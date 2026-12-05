local Driller = require("content/cells/drillers/Driller")

local Auger = setmetatable({
    name = "auger",
    k3 = 59,
    title = "Auger",
    description = "Driller and Mover in one. Attempts to push before drilling.",
    categories = { "movers", "drillers" },
    pushes = true
}, { __index = Driller })
Auger.__index = Auger

return Auger
