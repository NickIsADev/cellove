local VirtualInput = require("src/engine/input/VirtualInput")
local Rumble = require("src/engine/input/Rumble")
local ButtonHints = require("src/ui/overlays/ButtonHints")
local ScreenKeyboard = require("src/ui/overlays/ScreenKeyboard")
local RadialMenu = require("src/ui/overlays/RadialMenu")
local CrankDial = require("src/ui/overlays/CrankDial")
local Events = require("src/engine/modding/Events")
local Audio = require("src/engine/audio/Audio")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.gamepad
local action = constants.keybinds.action
local colors = constants.ui.colors
local directions = { [-1] = "back", [1] = "step" }

local function platform(joystick)
    local vendor, name = joystick:getDeviceInfo(), joystick:getName():lower()

    for _, entry in ipairs(config.platforms) do
        if entry.vendor == vendor then return entry.id end
        for _, pattern in ipairs(entry.names) do
            if name:find(pattern) then return entry.id end
        end
    end
    return config.fallback
end

local function stick(joystick, side)
    local x, y = joystick:getGamepadAxis(side .. "x"), joystick:getGamepadAxis(side .. "y")
    local length = math.sqrt(x * x + y * y)
    if length < config.deadzone then return 0, 0, 0 end
    return x / length, y / length, math.min(1, (length - config.deadzone) / (1 - config.deadzone))
end

local function busy(joystick)
    if select(3, stick(joystick, "left")) > 0 or select(3, stick(joystick, "right")) > 0 then return true end

    for axis in pairs(config.triggers) do
        if joystick:getGamepadAxis(axis) > config.threshold then return true end
    end
end

local function nearest(targets, x, y, dx, dy)
    local best, score

    for _, target in ipairs(targets) do
        local cx, cy = target.x + target.width / 2, target.y + target.height / 2
        local along = (cx - x) * dx + (cy - y) * dy

        if along > 1 and not utils.inside(x, y, target.x, target.y, target.width, target.height) then
            local gap = dx ~= 0 and math.max(target.y - y, y - target.y - target.height, 0)
                or math.max(target.x - x, x - target.x - target.width, 0)
            local offset = math.abs((cx - x) * dy) + math.abs((cy - y) * dx)
            local value = along + gap * 3 + offset * 0.1

            if not score or value < score then best, score = target, value end
        end
    end
    return best
end

local InputManager = {}
InputManager.__index = InputManager

function InputManager.new(data)
    local self = setmetatable({}, InputManager)
    self.manager = data.manager
    self.renderer = data.renderer
    self.settings = data.settings
    self.binds = data.binds
    self.rumble = Rumble.new(data.settings)
    self.hints = ButtonHints.new({
        renderer = data.renderer,
        binds = data.binds,
        usable = function(id)
            local scene = self.manager.current
            return not scene.usable or scene:usable(id)
        end,
        progress = function(button) return self:_progress(button) end
    })
    self.radial = RadialMenu.new(data.renderer)
    self.crank = CrankDial.new(data.renderer)
    self.keyboard = ScreenKeyboard.new({
        renderer = data.renderer,
        settings = data.settings,
        send = function(...) self.manager:send(...) end
    })
    self.held = {}
    self.pending = {}
    self.since = {}
    self.triggers = {}

    VirtualInput.cursor, VirtualInput.keys = nil, {}
    love.mouse.setVisible(true)

    Audio.listen(function(name) self:_shake(name) end)
    Events.on("editor:cell", function(_, _, _, state) self:_shake(state and "place" or "erase") end)
    return self
end

function InputManager:_shake(name)
    if VirtualInput.cursor then self.rumble:play(self.joystick, name) end
end

function InputManager:_progress(button)
    local since, delay = self.since[button], config.ring.delay
    return since and utils.clamp((love.timer.getTime() - since - delay) / (config.hold - delay), 0, 1) or 0
end

function InputManager:_context()
    if self.keyboard.active then return "keyboard" end
    if self.radial.active then return "wheel" end

    local scene = self.manager.current
    return scene.context and scene:context() or "menu"
end

function InputManager:_activate(joystick)
    self.joystick, self.platform = joystick, platform(joystick)
    if VirtualInput.cursor then return end

    local x, y = love.mouse.getPosition()
    if x == 0 and y == 0 then x, y = love.graphics.getWidth() / 2, love.graphics.getHeight() / 2 end
    VirtualInput.cursor = { x = x, y = y }
    love.mouse.setVisible(false)
