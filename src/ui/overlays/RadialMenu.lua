local IconButton = require("src/ui/widgets/IconButton")
local Panel = require("src/ui/Panel")
local Glow = require("src/ui/decor/Glow")
local Audio = require("src/engine/audio/Audio")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.gamepad.wheel
local colors = constants.ui.colors
local shadow = constants.ui.shadow

local RadialMenu = {}
RadialMenu.__index = RadialMenu

function RadialMenu.new(renderer)
    local self = setmetatable({}, RadialMenu)
    self.renderer = renderer
    self.active = false
    self.slots = {}
    for index = 1, config.page do
        self.slots[index] = IconButton.new({
            renderer = renderer,
            size = config.slot,
            growth = config.growth,
            alpha = { idle = config.idle, hover = 1 },
            glow = true
        })
    end
    return self
end

function RadialMenu:_pages()
    return math.ceil(#self.items / config.page)
end

function RadialMenu:_count()
    return math.min(config.page, #self.items - (self.current - 1) * config.page)
end

function RadialMenu:_item(index)
    return self.items[(self.current - 1) * config.page + index]
end

function RadialMenu:_turn(current)
    self.current, self.index, self.selected = current, nil, nil

    for index, slot in ipairs(self.slots) do
        local item = self:_item(index)

        slot.hover = 0
        if item then
            slot.folder, slot.texture, slot.rotation = item.folder, item.texture, item.rotation or 0
            if item.selected then self.selected = item end
        end
    end
end

function RadialMenu:_drawPager(folder, cx, top)
    local pager, textures = config.pager, self.renderer.textures
    local icon, arrow = textures.ui[folder .. pager.button], textures.markers[pager.arrow]
    local scale = pager.size / arrow:getWidth()
    local reach = pager.icon / 2 + pager.gap + pager.size / 2

    love.graphics.setColor(utils.fromHex(colors.white))
    love.graphics.draw(icon, cx - pager.icon / 2, top, 0, pager.icon / icon:getWidth(), pager.icon / icon:getHeight())
    for side, rotation in pairs({ [-1] = math.pi, [1] = 0 }) do
        love.graphics.draw(arrow, cx + side * reach, top + pager.icon / 2, rotation, scale, scale,
            arrow:getWidth() / 2, arrow:getHeight() / 2)
    end

    love.graphics.setColor(utils.fromHex(colors.muted))
    love.graphics.printf(string.format(pager.text, self.current, self:_pages()), cx - config.radius, top + pager.icon + pager.gap,
        config.radius * 2, "center")
end

function RadialMenu:open(items, title)
    if #items == 0 then return end

    local current = 1
    for index, item in ipairs(items) do
        if item.selected then current = math.ceil(index / config.page) end
    end

    self.active, self.items, self.title = true, items, title
    self:_turn(current)
end

function RadialMenu:close()
    if not self.active then return end

    self.active = false
    return self.index and self:_item(self.index)
end

function RadialMenu:aim(x, y)
    local turn = (math.atan2(x, -y) / (math.pi * 2)) % 1
    local index = math.floor(turn * self:_count() + 0.5) % self:_count() + 1
    if index == self.index then return false end

    self.index = index
    return true
end

function RadialMenu:page(step)
    if step == 0 or self:_pages() == 1 then return end

    self:_turn((self.current - 1 + step) % self:_pages() + 1)
    Audio.play("click")
end

function RadialMenu:update(dt)
    local ease = math.min(1, constants.ui.hover.speed * dt)

    for index, slot in ipairs(self.slots) do
        slot.hover = utils.lerp(slot.hover, index == self.index and 1 or 0, ease)
    end
end

function RadialMenu:draw(folder)
    if not self.active then return end

    local w, h = love.graphics.getDimensions()
    local cx, cy = w / 2, h / 2
    local font, previousFont = self.renderer:font(config.font), love.graphics.getFont()
    local count, corner = self:_count(), config.corner

    Glow.draw(cx, cy, config.glow, shadow.alpha)

    for index = 1, count do
        local slot = self.slots[index]
        local angle = (index - 1) / count * math.pi * 2 - math.pi / 2
        local x = cx + math.cos(angle) * config.radius - config.slot / 2
        local y = cy + math.sin(angle) * config.radius - config.slot / 2

        slot:place(x, y)
        slot:draw()
        if self:_item(index).selected then
            Panel.corners(slot.x - corner.pad, slot.y - corner.pad, config.slot + corner.pad * 2, config.slot + corner.pad * 2,
                corner.length, corner.width, colors.white)
        end
    end

    love.graphics.setFont(font)
    local item = self.index and self:_item(self.index) or self.selected
    local title = item and item.title or self.title
    utils.drawShadowed(function(ox, oy)
        love.graphics.printf(title, cx - config.radius + ox, cy - font:getHeight() / 2 + oy, config.radius * 2, "center")
    end, shadow.offset / 2, shadow.alpha)

    if self:_pages() > 1 then self:_drawPager(folder, cx, cy + font:getHeight()) end

    love.graphics.setFont(previousFont)
    love.graphics.setColor(utils.fromHex(colors.white))
end

return RadialMenu
