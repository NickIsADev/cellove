local BulkTrash = require("content/cells/destroyers/BulkTrash")

local BulkPhantom = setmetatable({
    name = "bulkphantom",
    k3 = 734,
    title = "Bulk Phantom",
    description = "Phantom and Bulk Trash in one.",
    phantom = true
}, { __index = BulkTrash })
BulkPhantom.__index = BulkPhantom

return BulkPhantom
