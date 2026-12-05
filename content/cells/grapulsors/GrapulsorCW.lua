local BaseGrapulsor = require("content/cells/abstract/BaseGrapulsor")

local GrapulsorCW = setmetatable({
    name = "grapulsor_cw",
    k3 = 81,
    title = "Grapulsor (CW)",
    description = "Drags the cells on every side of it clockwise around itself every tick.",
    spin = 1
}, { __index = BaseGrapulsor })
GrapulsorCW.__index = GrapulsorCW

return GrapulsorCW
