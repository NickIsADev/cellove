local constants = require("src/constants")
local Events = require("src/engine/modding/Events")
local Audio = require("src/engine/audio/Audio")
local Display = require("src/engine/graphics/Display")
local InputManager = require("src/engine/input/InputManager")
local utils = require("src/utils")

local config = constants.scene
local colors = constants.ui.colors

local binds = {
    reloadPacks = function(self)
        self:run(function() self.texturePacks:reload() end, config.reloadPacks)
    end,
    restart = function() love.event.quit("restart") end
}

local SceneManager = {}
SceneManager.__index = SceneManager
SceneManager.callbacks = config.callbacks.all

function SceneManager.new(data)
    local self = setmetatable({}, SceneManager)
    self.renderer = data.renderer
    self.keybinds = data.keybinds
    self.texturePacks = data.texturePacks
    self.debug = data.debug
    self.scenes = {}
    self.fade = 0
    self.hold = 0
    self.clock = 0
    self.input = InputManager.new({
        manager = self,
        renderer = data.renderer,
        settings = data.settings,
        binds = data.binds
    })
    return self
end

function SceneManager:_enter(name, data)
    local scene = self.scenes[name]
    local previous = self.current

    if previous then
        if previous.leave then previous:leave() end
        Events.emit("scene:leave", self.name)
    end

    self.current, self.name = scene, name
    self.input:entered()
    if scene.enter then scene:enter(previous, data) end
    Events.emit("scene:enter", name, data)
end

function SceneManager:_throttle()
    local rate = love.window.isMinimized() and config.idle.minimized
        or not love.window.hasFocus() and config.idle.unfocused

    if rate then love.timer.sleep(1 / rate) end
end

function SceneManager:_drawLoading()
    local renderer = self.renderer
    local w, h = love.graphics.getDimensions()
    local cx, cy = w / 2, h / 2 - 16

    local spinner = renderer.textures.cells[config.loading.spinner.texture]
    local tw, th = spinner:getDimensions()
    local scale = config.loading.spinner.size / tw

    love.graphics.setColor(utils.fromHex(colors.white, self.fade))
    love.graphics.draw(spinner, cx, cy, self.clock * config.loading.spinner.speed, scale, scale, tw / 2, th / 2)

    local font = renderer:font(config.loading.size)
    love.graphics.setFont(font)
    local text = self.pending and self.pending.text or config.loading.text
    love.graphics.print(text, cx - font:getWidth(text) / 2, cy + config.loading.spinner.size / 2 + 24)
end

function SceneManager:_dispatch(event, name, ...)
    Events.emit(event, ...)

    local handler = self.current and self.current[name]
    return handler and handler(self.current, ...)
end

for _, name in ipairs(config.callbacks.forwarded) do
    local pointer = config.callbacks.pointer[name]
    local event = "game:" .. name

    SceneManager[name] = function(self, ...)
        self.input:observe(name, ...)

        if pointer then return self:send(name, Display.point(...)) end
        return self:send(name, ...)
    end
end

local keypressed = SceneManager.keypressed

function SceneManager:keypressed(key, scancode, repeated)
    if not (repeated or self.current.listening) then
        for id, action in pairs(binds) do
            if self.keybinds:pressed(id, key) then return action(self) end
        end
    end
    return keypressed(self, key, scancode, repeated)
end

function SceneManager:send(name, ...)
    self.debug:record(name, ...)
    return self:_dispatch("game:" .. name, name, ...)
end

function SceneManager:gamepadpressed(joystick, button)
    self.input:press(joystick, button)
end

function SceneManager:gamepadreleased(joystick, button)
    self.input:release(joystick, button)
end

function SceneManager:joystickremoved(joystick)
    self.input:removed(joystick)
end

function SceneManager:register(name, scene)
    assert(not self.scenes[name], "duplicate scene " .. name)
    self.scenes[name] = scene
end

function SceneManager:switch(name, data)
    assert(self.scenes[name], "unknown scene " .. name)

    if not self.current then
        self:_enter(name, data)
        self.fade = 1
    elseif not self.pending then
        self.pending = { name = name, data = data }
        self.hold = 0
    end
end

function SceneManager:swap(name, data)
    if not self.pending then self:_enter(name, data) end
end

function SceneManager:run(action, text)
    if self.pending then return end

    self.pending = { action = action, text = text }
    self.hold = 0
end

function SceneManager:update(dt)
    self:_throttle()
    self.debug:update(dt)
    Display.refresh()
    dt = math.min(dt, config.maxDelta)
    self.clock = self.clock + dt
    Audio.update()
    self.input:update(dt)

    if self.pending then
        self.fade = math.min(1, self.fade + dt / config.fade.time)
        if self.fade == 1 then
            self.hold = self.hold + dt
            if self.hold >= config.fade.hold then
                local pending = self.pending
                self.pending = nil
                if pending.action then
                    pending.action()
                    return collectgarbage()
                end
                self:_enter(pending.name, pending.data)
                collectgarbage()
            end
        end
    else
        self.fade = math.max(0, self.fade - dt / config.fade.time)
    end

    local scene = self.current
    if scene and scene.update then scene:update(dt) end
    Events.emit("game:update", dt)
end

function SceneManager:draw()
    if love.window.isMinimized() then return end

    love.graphics.push()
    love.graphics.scale(Display.scale)

    local scene = self.current
    if scene and scene.draw then scene:draw() end
    Events.emit("game:draw")

    self.debug:draw(self)
    self.input:draw()

    if self.fade > 0 then
        love.graphics.setColor(0, 0, 0, self.fade)
        love.graphics.rectangle("fill", 0, 0, love.graphics.getDimensions())
        self:_drawLoading()
        love.graphics.setColor(1, 1, 1)
    end

    love.graphics.pop()
end

return SceneManager
