return {
  {
    'saghen/blink.cmp',
    version = '1.*',
    event = { 'InsertEnter', 'CmdlineEnter' },
    dependencies = {
      {
        'L3MON4D3/LuaSnip',
        build = (function()
          if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then
            return
          end
          return 'make install_jsregexp'
        end)(),
        dependencies = {
          {
            'rafamadriz/friendly-snippets',
            config = function()
              require('luasnip.loaders.from_vscode').lazy_load()
              require('luasnip.loaders.from_snipmate').lazy_load { paths = { './snippets' } }

              require('luasnip').filetype_extend('typescript', { 'tsdoc' })
              require('luasnip').filetype_extend('javascript', { 'jsdoc' })
              require('luasnip').filetype_extend('php', { 'phpdoc' })
            end,
          },
        },
      },
      'folke/lazydev.nvim',
    },
    opts = {
      keymap = {
        preset = 'none',
        ['<C-n>'] = { 'select_next', 'fallback_to_mappings' },
        ['<C-p>'] = { 'select_prev', 'fallback_to_mappings' },
        ['<C-y>'] = { 'select_and_accept', 'fallback' },
        ['<C-e>'] = { 'hide', 'fallback' },
        ['<C-Space>'] = { 'show', 'show_documentation', 'hide_documentation' },
        ['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
        ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
        ['<C-l>'] = { 'snippet_forward', 'fallback' },
        ['<C-h>'] = { 'snippet_backward', 'fallback' },
        ['<Down>'] = { 'hide', 'fallback' },
        ['<Up>'] = { 'hide', 'fallback' },
      },
      appearance = {
        nerd_font_variant = 'mono',
      },
      snippets = {
        preset = 'luasnip',
      },
      completion = {
        accept = {
          auto_brackets = { enabled = true },
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 200,
        },
        ghost_text = {
          enabled = true,
        },
        list = {
          selection = {
            preselect = true,
            auto_insert = false,
          },
        },
        menu = {
          draw = {
            columns = {
              { 'kind_icon' },
              { 'label', 'label_description', gap = 1 },
              { 'kind' },
            },
          },
        },
      },
      cmdline = {
        enabled = true,
        completion = {
          menu = { auto_show = true },
        },
      },
      signature = {
        enabled = true,
      },
      sources = {
        default = { 'lazydev', 'lsp', 'path', 'snippets', 'buffer' },
        providers = {
          lazydev = {
            name = 'LazyDev',
            module = 'lazydev.integrations.blink',
            score_offset = 100,
          },
        },
      },
      fuzzy = {
        implementation = 'prefer_rust_with_warning',
      },
    },
  },
}
-- vim: ts=2 sts=2 sw=2 et
