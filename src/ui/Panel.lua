local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.ui.panel
local row = constants.ui.list.row
local colors = constants.ui.colors
local heading = config.heading
local skin

local function add(vertices, x, y, u, v)
    local size = skin:getTexture():getWidth()
    vertices[#vertices + 1] = { x, y, u / size, v / size }
end

local function quad(vertices, left, top, right, bottom, u, v, s, t)
    add(vertices, left, top, u, v)
    add(vertices, right, top, s, v)
    add(vertices, right, bottom, s, t)
    add(vertices, left, top, u, v)
    add(vertices, right, bottom, s, t)
    add(vertices, left, bottom, u, t)
end

local function wall(x, y, width, height, alpha)
    local size = skin:getTexture():getWidth()
    local fit = math.min(width, height) / size
    local scale = fit < 1 and fit or math.min(config.scale, math.floor(fit))
    local slice, flat, glint = config.slice, config.flat, config.glint
    x, y = math.floor(x), math.floor(y)

    local vertices = {}
    local edge = slice * scale
    local l, t, r, b = x + edge, y + edge, x + width - edge, y + height - edge
    local far, middle = size - slice, size / 2 + 0.5

    quad(vertices, x, y, l, t, 0, 0, slice, slice)
    quad(vertices, r, y, x + width, t, far, 0, size, slice)
    quad(vertices, x, b, l, y + height, 0, far, slice, size)
    quad(vertices, r, b, x + width, y + height, far, far, size, size)
    quad(vertices, l, y, r, t, flat.high, 0, flat.high + 1, slice)
    quad(vertices, l, b, r, y + height, flat.low, far, flat.low + 1, size)
    quad(vertices, x, t, l, b, 0, flat.high, slice, flat.high + 1)
    quad(vertices, r, t, x + width, b, far, flat.low, size, flat.low + 1)

    local top, bottom = glint.top * scale, glint.bottom * scale
    add(vertices, l, t, slice, slice)
    add(vertices, l + top, t, slice + glint.top, slice)
    add(vertices, l, t + top, slice, slice + glint.top)
    add(vertices, r, b, far, far)
    add(vertices, r - bottom, b, far - glint.bottom, far)
    add(vertices, r, b - bottom, far, far - glint.bottom)

    local rest = { { l + top, t }, { r, t }, { r, b - bottom }, { r - bottom, b }, { l, b }, { l, t + top } }
    for index = 2, #rest - 1 do
        for _, point in ipairs({ rest[1], rest[index], rest[index + 1] }) do
            add(vertices, point[1], point[2], middle, middle)
        end
    end

    quad(vertices, r - scale, t, r, t + scale, far - 1, slice, far, slice + 1)
    quad(vertices, l, b - scale, l + scale, b, slice, far - 1, slice + 1, far)

    skin:setVertices(vertices)
    love.graphics.setColor(utils.fromHex(colors.white, alpha))
    love.graphics.draw(skin)
end

local Panel = {}

function Panel.skin(texture)
    skin = love.graphics.newMesh(78, "triangles", "stream")
    skin:setTexture(texture)
end

function Panel.fill(x, y, width, height, color, alpha)
    love.graphics.setColor(utils.fromHex(color, alpha))
    love.graphics.rectangle("fill", x, y, width, height)
end

function Panel.outline(x, y, width, height, color, alpha)
    love.graphics.setLineWidth(config.width)
    love.graphics.setColor(utils.fromHex(color, alpha))
    love.graphics.rectangle("line", x, y, width, height)
    love.graphics.setLineWidth(1)
end

function Panel.dashed(x, y, width, height, color, alpha, phase)
    local dash = config.dash
    local edges = {
        { x, y, x + width, y },
        { x + width, y, x + width, y + height },
        { x + width, y + height, x, y + height },
        { x, y + height, x, y }
    }
    local travelled = phase

    love.graphics.setLineWidth(config.width)
    love.graphics.setColor(utils.fromHex(color, alpha))
    for _, edge in ipairs(edges) do
        local dx, dy = edge[3] - edge[1], edge[4] - edge[2]
        local length = math.abs(dx + dy)
        local from = -(travelled % (dash * 2))

        for start = from, length, dash * 2 do
            local a, b = math.max(start, 0), math.min(start + dash, length)
            if b > a then
                local ux, uy = dx / length, dy / length
                love.graphics.line(edge[1] + ux * a, edge[2] + uy * a, edge[1] + ux * b, edge[2] + uy * b)
            end
        end
        travelled = travelled + length
    end
    love.graphics.setLineWidth(1)
end

function Panel.corners(x, y, width, height, length, thickness, color, alpha)
    love.graphics.setColor(utils.fromHex(color, alpha))
    for _, side in ipairs({ { x, 1 }, { x + width, -1 } }) do
        for _, edge in ipairs({ { y, 1 }, { y + height, -1 } }) do
            love.graphics.rectangle("fill", side[1], edge[1], length * side[2], thickness * edge[2])
            love.graphics.rectangle("fill", side[1], edge[1], thickness * side[2], length * edge[2])
        end
    end
end

function Panel.placeholder(x, y, width, height, fade)
    Panel.fill(x, y, width, height, colors.white, config.hole.fill * fade)
    Panel.dashed(x, y, width, height, colors.white, config.hole.alpha * fade, love.timer.getTime() * config.hole.speed)
end

function Panel.selected(x, y, width, height, fade)
    fade = fade or 1

    Panel.fill(x, y, width, height, colors.white, row.selected * fade)
    Panel.outline(x, y, width, height, colors.white, row.outline * fade)
end

function Panel.draw(x, y, width, height, style)
    style = style or {}
    local fade = style.fade or 1

    local alpha = (style.alpha or config.alpha) * fade

    if style.fill then
        Panel.fill(x, y, width, height, style.fill, alpha)
    else
        wall(x, y, width, height, alpha)
    end
    Panel.outline(x, y, width, height, style.border or colors.outline, (style.borderAlpha or 1) * fade)

    if style.highlight and style.highlight > 0 then
        Panel.outline(x, y, width, height, colors.white, config.highlight * style.highlight)
    end
end

function Panel.headingWidth(font, title, texture)
    return font:getWidth(title) + (texture and font:getHeight() + heading.gap or 0)
end

function Panel.heading(renderer, font, x, y, title, texture)
    love.graphics.setFont(font)
    love.graphics.setColor(utils.fromHex(colors.white))

    if texture then
        local icon, size = renderer.textures.cells[texture], font:getHeight()

        love.graphics.draw(icon, x, y + font:getBaseline() * heading.center - size / 2, 0,
            size / icon:getWidth(), size / icon:getHeight())
        x = x + size + heading.gap
    end
    love.graphics.print(title, x, y)
end

return Panel
