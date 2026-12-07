local M = { sections = {}, overrides = {} }

local obsidian = require("plugins.obsidian")
if vim.uv.fs_stat(obsidian.vault_path()) ~= nil then
    M.sections.obsidian = obsidian.section
end
M.sections.luasnip = require("plugins.luasnip")
M.sections["code-runner"] = require("plugins.code_runner")

M.overrides["blink-cmp"] = require("plugins.blink")
M.overrides.dashboard = require("plugins.dashboard")

return M
