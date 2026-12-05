local SuperRepulsor = require("content/cells/repulsors/SuperRepulsor")

local SuperFan = setmetatable({
    name = "superfan",
    k3 = 435,
    title = "Super Fan",
    description = "Super Repulsor that keeps pushing across empty tiles and cells that destroy.",
    subtick = { "superFan" },
    skips = true
}, { __index = SuperRepulsor })
SuperFan.__index = SuperFan

return SuperFan
