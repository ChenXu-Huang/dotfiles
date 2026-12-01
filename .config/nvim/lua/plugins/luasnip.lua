local config_root = vim.fn.stdpath("config")

return {
    "L3MON4D3/LuaSnip",
    build = "make install_jsregexp",
    dependencies = { "rafamadriz/friendly-snippets" },
    opts = {
        enable_autosnippets = true,
    },
    config = function(opts)
        local luasnip = require("luasnip")
        luasnip.setup(opts)
        luasnip.filetype_extend("plaintex", { "tex" })

        local from_vscode = require("luasnip.loaders.from_vscode")
        local json_path = vim.fs.joinpath(config_root, "snippets")
        if vim.fn.isdirectory(json_path) == 1 then
            from_vscode.lazy_load({ paths = { json_path } })
        end

        vim.api.nvim_create_autocmd("User", {
            pattern = "VellumAfter blink-cmp",
            once = true,
            callback = function()
                from_vscode.lazy_load()
            end,
        })

        local from_lua = require("luasnip.loaders.from_lua")
        local lua_path = vim.fs.joinpath(config_root, "lua/snippets")
        if vim.fn.isdirectory(lua_path) == 1 then
            from_lua.lazy_load({ paths = { lua_path } })
        end
    end,
}
