local Simulator = require("src/engine/simulation/Simulator")
local Markers = require("src/engine/simulation/Markers")
local Editor = require("src/editor/Editor")
local Toast = require("src/ui/overlays/Toast")
local constants = require("src/constants")

local config = constants.toast
local text = constants.selector.text.toast
local labels = constants.debug.text.game
local showcase = constants.debug.showcase

local GameScene = {}
GameScene.__index = GameScene

function GameScene.new(data)
    local self = setmetatable({}, GameScene)
    self.manager = data.manager
    self.renderer = data.renderer
    self.registry = data.registry
    self.settings = data.settings
    self.keybinds = data.keybinds
    self.contraptions = data.contraptions
    self.screenshots = data.screenshots
    self.toast = Toast.new(data.renderer)
    self.markers = Markers.new()

    local subticks, rear, sweeps, effects = data.registry:subticks()
    self.simulator = Simulator.new({ subticks = subticks, rear = rear, sweeps = sweeps, effects = effects })
    self.editor = Editor.new({
        simulator = self.simulator,
        renderer = self.renderer,
        registry = data.registry,
        settings = self.settings,
        keybinds = self.keybinds,
        markers = self.markers,
        contraptions = self.contraptions,
        stamps = data.stamps,
        toast = self.toast,
        menu = {
            export = function() self:_export() end,
            puzzle = function() self:_puzzle() end,
            options = function() self.manager:switch("options", { back = { scene = "game", data = { resume = true } } }) end,
            back = function() self.manager:switch("contraptions", { select = self.name }) end
        }
    })

    self.settings:listen("tickSpeed", function(tickSpeed)
        self.simulator.interval = 1 / tickSpeed
    end)
    return self
end

function GameScene:_load(contraption)
    self.simulator:load(contraption)
    self.markers:load(contraption.markers)
    self.editor:reset()
    self.renderer.camera:focus(contraption.width, contraption.height)
    self.checkpoint = self.contraptions:export(self:_snapshot())
end

function GameScene:_snapshot()
    local data = self.simulator:snapshot()
    return {
        width = data.width,
        height = data.height,
        border = data.border,
        cells = data.cells,
        markers = self.markers.items
    }
end

function GameScene:_save(automatic)
    if not self.name then return end

    local data = self:_snapshot()
    local encoded = self.contraptions:export(data)
    if automatic and encoded == self.checkpoint then return end

    if self.contraptions:save(self.name, data) then
        self.checkpoint = encoded
        if not automatic then self.toast:show(string.format(text.saved, self.name)) end
    else
        self.toast:show(string.format(text.notSaved, self.name), true)
    end
end

function GameScene:_export()
    love.system.setClipboardText(self.contraptions:export(self:_snapshot()))
    self.toast:show(string.format(text.copied, self.name or constants.contraptions.defaultName))
end

function GameScene:_screenshot()
    self.screenshots:take(self.simulator, self.markers.items, self.editor:selection())
    self.toast:show(constants.screenshots.text.saved)
end

function GameScene:_puzzle()
    self.manager:switch("puzzle", {
        name = self.name or constants.contraptions.defaultName,
        data = self:_snapshot(),
        back = { scene = "game", data = { resume = true } }
    })
end

