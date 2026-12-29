local Display = require("src/engine/graphics/Display")
local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.ui.capture
local colors = constants.ui.colors
local shadow = constants.ui.shadow

local BaseCapture = {}
BaseCapture.__index = BaseCapture

function BaseCapture:_prepare()
    local width, height = Display.size()
    if self.width == width and self.height == height then return end

    self.width, self.height, self.layers = width, height, {}
    self.shader = self.shader or love.graphics.newShader(config.shader)
    for index, divisor in ipairs({ 1, 2, 4, 4 }) do
        self.layers[index] = love.graphics.newCanvas(math.ceil(width / divisor), math.ceil(height / divisor))
        self.layers[index]:setFilter("linear", "linear")
    end
end

function BaseCapture:_copy(from, to, scale)
    love.graphics.setCanvas(to)
    love.graphics.draw(from, 0, 0, 0, scale, scale)
end

function BaseCapture:_backdrop(behind)
    self:_prepare()

    local previous = love.graphics.getCanvas()
    local full, half, small, pass = unpack(self.layers)

    love.graphics.setCanvas(full)
    love.graphics.clear(0, 0, 0, 1)
    behind()

    love.graphics.push()
    love.graphics.origin()
    love.graphics.setColor(utils.fromHex(colors.white))
    self:_copy(full, half, 0.5)
    self:_copy(half, small, 0.5)
    love.graphics.setShader(self.shader)
    self.shader:send("offset", { 1 / small:getWidth(), 0 })
    self:_copy(small, pass, 1)

    love.graphics.setShader()
    love.graphics.setCanvas(previous)
    love.graphics.draw(full)

    local shade, fade = config.shade, math.min(1, (love.timer.getTime() - self.opened) / config.fade)

    love.graphics.setShader(self.shader)
    self.shader:send("offset", { 0, 1 / pass:getHeight() })
    love.graphics.setColor(shade, shade, shade, fade)
    love.graphics.draw(pass, 0, 0, 0, self.width / pass:getWidth(), self.height / pass:getHeight())
    love.graphics.setShader()
    love.graphics.pop()
end

function BaseCapture:_write(value, font, y, color)
    local width = love.graphics.getWidth()

    love.graphics.setFont(font)
    utils.drawShadowed(function(dx, dy)
        love.graphics.printf(value, dx, math.floor(y) + dy, width, "center")
    end, shadow.offset / 2, shadow.alpha, color)
end

function BaseCapture:open(row)
    self.active, self.row, self.opened = true, row, love.timer.getTime()
end

function BaseCapture:close()
    self.active = false
end

function BaseCapture:draw(behind)
    if not self.active then return behind() end

    local previousFont = love.graphics.getFont()

    self:_backdrop(behind)

    local width, height = love.graphics.getDimensions()
    self:_draw(width, height, self.renderer:font(config.font.title), self.renderer:font(config.font.hint))

    love.graphics.setFont(previousFont)
    love.graphics.setColor(utils.fromHex(colors.white))
end

return BaseCapture
