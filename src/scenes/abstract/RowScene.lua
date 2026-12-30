local ScrollingBackground = require("src/ui/decor/ScrollingBackground")
local BackButton = require("src/ui/widgets/BackButton")
local IconButton = require("src/ui/widgets/IconButton")
local ScrollView = require("src/ui/widgets/ScrollView")
local TabBar = require("src/ui/widgets/TabBar")
local Panel = require("src/ui/Panel")
local Prompt = require("src/ui/overlays/Prompt")
local Tooltip = require("src/ui/overlays/Tooltip")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.rows
local detail = config.detail
local colors = constants.ui.colors
local background

local RowScene = {}
RowScene.__index = RowScene

function RowScene:setup(data, spec)
    self.manager = data.manager
    self.renderer = data.renderer
    self.spec = spec
    background = background or ScrollingBackground.new(data.renderer)
    self.back = BackButton.new(data.renderer)
    self.tabs = TabBar.new({
        renderer = data.renderer,
        tabs = config.tabs,
        onPick = function(tab)
            self.manager:swap(tab.scene, {
                page = tab.page,
                back = self.exit,
                from = self.tabs.selected
            })
        end
    })
    self.tooltip = Tooltip.new(data.renderer)
    self.prompt = Prompt.new(data.renderer)
    self.reset = IconButton.new({
        renderer = data.renderer,
        folder = "cells",
        texture = config.reset.texture,
        size = config.reset.size,
        title = spec.reset.title,
        description = spec.reset.description
    })
    self.list = ScrollView.new({
        renderer = data.renderer,
        gap = config.row.gap,
        drawRow = function(...) self:_drawRow(...) end
    })
    self.rows = {}
    self.hover = {}
end

function RowScene:_layout()
    local w, h = love.graphics.getDimensions()
    local bar, margin = config.bar, config.row.margin
    local top = bar.height
    local room = w - margin * 2
    local side = room >= detail.min + detail.gap + detail.width and detail.width + detail.gap or 0
    local width = math.min(config.row.width, room - side)
    local left = (w - width - side) / 2

    if self.tabs:natural() <= w - bar.side * 2 then
        self.tabs:place(bar.side, (top - config.tab.height) / 2, w - bar.side * 2)
    else
        self.tabs:place(margin, top, room)
        top = top + config.tab.height + margin
    end

    self.list:place(left, top, width, h - config.row.bottom - top)
    self.detail = side > 0 and {
        x = left + width + detail.gap,
        y = top,
        width = detail.width,
        height = math.min(h - config.row.bottom, self.list.y + self.list.height) - top
    }
    self.reset:place(w - config.reset.margin - config.reset.size, config.reset.margin)
end

