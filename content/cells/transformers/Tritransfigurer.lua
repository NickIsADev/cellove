local Transformer = require("content/cells/transformers/Transformer")

local Tritransfigurer = setmetatable({
    name = "tritransfigurer",
    k3 = 541,
    title = "Tritransfigurer",
    description = "Three Transfigurers in one, facing forward and to both sides.",
    outputs = { 0, 1, 3 },
    rear = true,
    rotates = false
}, { __index = Transformer })
Tritransfigurer.__index = Tritransfigurer

return Tritransfigurer
