return {
  {
    "navarasu/onedark.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("onedark").setup({
        style = "dark",
        transparent = true,
        code_style = {
          comments = "italic",
          keywords = "bold",
          functions = "none",
          strings = "none",
          variables = "none",
        },
        highlights = {
          NormalFloat = { bg = "#1e2125" },
          FloatBorder = { bg = "#1e2125" },
          Pmenu = { bg = "#1e2125" },
          PmenuSel = { bg = "#3e4451" },
          PmenuSbar = { bg = "#1e2125" },
          PmenuThumb = { bg = "#3e4451" },
          NoiceCmdlinePopup = { bg = "#1e2125" },
          NoiceCmdlinePopupBorder = { bg = "#1e2125" },
          LineNr = { fg = "#3e4451" },
          CursorLineNr = { fg = "#abb2bf" },
          SnacksNormal = { bg = "#1e2125" },
          SnacksNormalNC = { bg = "#1e2125" },
          SnacksPickerNormal = { bg = "#1e2125" },
          SnacksPickerBorder = { bg = "#1e2125" },
          SnacksPickerPrompt = { bg = "#1e2125" },
          SnacksPickerInput = { bg = "#1e2125" },
          SnacksExplorerNormal = { bg = "#1e2125" },
          SnacksExplorerBorder = { bg = "#1e2125" },
          SnacksBackdrop = { bg = "#000000" },
          -- Avante sidebar: no float block or pill headers, just one faint
          -- separator line. Avante skips groups that are already defined.
          AvanteSidebarNormal = { fg = "#abb2bf", bg = "none" },
          AvanteSidebarWinSeparator = { fg = "#3e4451", bg = "none" },
          AvanteSidebarWinHorizontalSeparator = { fg = "#3e4451", bg = "none" },
          AvanteSectionSeparator = { fg = "#2c313a", bg = "none" }, -- lines between sidebar sections
          AvanteTitle = { fg = "#5c6370", bg = "none" },
          AvanteReversedTitle = { fg = "#5c6370", bg = "none" },
          AvanteSubtitle = { fg = "#5c6370", bg = "none" },
          AvanteReversedSubtitle = { fg = "#5c6370", bg = "none" },
          AvanteThirdTitle = { fg = "#5c6370", bg = "none" },
          AvanteReversedThirdTitle = { fg = "#5c6370", bg = "none" },
          -- Avante state pills (generating, thinking, ...): avante's own
          -- colors, moved from the background onto the text.
          AvanteStateSpinnerGenerating = { fg = "#ab9df2", bg = "none" },
          AvanteStateSpinnerToolCalling = { fg = "#56b6c2", bg = "none" },
          AvanteStateSpinnerFailed = { fg = "#e06c75", bg = "none" },
          AvanteStateSpinnerSucceeded = { fg = "#98c379", bg = "none" },
          AvanteStateSpinnerSearching = { fg = "#c678dd", bg = "none" },
          AvanteStateSpinnerThinking = { fg = "#c678dd", bg = "none" },
          AvanteStateSpinnerCompacting = { fg = "#c678dd", bg = "none" },
        },
      })
      -- `onedark.load()` is itself `:colorscheme onedark`, so calling both
      -- sourced colors/onedark.lua twice (~5ms) and fired ColorScheme twice.
      vim.cmd("colorscheme onedark")
    end,
  },
}
