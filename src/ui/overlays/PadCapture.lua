local BaseCapture = require("src/ui/abstract/BaseCapture")
local Panel = require("src/ui/Panel")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.binds.capture
local layout = constants.ui.capture
local text = config.text
local colors = constants.ui.colors

local PadCapture = setmetatable({}, { __index = BaseCapture })
PadCapture.__index = PadCapture

function PadCapture.new(data)
    local self = setmetatable({}, PadCapture)
    self.renderer = data.renderer
    self.hints = data.hints
    self.folder = data.folder
    self.active = false
    return self
end

function PadCapture:_drawCancel(font, x, y)
    local cancel = config.cancel
    local left = math.floor(x - (cancel.icon + cancel.gap + font:getWidth(text.cancel)) / 2)

    self.hints:icon(self.folder(), cancel.button, left, y, cancel.icon)
    love.graphics.setFont(font)
    love.graphics.setColor(utils.fromHex(colors.muted))
    love.graphics.print(text.cancel, left + cancel.icon + cancel.gap, y + math.floor((cancel.icon - font:getHeight()) / 2))
end

function PadCapture:_drawSlot(x, y)
    local size, icon, corner = config.slot, config.icon, config.corner
    local grow = self.first and 0 or math.floor(math.sin(love.timer.getTime() * config.pulse.speed) * config.pulse.size + 0.5)
    local inset = (size - icon) / 2

    Panel.corners(x - grow, y - grow, size + grow * 2, size + grow * 2, corner.length, corner.width, colors.white)
    if self.first then self.hints:icon(self.folder(), self.first, x + inset, y + inset, icon, true) end
end

function PadCapture:_draw(width, height, title, hint)
    local size, gap, bar = config.slot, layout.gap, config.bar
    local top = math.floor((height - title:getHeight() - gap * 3 - size - hint:getHeight() - bar.height) / 2)
    local slot = top + title:getHeight() + gap
    local status = slot + size + gap
    local label = not self.first and text.idle or self:progress() < 1 and text.tap or text.hold

    self:_write(self.row.title, title, top, colors.white)
    self:_drawSlot(math.floor((width - size) / 2), slot)
    self:_write(label, hint, status, self.first and colors.white or colors.muted)
    Panel.fill(math.floor((width - bar.width) / 2), status + hint:getHeight() + gap, bar.width * self.time / config.time,
        bar.height, colors.accent, 1)

    self:_drawCancel(hint, width / 2, height - layout.margin - config.cancel.icon)
end

function PadCapture:open(row)
    BaseCapture.open(self, row)
    self.time, self.first = config.time, nil
end

function PadCapture:progress()
    return self.first and math.min(1, (love.timer.getTime() - self.since) / config.hold) or 0
end

function PadCapture:press(button)
    if not self.first then
        self.first, self.since = button, love.timer.getTime()
    elseif button ~= self.first then
        local combo = { self.first, button }
        table.sort(combo)
        return table.concat(combo, "+")
    end
end

function PadCapture:release(button)
    if button == self.first then return button, self:progress() == 1 end
end

function PadCapture:expired(dt)
    if not self.first then self.time = self.time - dt end
    return self.time <= 0
end

return PadCapture
