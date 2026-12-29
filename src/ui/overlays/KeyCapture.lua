local BaseCapture = require("src/ui/abstract/BaseCapture")
local Keyboard = require("src/ui/widgets/Keyboard")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.keybinds.capture
local layout = constants.ui.capture
local pad = constants.ui.keyboard.pad
local colors = constants.ui.colors

local KeyCapture = setmetatable({}, { __index = BaseCapture })
KeyCapture.__index = KeyCapture

function KeyCapture.new(data)
    local self = setmetatable({}, KeyCapture)
    self.renderer = data.renderer
    self.keybinds = data.keybinds
    self.board = Keyboard.new(data.renderer)
    self.active = false
    return self
end

function KeyCapture:_style(cap)
    local locked = config.locked[cap.key]
    local lit = not locked and love.keyboard.isDown(cap.key)
    local taken = not locked and self.keybinds:taken(self.keybinds:chord(cap.key), self.row.id)

    return {
        lit = lit,
        muted = locked,
        border = taken and colors.warning,
        tint = taken and colors.warning
    }
end

function KeyCapture:_draw(width, height, title, hint)
    local header = title:getHeight() + layout.gap
    local footer = layout.margin + hint:getHeight()
    local boardWidth, boardHeight = self.board:bounds()
    local scale = math.min(1, (width - layout.margin * 2) / boardWidth, (height - header - footer * 2) / boardHeight)
    local top = math.floor((height - header - boardHeight * scale) / 2)

    self:_write(self.row.title, title, top, colors.white)

    love.graphics.push()
    love.graphics.translate(math.floor((width - boardWidth * scale) / 2), top + header)
    love.graphics.scale(scale)
    self.board:draw(pad, pad, function(cap) return self:_style(cap) end)
    love.graphics.pop()

    self:_write(config.cancel, hint, height - footer, colors.muted)
end

return KeyCapture
