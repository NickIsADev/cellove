local BaseCapture = require("src/ui/abstract/BaseCapture")
local Keyboard = require("src/ui/widgets/Keyboard")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.hotkeys.capture
local layout = constants.ui.capture
local colors = constants.ui.colors

local board = Keyboard.new(config.keyboard, config.key)

local KeyCapture = setmetatable({}, { __index = BaseCapture })
KeyCapture.__index = KeyCapture

function KeyCapture.new(data)
    local self = setmetatable({}, KeyCapture)
    self.renderer = data.renderer
    self.hotkeys = data.hotkeys
    self.active = false
    return self
end

function KeyCapture:_style(cap)
    local locked = config.locked[cap.key]
    local lit = not locked and love.keyboard.isDown(cap.key)
    local taken = not locked and self.hotkeys:taken(self.hotkeys:chord(cap.key), self.row.id)

    return lit and colors.accent or colors.panel,
        taken and colors.warning,
        (lit and colors.dark) or (taken and colors.warning) or (locked and colors.muted) or colors.white
end

function KeyCapture:_draw(width, height, title, hint)
    local header = title:getHeight() + layout.gap
    local footer = layout.margin + hint:getHeight()
    local scale = math.min(1, (width - layout.margin * 2) / board.width, (height - header - footer * 2) / board.height)
    local top = math.floor((height - header - board.height * scale) / 2)

    self:_write(self.row.title, title, top, colors.white)

    love.graphics.push()
    love.graphics.translate(math.floor((width - board.width * scale) / 2), top + header)
    love.graphics.scale(scale)
    love.graphics.setFont(self.renderer:font(config.font))
    board:draw(0, 0, function(cap) return self:_style(cap) end)
    love.graphics.pop()

    self:_write(config.cancel, hint, height - footer, colors.muted)
end

return KeyCapture
