local opts = { buffer = true, silent = true }

-- Indent (Buffer-local)
vim.opt_local.tabstop = 2
vim.opt_local.shiftwidth = 2
vim.opt_local.softtabstop = 2
vim.opt_local.expandtab = true

-- Compile
local function compile_beamer_with_style()
  local buf_content = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
  local filename = vim.fn.expand("%")
  local output = vim.fn.expand("%:r") .. ".pdf"
  local cmd = "pandoc " .. vim.fn.shellescape(filename) .. " -o " .. vim.fn.shellescape(output)

  if buf_content:find("beamer") then
    cmd = cmd .. " -t beamer"
  end

  if buf_content:find("bibliography:") then
    cmd = cmd .. " --citeproc"
    local filter_path = vim.fn.stdpath("config") .. "/ftplugin/cite-format.lua"
    if vim.fn.filereadable(filter_path) == 1 then
      cmd = cmd .. " --lua-filter=" .. vim.fn.shellescape(filter_path)
    end
  end

  print("Compiling (Async)...")
  local stderr_lines = {}

  vim.fn.jobstart(cmd, {
    stdout_buffered = true,
    stderr_buffered = true,
    on_stderr = function(_, data)
      if data then
        for _, line in ipairs(data) do
          if line ~= "" then table.insert(stderr_lines, line) end
        end
      end
    end,
    on_exit = function(_, code)
      if code == 0 then
        print("Success: " .. output)
        vim.fn.setqflist({})
        vim.cmd("cclose")
      else
        vim.fn.setqflist({}, "r", {
          title = "Pandoc Errors",
          lines = stderr_lines,
          efm = "%E! LaTeX Error: %m," ..
                "%E! %m," ..
                "%Cl.%l %m," ..
                "%+C  %m," ..
                "pandoc: %f: line %l\\, column %c: %m," ..
                "pandoc: %f: %m," ..
                "pandoc: %m",
        })
        vim.cmd("copen")
        vim.notify("Pandoc failed! Check Quickfix list (:copen)", vim.log.levels.ERROR)
      end
    end,
  })
end

vim.keymap.set("n", "<C-T>", compile_beamer_with_style, { buffer = true, desc = "Smart Pandoc Compile" })

-- View
vim.keymap.set("n", "<C-O>", function()
  local pdf = vim.fn.expand("%:r") .. ".pdf"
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
