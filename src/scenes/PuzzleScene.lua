local Result = require("src/ui/overlays/Result")
local Lift = require("src/ui/decor/Lift")
local PauseMenu = require("src/editor/panels/PauseMenu")
local Controls = require("src/editor/panels/Controls")
local Toast = require("src/ui/overlays/Toast")
local Puzzle = require("src/engine/simulation/Puzzle")
local RichText = require("src/engine/graphics/RichText")
local Events = require("src/engine/modding/Events")
local Audio = require("src/engine/audio/Audio")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.puzzles
local colors = constants.ui.colors
local shadow = constants.ui.shadow
local cast = constants.renderer.shadow
local tile = constants.grid.tile

local PuzzleScene = {}
PuzzleScene.__index = PuzzleScene

function PuzzleScene.new(data)
    local self = setmetatable({}, PuzzleScene)
    self.manager = data.manager
    self.renderer = data.renderer
    self.keybinds = data.keybinds
    self.puzzles = data.puzzles
    self.progress = data.progress
    self.screenshots = data.screenshots
    self.toast = Toast.new(data.renderer)
    self.puzzle = Puzzle.new({ registry = data.registry, settings = data.settings })
    self.simulator = self.puzzle.simulator
    self.controls = Controls.new(data.renderer, self.simulator, config.hidden)
    self.result = Result.new(data.renderer)
    self.pauseMenu = PauseMenu.new({
        renderer = data.renderer,
        layout = "puzzle",
        onOpen = function() self.simulator:pause() end,
        actions = {
            reset = function() self:_reset() end,
            options = function() self.manager:switch("options", { back = { scene = "puzzle", data = { resume = true } } }) end,
            back = function() self:_exit() end
        }
    })
    self.landings = {}
    self.cleared = false
    self.tick = 0
    return self
end

function PuzzleScene:_exit()
    self.manager:switch(self.back.scene, self.back.data)
end

function PuzzleScene:_reset()
    self.puzzle:load(self.info.data)
    self.landings = {}
    self.timer, self.cleared = nil, false
    Events.emit("puzzle:start", self.info)
end

function PuzzleScene:_screenshot()
    self.screenshots:take(self.simulator, self.puzzle.markers.items)
    self.toast:show(constants.screenshots.text.saved)
end

function PuzzleScene:_replay()
    self.result:close()
    self:_reset()
end

function PuzzleScene:_locked()
    return self.result.active or self.pauseMenu.active
end

function PuzzleScene:_win()
    local id = self.info.id
    local following = id and self.puzzles:after(id)

    self.timer, self.cleared = nil, true
    if id then self.progress:complete(id) end
    Events.emit("puzzle:solved", self.info)
    self.result:open({
        name = self.info.name,
        actions = {
            replay = function() self:_replay() end,
            puzzles = function() self:_exit() end,
            next = following and function() self.manager:switch("puzzle", { id = following.id }) end
        }
    })
end

function PuzzleScene:_lose()
    self.cleared = true
    self.simulator:pause()
    Events.emit("puzzle:failed", self.info)
    self.result:open({
        name = self.info.name,
        failed = true,
        actions = {
            replay = function() self:_replay() end,
            puzzles = function() self:_exit() end
        }
    })
end

function PuzzleScene:_watch(dt)
    if self.simulator.pending then return end

    local tick = self.simulator.time.tick
    local rewound = tick < self.tick
    self.tick = tick

    if rewound or not self.simulator:started() then
        self.timer, self.cleared = nil, false
    elseif self.timer then
        self.timer = self.timer - dt
        if self.timer <= 0 then self:_win() end
    elseif not self.cleared and self.puzzle:failed() then
        self:_lose()
    elseif not self.cleared and self.puzzle:solved() then
        self.timer = self.simulator.interval + config.delay
        self.simulator:pause()
    end
end

function PuzzleScene:_size()
    return tile * self.renderer.camera.zoom
