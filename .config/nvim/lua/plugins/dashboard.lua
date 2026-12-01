return function(spec)
    local path = vim.fs.joinpath(vim.fn.stdpath("config"), "lua/plugins/init.lua")
    for _, item in ipairs(spec.opts.config.center) do
        if item.desc == "Edit user config" then
            item.desc = "Edit plugin registry"
            item.action = "edit " .. path
        end
    end
end
