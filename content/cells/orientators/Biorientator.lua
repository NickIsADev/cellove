local BaseOrientator = require("content/cells/abstract/BaseOrientator")

local Biorientator = setmetatable({
    name = "biorientator",
    k3 = 573,
    title = "Biorientator",
    description = "Two Orientators in one, facing both sides.",
    outputs = { 1, 3 },
    rear = true
}, { __index = BaseOrientator })
Biorientator.__index = Biorientator

return Biorientator
