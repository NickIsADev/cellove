local JumpTrash = require("content/cells/destroyers/JumpTrash")

local JumpPhantom = setmetatable({
    name = "jumpphantom",
    k3 = 349,
    title = "Jump Phantom",
    description = "Phantom and Jump Trash in one.",
    phantom = true
}, { __index = JumpTrash })
JumpPhantom.__index = JumpPhantom

return JumpPhantom
