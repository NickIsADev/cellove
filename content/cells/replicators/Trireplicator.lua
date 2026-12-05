local Replicator = require("content/cells/replicators/Replicator")

local Trireplicator = setmetatable({
    name = "trireplicator",
    k3 = 398,
    title = "Trireplicator",
    description = "Three Replicators in one, facing forward and to both sides.",
    outputs = { 0, 1, 3 }
}, { __index = Replicator })
Trireplicator.__index = Trireplicator

return Trireplicator
