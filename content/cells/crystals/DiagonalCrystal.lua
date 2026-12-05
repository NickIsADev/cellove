local BaseCrystal = require("content/cells/abstract/BaseCrystal")
local constants = require("src/constants")

local DiagonalCrystal = setmetatable({
    name = "diagonalcrystal",
    k3 = 498,
    title = "Diagonal Crystal",
    description = "Swaps the cells one and two tiles away from it on every diagonal every tick.",
    subtick = { "crystalDiagonal" },
    sweep = { crystalDiagonal = constants.simulator.sweeps.diagonal },
    sides = { 0, 1, 2, 3 }
}, { __index = BaseCrystal })
DiagonalCrystal.__index = DiagonalCrystal

function DiagonalCrystal:setup()
    self.covered, self.faces = {}, {}

    for _, side in ipairs(self.sides) do
        self.covered[side] = true
        self.faces[#self.faces + 1] = side + 0.5
    end
end

function DiagonalCrystal:update(_, direction)
    local side = math.floor(constants.simulator.corners[direction])
    if not self.covered[(side - self.rotation) % 4] then return end

    local first, second = constants.directions[side], constants.directions[(side + 1) % 4]

    self:_swap(first[1] + second[1], first[2] + second[2])
end

return DiagonalCrystal
