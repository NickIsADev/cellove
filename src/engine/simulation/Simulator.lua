local Grid = require("src/engine/simulation/Grid")
local Movement = require("src/engine/simulation/Movement")
local Effects = require("src/engine/simulation/Effects")
local Timeline = require("src/engine/simulation/Timeline")
local Events = require("src/engine/modding/Events")
local Audio = require("src/engine/audio/Audio")
local constants = require("src/constants")
local utils = require("src/utils")

local none = {}
local chunk, stride = constants.simulator.chunk.size, constants.simulator.chunk.stride

local function range(size, direction, rear)
    if (rear and direction or -direction) > 0 then return 1, size, 1 end
    return size, 1, -1
end

local Simulator = {}
Simulator.__index = Simulator

function Simulator.new(data)
    local self = setmetatable({}, Simulator)
    self.order = data.subticks or { 0 }
    self.maxSubticks = #self.order
    self.effects = data.effects or {}
    self.rear = data.rear or {}
    self.sweeps = data.sweeps or {}
    self.grid = Grid.new(data)
    self.grid.simulator = self
    self.movement = Movement.new({ simulator = self })
    self.interval = data.interval or constants.simulator.interval
    self.profile = { sim = 0, post = 0, memory = 0, moves = 0 }
    self.cursor = { x = 0, y = 0 }
    self.timeline = Timeline.new(self)
    self.read = function() return self:_input() end
    self:_rewind()
    return self
end

function Simulator:_rewind()
    self.paused = true
    self.timer = 0
    self.lag = 0
    self.pending = nil
    self.dying = {}
    self.stores = {}
    self.drag = nil
    self.movement.queue, self.movement.dead = {}, {}
    self.timeline:reset()
    self.time = {
        tick = 0,
        subtick = 0,
        pass = 0
    }
end

function Simulator:_sync()
    self.dying = {}

    for _, cell in ipairs(self.grid.touched) do
        cell.path, cell.own, cell.turn, cell.born, cell.grow, cell.shrink, cell.arriving = nil, nil, 0, nil, nil, nil, nil
        cell.spark, cell.sparked = nil, nil
    end
    self.grid.touched = {}
    Effects.sweep(self.grid)
end

function Simulator:_traverse(subtick, direction, columns, from, to, step, reverse)
    local grid = self.grid
    local count = grid:lines(subtick)
    if not count or (direction ~= constants.simulator.scan and count.directional == 0) then return end

    local axis = columns and count.cols or count.rows
    local lines, chunks = axis.lines, axis.chunks
    local stacks, width = grid:scanned(), grid.width
    local length = columns and grid.height or width
    local last = math.floor((length - 1) / chunk)

    for outer = from, to, step do
        if (lines[outer] or 0) > 0 then
            for i = 0, last do
                local block = reverse and last - i or i

                if (chunks[outer * stride + block] or 0) > 0 then
                    local low, high = block * chunk + 1, math.min(length, (block + 1) * chunk)
                    if reverse then low, high = high, low end

                    for inner = low, high, reverse and -1 or 1 do
                        local index = columns and (inner - 1) * width + outer or (outer - 1) * width + inner
                        for _, stack in ipairs(stacks) do
                            local cell = stack[index]
                            if cell then
                                self:run(cell, subtick, direction)
                                if self.deadline and love.timer.getTime() > self.deadline then self:_yield() end
                            end
                        end
                    end
                end
            end
        end
    end
end

function Simulator:_sweep(subtick, direction, sweep)
    local columns, grid = sweep.columns, self.grid
    local from, to, step = range(columns and grid.width or grid.height, columns and sweep.x or sweep.y, true)
    local _, _, along = range(columns and grid.height or grid.width, columns and sweep.y or sweep.x, true)

    self:_traverse(subtick, direction, columns, from, to, step, along < 0)
end

function Simulator:_scan(subtick, direction)
    local sweeps = self.sweeps[subtick]
    if sweeps then
        local sweep = sweeps[direction]
        return sweep and self:_sweep(subtick, direction, sweep)
    end

    local grid = self.grid
    local facing = constants.directions[direction]
    local horizontal = facing[1] ~= 0
    local from, to, step = range(horizontal and grid.width or grid.height, horizontal and facing[1] or facing[2], self.rear[subtick])

    self:_traverse(subtick, direction, horizontal, from, to, step, horizontal)
