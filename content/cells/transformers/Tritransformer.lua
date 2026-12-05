local Transformer = require("content/cells/transformers/Transformer")

local Tritransformer = setmetatable({
    name = "tritransformer",
    k3 = 537,
    title = "Tritransformer",
    description = "Three Transformers in one, facing forward and to both sides.",
    outputs = { 0, 1, 3 },
    rear = true
}, { __index = Transformer })
Tritransformer.__index = Tritransformer

return Tritransformer
