local uname = vim.uv.os_uname()
local is_windows = uname.sysname == "Windows_NT"
local is_wsl = uname.release:find("WSL") ~= nil
local is_mac = uname.sysname == "Darwin"

local M = {}

local function check(cmd, behavior)
    if vim.fn.executable(cmd) == 1 then
        vim.health.ok(cmd .. " is installed.")
    elseif behavior then
        behavior()
    else
        vim.health.warn(cmd .. " is missing.")
    end
end

function M.check()
    vim.health.start("Personal")

    if is_windows or is_wsl then
        check(vim.fs.joinpath(vim.fn.stdpath("config"), "bin/im-select.exe"), function()
            vim.health.warn(
                "im-select.exe enables automatic IME switching for Chinese. See https://github.com/daipeihust/im-select"
            )
        end)
    end

    if is_mac then
        check("macism", function()
            vim.health.warn("macism enables automatic IME switching for Chinese.")
        end)
    end
end

return M
