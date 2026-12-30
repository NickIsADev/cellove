local Tooltip = require("src/ui/overlays/Tooltip")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.gamepad
local colors = constants.ui.colors

local function overlaps(x, y, size, area)
    return area and x < area.x + area.width and area.x < x + size and y < area.y + area.height and area.y < y + size
end

local ButtonHints = {}
ButtonHints.__index = ButtonHints

function ButtonHints.new(data)
    local self = setmetatable({}, ButtonHints)
    self.renderer = data.renderer
    self.binds = data.binds
    self.progress = data.progress
    self.usable = data.usable
    return self
end

function ButtonHints:_ring(button, x, y, radius)
    local ring = config.ring
    local progress = self.progress and self.progress(button) or 0

    love.graphics.setLineStyle("rough")
    love.graphics.setLineWidth(ring.width)
    love.graphics.setColor(utils.fromHex(colors.white, ring.alpha.idle))
    love.graphics.circle("line", x, y, radius)
    if progress > 0 then
        love.graphics.setColor(utils.fromHex(colors.white, ring.alpha.fill))
        love.graphics.arc("line", "open", x, y, radius, -math.pi / 2, math.pi * 2 * progress - math.pi / 2)
    end
    love.graphics.setLineWidth(1)
    love.graphics.setLineStyle("smooth")
end

function ButtonHints:width(button, size)
    return button:find("+", 1, true) and size * 2 + config.hints.gap or size
end

function ButtonHints:icon(folder, button, x, y, size, hold)
    local first, second = button:match("^(%w+)%+(%w+)$")
    if first then
        self:icon(folder, first, x, y, size)
        return self:icon(folder, second, x + size + config.hints.gap, y, size)
    end

    local texture = self.renderer.textures.ui[folder .. button]

    love.graphics.setColor(utils.fromHex(colors.white))
    love.graphics.draw(texture, x, y, 0, size / texture:getWidth(), size / texture:getHeight())
    if hold then self:_ring(button, x + size / 2, y + size / 2, size / 2 + config.ring.pad) end
end

function ButtonHints:badges(folder, context, targets)
    local badge, shown = config.badge, {}

    for _, target in ipairs(targets) do
        local id = target.bind
        if id and self.binds:has(context, id) and self.usable(id) then
            local x = target.left and target.x - badge.offset or target.x + target.width - badge.size + badge.offset
            local y = math.min(target.y + target.height - badge.size + badge.offset, love.graphics.getHeight() - badge.size - config.ring.pad - config.ring.width)

            shown[id] = true
            if not overlaps(x, y, badge.size, Tooltip.area) then
                self:icon(folder, self.binds:get(id), x, y, badge.size, self.binds:held(id))
            end
        end
    end
    Tooltip.area = nil
    return shown
end

function ButtonHints:strip(folder, context, shown, bottom)
    local style = config.hints
    local font, previousFont = self.renderer:font(style.font), love.graphics.getFont()
    local groups, width = {}, -style.spacing

    for _, spec in ipairs(self.binds:context(context)) do
        if spec.hint and not shown[spec.id] and self.usable(spec.id) then
            local group = groups[#groups]
            if not group or group.hint ~= spec.hint then
                group = { hint = spec.hint, specs = {} }
                groups[#groups + 1] = group
                width = width + style.spacing + font:getWidth(spec.hint)
            end
            group.specs[#group.specs + 1] = spec
            width = width + style.icon + style.gap
        end
    end

    local x = math.floor((love.graphics.getWidth() - width) / 2)
    local y = love.graphics.getHeight() - bottom - style.margin - style.icon

    love.graphics.setFont(font)
    for _, group in ipairs(groups) do
        for _, spec in ipairs(group.specs) do
            self:icon(folder, self.binds:get(spec.id), x, y, style.icon, self.binds:held(spec.id))
            x = x + style.icon + style.gap
        end

        utils.drawShadowed(function(dx, dy)
            love.graphics.print(group.hint, x + dx, y + dy + math.floor((style.icon - font:getHeight()) / 2))
        end, 1, style.alpha)
        x = x + font:getWidth(group.hint) + style.spacing
    end

    love.graphics.setFont(previousFont)
    love.graphics.setColor(utils.fromHex(colors.white))
end

return ButtonHints
