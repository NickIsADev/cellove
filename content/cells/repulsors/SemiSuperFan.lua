local SuperFan = require("content/cells/repulsors/SuperFan")

local SemiSuperFan = setmetatable({
    name = "semisuperfan",
    k3 = 725,
    title = "Super Semifan",
    description = "Super Fan that only pushes in front of and behind it.",
    outputs = { 0, 2 }
}, { __index = SuperFan })
SemiSuperFan.__index = SemiSuperFan

return SemiSuperFan
