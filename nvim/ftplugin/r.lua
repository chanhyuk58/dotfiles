local opts = { buffer = true, silent = true }

-- Indent (Buffer-local)
vim.opt_local.tabstop = 2
vim.opt_local.shiftwidth = 2
vim.opt_local.softtabstop = 2
vim.opt_local.expandtab = true

-- Run & View
vim.opt_local.makeprg = "R CMD BATCH --no-save '%:p'"
vim.keymap.set("n", "<C-T>", "<Cmd>silent write | silent make!<CR>", opts)
vim.keymap.set("n", "<C-O>", "<Cmd>split %:p:r.Rout<CR>", opts)

-- Slime
vim.keymap.set("n", ",l", "<Plug>SlimeLineSend", { buffer = true, remap = true })
vim.keymap.set("x", ",l", "<Plug>SlimeRegionSend", { buffer = true, remap = true })
vim.keymap.set("n", ",;", "<Plug>SlimeParagraphSend", { buffer = true, remap = true })
