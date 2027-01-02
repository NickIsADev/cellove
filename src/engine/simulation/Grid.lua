local constants = require("src/constants")
local utils = require("src/utils")

local layers, main = constants.grid.layers, constants.grid.layer
local chunk, stride = constants.simulator.chunk.size, constants.simulator.chunk.stride
local sides = {
    { 0, -1 },
    { -1, 0 },
    { 1, 0 },
    { 0, 1 }
}

local function tally(lines, index, amount)
    lines[index] = (lines[index] or 0) + amount
end

local function tallyAxis(axis, line, along, amount)
    tally(axis.lines, line, amount)
    tally(axis.chunks, line * stride + math.floor((along - 1) / chunk), amount)
end

local Grid = {}
Grid.__index = Grid

function Grid.new(data)
    data = data or {}

    local self = setmetatable({}, Grid)
    self.width = data.width or constants.grid.default.width
    self.height = data.height or constants.grid.default.height
    self.version = 0
    self.layout = 0
    self:clear()
    return self
end

function Grid:_index(x, y)
    return (y - 1) * self.width + x
end

function Grid:_coordinates(index)
    return (index - 1) % self.width + 1, math.floor((index - 1) / self.width) + 1
end

function Grid:_count(cell, x, y, amount)
    for _, subtick in ipairs(cell.subtick) do
        local count = self.counts[subtick]
        if not count then
            count = {
                total = 0,
                directional = 0,
                rows = { lines = {}, chunks = {} },
                cols = { lines = {}, chunks = {} }
            }
            self.counts[subtick] = count
        end

        count.total = count.total + amount
        if cell.directional then count.directional = count.directional + amount end
        tallyAxis(count.rows, y, x, amount)
        tallyAxis(count.cols, x, y, amount)
    end
end
jit.off(Grid._count)

function Grid:_around(x, y, distance, diamond, callback, layer, owner)
    local stack = self.stacks[layer or main]

    for dy = -distance, distance do
        for dx = -distance, distance do
            local nx, ny = x + dx, y + dy
            local reached = not diamond or math.abs(dx) + math.abs(dy) <= distance

            if reached and (dx ~= 0 or dy ~= 0) and self:bounds(nx, ny) then
                callback(stack[self:_index(nx, ny)], nx, ny, dx, dy, owner)
            end
        end
    end
end

function Grid:bounds(x, y)
    return x > 0 and x <= self.width and y > 0 and y <= self.height
end

function Grid:get(x, y, layer)
    if not self:bounds(x, y) then return not layer and self.edge or nil end
    return (layer and self.stacks[layer] or self.cells)[self:_index(x, y)]
end

function Grid:top(x, y)
    if not self:bounds(x, y) then return end

    local index = self:_index(x, y)
    for i = #layers, 1, -1 do
        local cell = self.stacks[layers[i]][index]
        if cell then return cell end
    end
end

function Grid:barred(x, y, dx, dy, action, mover)
    if self.extra == 0 or not self:bounds(x, y) then return false end

    local index = self:_index(x, y)
    for _, stack in ipairs(self.layered) do
        local cell = stack[index]
        if cell and cell:bars(dx, dy, action, mover) then return cell end
    end
    return false
end

function Grid:swallower(x, y, dx, dy, action, mover)
    if self.extra == 0 or not self:bounds(x, y) then return end

    local index = self:_index(x, y)
    for _, stack in ipairs(self.layered) do
        local cell = stack[index]
        if cell and cell:eats(dx, dy, action, mover) then return cell end
    end
end

function Grid:neighbors(x, y, distance, callback, layer, owner)
    self:_around(x, y, distance, true, callback, layer, owner)
end

function Grid:surrounding(x, y, distance, callback, layer, owner)
    self:_around(x, y, distance, false, callback, layer, owner)
end

