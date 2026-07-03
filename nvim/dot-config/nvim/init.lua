vim.o.termguicolors = true
vim.o.shiftwidth = 2
vim.o.tabstop = 2
vim.o.expandtab = true
vim.o.softtabstop = 2
vim.o.smartindent = true
vim.o.breakindent = true
vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = "yes"
vim.o.clipboard = "unnamedplus"
vim.o.scrolloff = 8
vim.o.wrap = false
vim.o.mouse = "a"
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.hlsearch = true
vim.o.inccommand = "split"
vim.o.undofile = true
vim.o.updatetime = 250
vim.o.list = true
vim.o.cursorline = true
vim.o.winborder = "bold"
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

vim.g.netrw_preview = 1
vim.g.netrw_liststyle = 3
vim.g.netrw_winsize = 30
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local map = vim.keymap.set

map('n', "<ESC>", "<cmd>nohl<CR>")

map('n', '<leader>cr', ':update<CR> :source<CR>')

-- FORCE MYSELF TO USE hjkl FOR NAV
map('n', '<left>', '<cmd>echo "Use h to move left!"<CR>')
map('n', '<right>', '<cmd>echo "Use l to move right!"<CR>')
map('n', '<up>', '<cmd>echo "Use k to move up!"<CR>')
map('n', '<down>', '<cmd>echo "Use j to move down!"<CR>')

-- See `:help vim.diagnostic.*` for documentation on any of the below functions
map('n', '<leader>e', vim.diagnostic.open_float)
map('n', '<leader>q', vim.diagnostic.setloclist)

local virt_lines_ns = vim.api.nvim_create_namespace 'on_diagnostic_jump'
--- @param diagnostic? vim.Diagnostic
--- @param bufnr integer
local function on_jump(diagnostic, bufnr)
  if not diagnostic then return end
  vim.diagnostic.show(
    virt_lines_ns,
    bufnr,
    { diagnostic },
    { virtual_lines = { current_line = true }, virtual_text = true }
  )
end
vim.diagnostic.config({ jump = { on_jump = on_jump } })

vim.pack.add({
  "https://github.com/Shatur/neovim-ayu",
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/mason-org/mason.nvim",
  "https://github.com/mason-org/mason-lspconfig.nvim",
  "https://github.com/ibhagwan/fzf-lua",
  "https://github.com/ibhagwan/fzf-lua",
  "https://github.com/stevearc/oil.nvim",
  "https://github.com/ray-x/go.nvim",
})

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client ~= nil and client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = false })
    end
  end,
})

require "ayu".colorscheme()
require "mason".setup()
local lsps = { "lua_ls", "bashls", "jsonls", "yamlls", "zls", "autotools_ls", "terraformls", "clangd" }
require "mason-lspconfig".setup({
  ensure_installed = lsps,
})
require "nvim-treesitter".setup()
local treesitter_langs = { "lua", "vim", "go", "hcl", "python", "yaml", "c", "javascript", "zig", "odin", "typescript" }
require("nvim-treesitter").install(treesitter_langs)
vim.api.nvim_create_autocmd('FileType', {
  pattern = treesitter_langs,
  callback = function() vim.treesitter.start() end,
})
require "fzf-lua".setup()
require("oil").setup({
  view_options = {
    show_hidden = true,
  },
  keymaps = {
    ["cp"] = "actions.copy_to_system_clipboard",
    ["pp"] = "actions.paste_from_system_clipboard",
  },
})
vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })

require "go".setup()

-- Run gofmt + goimports on save
local format_sync_grp = vim.api.nvim_create_augroup("goimports", {})
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*.go",
  callback = function()
    require('go.format').goimports()
  end,
  group = format_sync_grp,
})

vim.lsp.enable(lsps)
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      workspace = {
        library = vim.api.nvim_get_runtime_file("", true)
      }
    }
  }
})

map('n', '<leader>lf', vim.lsp.buf.format)