end

function InputManager:_releaseAll()
    self.pending, self.since = {}, {}
    self.radial:close()
    for button in pairs(self.held) do
        self:release(self.joystick, button)
    end
    self.crank:close()
    self.repeating, self.zooming, self.triggers, VirtualInput.keys = nil, nil, {}, {}
end

function InputManager:_deactivate()
    if not VirtualInput.cursor then return end

    self:_releaseAll()
    self.keyboard:close()
    VirtualInput.cursor = nil
    love.mouse.setVisible(true)
end

function InputManager:_point(x, y)
    local cursor = VirtualInput.cursor

    cursor.x, cursor.y = x, y
    self.manager:send("mousemoved", x, y, 0, 0)
end

function InputManager:_targets()
    local targets = {}
    local function add(target) targets[#targets + 1] = target end

    local owner = self.keyboard.active and self.keyboard or self.manager.current
    if owner.targets then owner:targets(add) end
    return targets
end

function InputManager:_follow(context)
    if context == "wheel" or context == "keyboard" then return end

    local previous = self.context
    self.context = context

    if context == "menu" and config.grid[previous] then
        local target = self:_targets()[1]
        if not target then return end

        self.resume = { VirtualInput.cursor.x, VirtualInput.cursor.y }
        self:_point(target.x + target.width / 2, target.y + target.height / 2)
    elseif config.grid[context] and self.resume then
        self:_point(unpack(self.resume))
        self.resume = nil
    end
end

function InputManager:_typable(x, y)
    for _, target in ipairs(self:_targets()) do
        if target.typable and utils.inside(x, y, target.x, target.y, target.width, target.height) then return target end
    end
end

function InputManager:_presses(button)
    local cursor, last, now = VirtualInput.cursor, self.clicked, love.timer.getTime()
    local repeated = last and last.button == button and now - last.time <= config.double.time
        and math.abs(cursor.x - last.x) + math.abs(cursor.y - last.y) <= config.double.distance

    self.clicked = {
        button = button,
        time = now,
        x = cursor.x,
        y = cursor.y,
        count = repeated and last.count + 1 or 1
    }
    return self.clicked.count
end

function InputManager:_click(button)
    local cursor = VirtualInput.cursor
    local field = button == 1 and self:_typable(cursor.x, cursor.y)

    self.manager:send("mousepressed", cursor.x, cursor.y, button, false, self:_presses(button))
    if not field then return end

    self.keyboard:open(field)
    self:_point(self.keyboard:home())
end

function InputManager:_start(button, bind)
    local scene = self.manager.current
    self.held[button] = bind

    if bind.mouse then
        self:_click(bind.mouse)
    elseif bind.zoom then
        self.zooming = { button = button, direction = bind.zoom }
    elseif bind.wheel then
        if scene.wheel then self.radial:open(scene:wheel(bind.wheel), bind.hint) end
    elseif bind.crank then
        if scene.simulator then self.crank:open() end
    elseif bind.radial then
        self.radial:close()
    elseif bind.keyboard then
        self.keyboard[bind.keyboard](self.keyboard, VirtualInput.cursor.x, VirtualInput.cursor.y)
    elseif bind.text then
        self.manager:send("textinput", bind.text)
    elseif bind.cancel and scene:cancellable() then
        self.manager:send("keypressed", "escape")
    elseif not bind.key then
        self.manager:send("keypressed", action .. bind.id)
    elseif bind.key == "escape" or not scene.listening then
        self.manager:send("keypressed", bind.key)
    end
end

function InputManager:_stop(button, bind)
    if bind.mouse then
        self.manager:send("mousereleased", VirtualInput.cursor.x, VirtualInput.cursor.y, bind.mouse)
    elseif bind.zoom and self.zooming and self.zooming.button == button then
        self.zooming = nil
    elseif bind.wheel then
        local item = self.radial:close()
        if item then item.run() end
    elseif bind.crank then
        self.crank:close()
    end
end

function InputManager:_navigate(dx, dy)
    if self.radial.active then return self.radial:page(dx) end

    local scene, context = self.manager.current, self:_context()
    if context ~= "keyboard" and scene.nudge and scene:nudge(dx, dy) then return end

    local camera = config.grid[context] and self.renderer.camera
    local x, y = VirtualInput.cursor.x, VirtualInput.cursor.y

    local target = (not camera or scene:covers(x, y)) and nearest(self:_targets(), x, y, dx, dy)
    if target then
        local left, top, width, height = target.x, target.y, target.width, target.height
        if target.reveal then left, top, width, height = target.reveal() end
        self:_point(left + width / 2, top + height / 2)
    elseif camera then
        self.settling = false
        self:_point(camera:neighbor(x, y, dx, dy, config.cursor.margin))
    end
end

function InputManager:_steer(playing)
    local x, y, force = stick(self.joystick, "left")

    for button, direction in pairs(config.directions) do
        local tilted = force > config.threshold and x * direction.x + y * direction.y > config.threshold
        local down = playing and (tilted or self.joystick:isGamepadDown(button))

        if down and not VirtualInput.keys[direction.key] then self.manager:send("keypressed", direction.key) end
        VirtualInput.keys[direction.key] = down or nil
    end
end

function InputManager:_aim()
    for _, side in ipairs({ "left", "right" }) do
        local x, y, force = stick(self.joystick, side)
        if force > config.threshold and self.radial:aim(x, y) then self:_shake("tick") end
    end
end

function InputManager:_turn()
    local steps = self.crank:spin(stick(self.joystick, "left"))

    for _ = 1, math.abs(steps) do
        self.manager:send("keypressed", action .. directions[steps > 0 and 1 or -1])
        self:_shake("step")
    end
end

function InputManager:_glide(dt, side)
    local cursor = VirtualInput.cursor
    local x, y, force = stick(self.joystick, side)
    if force == 0 then return false end

    local speed = config.cursor.speed * self.settings:get("cursorSpeed") / 100 * force ^ config.cursor.curve * dt
    cursor.x = utils.clamp(cursor.x + x * speed, 0, love.graphics.getWidth() - 1)
    cursor.y = utils.clamp(cursor.y + y * speed, 0, love.graphics.getHeight() - 1)
    return true
end

function InputManager:_look(dt, context)
    local x, y, force = stick(self.joystick, "right")
    if force == 0 then return false end

    if config.grid[context] then
        local speed = config.pan * force ^ config.cursor.curve * dt
        self.renderer.camera:pan(x * speed, y * speed)
        return true
    end
    self.manager:send("wheelmoved", 0, -y * force * config.scroll * dt)
    return false
end

function InputManager:_settle(dt, context)
    local cursor, scene = VirtualInput.cursor, self.manager.current
    local grid = config.grid[context] and self.settings:get("cursorSnap")
    if not (self.settling and grid) or scene:covers(cursor.x, cursor.y) then return false end

    local x, y = self.renderer.camera:center(cursor.x, cursor.y)
    local ease = math.min(1, config.cursor.snap * dt)

    cursor.x, cursor.y = utils.lerp(cursor.x, x, ease), utils.lerp(cursor.y, y, ease)
    self.settling = math.abs(cursor.x - x) + math.abs(cursor.y - y) > 0.5
    return true
end

function InputManager:_move(dt, context)
    local playing = context == "playing"
    local moved = self:_glide(dt, playing and "right" or "left")
    if not playing then moved = self:_look(dt, context) or moved end

    if moved then
        self.settling = true
    else
        moved = self:_settle(dt, context)
    end

    local cursor = VirtualInput.cursor
    if moved or next(self.held) then self.manager:send("mousemoved", cursor.x, cursor.y, 0, 0) end
end

function InputManager:_magnify(dt)
    local zooming = self.zooming
    if not zooming then return end

    local pressure = 1
    for axis, button in pairs(config.triggers) do
        if button == zooming.button then pressure = self.joystick:getGamepadAxis(axis) end
    end

    local factor = config.zoom ^ (pressure * zooming.direction * dt)
    self.renderer.camera:magnify(factor, VirtualInput.cursor.x, VirtualInput.cursor.y)
end

function InputManager:_repeat(dt)
    local held = self.repeating
    if not held then return end

    if not self.joystick:isGamepadDown(held.button) then
        self.repeating = nil
        return
    end

    held.timer = held.timer - dt
    if held.timer > 0 then return end

    held.timer = config.repeats.rate
    self:_navigate(held.x, held.y)
end

function InputManager:_wait(dt)
    for button, pending in pairs(self.pending) do
        pending.timer = pending.timer - dt
        if pending.hold and pending.timer <= 0 then
            self.pending[button] = nil
            self:_start(button, pending.hold)
        end
    end
end

function InputManager:_squeeze()
    for axis, button in pairs(config.triggers) do
        local down = self.joystick:getGamepadAxis(axis) > config.squeeze

        if down ~= (self.triggers[button] or false) then
            self.triggers[button] = down
            if down then self:press(self.joystick, button) else self:release(self.joystick, button) end
        end
    end
end

function InputManager:press(joystick, button)
    self:_activate(joystick)
    self.manager.debug:record("gamepadpressed", button)
    self.since[button] = love.timer.getTime()

    local scene, direction = self.manager.current, config.directions[button]
    if scene.listening and scene.bindButton then
        if not config.reserved[button] then scene:bindButton(button) end
        return
    end

    if direction then
        if self:_context() == "playing" then return end

        self.repeating = {
            button = button,
            x = direction.x,
            y = direction.y,
            timer = config.repeats.delay
        }
        return self:_navigate(direction.x, direction.y)
    end

    local context = self:_context()
    local chord, other = self.binds:chord(context, button, self.pending)
    if chord then
        self.pending[other] = nil
        return self:_start(button, chord)
    end

    local tap, hold = self.binds:find(context, button)
    if hold or self.binds:combines(context, button) then
        self.pending[button] = {
            tap = tap,
            hold = hold,
            timer = config.hold
        }
    elseif tap then
        self:_start(button, tap)
    end
end

function InputManager:release(_, button)
    self.since[button] = nil

    local scene = self.manager.current
    if scene.listening and scene.releaseButton then scene:releaseButton(button) end

    local pending = self.pending[button]
    if pending then
        self.pending[button] = nil
        if pending.tap then self:_start(button, pending.tap) end
    end

    local bind = self.held[button]
    if not bind then return end

    self.held[button] = nil
    self:_stop(button, bind)
end

function InputManager:removed(joystick)
    if joystick == self.joystick then self:_deactivate() end
end

function InputManager:observe(name, ...)
    if name == "focus" and not ... and VirtualInput.cursor then return self:_releaseAll() end
    if not config.physical[name] then return end

    local _, _, dx, dy = ...
    if name ~= "mousemoved" or dx ~= 0 or dy ~= 0 then self:_deactivate() end
end

function InputManager:entered()
    self.context, self.resume, self.settling = nil, nil, false
    self.radial:close()
    self.crank:close()
    self.keyboard:close()
end

function InputManager:device()
    if VirtualInput.cursor then return self.joystick end
end

function InputManager:folder()
    local icons = self.settings:get("buttonIcons")
    return config.textures .. (icons == "auto" and (self.platform or config.fallback) or icons) .. "/"
end

function InputManager:update(dt)
    for _, joystick in ipairs(love.joystick.getJoysticks()) do
        if joystick:isGamepad() and busy(joystick) then self:_activate(joystick) end
    end
    if not VirtualInput.cursor then return end

    self:_squeeze()
    self:_wait(dt)

    local context = self:_context()
    self:_follow(context)
    self:_steer(context == "playing")

    if self.radial.active then
        self.radial:update(dt)
        return self:_aim()
    end

    if self.crank.active then
        self:_turn()
    else
        self:_move(dt, context)
    end
    self:_magnify(dt)
    self:_repeat(dt)
end

function InputManager:draw()
    local cursor = VirtualInput.cursor
    if not cursor then return end

    local folder, context, scene = self:folder(), self:_context(), self.manager.current
    local footer = self.keyboard:footer() or scene.footer or 0
    self.keyboard:draw()
    self.radial:draw(folder)
    if self.crank.active then self.crank:draw(scene.simulator:position(), footer) end

    if self.settings:get("buttonHints") and not scene.listening then
        local shown = {}
        if context ~= "wheel" and context ~= "keyboard" then shown = self.hints:badges(folder, context, self:_targets()) end
        self.hints:strip(folder, context, shown, footer)
    end

    if self.radial.active or scene.listening then return end

    local style = config.cursor
    love.graphics.setColor(utils.fromHex(colors.white))
    love.graphics.draw(self.renderer.textures.ui[style.texture], math.floor(cursor.x), math.floor(cursor.y), 0,
        style.scale, style.scale, style.tip, style.tip)
end

return InputManager
