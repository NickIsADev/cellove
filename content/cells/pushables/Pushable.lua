local BaseCell = require("content/cells/abstract/BaseCell")

local Pushable = setmetatable({
    name = "pushable",
    k3 = 4,
    title = "Pushable",
    description = "Does nothing on its own, but can be pushed in any direction.",
    classic = true,
    faces = {},
    categories = { "pushables" },
    rigid = true
}, { __index = BaseCell })
Pushable.__index = Pushable

return Pushable
