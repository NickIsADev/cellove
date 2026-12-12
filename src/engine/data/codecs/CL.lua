local Properties = require("src/engine/registry/Properties")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.contraptions
local limits = constants.grid.limits
local layers, main = constants.grid.layers, constants.grid.layer
local base = constants.registry.base.namespace
local modes = constants.markers.align.modes
local kinds, codes = config.kinds, {}
for code, kind in ipairs(kinds) do
    codes[kind] = code - 1
end

local function byPosition(a, b)
    if a.y ~= b.y then return a.y < b.y end
    return a.x < b.x
end

local function shorten(id)
    return (id:gsub("^" .. base .. ":", ""))
end

local function expand(id)
    return id:find(":") and id or base .. ":" .. id
end

local function runLengths(cells, code, index)
    local runs, i = {}, 1
    while i <= #cells do
        local entry = cells[i]
        local start, size = index(entry), 1
        while cells[i + size] and code(cells[i + size]) == code(entry) and index(cells[i + size]) == start + size do
            size = size + 1
        end

        runs[#runs + 1] = { entry = entry, start = start, size = size }
        i = i + size
    end
    return runs
end

local function writeRuns(parts, runs, code)
    local last = 0
    for _, run in ipairs(runs) do
        parts[#parts + 1] = utils.packVarint(run.start - last)
        if run.size > 1 then
            parts[#parts + 1] = utils.packVarint(code(run.entry) * 2 + 1)
            parts[#parts + 1] = utils.packVarint(run.size - 2)
        else
            parts[#parts + 1] = utils.packVarint(code(run.entry) * 2)
        end
        last = run.start + run.size
    end
end

local function writeProps(parts, cells, index)
    local tuned = {}
    for _, entry in ipairs(cells) do
        if Properties.custom(entry) then tuned[#tuned + 1] = entry end
    end

    parts[#parts + 1] = utils.packVarint(#tuned)
    local at = 0
    for _, entry in ipairs(tuned) do
        local properties = entry.class.properties
        parts[#parts + 1] = utils.packVarint(index(entry) - at)
        parts[#parts + 1] = utils.packVarint(#properties)
        at = index(entry)

        for _, property in ipairs(properties) do
            parts[#parts + 1] = Properties.pack(property, Properties.value(entry.props, property))
        end
    end
    return #tuned
end

local function serialize(data, default)
    local cells, stacks = {}, {}
    for _, entry in ipairs(data.cells) do
        local layer = entry.class.layer
        stacks[layer] = stacks[layer] or {}
        table.insert(stacks[layer], entry)
        cells[#cells + 1] = entry
    end
    for _, stack in pairs(stacks) do
        table.sort(stack, byPosition)
    end

    local palette, slots, counts = {}, {}, {}
    for _, entry in ipairs(cells) do
        local id = entry.class.id
        if not counts[id] then palette[#palette + 1] = id end
        counts[id] = (counts[id] or 0) + 1
    end

    table.sort(palette, function(a, b)
        if counts[a] ~= counts[b] then return counts[a] > counts[b] end
        return a < b
    end)
    for slot, id in ipairs(palette) do
        slots[id] = slot - 1
    end

    local function code(entry) return slots[entry.class.id] * 4 + entry.rotation end
    local function index(entry) return (entry.y - 1) * data.width + entry.x - 1 end

    local parts = { utils.packVarint(data.width), utils.packVarint(data.height), utils.packVarint(#palette) }
    for _, id in ipairs(palette) do
        parts[#parts + 1] = utils.packString(shorten(id))
    end

    writeRuns(parts, runLengths(stacks[main] or {}, code, index), code)

    local markers = {}
    for _, marker in ipairs(data.markers or {}) do
        markers[#markers + 1] = marker
    end
    table.sort(markers, byPosition)

    if #markers > 0 then
        parts[#parts + 1] = utils.packVarint(data.width * data.height)
        parts[#parts + 1] = utils.packVarint(#markers)

        local at = 0
        for _, marker in ipairs(markers) do
            local code, rotation = codes[marker.kind], marker.rotation or 0
            local always = not code or config.rotated[marker.kind]
            local flags = marker.color and config.colorFlag or 0
            if rotation > 0 and not always then flags = flags + config.turnFlag end
            if marker.align then flags = flags + config.alignFlag end

            parts[#parts + 1] = utils.packVarint((code or config.custom.code) + flags)
            parts[#parts + 1] = utils.packVarint(index(marker) - at)
            at = index(marker)

            if not code then
                parts[#parts + 1] = utils.packString(marker.kind)
            elseif marker.kind == "label" then
                parts[#parts + 1] = utils.packString(marker.text)
            elseif marker.kind == "box" then
                parts[#parts + 1] = utils.packVarint(marker.width)
                parts[#parts + 1] = utils.packVarint(marker.height)
            end
            if always or rotation > 0 then parts[#parts + 1] = utils.packVarint(rotation) end
            if marker.color then parts[#parts + 1] = utils.packVarint(marker.color) end
            if marker.align then parts[#parts + 1] = utils.packVarint(marker.align) end
        end
    end

    local props = {}
    if writeProps(props, stacks[main] or {}, index) > 0 then
        parts[#parts + 1] = utils.packVarint(data.width * data.height + 1)
        parts[#parts + 1] = table.concat(props)
    end

    for slot, layer in ipairs(layers) do
        if layer ~= main and stacks[layer] then
            local runs = runLengths(stacks[layer], code, index)

            parts[#parts + 1] = utils.packVarint(data.width * data.height + 3)
            parts[#parts + 1] = utils.packVarint(slot - 1)
            parts[#parts + 1] = utils.packVarint(#runs)
            writeRuns(parts, runs, code)
            writeProps(parts, stacks[layer], index)
        end
    end

    if data.border and data.border ~= default then
        parts[#parts + 1] = utils.packVarint(data.width * data.height + 2)
        parts[#parts + 1] = utils.packString(shorten(data.border.id))
    end
    return table.concat(parts)
end

local function parseMarkers(payload, position, width, total)
    local count
    count, position = utils.unpackVarint(payload, position)
    if not count then return end

    local markers, at = {}, 0
    for _ = 1, count do
        local code, gap
        code, position = utils.unpackVarint(payload, position)
        if not code then return end
        gap, position = utils.unpackVarint(payload, position)
        if not gap or at + gap >= total then return end

        at = at + gap
        local slot = code % config.colorFlag
        local turned = bit.band(code, config.turnFlag) ~= 0
        local marker = {
            x = at % width + 1,
            y = math.floor(at / width) + 1
        }

        if slot == config.custom.code then
            marker.kind, position = utils.unpackString(payload, position)
            if not marker.kind then return end
            turned = true
        else
            marker.kind = kinds[slot + 1]

            if marker.kind == "label" then
                marker.text, position = utils.unpackString(payload, position)
                if not marker.text then return end
            elseif marker.kind == "box" then
                marker.width, position = utils.unpackVarint(payload, position)
                if not marker.width then return end
                marker.height, position = utils.unpackVarint(payload, position)
                if not marker.height then return end
                if marker.width < 1 or marker.height < 1 or marker.x + marker.width - 1 > width or marker.y + marker.height - 1 > total / width then return end
            elseif not marker.kind then return end
            turned = turned or config.rotated[marker.kind]
        end

        if turned then
            marker.rotation, position = utils.unpackVarint(payload, position)
            if not marker.rotation or marker.rotation > 3 then return end
        end
        if bit.band(code, config.colorFlag) ~= 0 then
            marker.color, position = utils.unpackVarint(payload, position)
            if not marker.color or marker.color > 0xFFFFFF then return end
        end
        if bit.band(code, config.alignFlag) ~= 0 then
            marker.align, position = utils.unpackVarint(payload, position)
            if not marker.align or marker.align > #modes then return end
        end
        if slot ~= config.custom.code or config.custom.kinds[marker.kind] then
            markers[#markers + 1] = marker
        end
    end
    return markers, position
end

local function parseProps(payload, position, byIndex, partial, registry)
    local count
    count, position = utils.unpackVarint(payload, position)
    if not count then return end

    local at = 0
    for _ = 1, count do
        local gap, size
        gap, position = utils.unpackVarint(payload, position)
        if not gap then return end
        size, position = utils.unpackVarint(payload, position)
        if not size then return end

        at = at + gap
        local cell = byIndex[at]
        if not cell then return partial and #payload + 1 end

        cell.props = {}
        for slot = 1, size do
            local property, value = cell.class.properties[slot]
            if not property then return end

            value, position = Properties.unpack(property, payload, position, registry)
            if not position then return end
            cell.props[property.id] = value
        end
    end
    return position
end

local function parseBorder(payload, position, registry)
    local id
    id, position = utils.unpackString(payload, position)
    if not id then return end

    return registry.cells[expand(id)], position
end

local function parseRun(payload, position, gap, context, cells, byIndex)
    local tag, run = nil, 1

    tag, position = utils.unpackVarint(payload, position)
    if not tag then return end

    if tag % 2 == 1 then
        local extra
        extra, position = utils.unpackVarint(payload, position)
        if not extra then return end
        run = extra + 2
    end

    local index = context.index + gap
    if index + run > context.total then return end

    local code = math.floor(tag / 2)
    local class, rotation = context.palette[math.floor(code / 4) + 1], code % 4
    if class then
        for at = index, index + run - 1 do
            local cell = {
                class = class,
                rotation = rotation,
                x = at % context.width + 1,
                y = math.floor(at / context.width) + 1
            }
            cells[#cells + 1] = cell
            byIndex[at] = cell
        end
    end
    context.index = index + run
    return position
end

local function parseLayer(payload, position, context, cells, partial, registry)
    local slot, count
    slot, position = utils.unpackVarint(payload, position)
    if not slot or not layers[slot + 1] then return end
    count, position = utils.unpackVarint(payload, position)
    if not count then return end

    local byIndex, inner = {}, { index = 0, total = context.total, width = context.width, palette = context.palette }
    for _ = 1, count do
        local gap
        gap, position = utils.unpackVarint(payload, position)
        if not gap then return end

        position = parseRun(payload, position, gap, inner, cells, byIndex)
        if not position then return end
    end
    return parseProps(payload, position, byIndex, partial, registry)
end

local function parse(payload, registry)
    local width, position = utils.unpackVarint(payload, 1)
    if not width then return end
    local height
    height, position = utils.unpackVarint(payload, position)
    if not height then return end
    if width < limits.min or height < limits.min or width > limits.max or height > limits.max then return end

    local count
    count, position = utils.unpackVarint(payload, position)
    if not count then return end

    local palette, missing = {}, {}
    for i = 1, count do
        local id
        id, position = utils.unpackString(payload, position)
        if not id then return end

        id = expand(id)
        palette[i] = registry.cells[id]

        local namespace = id:match("^[^:]+")
        if not palette[i] and not utils.has(missing, namespace) then missing[#missing + 1] = namespace end
    end

    local total = width * height
    local cells, markers, border, byIndex = {}, {}, nil, {}
    local context = { index = 0, total = total, width = width, palette = palette }
    while position <= #payload do
        local gap

        gap, position = utils.unpackVarint(payload, position)
        if not gap then return end

        if gap == total then
            markers, position = parseMarkers(payload, position, width, total)
            if not markers then return end
        elseif gap == total + 1 then
            position = parseProps(payload, position, byIndex, #missing > 0, registry)
            if not position then return end
        elseif gap == total + 2 then
            border, position = parseBorder(payload, position, registry)
            if not position then return end
        elseif gap == total + 3 then
            position = parseLayer(payload, position, context, cells, #missing > 0, registry)
            if not position then return end
        else
            position = parseRun(payload, position, gap, context, cells, byIndex)
            if not position then return end
        end
    end
    return {
        width = width,
        height = height,
        border = border,
        cells = cells,
        markers = markers,
        missing = missing
    }
end

local CL = {}
CL.__index = CL

function CL.new(data)
    local self = setmetatable({}, CL)
    self.registry = data.registry
    return self
end

function CL:matches(text)
    for _, prefix in pairs(config.prefix) do
        if text:sub(1, #prefix) == prefix then return true end
    end
end

function CL:encode(data)
    local raw = serialize(data, self.registry.border)
    local packed = love.data.compress("string", config.compression, raw, config.level)

    if #packed < #raw then return config.prefix.deflate .. utils.encode85(packed, config.alphabet) end
    return config.prefix.raw .. utils.encode85(raw, config.alphabet)
end

function CL:decode(text)
    for mode, prefix in pairs(config.prefix) do
        if text:sub(1, #prefix) == prefix then
            local body = utils.decode85(text:sub(#prefix + 1), config.alphabet)
            local ok, payload = pcall(function()
                if mode == "deflate" then return love.data.decompress("string", config.compression, body) end
                return body
            end)
            return ok and payload and parse(payload, self.registry)
        end
    end
end

return CL
