local Keyboard = require("src/ui/widgets/Keyboard")
local Panel = require("src/ui/Panel")
local Audio = require("src/engine/audio/Audio")
local VirtualInput = require("src/engine/input/VirtualInput")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.gamepad.keyboard
local hints = constants.gamepad.hints
local colors = constants.ui.colors

local board = Keyboard.new(config.rows, config.key)

local ScreenKeyboard = {}
ScreenKeyboard.__index = ScreenKeyboard

function ScreenKeyboard.new(data)
    local self = setmetatable({}, ScreenKeyboard)
    self.renderer = data.renderer
    self.send = data.send
    self.active = false
    return self
end

function ScreenKeyboard:_origin()
    local w, h = love.graphics.getDimensions()
    local y = self.top and config.margin + config.pad or h - config.margin - config.pad - board.height

    return (w - board.width) / 2, y
end

function ScreenKeyboard:_value(cap)
    if not self.shifted then return cap.key end
    return config.shifted[cap.key] or cap.key:upper()
end

function ScreenKeyboard:open(field)
    self.active, self.shifted = true, false
    VirtualInput.typing = true
    self.top = field.y + field.height / 2 > love.graphics.getHeight() / 2
end

function ScreenKeyboard:close()
    self.active = false
    VirtualInput.typing = false
end

function ScreenKeyboard:footer()
    if self.active and not self.top then return config.margin + config.pad * 2 + board.height end
end

function ScreenKeyboard:shift()
    self.shifted = not self.shifted
end

function ScreenKeyboard:home()
    local x, y = self:_origin()

    for _, cap in ipairs(board.caps) do
        if cap.key == config.start then return x + cap.x + cap.width / 2, y + cap.y + board.size / 2 end
    end
end

function ScreenKeyboard:press(x, y)
    local left, top = self:_origin()
    local cap = board:at(x - left, y - top)
    if not cap then return end

    Audio.play("click")
    if cap.key == "done" then
        self:close()
    elseif cap.key == "shift" then
        self:shift()
    elseif cap.key == "backspace" then
        self.send("keypressed", cap.key)
    else
        self.send("textinput", cap.key == "space" and " " or self:_value(cap))
    end
end

function ScreenKeyboard:targets(add)
    local x, y = self:_origin()

    for _, cap in ipairs(board.caps) do
        add({
            x = x + cap.x,
            y = y + cap.y,
            width = cap.width,
            height = board.size
        })
    end
end

function ScreenKeyboard:draw()
    if not self.active then return end

    local x, y = self:_origin()
    local mx, my = love.mouse.getPosition()
    local hovered = board:at(mx - x, my - y)
    local previousFont = love.graphics.getFont()
    local pad = config.pad

    local header = self.top and 0 or hints.icon + hints.margin * 2
    Panel.draw(x - pad, y - pad - header, board.width + pad * 2, board.height + pad * 2 + header, { alpha = 1 })
    love.graphics.setFont(self.renderer:font(config.font))
    board:draw(x, y, function(cap)
        local lit = cap == hovered or cap.key == "shift" and self.shifted
        local label = cap.span == 1 and self.shifted and self:_value(cap)

        return lit and colors.accent or colors.panel, colors.border, lit and colors.dark or colors.white, label
    end)

    love.graphics.setFont(previousFont)
    love.graphics.setColor(utils.fromHex(colors.white))
end

return ScreenKeyboard
