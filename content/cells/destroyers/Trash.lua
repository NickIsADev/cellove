local BaseCell = require("content/cells/abstract/BaseCell")

local Trash = setmetatable({
    name = "trash",
    k3 = 12,
    title = "Trash",
    description = "Deletes any cell that moves into it.",
    classic = true,
    categories = { "trashes" },
    fixed = true,
    destroys = true
}, { __index = BaseCell })
Trash.__index = Trash

function Trash:eats()
    return true
end

function Trash:cloneable()
    return not self.phantom
end

return Trash
