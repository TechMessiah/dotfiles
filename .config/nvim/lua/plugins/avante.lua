return {
  {
    "yetone/avante.nvim",
    build = "make",
    event = "VeryLazy",
    version = false, -- avante breaks on tagged releases; track main
    init = function()
      -- Per-pane look. Section lines get their own fainter group: avante maps
      -- WinSeparator to AvanteSidebarWinSeparator in every pane and on the
      -- code window, so changing that would also fade the outer border.
      -- Text starts flush against the border except in the input (it has a
      -- sign-column gutter), so the other panes get a small blank one.
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "Avante", "AvanteInput", "AvanteSelectedFiles", "AvanteSelectedCode", "AvanteTodos" },
        group = vim.api.nvim_create_augroup("avante_panes", { clear = true }),
        callback = function(ev)
          vim.schedule(function()
            local win = vim.fn.bufwinid(ev.buf)
            if win == -1 then return end
            vim.wo[win].winhighlight =
              vim.wo[win].winhighlight:gsub("WinSeparator:[^,]*", "WinSeparator:AvanteSectionSeparator")
            if vim.bo[ev.buf].filetype ~= "AvanteInput" then vim.wo[win].statuscolumn = "  " end
          end)
        end,
      })

      -- Avante stacks the selected-files list above the Ask input and has no
      -- option to change that. Each time the list is (re)created, move it
      -- below the input and let avante re-apply its section heights.
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "AvanteSelectedFiles",
        group = vim.api.nvim_create_augroup("avante_files_below_input", { clear = true }),
        callback = function(ev)
          vim.schedule(function()
            local files = vim.fn.bufwinid(ev.buf)
            local input = vim.iter(vim.api.nvim_tabpage_list_wins(0)):find(
              function(win) return vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "AvanteInput" end
            )
            if files == -1 or not input then return end
            vim.fn.win_splitmove(files, input, { rightbelow = true })
            local sidebar = require("avante").get()
            if sidebar then sidebar:adjust_layout() end
          end)
        end,
      })
    end,
    ---@module 'avante'
    ---@type avante.Config
    opts = {
      -- "codex" is avante's built-in ACP provider. It spawns `codex-acp`
      -- (npm i -g @agentclientprotocol/codex-acp), which reuses the
      -- ChatGPT login in ~/.codex, so no API key is needed.
      provider = "codex",
      input = { provider = "snacks" },
      selector = { provider = "snacks" },
      windows = {
        fillchars = "eob: ,vert:│",
        sidebar_header = { rounded = false, align = "left" },
      },
    },
    config = function(_, opts)
      require("avante").setup(opts)

      -- Header alignment is one global option and the selected-files title
      -- is built with an icon baked in. Center that one title, without the icon.
      local Sidebar = require("avante.sidebar")
      local header = require("avante.config").windows.sidebar_header
      local render_header = Sidebar.render_header
      function Sidebar:render_header(winid, bufnr, text, ...)
        local files = self.containers.selected_files
        if not (files and winid == files.winid) then return render_header(self, winid, bufnr, text, ...) end
        local align = header.align
        header.align = "center"
        render_header(self, winid, bufnr, (text:gsub("^.-Selected", "Selected")), ...)
        header.align = align
      end
    end,
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      { "ColinKennedy/mega.cmdparse", dependencies = { "ColinKennedy/mega.logging" } },
      "folke/snacks.nvim",
      "nvim-mini/mini.icons",
    },
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    optional = true,
    ft = { "Avante" },
    opts = { file_types = { "markdown", "markdown.mdx", "rmd", "Avante" } },
  },
}
