local utils = require("vellum.core.utils")

local previous_im_code_mac = nil

return function()
    local config_path = vim.fn.stdpath("config")
    local ime_autogroup = vim.api.nvim_create_augroup("ImeAutoGroup", { clear = true })

    if utils.is_windows or utils.is_wsl then
        local im_select_path = vim.fs.joinpath(config_path, "bin/im-select.exe")

        if vim.uv.fs_stat(im_select_path) then
            local function autocmd(event, code)
                vim.api.nvim_create_autocmd(event, {
                    group = ime_autogroup,
                    callback = function()
                        vim.cmd(":silent :!" .. im_select_path .. " " .. code)
                    end,
                })
            end

            autocmd("InsertLeave", 1033)
            autocmd("InsertEnter", 2052)
            autocmd("VimLeavePre", 2052)
        end
    elseif utils.is_mac then
        if vim.fn.executable("macism") == 1 then
            vim.api.nvim_create_autocmd("InsertLeave", {
                group = ime_autogroup,
                callback = function()
                    vim.system({ "macism" }, { text = true }, function(out)
                        previous_im_code_mac = string.gsub(out.stdout, "\n", "")
                    end)
                    vim.cmd(":silent :!macism com.apple.keylayout.ABC")
                end,
            })

            vim.api.nvim_create_autocmd("InsertEnter", {
                group = ime_autogroup,
                callback = function()
                    if previous_im_code_mac then
                        vim.cmd(":silent :!macism " .. previous_im_code_mac)
                    end
                    previous_im_code_mac = nil
                end,
            })
        end
    elseif utils.is_linux then
        vim.cmd([[
            let fcitx5state=system("fcitx5-remote")
            autocmd InsertLeave * :silent let fcitx5state=system("fcitx5-remote")[0] | silent !fcitx5-remote -c
            autocmd InsertEnter * :silent if fcitx5state == 2 | call system("fcitx5-remote -o") | endif
        ]])
    end
end
