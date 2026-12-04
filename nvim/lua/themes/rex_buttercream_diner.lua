-- Port of Rex's built-in Buttercream Diner palette to NvChad/base46.
-- Colors come from Rex's themes.json: source ANSI colors and UI surface tokens.
local M = {}

M.base_30 = {
  white = "#4d3f33",
  darker_black = "#fbf3dd",
  black = "#fcf6e6", -- Rex terminal surface
  black2 = "#f0e9d6",
  one_bg = "#fdf8eb",
  one_bg2 = "#f2dfae",
  one_bg3 = "#ece4ce",
  grey = "#d7cdb9",
  grey_fg = "#8a7a68",
  grey_fg2 = "#918474",
  light_grey = "#756759",
  red = "#c8432f",
  baby_pink = "#e0553f",
  pink = "#b968a2",
  line = "#ece4ce",
  green = "#5c8a3c",
  vibrant_green = "#6fa24a",
  nord_blue = "#5089bf",
  blue = "#3f74a8",
  yellow = "#ac7c14",
  sun = "#c79320",
  purple = "#a2538c",
  dark_purple = "#a2538c",
  teal = "#38857a",
  orange = "#e0553f",
  cyan = "#479e91",
  statusline_bg = "#f0e9d6",
  lightbg = "#fdf8eb",
  pmenu_bg = "#d1603d",
  folder_bg = "#3f74a8",
}

M.base_16 = {
  base00 = "#fcf6e6",
  base01 = "#fdf8eb",
  base02 = "#f2dfae",
  base03 = "#918474",
  base04 = "#756759",
  base05 = "#4d3f33",
  base06 = "#8a7a68",
  base07 = "#4d3f33",
  base08 = "#c8432f",
  base09 = "#e0553f",
  base0A = "#ac7c14",
  base0B = "#5c8a3c",
  base0C = "#38857a",
  base0D = "#3f74a8",
  base0E = "#a2538c",
  base0F = "#b968a2",
}

M.type = "light"
M.polish_hl = {
  defaults = {
    Cursor = { fg = "#fbf3dd", bg = "#d1603d" },
    Visual = { fg = "#4d3f33", bg = "#f2dfae" },
  },
}

return require("base46").override_theme(M, "rex_buttercream_diner")
