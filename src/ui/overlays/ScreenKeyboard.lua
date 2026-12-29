local Keyboard = require("src/ui/widgets/Keyboard")
local Audio = require("src/engine/audio/Audio")
local VirtualInput = require("src/engine/input/VirtualInput")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.gamepad.keyboard
local hints = constants.gamepad.hints
local layout = constants.ui.keyboard
local colors = constants.ui.colors

local ScreenKeyboard = {}
ScreenKeyboard.__index = ScreenKeyboard

function ScreenKeyboard.new(data)
    local self = setmetatable({}, ScreenKeyboard)
    self.renderer = data.renderer
    self.send = data.send
    self.settings = data.settings
    self.board = Keyboard.new(data.renderer)
    self.active = false
    return self
end

function ScreenKeyboard:_origin()
    local w, h = love.graphics.getDimensions()
    local y = self.top and config.margin + layout.pad or h - config.margin - layout.pad - self.board.height

    return (w - self.board.width) / 2, y
end

function ScreenKeyboard:_header()
    if self.top or not self.settings:get("buttonHints") then return 0 end
    return hints.icon + layout.pad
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
    if self.active and not self.top then return config.margin + layout.pad * 2 + self.board.height - hints.margin end
end

function ScreenKeyboard:shift()
    self.shifted = not self.shifted
end

function ScreenKeyboard:home()
    local x, y = self:_origin()

    for _, cap in ipairs(self.board.caps) do
        if cap.key == config.start then return x + cap.x + cap.width / 2, y + cap.y + self.board.size / 2 end
    end
end

function ScreenKeyboard:press(x, y)
    local left, top = self:_origin()
    local cap = self.board:at(x - left, y - top)
    if not cap then return end

    local action = config.actions[cap.key]
    if action == false then return end

    Audio.play("click")
    if action == "done" then
        self:close()
    elseif action == "shift" then
        self:shift()
    elseif cap.key == "backspace" then
        self.send("keypressed", cap.key)
    else
        self.send("textinput", cap.key == "space" and " " or self:_value(cap))
    end
end

function ScreenKeyboard:targets(add)
    local x, y = self:_origin()

    for _, cap in ipairs(self.board.caps) do
        if config.actions[cap.key] ~= false then
            add({
                x = x + cap.x,
                y = y + cap.y,
                width = cap.width,
                height = self.board.size
            })
        end
    end
end

function ScreenKeyboard:draw()
    if not self.active then return end

    local x, y = self:_origin()
    local mx, my = love.mouse.getPosition()
    local hovered = self.board:at(mx - x, my - y)
    local previousFont = love.graphics.getFont()

    self.board:draw(x, y, function(cap)
        local action = config.actions[cap.key]

        return {
            lit = action ~= false and (cap == hovered or action == "shift" and self.shifted),
            muted = action == false,
            label = #cap.key == 1 and self.shifted and self:_value(cap)
        }
    end, { header = self:_header() })

    love.graphics.setFont(previousFont)
    love.graphics.setColor(utils.fromHex(colors.white))
end

return ScreenKeyboard
