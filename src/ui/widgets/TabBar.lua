local Panel = require("src/ui/Panel")
local Audio = require("src/engine/audio/Audio")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.rows.tab
local colors = constants.ui.colors

local TabBar = {}
TabBar.__index = TabBar

function TabBar.new(data)
    local self = setmetatable({}, TabBar)
    self.renderer = data.renderer
    self.tabs = data.tabs
    self.onPick = data.onPick
    self.selected = 1
    self.boxes = {}
    self.hover = {}
    return self
end

function TabBar:_width(index, compact)
    local width = config.icon.size + config.pad * 2
    if compact and index ~= self.selected then return width end

    return width + config.icon.gap + self.renderer:font(config.font):getWidth(self.tabs[index].title)
end

function TabBar:_at(x, y)
    for index, box in ipairs(self.boxes) do
        if utils.inside(x, y, box.x, box.y, box.width, box.height) then return index end
    end
end

function TabBar:natural(compact)
    local total = config.gap * (#self.tabs - 1)
    for index = 1, #self.tabs do
        total = total + self:_width(index, compact)
    end
    return total
end

function TabBar:place(x, y, width)
    local compact = self:natural() > width
    local total = self:natural(compact)
    local scale = math.min(1, width / total)
    local left = x + (width - total * scale) / 2

    for index = 1, #self.tabs do
        local tabWidth = self:_width(index, compact) * scale
        self.boxes[index] = {
            x = math.floor(left),
            y = math.floor(y),
            width = math.floor(tabWidth),
            height = config.height,
            titled = not compact or index == self.selected
        }
        left = left + tabWidth + config.gap * scale
    end
end

function TabBar:select(id, from)
    self.hover = {}
    if from then self.hover[from] = 1 end

    for index, tab in ipairs(self.tabs) do
        if (tab.page or tab.scene) == id then self.selected = index end
    end
end

function TabBar:pick(index)
    Audio.play("click")
    self.onPick(self.tabs[index])
end

function TabBar:update(dt, active)
    local hovered = active and self:_at(love.mouse.getPosition())
    local ease = math.min(1, constants.ui.hover.speed * dt)

    for index = 1, #self.tabs do
        self.hover[index] = utils.lerp(self.hover[index] or 0, index == hovered and 1 or 0, ease)
    end
end

function TabBar:targets(add)
    for index, box in ipairs(self.boxes) do
        add({
            x = box.x,
            y = box.y,
            width = box.width,
            height = box.height,
            left = index == 1,
            bind = index == 1 and "tabPrev" or index == #self.boxes and "tabNext" or nil
        })
    end
end

function TabBar:mousepressed(x, y)
    local index = self:_at(x, y)
    if not index then return false end

    if index ~= self.selected then self:pick(index) end
    return true
end

function TabBar:draw()
    local font = self.renderer:font(config.font)

    love.graphics.setFont(font)
    for index, box in ipairs(self.boxes) do
        local selected = index == self.selected
        local hover = self.hover[index] or 0

        if selected then
            Panel.fill(box.x, box.y, box.width, box.height, colors.white, 1)
        else
            Panel.hover(box.x, box.y, box.width, box.height, hover)
        end

        local tab, icon = self.tabs[index], config.icon
        local texture = self.renderer.textures.ui[tab.icon]
        local scale = icon.size / texture:getWidth()
        local left = box.x + math.floor(box.titled and config.pad or (box.width - icon.size) / 2)

        love.graphics.setColor(utils.fromHex(selected and colors.dark or colors.white, selected and 1 or 0.6 + 0.4 * hover))
        love.graphics.draw(texture, left, box.y + math.floor((box.height - icon.size) / 2), 0, scale, scale)
        if box.titled then
            utils.printFitted(tab.title, left + icon.size + icon.gap, box.y + (box.height - font:getHeight()) / 2 + config.drop,
                box.width - config.pad * 2 - icon.size - icon.gap)
        end
    end
end

return TabBar
