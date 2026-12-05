local Transformer = require("content/cells/transformers/Transformer")

local Bitransfigurer = setmetatable({
    name = "bitransfigurer",
    k3 = 540,
    title = "Bitransfigurer",
    description = "Two Transfigurers in one, facing both sides.",
    outputs = { 1, 3 },
    rear = true,
    rotates = false
}, { __index = Transformer })
Bitransfigurer.__index = Bitransfigurer

return Bitransfigurer