function Grid:flood(x, y, accept, layer)
    local seen, points = { [self:_index(x, y)] = true }, { { x, y } }
    local stack = self.stacks[layer or main]

    for _, point in ipairs(points) do
        for _, side in ipairs(sides) do
            local nx, ny = point[1] + side[1], point[2] + side[2]
            local index = self:_index(nx, ny)

            if self:bounds(nx, ny) and not seen[index] and accept(stack[index], nx, ny) then
                seen[index] = true
                points[#points + 1] = { nx, ny }
            end
        end
    end
    return points
end

function Grid:scanned()
    return self.extra > 0 and self.order or self.front
end

function Grid:lines(subtick)
    local count = self.counts[subtick]
    return count and count.total > 0 and count
end

function Grid:changed(x, y, dx, dy)
    local stamps = self.stamps
    if dy == 0 then return stamps.rows[y] or stamps.all end
    if dx == 0 then return stamps.cols[x] or stamps.all end
    return self.layout
end

function Grid:invalidate()
    self.version = self.version + 1
    self.layout = self.layout + 1
    self.stamps = {
        all = self.layout,
        rows = {},
        cols = {}
    }
end

function Grid:track(cell)
    self.version = self.version + 1
    self.touched[#self.touched + 1] = cell
end

function Grid:touch(cell)
    self:invalidate()
    self.touched[#self.touched + 1] = cell
end

function Grid:_put(x, y, cell, layer)
    local stack = self.stacks[layer]
    local index = self:_index(x, y)
    local old = stack[index]

    if old then self:_count(old, x, y, -1) end
    stack[index] = cell
    self.extra = self.extra - (old and 1 or 0) + (cell and 1 or 0)

    if cell then
        self:_count(cell, x, y, 1)
        cell.x, cell.y, cell.grid, cell.simulator = x, y, self, self.simulator
    end
    return true
end

function Grid:set(x, y, cell, layer)
    if not self:bounds(x, y) then return false end

    layer = cell and cell.layer or layer or main
    self.version = self.version + 1
    self.layout = self.layout + 1
    self.stamps.rows[y], self.stamps.cols[x] = self.layout, self.layout
    if layer ~= main then return self:_put(x, y, cell, layer) end

    local index = self:_index(x, y)
    local old = self.cells[index]
    if old then self:_count(old, x, y, -1) end

    self.cells[index] = cell
    self.players[index] = cell and cell.player and cell or nil
    self.total = self.total - (old and 1 or 0) + (cell and 1 or 0)

    if cell then
        self:_count(cell, x, y, 1)
        cell.x, cell.y, cell.grid, cell.simulator = x, y, self, self.simulator
        if cell.effects then self.effected[cell] = true end
    end

    return true
end

function Grid:resize(width, height, border)
    self:clear()
    self.width = width
    self.height = height
    self:setBorder(border)
end

function Grid:setBorder(border)
    self:invalidate()
    self.border = border
    self.edge = border:new()
    self.edge.fixed, self.edge.anchored, self.edge.grid = true, true, self
    if self.edge.held then self.edge.eats = function() return false end end
    if self.saved then self.saved.border = border end
end

function Grid:reshape(width, height)
    local kept = {}
    for _, layer in ipairs(layers) do
        for i = 1, self.width * self.height do
            local cell = self.stacks[layer][i]
            if cell and cell.x <= width and cell.y <= height then kept[#kept + 1] = cell end
        end
    end

    self:clear()
    self.width, self.height = width, height
    for _, cell in ipairs(kept) do
        self:set(cell.x, cell.y, cell)
    end
end

function Grid:clear()
    self:invalidate()
    self.stacks, self.order, self.layered, self.extra = {}, {}, {}, 0
    for i, layer in ipairs(layers) do
        self.stacks[layer] = {}
        self.order[i] = self.stacks[layer]
        if layer ~= main then self.layered[#self.layered + 1] = self.stacks[layer] end
    end
    self.cells = self.stacks[main]
    self.front = { self.cells }
    self.players = {}
    self.counts = {}
    self.touched = {}
    self.effected = {}
    self.total = 0
end

function Grid:snapshot()
    local cells = {}
    for _, layer in ipairs(layers) do
        for i = 1, self.width * self.height do
            local cell = self.stacks[layer][i]
            if cell then
                cells[#cells + 1] = {
                    class = getmetatable(cell),
                    rotation = cell.rotation,
                    props = utils.copy(cell.props),
                    x = cell.x,
                    y = cell.y
                }
            end
        end
    end
    return {
        width = self.width,
        height = self.height,
        border = self.border,
        cells = cells
    }
end

function Grid:populate(cells)
    for _, entry in ipairs(cells) do
        self:set(entry.x, entry.y, entry.class:new({ rotation = entry.rotation, props = entry.props }))
    end
end

function Grid:save()
    self.saved = self:snapshot()
end

function Grid:reset()
    self:clear()
    self:populate(self.saved.cells)
end

return Grid
