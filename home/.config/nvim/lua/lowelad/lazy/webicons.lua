return {
  "goolord/alpha-nvim",
  dependencies = { "nvim-mini/mini.icons" },
  config = function()
    local alpha = require("alpha")
    local dashboard = require("alpha.themes.dashboard")

    dashboard.section.buttons.val = {
      dashboard.button("n", "󰈔  New File", ":ene <BAR> startinsert<CR>"),
      dashboard.button("SPC f f", "󰈞  Fuzzy Find", ":Telescope find_files<CR>"),
      dashboard.button("SPC f r", "󰄉  Recent Files", ":Telescope oldfiles<CR>"),
      dashboard.button("SPC f g", "󰊄  Fuzzy Grep", ":Telescope git_files<CR>"),
      dashboard.button("q", "󰈆  Quit", "<cmd>q!<cr>"),
    }

    dashboard.section.footer.val = { os.date("%A, %B %-d, %Y") }
    dashboard.section.footer.opts.hl = "AlphaFooter"

    -- Vertically center the dashboard: top padding = half the leftover
    -- space between the window height and the rendered content.
    local function top_padding()
      local content = #dashboard.section.buttons.val -- one line per button
          + #dashboard.section.footer.val            -- footer lines
          + 1                                        -- inner padding below
      return math.max(1, math.floor((vim.o.lines - content) / 2) - 1)
    end

    dashboard.config.layout = {
      { type = "padding", val = top_padding() },
      dashboard.section.buttons,
      { type = "padding", val = 1 },
      dashboard.section.footer,
    }

    alpha.setup(dashboard.config)
    vim.cmd([[autocmd FileType alpha setlocal nofoldenable]])

    -- Keep it centered when the window is resized while open.
    vim.api.nvim_create_autocmd("VimResized", {
      callback = function()
        if vim.bo.filetype == "alpha" then
          dashboard.config.layout[1].val = top_padding()
          pcall(require("alpha").redraw)
        end
      end,
    })
  end,
}
