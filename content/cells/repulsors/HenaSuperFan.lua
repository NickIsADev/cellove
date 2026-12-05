local SuperFan = require("content/cells/repulsors/SuperFan")

local HenaSuperFan = setmetatable({
    name = "henasuperfan",
    k3 = 728,
    title = "Super Henafan",
    description = "Super Fan that only pushes in front of it and to both its sides.",
    outputs = { 0, 1, 3 }
}, { __index = SuperFan })
HenaSuperFan.__index = HenaSuperFan

return HenaSuperFan
