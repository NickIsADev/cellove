local Mover = require("content/cells/movers/Mover")

local Crasher = setmetatable({
    name = "crasher",
    k3 = 269,
    title = "Crasher",
    description = "Mover and Slicer in one. Attempts to push before slicing.",
    categories = { "movers", "slicers" }
}, { __index = Mover })
Crasher.__index = Crasher

function Crasher:update()
    return self:push() or self:slice()
end

return Crasher
