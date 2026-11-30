-- neo light colourscheme built from the same palette as the rest of the desktop
-- maple mono has a cursive italic so comments and keywords use it as an accent
local italic_groups = {
  "Comment", "@comment", "Keyword", "@keyword", "@keyword.function", "@keyword.return",
  "@keyword.conditional", "@keyword.repeat", "@variable.builtin", "@variable.parameter",
  "@type.builtin", "@attribute", "SpecialComment",
}

local c = {
  ink = "#1B1A19", cream = "#F0E6DA", sand = "#E6DACB", muted = "#7A6E66",
  lilac = "#D6B8EE", plum = "#8D58B3",
}

-- start screen colours, lilac first with plum where text needs to stay readable on cream
local dashboard = {
  NeoDashLilac = { fg = c.lilac },
  NeoDashInk = { fg = c.ink },
  NeoDashTitle = { fg = c.plum, bold = true, italic = true },
  SnacksDashboardNormal = { fg = c.ink, bg = c.cream },
  SnacksDashboardHeader = { fg = c.plum, bold = true },
  SnacksDashboardIcon = { fg = c.plum },
  SnacksDashboardKey = { fg = c.ink, bg = c.lilac, bold = true },
  SnacksDashboardDesc = { fg = c.ink },
  SnacksDashboardFooter = { fg = c.muted, italic = true },
  SnacksDashboardSpecial = { fg = c.plum, italic = true },
  SnacksDashboardTitle = { fg = c.plum, bold = true, italic = true },
  SnacksDashboardFile = { fg = c.ink },
  SnacksDashboardDir = { fg = c.muted },
}

return {
  { "nvim-mini/mini.base16", lazy = true },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = function()
        vim.o.background = "light"
        require("mini.base16").setup({
          palette = {
            base00 = "#F0E6DA", base01 = "#E6DACB", base02 = "#D9CBBA", base03 = "#7A6E66",
            base04 = "#5A504A", base05 = "#1B1A19", base06 = "#1B1A19", base07 = "#FBF5EE",
            base08 = "#C4473A", base09 = "#C8692A", base0A = "#B07D12", base0B = "#5C8A3A",
            base0C = "#2E8273", base0D = "#3E6DA6", base0E = "#8D58B3", base0F = "#6B3F1D",
          },
        })
        vim.g.colors_name = "neo"
        for _, group in ipairs(italic_groups) do
          local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
          hl.italic = true
          vim.api.nvim_set_hl(0, group, hl)
        end
        for group, spec in pairs(dashboard) do
          vim.api.nvim_set_hl(0, group, spec)
        end
      end,
    },
  },
}
