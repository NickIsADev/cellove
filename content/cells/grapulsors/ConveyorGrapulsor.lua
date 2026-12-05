local BaseGrapulsor = require("content/cells/abstract/BaseGrapulsor")

local ConveyorGrapulsor = setmetatable({
    name = "conveyorgrapulsor",
    k3 = 227,
    title = "Conveyor Grapulsor",
    description = "Drags the cells on both of its sides forward every tick.",
    outputs = { 0 }
}, { __index = BaseGrapulsor })
ConveyorGrapulsor.__index = ConveyorGrapulsor

return ConveyorGrapulsor
