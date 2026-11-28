local M = {}

local replacements = {
  ["−"] = "-", ["≤"] = "\\le", ["≥"] = "\\ge",
  ["∈"] = "\\in", ["∪"] = "\\cup", ["∩"] = "\\cap",
  ["≈"] = "\\approx", ["≠"] = "\\neq", ["∞"] = "\\infty",
}

local greek_names = { "alpha", "beta", "gamma", "delta", "epsilon", "zeta", "eta", "theta", "iota", "kappa", "lambda", "mu", "nu", "xi", "omicron", "pi", "rho", "sigma", "tau", "upsilon", "phi", "chi", "psi", "omega" }
for i, name in ipairs(greek_names) do
  replacements[vim.fn.nr2char(0x03B1 + i - 1)] = "\\" .. name
end

function M.clean_unicode_paste()
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  for i, line in ipairs(lines) do
    local modified = false
    
    for unicode, latex in pairs(replacements) do
      local start_idx = 1
      while true do
        local found_idx = string.find(line, unicode, start_idx, true)
        if not found_idx then break end
        
        local before = string.sub(line, 1, found_idx - 1)
        local _, dollar_count = string.gsub(before, "%$", "")
        
        if dollar_count % 2 == 1 then
          line = string.sub(line, 1, found_idx - 1) .. latex .. string.sub(line, found_idx + string.len(unicode))
          start_idx = found_idx + string.len(latex)
        else
          local wrapped = "$" .. latex .. "$"
          line = string.sub(line, 1, found_idx - 1) .. wrapped .. string.sub(line, found_idx + string.len(unicode))
          start_idx = found_idx + string.len(wrapped)
        end
        modified = true
      end
    end
    
    if modified then
      vim.api.nvim_buf_set_lines(0, i - 1, i, false, {line})
    end
  end
end

vim.keymap.set('n', '<leader>cu', M.clean_unicode_paste, { desc = "Clean Unicode" })
vim.api.nvim_create_user_command('CleanUnicode', M.clean_unicode_paste, {})

return M