function RowScene:_shiftTab(step)
    local tabs = self.tabs
    local index = utils.clamp(tabs.selected + step, 1, #tabs.tabs)
    if index ~= tabs.selected then tabs:pick(index) end
end

function RowScene:_setRows(rows)
    self.rows = rows
    self.list:setItems(rows)
    for index = 1, #rows do
        self.hover[index] = 0
    end
end

function RowScene:_requestReset()
    local dialog = self.spec.reset.prompt

    self.prompt:open({
        title = dialog.title,
        message = dialog.message,
        confirm = dialog.confirm,
        onConfirm = function() self:_restore() end
    })
end

function RowScene:_drawPanel(index, x, y, width, height)
    Panel.draw(x, y, width, height, { highlight = self.hover[index] })
end

function RowScene:_drawFrame(index, row, x, y, width, height)
    local font = self.renderer:font(config.font.text)

    self:_drawPanel(index, x, y, width, height)

    love.graphics.setFont(font)
    love.graphics.setColor(utils.fromHex(colors.white, 0.8 + 0.2 * self.hover[index]))
    love.graphics.print(row.title, x + config.row.pad, y + (height - font:getHeight()) / 2)
    return font
end

function RowScene:_drawHeading(_, row, x, y, _, height)
    local font = self.renderer:font(config.font.text)

    love.graphics.setFont(font)
    love.graphics.setColor(utils.fromHex(colors.muted))
    love.graphics.print(row.title, x, y + (height - font:getHeight()) / 2)
end

function RowScene:_drawRow(index, row, ...)
    self.drawers[row.kind](self, index, row, ...)
end

function RowScene:_describe(row)
    return row.title, row.description
end

function RowScene:_detailRow()
    if self.described then return self.described end

    for index, row in ipairs(self.rows) do
        if not row.inert then return index end
    end
end

function RowScene:_drawChoices() end

function RowScene:_drawDetail()
    local box, index = self.detail, self:_detailRow()
    if not (box and index) then return end

    local title, description = self:_describe(self.rows[index], index, love.mouse.getPosition())
    local x, width = box.x + detail.pad, box.width - detail.pad * 2
    local titleFont = self.renderer:font(detail.font.title)
    local textFont = self.renderer:font(detail.font.text)
    local _, lines = titleFont:getWrap(title, width)
    local textY = box.y + detail.pad * 2 + #lines * titleFont:getHeight()
    local _, wrapped = textFont:getWrap(description or "", width)

    Panel.draw(box.x, box.y, box.width, box.height)
    love.graphics.setFont(titleFont)
    love.graphics.setColor(utils.fromHex(colors.white))
    love.graphics.printf(title, x, box.y + detail.pad, width)

    love.graphics.setFont(textFont)
    love.graphics.setColor(utils.fromHex(colors.white, 0.7))
    love.graphics.printf(description or "", x, textY, width)
    self:_drawChoices(self.rows[index], x, textY + #wrapped * textFont:getHeight() + detail.pad, width)
end

function RowScene:_drawTooltip()
    local mx, my = love.mouse.getPosition()
    local index = self.list:rowAt(mx, my)
    if not index then return end

    local title, description = self:_describe(self.rows[index], index, mx, my)
    if description then self.tooltip:draw(title, description) end
end

function RowScene:enter(_, data)
    self.exit = data and data.back or { scene = "menu" }
    self.described = nil
    self.tabs:select(self.tab, data and data.from)
    self.list:resetScroll()
    self:_layout()
end

function RowScene:update(dt)
    self:_layout()
    background:update(dt)

    local mx, my = love.mouse.getPosition()
    local hoveredRow = self.drag or not self.prompt.active and self.list:rowAt(mx, my)
    local ease = math.min(1, constants.ui.hover.speed * dt)

    for index = 1, #self.rows do
        local target = index == hoveredRow and 1 or 0
        self.hover[index] = utils.lerp(self.hover[index], target, ease)
    end

    if hoveredRow and not self.rows[hoveredRow].inert then self.described = hoveredRow end

    self.back:update(dt)
    self.tabs:update(dt, not self.prompt.active)
    self.reset:update(dt)
    self.prompt:update(dt)
end

function RowScene:targets(add)
    if self.prompt.active then return self.prompt:targets(add) end

    self.back:targets(add)
    self.reset:targets(add)
    self.tabs:targets(add)
    self.list:targets(add, function(x, y, _, height) return x, y + height / 2, config.row.pad * 2, height / 2 end)
end

function RowScene:mousepressed(x, y, button)
    if self.prompt:mousepressed(x, y, button) then return end
    if button ~= 1 then return end

    if self.back:hit(x, y) then return self.manager:switch(self.exit.scene, self.exit.data) end

    if self.reset:hit(x, y) then return self:_requestReset() end

    if self.tabs:mousepressed(x, y) or self.list:mousepressed(x, y, button) then return end

    local index = self.list:rowAt(x, y)
    if index then self:_press(index, self.rows[index], x, y) end
end

function RowScene:mousemoved(x, y)
    self.list:mousemoved(x, y)
end

function RowScene:wheelmoved(_, y)
    if not self.prompt.active then self.list:wheelmoved(y) end
end

function RowScene:mousereleased(_, _, button)
    if button == 1 then self.list:mousereleased() end
end

function RowScene:keypressed(key)
    if self.prompt:keypressed(key) then return end

    if key == "escape" then return self.manager:switch(self.exit.scene, self.exit.data) end

    if config.steps[key] then self:_shiftTab(config.steps[key]) end
end

function RowScene:draw()
    local previousFont = love.graphics.getFont()

    background:draw()
    self.list:draw()
    self:_drawDetail()
    self.back:draw()
    self.tabs:draw()
    self.reset:draw()
    self.prompt:draw()

    if not self.prompt.active then
        if not self.detail then self:_drawTooltip() end
        self.reset:drawTooltip(self.tooltip)
    end

    love.graphics.setFont(previousFont)
    love.graphics.setColor(utils.fromHex(colors.white))
end

return RowScene
