local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    -- lazyvim and its plugins
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    -- then everything in lua/plugins on top
    { import = "plugins" },
  },
  defaults = {
    -- only lazyvims own plugins lazy load by default, yours load at startup
        -- set this to true if you want yours lazy loaded too
    lazy = false,
    -- lots of plugins have old releases that can break things so stick to latest commits
    version = false, -- always the latest git commit
    -- version = "*", -- or the latest stable release for plugins that use semver
  },
  install = { colorscheme = { "tokyonight", "habamax" } },
  checker = {
    enabled = true, -- checks for plugin updates now and then
    notify = false, -- but doesnt pop up about it
  },
  performance = {
    rtp = {
      -- built in plugins nobody really uses
      disabled_plugins = {
        "gzip",
        -- "matchit",
        -- "matchparen",
        -- "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