end

function Simulator:_changed()
    if #self.dying > 0 then return true end

    for _, cell in ipairs(self.grid.touched) do
        if cell.path or cell.turn ~= 0 then return true end
    end
end

function Simulator:_input()
    local first, held = self.pressed, {}
    local action = self.fired
    self.pressed, self.fired = nil, nil
    if first then held[first] = true end

    for _, control in ipairs(constants.simulator.controls) do
        if love.keyboard.isDown(unpack(control.keys)) then
            held[control.direction] = true
            first = first or control.direction
        end
    end

    return {
        first = first,
        held = held,
        action = action,
        x = self.cursor.x,
        y = self.cursor.y,
        dragging = self.drag ~= nil
    }
end

function Simulator:_apply(input)
    self.input, self.held, self.action = input.first, input.held, input.action
    self.cursor.x, self.cursor.y = input.x, input.y
    if not input.dragging then self.drag = nil end
end

function Simulator:_finish()
    repeat
        self:_pass()
    until self.time.subtick % self.maxSubticks == 0 and self.time.pass == 0
end

function Simulator:_yield()
    local away, start, memory = self.away, love.timer.getTime(), collectgarbage("count")
    coroutine.yield()
    away.time = away.time + love.timer.getTime() - start
    away.memory = away.memory + collectgarbage("count") - memory
end

function Simulator:_resume(deadline)
    local task = self.pending
    self.deadline = deadline
    local ok, err = coroutine.resume(task, self)
    self.deadline = nil

    if not ok then
        self.pending = nil
        error(debug.traceback(task, err), 0)
    end
    if coroutine.status(task) ~= "dead" then return end

    self.pending = nil
    if self.away.time > 0 then self.lag = self.timer end
end

function Simulator:_tick()
    local profile, start, memory = self.profile, love.timer.getTime(), collectgarbage("count")
    local away = { time = 0, memory = 0 }
    self.away = away
    self.movement.moves = 0
    self:_finish()

    local middle = love.timer.getTime()
    if self:_changed() then Audio.play("tick") end
    Events.emit("simulator:tick", self)

    profile.sim, profile.post = (middle - start - away.time) * 1000, (love.timer.getTime() - middle) * 1000
    profile.memory, profile.moves = (collectgarbage("count") - memory - away.memory) / 1024, self.movement.moves
end

function Simulator:_pass()
    local time, passes = self.time, constants.simulator.passes

    if time.pass == 0 then
        local fresh = time.subtick % self.maxSubticks == 0
        if time.subtick == 0 then self:save() end
        if fresh then self.timeline:begin(time.tick + 1) end

        time.subtick = time.subtick + 1
        if fresh then
            time.tick = time.tick + 1
            self:_apply(self.timeline:input(time.tick, self.read))
        end
    end

    time.pass = time.pass + 1
    local subtick = self.order[(time.subtick - 1) % self.maxSubticks + 1]
    local direction, last = passes[time.pass], time.pass == #passes
    self:_scan(subtick, direction)

    for _, effect in ipairs(self.effects[subtick] or none) do
        if effect.directional or last then Effects.run(self.grid, effect, subtick, direction) end
    end
    if last then time.pass = 0 end
end

function Simulator:run(cell, subtick, direction)
    local class = getmetatable(cell)
    local lookup = class.lookup
    if not lookup.subtick[subtick] then return end

    local multi = false
    if class.directional then
        if not lookup.outputs[(direction - cell.rotation) % 4] then return end
        multi = #class.outputs > 1
    elseif direction ~= constants.simulator.scan then return end

    local stamp = self.time.subtick
    if cell.updated == self.time.tick then return end

    if multi then
        cell.dirs = cell.dirs or {}
        if cell.dirs[direction] == stamp then return end
        cell.dirs[direction] = stamp
    else
        if cell.ran == stamp then return end
        cell.ran = stamp
    end

    cell.simulator = self
    cell:update(subtick, direction)
    self.movement:flush()
end

function Simulator:started()
    return not self.paused or self.time.subtick > 0
end

function Simulator:position()
    local time = self.time
    if time.subtick == 0 then return 0, 0, 0 end
    return time.tick, (time.subtick - 1) % self.maxSubticks, time.pass == 0 and #constants.simulator.passes or time.pass