end

function PuzzleScene:_follow(dt)
    local x, y = love.mouse.getPosition()
    local half = self:_size() / 2

    Lift.follow(self.card, x - half, y - half, dt)
end

function PuzzleScene:_drawCard(cell, state)
    local renderer = self.renderer
    local zoom, size = renderer.camera.zoom, self:_size()

    local function sprite(offset)
        love.graphics.push()
        love.graphics.translate(size / 2, size / 2)
        love.graphics.scale(zoom)
        renderer:drawSprite(cell.texture, 0.5, 0.5, cell.rotation, 1, offset / zoom)
        love.graphics.pop()
    end

    Lift.draw(state, size, size,
        function(_, _, raise)
            if not renderer.shadows then return end

            love.graphics.setColor(utils.fromHex(0x000000, cast.alpha))
            sprite(size * cast.distance * utils.lerp(cast.heights.foreground, cast.heights.held, raise))
        end,
        function()
            love.graphics.setColor(utils.fromHex(colors.white))
            sprite(0)
        end)
end

function PuzzleScene:_drawLanding(item)
    local x, y = self.renderer.camera:gridToScreen(item.x, item.y)

    self:_drawCard(item.cell, Lift.at(item.landing, x, y))
end

function PuzzleScene:_drawHeld()
    local held = self.puzzle.held

    if held then return self:_drawCard(held.cell, self.card) end

    for _, item in ipairs(self.landings) do
        self:_drawLanding(item)
    end
end

function PuzzleScene:_drawEnemies()
    local hud, renderer = config.hud, self.renderer
    local font, icon = renderer:font(hud.count), renderer.textures.cells.enemy
    local count = tostring(self.puzzle:remaining())
    local y = love.graphics.getHeight() - hud.margin - hud.icon

    love.graphics.setFont(font)
    utils.drawShadowed(function(ox, oy)
        love.graphics.draw(icon, hud.margin + ox, y + oy, 0, hud.icon / icon:getWidth(), hud.icon / icon:getHeight())
        love.graphics.print(count, hud.margin + hud.icon + hud.gap + ox, y + (hud.icon - font:getHeight()) / 2 + oy)
    end, shadow.offset, shadow.alpha)
end

function PuzzleScene:_drawHud()
    local hud = config.hud
    local title, detail = self.renderer:font(hud.title), self.renderer:font(hud.detail)
    local x = (love.graphics.getWidth() - hud.width) / 2
    local previousFont = love.graphics.getFont()

    love.graphics.setFont(title)
    utils.drawShadowed(function(ox, oy)
        love.graphics.printf(self.info.name, x + ox, hud.margin + oy, hud.width, "center")
    end, shadow.offset, shadow.alpha)

    love.graphics.setFont(detail)
    self.tip:draw(x, hud.margin + title:getHeight() + hud.gap, hud.width, "center")

    self:_drawEnemies()

    love.graphics.setFont(previousFont)
    love.graphics.setColor(utils.fromHex(colors.white))
end

function PuzzleScene:enter(_, data)
    self.toast:clear()
    if data.resume then return end

    self.info = data.id and self.puzzles:get(data.id) or data
    self.tip = RichText.new(self.renderer, self.info.tip or "", { utils.fromHex(colors.white, 0.7) })
    self.back = data.back or { scene = "puzzles", data = { select = data.id } }

    self.pauseMenu:setLayout(data.back and "custom" or "puzzle")
    self:_reset()
    self.renderer.camera:focus(self.info.data.width, self.info.data.height)
end

function PuzzleScene:leave()
    self.puzzle:cancel()
    self.simulator:pause()
    self.result:close()
    self.pauseMenu:close()
    self.toast:clear()
end

function PuzzleScene:context()
    if self:_locked() then return "menu" end
    return self.simulator:focus() and "playing" or "puzzle"
end

