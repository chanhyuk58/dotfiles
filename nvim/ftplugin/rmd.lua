local opts = { buffer = true, silent = true }

-- Indent (Buffer-local)
vim.opt_local.tabstop = 2
vim.opt_local.shiftwidth = 2
vim.opt_local.softtabstop = 2
vim.opt_local.expandtab = true

-- Compile & View
vim.opt_local.makeprg = 'R --vanilla --quiet -e "rmarkdown::render(\'%:p\')"'
vim.keymap.set("n", "<C-T>", "<Cmd>silent write | make! | cwindow<CR>", opts)
vim.keymap.set("n", "<C-O>", function()
  local pdf = vim.fn.expand("%:p:r") .. ".pdf"
  if vim.fn.filereadable(pdf) == 1 then
    vim.fn.jobstart({ "open", "-a", "Skim", pdf })
  end
end, opts)

-- Slime
vim.keymap.set("n", ",l", "<Plug>SlimeLineSend", { buffer = true, remap = true })
vim.keymap.set("x", ",l", "<Plug>SlimeRegionSend", { buffer = true, remap = true })
vim.keymap.set("n", ",;", "<Plug>SlimeParagraphSend", { buffer = true, remap = true })

-- Modification dates
vim.api.nvim_create_autocmd({ "BufWritePre", "FileWritePre" }, {
  buffer = 0,
  callback = function()
    local last_line = math.min(20, vim.fn.line("$"))
    for i = 1, last_line do
      local line = vim.fn.getline(i)
      if line:match("^modified:") then
        vim.fn.setline(i, "modified: " .. os.date("%Y-%m-%d %H:%M:%S"))
        break
      end
    end
  end,
})

-- Treesitter
vim.treesitter.language.register("markdown", "rmd")
pcall(vim.treesitter.start, 0, "markdown")
