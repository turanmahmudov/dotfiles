-- External theme switcher for system-wide theme integration
-- The generated file is written by the theme tool outside of Neovim.
-- SIGUSR1 tells a running instance to re-read it.

local generated_theme_file = vim.fn.expand '~/.config/themes/_generated/nvim.lua'

local function applyExternalTheme(silent)
  if vim.fn.filereadable(generated_theme_file) == 0 then
    if not silent then
      vim.notify('Theme config not found: ' .. generated_theme_file, vim.log.levels.INFO)
    end
    vim.cmd 'colorscheme nordfox'
    return
  end

  local success, err = pcall(dofile, generated_theme_file)
  if not success then
    vim.notify('Error loading external theme: ' .. tostring(err), vim.log.levels.WARN)
  elseif not silent then
    vim.notify('External theme reloaded', vim.log.levels.INFO)
  end
end

vim.api.nvim_create_autocmd('VimEnter', {
  group = vim.api.nvim_create_augroup('external-theme', { clear = true }),
  callback = function()
    applyExternalTheme(true)
  end,
})

vim.api.nvim_create_user_command('ReloadExternalTheme', function()
  applyExternalTheme(false)
end, {
  desc = 'Reload external theme configuration',
})

local signal = vim.uv.new_signal()
vim.uv.signal_start(signal, 'sigusr1', function()
  vim.schedule(function()
    vim.defer_fn(function()
      applyExternalTheme(false)
    end, 50)
  end)
end)
