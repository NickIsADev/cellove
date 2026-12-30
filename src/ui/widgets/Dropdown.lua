local ScrollList = require("src/ui/widgets/ScrollList")
local Audio = require("src/engine/audio/Audio")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.ui.dropdown
local colors = constants.ui.colors

local Dropdown = {}
Dropdown.__index = Dropdown

function Dropdown.new(data)
    local self = setmetatable({}, Dropdown)
    self.renderer = data.renderer
    self.onPick = data.onPick
    self.items = data.items
    self.shown = false
    self.x, self.y, self.width = 0, 0, config.width
    self.list = ScrollList.new({
        renderer = data.renderer,
        rowHeight = config.height,
        pad = config.pad,
        alpha = 1,
        drawRow = function(...) self:_drawRow(...) end
    })
    self.list:setItems(self.items)
    return self
end

function Dropdown.owner(widgets)
    for _, widget in ipairs(widgets) do
        if widget.menu and widget.menu.shown then return widget end
    end
end

function Dropdown:_drawCheck(checked, x, y)
    local check = config.check
    local texture = self.renderer.textures.ui[checked and check.on or check.off]

    love.graphics.setColor(utils.fromHex(checked and colors.accent or colors.white))
    love.graphics.draw(texture, x, y, 0, check.size / texture:getWidth(), check.size / texture:getHeight())
end

function Dropdown:_drawRow(item, x, y, width, height, _, selected)
    local font = self.renderer:font(config.font)

    local left = x + config.inset
    local alpha = selected and 1 or 0.7

    if item.icon then
        local texture = self.renderer.textures.cells[item.icon]
        love.graphics.setColor(utils.fromHex(colors.white, alpha))
        love.graphics.draw(texture, left, y + (height - config.icon) / 2, 0, config.icon / texture:getWidth(), config.icon / texture:getHeight())
        left = left + config.icon + config.gap
    end

    love.graphics.setFont(font)
    love.graphics.setColor(utils.fromHex(colors.white, alpha))
    love.graphics.print(item.title, left, y + (height - font:getHeight()) / 2)

    if item.divider then
        love.graphics.setColor(utils.fromHex(colors.white, config.divider))
        love.graphics.rectangle("fill", x + config.inset, y, width - config.inset * 2, 1)
    end
    if item.checked ~= nil then
        return self:_drawCheck(item.checked, x + width - config.inset - config.check.size, y + (height - config.check.size) / 2)
    end
    if not item.detail then return end

    love.graphics.setColor(utils.fromHex(colors.muted, alpha))
    love.graphics.print(item.detail, x + width - config.inset - font:getWidth(item.detail), y + (height - font:getHeight()) / 2)
end

function Dropdown:height()
    return #self.items * config.height + config.pad * 2
end

function Dropdown:select(id)
    for index, item in ipairs(self.items) do
        if item.id == id then self.list:select(index) end
    end
end

function Dropdown:place(x, y, width)
    self.x, self.y, self.width = x, y, width or config.width
    self.list:place(self.x, self.y, self.width, self:height())
end

function Dropdown:show()
    self.shown = true
end

function Dropdown:hide()
    self.shown = false
end

function Dropdown:contains(x, y)
    return self.shown and utils.inside(x, y, self.list.x, self.list.y, self.list.width, self.list.height)
end

function Dropdown:targets(add)
    self.list:targets(add)
end

function Dropdown:update(dt)
    self.list:update(dt, self.shown)
end

function Dropdown:mousepressed(x, y)
    if not self.shown then return false end

    local index = self.list:rowAt(x, y)
    self.shown = false
    if index then
        Audio.play("click")
        self.list:select(index)
        self.onPick(self.items[index])
    end
    return true
end

function Dropdown:draw()
    if self.shown then self.list:draw() end
end

return Dropdown
