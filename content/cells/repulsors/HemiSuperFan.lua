local SuperFan = require("content/cells/repulsors/SuperFan")

local HemiSuperFan = setmetatable({
    name = "hemisuperfan",
    k3 = 727,
    title = "Super Hemifan",
    description = "Super Fan that only pushes in front of it and to its left.",
    outputs = { 0, 3 }
}, { __index = SuperFan })
HemiSuperFan.__index = HemiSuperFan

return HemiSuperFan
