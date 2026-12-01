local config_root = vim.fs.dirname(debug.getinfo(1, "S").source:sub(2))
if config_root ~= "" then
    vim.opt.rtp:prepend(config_root)
end

local source = vim.env.VELLUM_SOURCE or vim.fn.expand("~/Projects/vellum.nvim")
if vim.fn.isdirectory(source) == 0 then
    error("[dotfiles] vellum.nvim not found at " .. source .. " (clone it there or set VELLUM_SOURCE)")
end
vim.opt.rtp:prepend(source)

local extra = require("config.extra")
local plugins = require("plugins")

require("vellum").setup({
    preset = "balanced",
    startup_dir = "~/Projects",
    extras = extra.extras,
    keymaps = require("config.keymaps"),
    groups = { o = "+obsidian", r = "+run" },
    plugins = plugins.sections,
    plugin_overrides = plugins.overrides,
    lsp = extra.lsp,
    hooks = require("config.hooks"),
})
