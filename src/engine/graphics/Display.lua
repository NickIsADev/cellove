local constants = require("src/constants")

local config = constants.display
local graphics, mouse = love.graphics, love.mouse
local real = {
    dimensions = graphics.getDimensions,
    position = mouse.getPosition,
    scissor = graphics.setScissor,
    print = graphics.print,
    printf = graphics.printf
}

local Display = { scale = 1, user = 1 }

function Display.new(data)
    data.settings:listen("uiScale", function(percent)
        Display.user = percent / 100
        Display.refresh()
    end)
end

function Display.refresh()
    local w, h = real.dimensions()
    local fit = math.min(w / config.base.width, h / config.base.height)

    Display.scale = Display.user * math.max(1, math.floor(fit + config.slack))
end

function Display.size()
    return real.dimensions()
end

function Display.dpi()
    return graphics.getDPIScale() * Display.scale
end

function Display.point(x, y, ...)
    return x / Display.scale, y / Display.scale, ...
end

function graphics.getDimensions()
    local w, h = real.dimensions()
    return math.ceil(w / Display.scale / 2) * 2, math.ceil(h / Display.scale / 2) * 2
end

function graphics.getWidth()
    return (graphics.getDimensions())
end

function graphics.getHeight()
    return select(2, graphics.getDimensions())
end

local function snap(x, y)
    local sx, sy = graphics.transformPoint(x, y)
    return graphics.inverseTransformPoint(math.floor(sx + 0.5), math.floor(sy + 0.5))
end

for _, name in ipairs({ "print", "printf" }) do
    graphics[name] = function(text, x, y, ...)
        if type(x) ~= "number" then return real[name](text, x, y, ...) end

        x, y = snap(x, y or 0)
        return real[name](text, x, y, ...)
    end
end

function graphics.setScissor(x, y, w, h)
    if not x then return real.scissor() end
    local scale = Display.scale
    return real.scissor(x * scale, y * scale, w * scale, h * scale)
end

function mouse.getPosition()
    return Display.point(real.position())
end

function mouse.getX()
    return (mouse.getPosition())
end

function mouse.getY()
    return select(2, mouse.getPosition())
end

return Display
