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
