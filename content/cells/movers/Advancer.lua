local BaseCell = require("content/cells/abstract/BaseCell")
local constants = require("src/constants")

local Advancer = setmetatable({
    name = "advancer",
    k3 = 28,
    title = "Advancer",
    description = "Puller and Mover in one.",
    categories = { "movers", "pullers" },
    subtick = { "puller" },
    drive = { push = true, pull = true, grab = true },
    directional = true
}, { __index = BaseCell })
Advancer.__index = Advancer

function Advancer:force(dx, dy, action)
    if action == "grab" then return 0 end
    return self:_along(dx, dy) * constants.force.strength
end

function Advancer:update()
    self:advance(nil, nil, self.options)
end

return Advancer
