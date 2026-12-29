require("src/engine/graphics/Display")

local position, isDown = love.mouse.getPosition, love.keyboard.isDown

local VirtualInput = { keys = {} }

function love.mouse.getPosition()
    local cursor = VirtualInput.cursor
    if cursor then return cursor.x, cursor.y end
    return position()
end

function love.keyboard.isDown(...)
    for index = 1, select("#", ...) do
        if VirtualInput.keys[select(index, ...)] then return true end
    end
    return isDown(...)
end

return VirtualInput
