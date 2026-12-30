local BaseBindScene = require("src/scenes/abstract/BaseBindScene")
local PadCapture = require("src/ui/overlays/PadCapture")
local ButtonHints = require("src/ui/overlays/ButtonHints")
local Audio = require("src/engine/audio/Audio")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.binds
local layout = constants.rows
local colors = constants.ui.colors
local directions = constants.gamepad.directions

local BindsScene = setmetatable({}, { __index = BaseBindScene })
BindsScene.__index = BindsScene

function BindsScene.new(data)
    local self = setmetatable({}, BindsScene)
    self.tab = "binds"
    self.hints = ButtonHints.new({
        renderer = data.renderer,
        binds = data.binds,
        progress = function() return self.capture:progress() end
    })
    self:_build(data, config, data.binds, PadCapture.new({
        renderer = data.renderer,
        hints = self.hints,
        folder = function() return self.manager.input:folder() end
    }))
    return self
end

function BindsScene:_drawBind(index, row, x, y, width, height)
    local font = self:_drawFrame(index, row, x, y, width, height)
    local button, held = self.store:get(row.id), self.store:held(row.id)
    local left = self:_edge(x, width, row) - self.hints:width(button, config.icon)

    self.hints:icon(self.manager.input:folder(), button, left, y + (height - config.icon) / 2, config.icon)

    if held then
        local tag = config.hold
        local small = self.renderer:font(tag.font)

        left = left - tag.gap - small:getWidth(tag.text)
        love.graphics.setFont(small)
        love.graphics.setColor(utils.fromHex(colors.muted))
        love.graphics.print(tag.text, left, y + math.floor((height - small:getHeight()) / 2))
        love.graphics.setFont(font)
    end
    if #self.store:conflicts(row.id) == 0 then return end

    love.graphics.setColor(utils.fromHex(colors.warning))
    love.graphics.print("!", left - layout.row.pad - font:getWidth("!"), y + (height - font:getHeight()) / 2)
end

function BindsScene:_assign(button, hold)
    self.store:bind(self.listening, button, hold)
    Audio.play("click")
    self:_stop()
end

function BindsScene:bindButton(button)
    if directions[button] then return self:_stop() end

    local combo = self.capture:press(button)
    if combo then self:_assign(combo) end
end

function BindsScene:releaseButton(button)
    local bound, hold = self.capture:release(button)
    if bound then self:_assign(bound, hold) end
end

function BindsScene:update(dt)
    BaseBindScene.update(self, dt)
    if self.listening and self.capture:expired(dt) then self:_stop() end
end

function BindsScene:targets(add)
    if not self.listening then BaseBindScene.targets(self, add) end
end

function BindsScene:keypressed(key)
    if not self.listening then return BaseBindScene.keypressed(self, key) end

    if key == "escape" then self:_stop() end
end

return BindsScene
