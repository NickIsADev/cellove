local Driller = require("content/cells/drillers/Driller")

local Bringer = setmetatable({
    name = "bringer",
    k3 = 61,
    title = "Bringer",
    description = "Driller and Puller in one.",
    categories = { "pullers", "drillers" },
    pulls = true
}, { __index = Driller })
Bringer.__index = Bringer

function Bringer:update()
    if not self:pull() then self:drill() end
end

return Bringer
