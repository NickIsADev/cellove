local ConveyorGrapulsor = require("content/cells/grapulsors/ConveyorGrapulsor")

local CrossConveyorGrapulsor = setmetatable({
    name = "crossconveyorgrapulsor",
    k3 = 228,
    title = "Cross Conveyor Grapulsor",
    description = "Two Conveyor Grapulsors in one, facing forward and left.",
    outputs = { 0, 3 }
}, { __index = ConveyorGrapulsor })
CrossConveyorGrapulsor.__index = CrossConveyorGrapulsor

return CrossConveyorGrapulsor
