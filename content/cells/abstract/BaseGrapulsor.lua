local BaseCell = require("content/cells/abstract/BaseCell")
local constants = require("src/constants")

local BaseGrapulsor = setmetatable({
    categories = { "grapulsors" },
    subtick = { "grapulsor" },
    directional = true,
    outputs = { 0, 1, 2, 3 }
}, { __index = BaseCell })
BaseGrapulsor.__index = BaseGrapulsor

function BaseGrapulsor:update(_, direction)
    local facing = constants.directions[direction]

    self.simulator.movement:flank(self.x, self.y, facing[1], facing[2], { side = self.spin and -self.spin })
end

return BaseGrapulsor
