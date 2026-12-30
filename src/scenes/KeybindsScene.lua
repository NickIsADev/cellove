local BaseBindScene = require("src/scenes/abstract/BaseBindScene")
local KeyCapture = require("src/ui/overlays/KeyCapture")
local Audio = require("src/engine/audio/Audio")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.keybinds
local layout = constants.rows
local colors = constants.ui.colors

local KeybindsScene = setmetatable({}, { __index = BaseBindScene })
KeybindsScene.__index = KeybindsScene

function KeybindsScene.new(data)
    local self = setmetatable({}, KeybindsScene)
    self.tab = "keybinds"
    self:_build(data, config, data.keybinds, KeyCapture.new({ renderer = data.renderer, keybinds = data.keybinds }))
    return self
end

function KeybindsScene:_drawBind(index, row, x, y, width, height)
    local font = self:_drawFrame(index, row, x, y, width, height)
    local text = self.store:label(row.id)
    local tint = #self.store:conflicts(row.id) > 0 and colors.warning or colors.white

    love.graphics.setColor(utils.fromHex(tint))
    love.graphics.print(text, self:_edge(x, width, row) - font:getWidth(text), y + (height - font:getHeight()) / 2)
end

function KeybindsScene:keypressed(key)
    if not self.listening then return BaseBindScene.keypressed(self, key) end

    if config.ignored[key] then return end

    if key ~= "escape" then
        self.store:bind(self.listening, self.store:chord(key))
        Audio.play("click")
    end
    self:_stop()
end

return KeybindsScene
