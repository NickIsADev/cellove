local Randulsor = require("content/cells/repulsors/Randulsor")

local Henarandulsor = setmetatable({
    name = "henarandulsor",
    k3 = 988,
    title = "Henarandulsor",
    description = "Randulsor that only acts in front of it and to both its sides.",
    outputs = { 0, 1, 3 }
}, { __index = Randulsor })
Henarandulsor.__index = Henarandulsor

return Henarandulsor
