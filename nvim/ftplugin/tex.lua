local opts = { buffer = true, silent = true }

-- Indent (Buffer-local)
vim.opt_local.tabstop = 2
vim.opt_local.shiftwidth = 2
vim.opt_local.softtabstop = 2
vim.opt_local.expandtab = true

-- Compiler & Make
vim.cmd("compiler latexmk")
vim.opt_local.makeprg = "latexmk -pdflatex -file-line-error -interaction=nonstopmode '%:p'"

vim.keymap.set("n", "<C-T>", function()
  vim.cmd("silent write")
  vim.cmd("silent make! | cwindow")
end, { buffer = true, desc = "LaTeX Compile & Jump on Error" })

vim.keymap.set("n", "<C-C>", "<Cmd>silent !latexmk -c '%:p'<CR>", { buffer = true, desc = "LaTeX Clean Aux Files" })

vim.keymap.set("n", "<C-O>", function()
  local pdf = vim.fn.expand("%:p:r") .. ".pdf"
  if vim.fn.filereadable(pdf) == 1 then
    vim.fn.jobstart({ "open", "-a", "Skim", pdf })
  else
    vim.notify("PDF not found. Compile first!", vim.log.levels.WARN)
  end
end, { buffer = true, desc = "Open in Skim" })

-- Slime
vim.keymap.set("n", ",l", "<Plug>SlimeLineSend", { buffer = true, remap = true })
vim.keymap.set("x", ",l", "<Plug>SlimeRegionSend", { buffer = true, remap = true })
vim.keymap.set("n", ",;", "<Plug>SlimeParagraphSend", { buffer = true, remap = true })
