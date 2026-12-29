local Panel = require("src/ui/Panel")
local utils = require("src/utils")

local Keyboard = {}
Keyboard.__index = Keyboard

function Keyboard.new(rows, key)
    local self = setmetatable({}, Keyboard)
    self.caps, self.width, self.size = {}, 0, key.size
    local unit = key.size + key.gap

    for row, list in ipairs(rows) do
        local x = 0
        for _, item in ipairs(list) do
            local cap = { x = x, y = (row - 1) * unit }

            if type(item) == "table" then
                cap.label, cap.key, cap.span = item[1], item[2], item[3]
            else
                cap.label, cap.key, cap.span = item:upper(), item, 1
            end
            cap.width = cap.span * unit - key.gap
            self.caps[#self.caps + 1] = cap
            x = x + cap.width + key.gap
        end
        self.width = math.max(self.width, x - key.gap)
    end
    self.height = #rows * unit - key.gap
    return self
end

function Keyboard:at(x, y)
    for _, cap in ipairs(self.caps) do
        if utils.inside(x, y, cap.x, cap.y, cap.width, self.size) then return cap end
    end
end

function Keyboard:draw(x, y, style)
    local font = love.graphics.getFont()

    for _, cap in ipairs(self.caps) do
        local fill, border, tint, label = style(cap)
        local capX, capY = x + cap.x, y + cap.y

        label = label or cap.label
        Panel.draw(capX, capY, cap.width, self.size, { fill = fill, border = border })
        love.graphics.setColor(utils.fromHex(tint))
        love.graphics.print(label, capX + (cap.width - font:getWidth(label)) / 2, capY + (self.size - font:getHeight()) / 2)
    end
end

return Keyboard
