return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      transparent_background = true,
      float = {
        transparent = true,
      },
      custom_highlights = function(colors)
        local border = { fg = colors.pink, bg = colors.none }
        return {
          -- Match FloaX rounded magenta border (Kitty ANSI magenta = Catppuccin Mocha pink)
          FloatBorder = border,
          LspInfoBorder = border,
          Pmenu = { bg = colors.none },
          PmenuBorder = border,
          BlinkCmpMenuBorder = border,
          BlinkCmpDocBorder = border,
          BlinkCmpSignatureHelpBorder = border,
          SnacksPickerBorder = border,
          SnacksPickerBoxBorder = border,
          SnacksPickerInputBorder = border,
          SnacksPickerListBorder = border,
          SnacksPickerPreviewBorder = border,
          TelescopeBorder = border,
          TelescopePromptBorder = border,
          TelescopeResultsBorder = border,
          TelescopePreviewBorder = border,
          WhichKeyBorder = border,
          NoiceCmdlinePopupBorder = border,
          NoicePopupBorder = border,
        }
      end,
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      -- Use catppuccin-nvim explicitly so Neovim 0.12's built-in catppuccin.vim does not shadow the plugin
      colorscheme = "catppuccin-nvim",
    },
  },
  {
    "folke/noice.nvim",
    opts = {
      presets = {
        lsp_doc_border = true,
      },
    },
  },
}
