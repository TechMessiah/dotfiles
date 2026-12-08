return {
  {
    "preservim/vim-pencil",
    ft = { "markdown", "text", "fountain" },
    init = function()
      vim.g["pencil#wrapModeDefault"] = "soft"
    end,
    config = function()
      local function soft()
        if vim.tbl_contains({ "markdown", "text", "fountain" }, vim.bo.filetype) then
          vim.cmd("SoftPencil")
        end
      end
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "markdown", "text", "fountain" },
        callback = soft,
      })
      soft()
    end,
  },
  {
    "kblin/vim-fountain",
    ft = "fountain",
  },
  {
    "shortcuts/no-neck-pain.nvim",
    cmd = { "NoNeckPain", "NoNeckPainResize", "NoNeckPainWidthUp", "NoNeckPainWidthDown" },
    keys = {
      {
        "<leader>zw",
        function()
          require("no-neck-pain").toggle()
          vim.schedule(function()
            require("config.prose").sync_column_separators()
          end)
        end,
        desc = "Toggle writing column",
      },
      {
        "<leader>zn",
        function()
          require("config.prose").toggle_writing_numbers()
        end,
        desc = "Toggle writing line numbers",
      },
    },
    opts = {
      width = 80,
      mappings = { enabled = false },
      buffers = {
        wo = {
          signcolumn = "no",
          foldcolumn = "0",
          number = false,
          relativenumber = false,
        },
      },
      callbacks = {
        postEnable = function()
          require("config.prose").sync_column_separators()
        end,
        postDisable = function()
          require("config.prose").sync_column_separators()
        end,
      },
    },
    config = function(_, opts)
      require("no-neck-pain").setup(opts)
      vim.api.nvim_set_hl(0, "WritingColumnSeparator", { fg = "NONE", bg = "NONE" })
      vim.api.nvim_create_autocmd("ColorScheme", {
        callback = function()
          vim.api.nvim_set_hl(0, "WritingColumnSeparator", { fg = "NONE", bg = "NONE" })
        end,
      })
      vim.api.nvim_create_autocmd({ "WinClosed", "WinEnter" }, {
        callback = function()
          local state = package.loaded["no-neck-pain.state"]
          if state and not state.enabled then
            require("config.prose").sync_column_separators()
          end
        end,
      })
    end,
  },
}
