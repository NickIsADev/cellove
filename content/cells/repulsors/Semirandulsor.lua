local Randulsor = require("content/cells/repulsors/Randulsor")

local Semirandulsor = setmetatable({
    name = "semirandulsor",
    k3 = 985,
    title = "Semirandulsor",
    description = "Randulsor that only acts in front of and behind it.",
    outputs = { 0, 2 }
}, { __index = Randulsor })
Semirandulsor.__index = Semirandulsor

return Semirandulsor
