local M = { sections = {}, overrides = {} }

M.sections.obsidian = require("plugins.obsidian").section
M.sections.luasnip = require("plugins.luasnip")
M.sections["code-runner"] = require("plugins.code_runner")

M.overrides["blink-cmp"] = require("plugins.blink")
M.overrides.dashboard = require("plugins.dashboard")

return M
