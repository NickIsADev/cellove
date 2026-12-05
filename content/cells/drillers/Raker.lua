local Driller = require("content/cells/drillers/Driller")

local Raker = setmetatable({
    name = "raker",
    k3 = 75,
    title = "Raker",
    description = "Driller and Grabber in one.",
    categories = { "grabbers", "drillers" },
    grabs = true
}, { __index = Driller })
Raker.__index = Raker

return Raker
