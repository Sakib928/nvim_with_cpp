-- Bootstrap Lazy.nvim (optional, still loaded for plugin use if needed later)
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Load plugins (you can add plugin configs in lua/plugins.lua later)
require("lazy").setup({
  -- Auto-pairs for automatic bracket closing
  {
    "windwp/nvim-autopairs",
    config = function()
      require("nvim-autopairs").setup({})
    end,
  },
  -- Other plugins (if any) go here
})

-- Filetype detection for .cpp
vim.filetype.add({
  extension = {
    cpp = "cpp",
  },
})

-- Editor basics
vim.opt.number = true             -- Show line numbers
vim.opt.relativenumber = true    -- Relative line numbers
vim.cmd('syntax on')             -- Enable syntax highlighting

-- Function keybindings for C++ CP workflow

-- Compile (F5)
vim.keymap.set('n', '<F5>', function()
  local filename = vim.fn.expand('%:t:r')         -- File name (without path or extension)
  local filepath = vim.fn.expand('%:p')           -- Full path of current file
  local outpath = "/tmp/" .. filename             -- Binary output path

  vim.cmd('w')  -- Save file
  vim.cmd('split | term g++ -std=c++20 -O2 -Wall ' .. filepath .. ' -o ' .. outpath)
end)

-- Compile and Run (F6)
vim.keymap.set('n', '<F6>', function()
  local filename = vim.fn.expand('%:t:r')         -- File name without extension
  local filepath = vim.fn.expand('%:p')           -- Full path of current file
  local outpath = "/tmp/" .. filename             -- Output binary path

  vim.cmd('w')  -- Save file
  vim.cmd('!g++ -std=c++20 -O2 -Wall ' .. filepath .. ' -o ' .. outpath)
  vim.cmd('split | terminal ' .. outpath)
end)

-- Toggle comment with Ctrl+/
vim.keymap.set('n', '<C-/>', function()
  local filetype = vim.bo.filetype
  local comment_string = "//"
  
  -- Get current line
  local line = vim.api.nvim_get_current_line()
  
  -- Check if line is already commented
  if line:match("^%s*" .. comment_string) then
    -- Uncomment: remove the comment string
    local new_line = line:gsub("^%s*" .. comment_string, "")
    vim.api.nvim_set_current_line(new_line)
  else
    -- Comment: add comment string at the beginning
    local new_line = comment_string .. " " .. line
    vim.api.nvim_set_current_line(new_line)
  end
end, { desc = "Toggle comment" })

-- Also work in visual mode to comment multiple lines
vim.keymap.set('v', '<C-/>', function()
  local comment_string = "//"
  local start_line = vim.fn.line("v")
  local end_line = vim.fn.line(".")
  
  -- Ensure start_line is before end_line
  if start_line > end_line then
    start_line, end_line = end_line, start_line
  end
  
  -- Check if all selected lines are commented
  local all_commented = true
  for i = start_line, end_line do
    local line = vim.api.nvim_buf_get_lines(0, i-1, i, false)[1]
    if not line:match("^%s*" .. comment_string) then
      all_commented = false
      break
    end
  end
  
  -- Toggle comments for all selected lines
  for i = start_line, end_line do
    local line = vim.api.nvim_buf_get_lines(0, i-1, i, false)[1]
    if all_commented then
      -- Uncomment
      local new_line = line:gsub("^%s*" .. comment_string, "")
      vim.api.nvim_buf_set_lines(0, i-1, i, false, { new_line })
    else
      -- Comment
      if not line:match("^%s*" .. comment_string) then
        local new_line = comment_string .. " " .. line
        vim.api.nvim_buf_set_lines(0, i-1, i, false, { new_line })
      end
    end
  end
end, { desc = "Toggle comment selection" })
