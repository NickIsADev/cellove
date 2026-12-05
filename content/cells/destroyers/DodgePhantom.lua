local DodgeTrash = require("content/cells/destroyers/DodgeTrash")

local DodgePhantom = setmetatable({
    name = "dodgephantom",
    k3 = 439,
    title = "Dodge Phantom",
    description = "Phantom and Dodge Trash in one.",
    phantom = true
}, { __index = DodgeTrash })
DodgePhantom.__index = DodgePhantom

return DodgePhantom
