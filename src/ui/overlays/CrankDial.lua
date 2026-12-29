local Glow = require("src/ui/decor/Glow")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.gamepad.crank
local colors = constants.ui.colors
local shadow = constants.ui.shadow

local turn = math.pi * 2
local arrows = { [-1] = math.pi, [1] = 0 }

local function dot(x, y, size, color, alpha)
    love.graphics.setColor(utils.fromHex(color, alpha))
    love.graphics.rectangle("fill", math.floor(x - size / 2), math.floor(y - size / 2), size, size)
end

local CrankDial = {}
CrankDial.__index = CrankDial

function CrankDial.new(renderer)
    local self = setmetatable({}, CrankDial)
    self.renderer = renderer
    self.active = false
    return self
end

function CrankDial:open()
    self.active, self.angle, self.turned, self.direction = true, nil, 0, nil
end

function CrankDial:close()
    self.active = false
end

function CrankDial:spin(x, y, force)
    if force < config.reach then
        self.angle = nil
        return 0
    end

    local angle, last = math.atan2(y, x), self.angle
    self.angle = angle
    if not last then return 0 end

    self.turned = self.turned + (angle - last + math.pi) % turn - math.pi

    local steps = 0
    while math.abs(self.turned) >= config.step do
        local direction = self.turned > 0 and 1 or -1

        self.turned = self.turned - direction * config.step
        self.direction, steps = direction, steps + direction
    end
    return steps
end

function CrankDial:draw(tick, bottom)
    if not self.active then return end

    local x = math.floor(love.graphics.getWidth() / 2)
    local y = math.floor(love.graphics.getHeight() - bottom - config.margin - config.glow)
    local large, small = self.renderer:font(config.font.tick), self.renderer:font(config.font.label)
    local previousFont = love.graphics.getFont()
    local radius = config.radius

    Glow.draw(x, y, config.glow, shadow.alpha)

    local count, mark = turn / config.step, config.mark
    local aimed = self.angle and math.floor(self.angle / config.step + 0.5) % count
    for index = 0, count - 1 do
        local angle = index * config.step
        dot(x + math.cos(angle) * radius, y + math.sin(angle) * radius,
            index == aimed and mark.active or mark.size, colors.white, index == aimed and 1 or 0.4)
    end

    local icon = self.renderer.textures.cells.nudger
    local scale = config.icon / icon:getWidth()
    for direction, rotation in pairs(arrows) do
        love.graphics.setColor(utils.fromHex(colors.white, self.direction == direction and 1 or 0.3))
        love.graphics.draw(icon, x + direction * (radius + config.icon), y, rotation, scale, scale,
            icon:getWidth() / 2, icon:getHeight() / 2)
    end

    love.graphics.setColor(utils.fromHex(colors.white))
    love.graphics.setFont(large)
    love.graphics.printf(tostring(tick), x - radius, y - large:getHeight() * 0.75, radius * 2, "center")
    love.graphics.setColor(utils.fromHex(colors.muted))
    love.graphics.setFont(small)
    love.graphics.printf(config.label, x - radius, y + small:getHeight() / 2, radius * 2, "center")

    love.graphics.setFont(previousFont)
    love.graphics.setColor(utils.fromHex(colors.white))
end

return CrankDial
