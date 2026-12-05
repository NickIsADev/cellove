local SuperGenerator = require("content/cells/supergenerators/SuperGenerator")

local SuperTrigenerator = setmetatable({
    name = "supertrigenerator",
    k3 = 607,
    title = "Super Trigenerator",
    description = "Three Super Generators in one, facing forward and to both sides.",
    outputs = { 0, 1, 3 },
    aligns = true
}, { __index = SuperGenerator })
SuperTrigenerator.__index = SuperTrigenerator

return SuperTrigenerator
