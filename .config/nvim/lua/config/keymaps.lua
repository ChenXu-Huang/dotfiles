local utils = require("vellum.core.utils")

local M = {}

if not utils.is_vscode then
    M.dsh_tui = {
        "n",
        "<leader>sd",
        function()
            local terminal = require("vellum.core.terminal")
            terminal.toggle("dsh", "vertical", {
                cmd = { "dsh-tui --resume", "dsh-tui" },
                escape = true,
                on_exit = function(code, term)
                    if code == 0 then
                        terminal.dispose(term)
                    elseif code then
                        vim.notify("dsh-tui exited with code " .. tostring(code), vim.log.levels.WARN)
                    end
                end,
            })
        end,
    }
end

return M
