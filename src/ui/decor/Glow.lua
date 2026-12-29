local segments, core, strength = 48, 0.55, 0.85

local function vertex(angle, radius, alpha)
    return {
        math.cos(angle) * radius,
        math.sin(angle) * radius,
        0, 0,
        1, 1, 1, alpha
    }
end

local function build()
    local vertices = {}

    for index = 1, segments do
        local a, b = (index - 1) / segments * math.pi * 2, index / segments * math.pi * 2

        for _, point in ipairs({
            vertex(0, 0, 1), vertex(a, core, strength), vertex(b, core, strength),
            vertex(a, core, strength), vertex(a, 1, 0), vertex(b, 1, 0),
            vertex(a, core, strength), vertex(b, 1, 0), vertex(b, core, strength)
        }) do
            vertices[#vertices + 1] = point
        end
    end
    return love.graphics.newMesh(vertices, "triangles", "static")
end

local mesh
local Glow = {}

function Glow.draw(x, y, radius, alpha)
    mesh = mesh or build()
    love.graphics.setColor(0, 0, 0, alpha)
    love.graphics.draw(mesh, x, y, 0, radius, radius)
end

return Glow
