local BaseGrapulsor = require("content/cells/abstract/BaseGrapulsor")

local GrapulsorCCW = setmetatable({
    name = "grapulsor_ccw",
    k3 = 82,
    title = "Grapulsor (CCW)",
    description = "Drags the cells on every side of it counter-clockwise around itself every tick.",
    spin = -1
}, { __index = BaseGrapulsor })
GrapulsorCCW.__index = GrapulsorCCW

return GrapulsorCCW
