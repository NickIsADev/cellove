local Panel = require("src/ui/Panel")
local Audio = require("src/engine/audio/Audio")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.ui.chip
local colors = constants.ui.colors

local ChipBar = {}
ChipBar.__index = ChipBar

function ChipBar.new(data)
    local self = setmetatable({}, ChipBar)
    self.renderer = data.renderer
    self.items = data.items
    self.onPick = data.onPick
    self.x, self.y = 0, 0
    self.boxes = {}
    self.hover = {}
    self.lit = {}
    return self
end

function ChipBar:_at(x, y)
    for index, box in ipairs(self.boxes) do
        if utils.inside(x, y, box.x, box.y, box.width, config.height) then return index end
    end
end

function ChipBar:place(x, y, width)
    local font = self.renderer:font(config.font)
    local total = config.gap * (#self.items - 1)

    for index, item in ipairs(self.items) do
        local box = {
            text = item.symbol .. " " .. item.title,
            y = y
        }
        box.width = font:getWidth(box.text) + config.pad * 2
        total = total + box.width
        self.boxes[index] = box
    end

    local scale = math.min(1, width / total)
    local left = x
    for _, box in ipairs(self.boxes) do
        box.x, box.width = math.floor(left), math.floor(box.width * scale)
        left = left + box.width + config.gap * scale
    end
end

function ChipBar:light(symbols)
    self.lit = utils.set(symbols)
end

function ChipBar:update(dt, active)
    local hovered = active and self:_at(love.mouse.getPosition())
    local ease = math.min(1, constants.ui.hover.speed * dt)

    for index = 1, #self.items do
        self.hover[index] = utils.lerp(self.hover[index] or 0, index == hovered and 1 or 0, ease)
    end
end

function ChipBar:targets(add)
    for _, box in ipairs(self.boxes) do
        add({
            x = box.x,
            y = box.y,
            width = box.width,
            height = config.height
        })
    end
end

function ChipBar:mousepressed(x, y)
    local index = self:_at(x, y)
    if not index then return false end

    Audio.play("click")
    self.onPick(self.items[index])
    return true
end

function ChipBar:draw()
    local font = self.renderer:font(config.font)

    love.graphics.setFont(font)
    for index, box in ipairs(self.boxes) do
        local lit = self.lit[self.items[index].symbol]
        local hover = self.hover[index] or 0

        if lit then
            Panel.fill(box.x, box.y, box.width, config.height, colors.white, 1)
        else
            Panel.outline(box.x, box.y, box.width, config.height, colors.outline, 1)
            Panel.hover(box.x, box.y, box.width, config.height, hover)
        end

        love.graphics.setColor(utils.fromHex(lit and colors.dark or colors.white, lit and 1 or 0.6 + 0.4 * hover))
        utils.printFitted(box.text, box.x + config.pad, box.y + (config.height - font:getHeight()) / 2,
            box.width - config.pad * 2)
    end
end

function ChipBar:drawTooltip(tooltip)
    local index = self:_at(love.mouse.getPosition())
    if index then tooltip:draw(self.items[index].title, self.items[index].description) end
end

return ChipBar
