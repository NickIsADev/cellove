local Panel = require("src/ui/Panel")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.ui.keyboard
local colors = constants.ui.colors

local Keyboard = {}
Keyboard.__index = Keyboard

function Keyboard.new(renderer)
    local self = setmetatable({}, Keyboard)
    self.renderer = renderer
    local key, rows = config.key, config.rows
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

function Keyboard:bounds()
    return self.width + config.pad * 2, self.height + config.pad * 2
end

function Keyboard:draw(x, y, style, options)
    local font = self.renderer:font(config.font)
    local header = options and options.header or 0
    local width, height = self:bounds()

    Panel.draw(x - config.pad, y - config.pad - header, width, height + header, { alpha = 1 })
    love.graphics.setFont(font)

    for _, cap in ipairs(self.caps) do
        local look = style(cap)
        local label = look.label or cap.label
        local capX, capY = x + cap.x, y + cap.y

        Panel.draw(capX, capY, cap.width, self.size, { fill = look.lit and colors.accent, border = look.border })
        love.graphics.setColor(utils.fromHex((look.lit and colors.dark) or look.tint or (look.muted and colors.muted) or colors.white))
        love.graphics.print(label, capX + (cap.width - font:getWidth(label)) / 2, capY + (self.size - font:getHeight()) / 2)
    end
end

return Keyboard
