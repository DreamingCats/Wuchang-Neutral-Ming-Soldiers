-- Release entry-point check in a standalone Lua runtime; not a game behavior test.
local scripts = assert(arg[1], "pass Scripts directory")
for _, name in ipairs({"main", "config", "runtime", "ming_policy", "ming_subtitle"}) do
    assert(loadfile(scripts .. "/" .. name .. ".lua"))
end
local config = assert(loadfile(scripts .. "/config.lua"))()
assert(config.enabled == true, "release default must be enabled")
local count = 0
for _, suffix in ipairs({"1", "2", "3", "4", "dlc"}) do
    local classes = dofile(scripts .. "/ming_chapter" .. suffix .. ".lua")
    assert(next(classes))
    for path in pairs(dofile(scripts .. "/ming_instances_chapter" .. suffix .. ".lua")) do
        assert(path:lower():find("^/game/maps/chapter" .. suffix .. "_logic/"))
        assert(not path:lower():find("_high", 1, true))
        count = count + 1
    end
end
assert(count == 245)
local installs = 0
local originalRequire = require
require = function(name)
    if name == "config" then return config end
    if name == "runtime" then
        return {install = function() installs = installs + 1 end}
    end
    return originalRequire(name)
end
assert(loadfile(scripts .. "/main.lua"))()
assert(installs == 1, "enabled must install runtime")
config.enabled = false
assert(loadfile(scripts .. "/main.lua"))()
assert(installs == 1, "disabled must not load/install runtime")
print("PASS: 15 Lua files parse; default=true; enabled loads runtime; disabled skips runtime")
