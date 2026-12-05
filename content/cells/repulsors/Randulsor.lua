local Repulsor = require("content/cells/repulsors/Repulsor")
local Impulsor = require("content/cells/impulsors/Impulsor")

local Randulsor = setmetatable({
    name = "randulsor",
    k3 = 984,
    title = "Randulsor",
    description = "Randomly pushes the cell in front of it away or pulls the cell two tiles away closer every tick.",
    categories = { "repulsors", "impulsors" },
    subtick = { "randulsor" }
}, { __index = Repulsor })
Randulsor.__index = Randulsor

function Randulsor:update(subtick, direction)
    if math.random() < 0.5 then
        Impulsor.update(self, subtick, (direction + 2) % 4)
    else
        Repulsor.update(self, subtick, direction)
    end
end

return Randulsor
