return {
  "f-person/auto-dark-mode.nvim",
  event = "VeryLazy",
  opts = function()
    local themes = require("chadrc").base46.theme_toggle

    local function set_theme(background, theme)
      local config = require("nvconfig").base46
      vim.o.background = background
      if config.theme ~= theme then
        config.theme = theme
        require("base46").load_all_highlights()
      end
    end

    return {
      set_light_mode = function()
        set_theme("light", themes[1])
      end,
      set_dark_mode = function()
        set_theme("dark", themes[2])
      end,
      update_interval = 3000,
      fallback = "dark",
    }
  end,
}
