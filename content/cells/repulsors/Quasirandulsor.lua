local Randulsor = require("content/cells/repulsors/Randulsor")

local Quasirandulsor = setmetatable({
    name = "quasirandulsor",
    k3 = 986,
    title = "Quasirandulsor",
    description = "Randulsor that only acts in front of it.",
    outputs = { 0 }
}, { __index = Randulsor })
Quasirandulsor.__index = Quasirandulsor

return Quasirandulsor