function GameScene:_showcase()
    self:_save(true)

    local classes = self.registry:list()
    local width = math.ceil(math.sqrt(#classes))
    local contraption = self.contraptions:blank(width, math.ceil(#classes / width))

    for index, class in ipairs(classes) do
        contraption.cells[index] = {
            class = class,
            rotation = 0,
            x = (index - 1) % width + 1,
            y = math.ceil(index / width)
        }
    end

    self.name = nil
    self:_load(contraption)
    self.toast:show(string.format(showcase.message, #classes))
end

function GameScene:enter(_, data)
    self.toast:clear()
    if data and data.resume then return end

    self.name = data and data.name
    self:_load(self.name and self.contraptions:load(self.name) or self.contraptions:blank())
end

function GameScene:leave()
    self:_save(true)
    self.simulator:pause()
    self.toast:clear()
end

function GameScene:quit()
    self:_save(true)
end

function GameScene:debugInfo()
    local sim, editor, camera = self.simulator, self.editor, self.renderer.camera
    local cost, paint = sim.profile, self.renderer.profile
    local grid = sim.grid
    local tick, subtick = sim:position()
    local gx, gy = self.renderer.camera:screenToGrid(love.mouse.getPosition())
    local cell = grid:get(gx, gy)

    local lines = {
        string.format(labels.sim, sim.paused and labels.paused or labels.running, tick, subtick, sim.time.pass),
        string.format(labels.speed, sim.interval * 1000, sim:progress() * 100),
        string.format(labels.grid, grid.width, grid.height, grid.total, #sim.dying, #self.renderer.particles.blasts),
        string.format(labels.tick, cost.sim, cost.post, cost.memory, cost.moves),
        string.format(labels.render, paint.collect, paint.layer),
        string.format(labels.camera, camera.x, camera.y, camera.zoom, camera.targetZoom),
        string.format(labels.tool, editor.toolId, editor.selected and editor.selected.name or constants.debug.text.none, editor.targetRotation % 4, #editor.history),
        string.format(labels.markers, #self.markers.items, self.name or constants.contraptions.defaultName),
        string.format(labels.cursor, gx, gy)
    }

    if cell then
        local path = cell.path and #cell.path or 0
        lines[#lines + 1] = string.format(labels.cell, getmetatable(cell).name, cell.rotation, cell.turn, path, tostring(cell.updated))
    end
    return lines
end

function GameScene:wheel(kind)
    return self.editor:wheel(kind)
end

function GameScene:context()
    if self.editor:typing() then return "menu" end
    return self.simulator:focus() and "playing" or "editor"
end

function GameScene:targets(add)
    self.editor:targets(add)
end

function GameScene:covers(x, y)
    return self.editor:covers(x, y)
end

function GameScene:cancellable()
    return self.editor:cancellable()
end

function GameScene:usable(id)
    return self.editor:typing() or self.editor:usable(id)
end

function GameScene:update(dt)
    self.renderer.camera:update(dt, self.editor:typing(), self.simulator:focus())
    self.editor:update(dt)
    self.simulator:update(dt)
    self.toast:update(dt)
end

function GameScene:draw()
    self.renderer:draw(self.simulator, self.simulator:progress(), self.markers.items)
    self.renderer:drawMarkers(self.markers.items)

    self.manager.debug:drawWorld(self.simulator)

    self.editor:draw()
    self.toast:draw(config.top)
end

function GameScene:wheelmoved(x, y)
    if not self.editor:wheelmoved(x, y) then self.renderer.camera:wheelmoved(x, y) end
end

function GameScene:mousepressed(x, y, button)
    self.simulator:complete()
    self.editor:mousepressed(x, y, button)
end

function GameScene:mousemoved(x, y)
    if love.mouse.isDown(1, 2) then self.simulator:complete() end
    self.editor:mousemoved(x, y)
end

function GameScene:mousereleased(x, y, button)
    self.simulator:complete()
    self.editor:mousereleased(x, y, button)
end

function GameScene:textinput(text)
    self.editor:textinput(text)
end

function GameScene:keypressed(key)
    self.simulator:complete()
    if self.editor:keypressed(key) then return end

    self.simulator:press(key)

    local keybinds = self.keybinds

    if keybinds:pressed("toggle", key) then
        self.simulator:toggle()
    elseif keybinds:pressed("step", key) then
        self.simulator:step()
    elseif keybinds:pressed("back", key) then
        self.simulator:back()
    elseif keybinds:pressed("substep", key) then
        self.simulator:substep()
    elseif keybinds:pressed("reset", key) then
        self.simulator:reset()
    elseif keybinds:pressed("save", key) then
        self:_save()
    elseif keybinds:pressed("screenshot", key) then
        self:_screenshot()
    elseif key == showcase.key and self.manager.debug.enabled then
        self:_showcase()
    end
end

return GameScene
