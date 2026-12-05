local Randulsor = require("content/cells/repulsors/Randulsor")

local Hemirandulsor = setmetatable({
    name = "hemirandulsor",
    k3 = 987,
    title = "Hemirandulsor",
    description = "Randulsor that only acts in front of it and to its left.",
    outputs = { 0, 3 }
}, { __index = Randulsor })
Hemirandulsor.__index = Hemirandulsor

return Hemirandulsor