end

function Simulator:progress()
    if self.pending or self.lag >= self.interval then return 1 end
    return utils.clamp((self.timer - self.lag) / (self.interval - self.lag), 0, 1)
end

function Simulator:complete()
    if self.pending and coroutine.status(self.pending) == "suspended" then self:_resume() end
end

function Simulator:press(key)
    if self.paused then return end

    for _, control in ipairs(constants.simulator.controls) do
        if utils.indexOf(control.keys, key) then self.pressed = control.direction end
    end
    if utils.indexOf(constants.simulator.fire, key) then self.fired = true end
end

function Simulator:focus()
    if self.paused then return end

    local count, x, y = 0, 0, 0
    for _, cell in pairs(self.grid.players) do
        count, x, y = count + 1, x + cell.x, y + cell.y
    end
    if count > 0 then return x / count, y / count end
end

function Simulator:update(dt)
    if self.timer < self.interval then
        self.timer = self.timer + dt
    end

    if not self.pending then
        if self.paused or self.timer < self.interval then return end

        self.timer, self.lag = self.timer - self.interval, 0
        self:_sync()
        self.pending = coroutine.create(self._tick)
    end
    self:_resume(love.timer.getTime() + constants.simulator.budget)
end

function Simulator:play()
    if not self.paused then return end

    self.paused = false
    Events.emit("simulator:play", self)
end

function Simulator:pause()
    if self.paused then return end

    self.paused = true
    self:complete()
    Events.emit("simulator:pause", self)
end

function Simulator:toggle()
    if self.paused then self:play() else self:pause() end
end

function Simulator:step()
    self:pause()
    self:complete()
    self.timer, self.lag = 0, 0
    self:_sync()
    self:_tick()
end

function Simulator:substep()
    self:pause()
    self:complete()
    self.timer, self.lag = 0, 0
    self:_sync()

    for _ = 1, self.maxSubticks * #constants.simulator.passes do
        self:_pass()
        if self:_changed() then return end
    end
end

function Simulator:back()
    self:pause()
    self:complete()
    if not (self.time.subtick > 0 and self.timeline:back()) then return end

    self.timer = self.interval
    Audio.play("tick")
    Events.emit("simulator:back", self)
end

function Simulator:restart()
    self.pending = nil
    self.time = { tick = 0, subtick = 0, pass = 0 }
    self.stores, self.drag, self.dying = {}, nil, {}
    self.movement.queue, self.movement.dead = {}, {}
    self.grid:reset()
end

function Simulator:advance()
    self:_sync()
    self:_finish()
end

function Simulator:discard(cell)
    local index = utils.indexOf(self.dying, cell.arriving)
    if index then table.remove(self.dying, index) end
end

function Simulator:click(x, y, button)
    local grid = self.grid
    if not (self:started() and grid:bounds(x, y)) then return false end

    self:complete()
    self:aim(x, y)
    for i = #grid.order, 1, -1 do
        local cell = grid.order[i][(y - 1) * grid.width + x]
        if cell then
            cell.simulator = self
            if cell:click(button) then
                self.timeline:mark()
                return true
            end
        end
    end
    return false
end

function Simulator:aim(x, y)
    self.cursor.x, self.cursor.y = x, y
end

function Simulator:drop()
    self.drag = nil
end

function Simulator:store(store)
    local cache = self.stores[store]
    if cache and (self:started() or cache.version == self.grid.version) then return cache.data end

    cache = { data = store.build(self:snapshot()), version = self.grid.version }
    self.stores[store] = cache
    return cache.data
end

function Simulator:save()
    self:complete()
    if self.time.subtick ~= 0 then return self.timeline:mark() end
    self.grid:save()
    self.stores = {}
end

function Simulator:snapshot()
    self:complete()
    return self:started() and self.grid.saved or self.grid:snapshot()
end

function Simulator:load(data)
    self:_rewind()
    self.grid:resize(data.width, data.height, data.border)
    self.grid:populate(data.cells)
    self.grid:save()
    Events.emit("simulator:load", self, data)
end

function Simulator:reset()
    self:_rewind()
    self.grid:reset()
    Events.emit("simulator:reset", self)
end

return Simulator
