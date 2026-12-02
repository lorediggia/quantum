local env = require("env")
for _, m in ipairs({ "look", "rules", "binds", "autostart" }) do require(m) end
local path = env.dotfiles .. "/local/hypr-local.lua"
local f = io.open(path)
if f then f:close(); dofile(path) end