function PuzzleScene:targets(add)
    if self.result.active then return self.result:targets(add) end

    self.pauseMenu:targets(add)
    if not self.pauseMenu.active then self.controls:targets(add) end
end

function PuzzleScene:covers(x, y)
    return self.pauseMenu:contains(x, y) or self.controls:buttonAt(x, y)
end

function PuzzleScene:usable(id)
    return id ~= "reset" or self.simulator:started()
end

function PuzzleScene:update(dt)
    self.renderer.camera:update(dt, self:_locked(), self.simulator:focus())
    self.simulator:update(dt)
    if self.puzzle.held then self:_follow(dt) end

    local hidden = {}
    for index = #self.landings, 1, -1 do
        local item = self.landings[index]

        if Lift.land(item.landing, dt) then
            hidden[item.cell] = true
        else
            table.remove(self.landings, index)
        end
    end

    self.renderer.hidden = hidden
    self:_watch(dt)
    self.pauseMenu:update(dt)
    self.result:update(dt)
    self.toast:update(dt)
end

function PuzzleScene:mousepressed(x, y, button)
    if self.result:mousepressed(x, y, button) or self.pauseMenu:mousepressed(x, y, button) then return end
    if button == 3 and not self:_locked() then return self.renderer.camera:grab(x, y) end
    if button ~= 1 then return end

    local control = self.controls:buttonAt(x, y)
    if control then
        Audio.play("click")
        return self.simulator[control](self.simulator)
    end

    local gx, gy = self.renderer.camera:screenToGrid(x, y)
    if self.simulator:click(gx, gy, button) then return end

    if not self.puzzle:lift(gx, gy) then return end

    self.card, self.landings = Lift.new(self.renderer.camera:gridToScreen(gx, gy)), {}
end

function PuzzleScene:mousemoved(x, y)
    self.pauseMenu:mousemoved(x, y)
    self.renderer.camera:drag(x, y)
    self.simulator:aim(self.renderer.camera:screenToGrid(x, y))
end

function PuzzleScene:mousereleased(x, y, button)
    if button == 1 then self.simulator:drop() end
    if button == 3 then self.renderer.camera:release() end
    local held = self.puzzle.held
    if button ~= 1 or not held then return end

    Audio.play("click")
    local gx, gy, other = self.puzzle:drop(self.renderer.camera:screenToGrid(x, y))
    self.landings = {}

    if other then
        table.insert(self.landings, {
            cell = other,
            x = held.x,
            y = held.y,
            landing = Lift.release(Lift.new(self.renderer.camera:gridToScreen(gx, gy)))
        })
    end

    table.insert(self.landings, {
        cell = held.cell,
        x = gx,
        y = gy,
        landing = Lift.release(self.card)
    })
end

function PuzzleScene:wheelmoved(x, y)
    if not self:_locked() then self.renderer.camera:wheelmoved(x, y) end
end

function PuzzleScene:keypressed(key)
    if self.result:keypressed(key) or self.pauseMenu:keypressed(key) or self.puzzle.held then return end

    self.simulator:press(key)

    local keybinds = self.keybinds

    if key == "escape" then
        self.pauseMenu:open()
    elseif keybinds:pressed("toggle", key) then
        self.simulator:toggle()
    elseif keybinds:pressed("step", key) then
        self.simulator:step()
    elseif keybinds:pressed("back", key) then
        self.simulator:back()
    elseif keybinds:pressed("reset", key) then
        self.simulator:reset()
    elseif keybinds:pressed("screenshot", key) then
        self:_screenshot()
    end
end

function PuzzleScene:draw()
    local markers = self.puzzle.markers.items

    self.renderer:draw(self.simulator, self.simulator:progress(), markers)
    self.renderer:drawMarkers(markers)
    self:_drawHeld()
    self:_drawHud()
    self.controls:draw()
    self.pauseMenu:draw()
    self.result:draw()
    self.toast:draw(constants.toast.top)
end

return PuzzleScene
