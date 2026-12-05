local SuperFan = require("content/cells/repulsors/SuperFan")

local QuasiSuperFan = setmetatable({
    name = "quasisuperfan",
    k3 = 726,
    title = "Super Quasifan",
    description = "Super Fan that only pushes in front of it.",
    outputs = { 0 }
}, { __index = SuperFan })
QuasiSuperFan.__index = QuasiSuperFan

return QuasiSuperFan
