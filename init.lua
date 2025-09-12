local opt = vim.opt
opt.expandtab = true
opt.autoindent = true
opt.softtabstop = 4
opt.shiftwidth = 4
opt.colorcolumn = "120"
opt.relativenumber = true

pcall(vim.cmd.colorscheme, "seoul256")

pcall(function()
  require("nvim-tree").setup()
end)

pcall(function()
  require("lsp_auto_hover").setup()
end)

pcall(function()
  require("flutter-tools").setup({})
end)

pcall(function()
  require("sus").setup({})
end)
