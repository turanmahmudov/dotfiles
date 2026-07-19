return {
  { -- Icon provider for bufferline, lualine and render-markdown
    'echasnovski/mini.nvim',
    init = function()
      -- Plugins that ask for nvim-web-devicons get the mini.icons shim instead
      package.preload['nvim-web-devicons'] = function()
        require('mini.icons').mock_nvim_web_devicons()
        return package.loaded['nvim-web-devicons']
      end
    end,
  },
}
