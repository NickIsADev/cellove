local BaseBindScene = require("src/scenes/abstract/BaseBindScene")
local KeyCapture = require("src/ui/overlays/KeyCapture")
local Audio = require("src/engine/audio/Audio")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.hotkeys
local layout = constants.rows
local colors = constants.ui.colors

local HotkeysScene = setmetatable({}, { __index = BaseBindScene })
HotkeysScene.__index = HotkeysScene

function HotkeysScene.new(data)
    local self = setmetatable({}, HotkeysScene)
    self:_build(data, config, data.hotkeys, KeyCapture.new({ renderer = data.renderer, hotkeys = data.hotkeys }))
    return self
end

function HotkeysScene:_drawBind(index, row, x, y, width, height)
    local font = self:_drawFrame(index, row, x, y, width, height)
    local text = self.store:label(row.id)
    local tint = #self.store:conflicts(row.id) > 0 and colors.warning or colors.white

    love.graphics.setColor(utils.fromHex(tint))
    love.graphics.print(text, self:_edge(x, width, row) - font:getWidth(text), y + (height - font:getHeight()) / 2)
end

function HotkeysScene:keypressed(key)
    if not self.listening then return BaseBindScene.keypressed(self, key) end

    if config.ignored[key] then return end

    if key ~= "escape" then
        self.store:bind(self.listening, self.store:chord(key))
        Audio.play("click")
    end
    self:_stop()
end

return HotkeysScene
