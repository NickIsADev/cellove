local Audio = require("src/engine/audio/Audio")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.simulator.history
local board = { "width", "height", "border", "edge", "stacks", "order", "layered", "extra", "cells", "front", "players", "counts", "touched", "effected", "total" }
local run = { "time", "stores", "drag", "held", "input", "action", "dying" }

local function clone(value, memo)
    if type(value) ~= "table" then return value end
    if memo[value] then return memo[value] end

    local meta = getmetatable(value)
    if meta and meta.__index ~= meta then return value end

    local copy = {}
    memo[value] = copy
    for key, item in pairs(value) do
        copy[clone(key, memo)] = clone(item, memo)
    end
    return setmetatable(copy, meta)
end

local function pick(source, keys)
    local result = {}
    for _, key in ipairs(keys) do
        result[key] = source[key]
    end
    return result
end

local Timeline = {}
Timeline.__index = Timeline

function Timeline.new(simulator)
    local self = setmetatable({}, Timeline)
    self.simulator = simulator
    self:reset()
    return self
end

function Timeline:_limit()
    return utils.clamp(math.floor(config.budget / math.max(1, self.simulator.grid.total)), config.min, config.max)
end

function Timeline:_copy(state)
    local sim = self.simulator

    return clone(state, {
        [sim] = sim,
        [sim.grid] = sim.grid,
        [sim.movement] = sim.movement
    })
end

function Timeline:_capture()
    local sim = self.simulator

    return self:_copy({ grid = pick(sim.grid, board), run = pick(sim, run) })
end

function Timeline:_restore(tick)
    local sim, state = self.simulator, self:_copy(self.frames[tick])

    for _, key in ipairs(board) do
        sim.grid[key] = state.grid[key]
    end
    for _, key in ipairs(run) do
        sim[key] = state.run[key]
    end
    sim.grid:invalidate()
end

function Timeline:_trim()
    local ticks = {}
    for tick in pairs(self.marks) do
        ticks[#ticks + 1] = tick
    end
    table.sort(ticks)

    for index = 1, #ticks - self:_limit() do
        self.marks[ticks[index]], self.frames[ticks[index]] = nil, nil
        self.floor = ticks[index + 1]
    end
end

function Timeline:_latest(target)
    local latest
    for tick in pairs(self.frames) do
        if tick <= target and (not latest or tick > latest) then latest = tick end
    end
    return latest
end

function Timeline:_replay(target)
    local sim = self.simulator
    local base, keep = self:_latest(target), self:_limit()

    if base then self:_restore(base) else sim:restart() end

    for tick = (base or 0) + 1, target do
        sim:advance()
        if tick > target - keep then self.frames[tick] = self:_capture() end
    end

    for tick in pairs(self.frames) do
        if tick <= target - keep and not self.marks[tick] then self.frames[tick] = nil end
    end
end

function Timeline:reset()
    self.frames, self.marks, self.tape = {}, {}, {}
    self.floor, self.edited = 0, false
    self.seed = love.math.random(config.seeds)
end

function Timeline:mark()
    self.edited = true
end

function Timeline:begin(tick)
    math.randomseed(self.seed + tick)
    if not self.edited then return end

    self.edited = false
    if tick == 1 then return end

    self.frames[tick - 1], self.marks[tick - 1] = self:_capture(), true
    self:_trim()
end

function Timeline:input(tick, read)
    local tape = self.tape
    if not tape[tick] then
        local entry, last = read(), tape[tick - 1]
        if last and utils.same(entry.held, last.held) then entry.held = last.held end
        tape[tick] = last and utils.same(entry, last) and last or entry
    end
    return tape[tick]
end

function Timeline:back()
    local sim = self.simulator
    local target = sim.time.tick - 1
    if target < self.floor then return false end

    for tick = target + 1, sim.time.tick do
        self.frames[tick], self.marks[tick], self.tape[tick] = nil, nil, nil
    end

    local x, y = sim.cursor.x, sim.cursor.y

    Audio.mute(true)
    self:_replay(target)
    Audio.mute(false)

    sim.cursor.x, sim.cursor.y = x, y
    sim.drag, sim.dying, self.edited = nil, {}, false
    return true
end

return Timeline
