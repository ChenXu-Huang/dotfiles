local config_root = vim.fs.dirname(debug.getinfo(1, "S").source:sub(2))
if config_root ~= "" then
    vim.opt.rtp:prepend(config_root)
end

local source = vim.env.VELLUM_SOURCE
if source == nil or source == "" then
    local checkout = vim.fn.expand("~/Projects/vellum.nvim")
    if vim.fn.isdirectory(checkout) == 1 then
        source = checkout
    end
end

if source ~= nil and source ~= "" then
    if vim.fn.isdirectory(source) == 0 then
        error("[dotfiles] VELLUM_SOURCE is not a directory: " .. source)
    end
    vim.opt.rtp:prepend(source)
else
    vim.pack.add({
        {
            src = "https://github.com/vellum-nvim/vellum.nvim",
            version = vim.version.range("0.2"),
        },
    })
end

if vim.g.vscode ~= nil then
    require("vellum.vscode").setup({
        plugins = {
            luasnip = require("plugins.luasnip"),
        },
    })
else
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
end
