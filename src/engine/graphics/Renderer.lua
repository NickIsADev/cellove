local constants = require("src/constants")
local Display = require("src/engine/graphics/Display")
local Camera = require("src/engine/graphics/Camera")
local Atlas = require("src/engine/graphics/Atlas")
local Particles = require("src/engine/graphics/Particles")
local RichText = require("src/engine/graphics/RichText")
local Markers = require("src/engine/simulation/Markers")
local Panel = require("src/ui/Panel")
local utils = require("src/utils")

local config = constants.texturepacks
local shots = constants.screenshots
local shadow = constants.renderer.shadow
local box = constants.renderer.box
local mark = constants.renderer.marker
local aligns = constants.markers.align.modes
local blast = constants.renderer.explosion
local clear = constants.renderer.clear
local tag = constants.renderer.tag
local tile = constants.grid.tile
local layers, main = constants.grid.layers, constants.grid.layer
local colors = constants.ui.colors
local stride = 6
local weak = { __mode = "k" }
local none = {}

local names = setmetatable({}, {
    __index = function(cache, kind)
        cache[kind] = utils.texture(kind)
        return cache[kind]
    end
})

local function push(list, cell, x, y, angle, size, fade)
    local n = list.n
    list[n + 1], list[n + 2], list[n + 3], list[n + 4], list[n + 5], list[n + 6] = cell, x, y, angle, size, fade
    list.n = n + stride
end

local function append(list, other)
    for i = 1, other.n do
        list[list.n + i] = other[i]
    end
    list.n = list.n + other.n
end

local function paint(data, x, y, tint)
    data:setPixel(x, y, tint[1], tint[2], tint[3], tint[4])
end

local function place(batch, size, x, y)
    batch:add((x - 0.5) * tile, (y - 0.5) * tile, 0, size.scale, size.scale, size.x, size.y)
end

local function drawLabel(text, x, y, angle, unit, align, fitX, fitY, tint)
    local width, height = text:measure(love.graphics.getFont())
    local slack = (tile - width * fitX * unit) / 2

    love.graphics.push()
    love.graphics.translate(x, y)
    love.graphics.rotate(angle)
    love.graphics.translate(align == "left" and -slack or align == "right" and slack or 0, 0)
    love.graphics.scale(unit)
    text:draw(-width * fitX / 2, -height * fitY / 2, nil, align, tint, fitX, fitY)
    love.graphics.pop()
end

local Renderer = {}
Renderer.__index = Renderer

function Renderer.new(data)
    local self = setmetatable({}, Renderer)
    self.texturePacks = data.texturePacks
    self.particles = Particles.new(function(name, folder) return (self:_sprite(name, folder)) end)
    self.shadows = true
    self.animated = true
    self.queues = {}
    for _, layer in ipairs(layers) do
        self.queues[layer] = { n = 0 }
    end
    self.rest = { n = 0 }
    self.tail = { n = 0 }
    self.cache = {}
    self.hidden = {}
    self.profile = { collect = 0, layer = 0 }
    self.reach = {}
    self.view = {}
    self.labels = setmetatable({}, weak)
    self.shadowShader = love.graphics.newShader(shadow.shader)
    self.backgroundQuad = love.graphics.newQuad(0, 0, 1, 1, 1, 1)
    self.camera = Camera.new({ keybinds = data.keybinds })

    data.settings:listen("packs", function() self:loadTextures() end)
    data.settings:listen("cellShadows", function(enabled) self.shadows = enabled end)
    data.settings:listen("explosions", function(enabled) self.particles.enabled = enabled end)
    data.settings:listen("animatedBackground", function(enabled) self.scrolling = enabled end)
    data.settings:listen("animationZoom", function(percent) self.far = percent / 100 end)
    data.settings:listen("shadowZoom", function(percent) self.shade = percent / 100 end)
    data.settings:listen("flatZoom", function(percent) self.flat = percent / 100 end)
    data.settings:listen("cellAnimation", function(enabled) self.animated = enabled end)
    return self
end

function Renderer:_path(folder, file)
    return self.texturePacks:find(folder, file)
end

function Renderer:_image(folder, name)
    local path = self:_path(folder, name .. ".png")
    if not path then self.missing[folder .. "/" .. name] = true end

    return path or self:_path(config.missing.folder, config.missing.name .. ".png")
end

function Renderer:_textures(folder)
    return setmetatable({}, {
        __index = function(cache, name)
            local image = love.graphics.newImage(self:_image(folder, name))
            local width, height = image:getDimensions()

            self.sizes[image] = {
                scale = tile / width,
                x = width / 2,
                y = height / 2
            }
            cache[name] = image
            return image
        end
    })
end

function Renderer:_sprite(name, folder)
    local texture = self.textures[folder or "cells"][name]
    return texture, self.sizes[texture]
end

function Renderer:_frame(name, folder)
    folder = folder or "cells"
    local frames = self.frames[folder]
    local frame = frames[name]
    if frame then return frame end

    local pixels = love.image.newImageData(self:_image(folder, name))
    local width, height = pixels:getDimensions()
    local quad = self.atlas:add(pixels)

    pixels:release()
    frame = {
        texture = quad and self.atlas.image or self.textures[folder][name],
        quad = quad or love.graphics.newQuad(0, 0, width, height, width, height),
        scale = tile / width,
        x = width / 2,
        y = height / 2
    }
    frames[name] = frame
    return frame
end

function Renderer:_reach(simulator)
    local grid, cache = simulator.grid, self.reach
    if cache.grid == grid and cache.version == grid.version and cache.dying == #simulator.dying then return cache.value end

    local reach = 1
    for _, list in ipairs({ grid.touched, simulator.dying }) do
        for _, cell in ipairs(list) do
            for _, point in ipairs(cell.path or none) do
                reach = math.max(reach, math.abs(point[1] - cell.x), math.abs(point[2] - cell.y))
            end
        end
    end

    cache.grid, cache.version, cache.dying, cache.value = grid, grid.version, #simulator.dying, reach
    return reach
end

function Renderer:_average(folder, name)
    local data = love.image.newImageData(self:_image(folder, name))
    local width, height = data:getDimensions()
    local r, g, b, a = 0, 0, 0, 0

    for y = 0, height - 1 do
        for x = 0, width - 1 do
            local pr, pg, pb, pa = data:getPixel(x, y)
            r, g, b, a = r + pr * pa, g + pg * pa, b + pb * pa, a + pa
        end
    end

    data:release()
    return a > 0 and { r / a, g / a, b / a, a / (width * height) } or clear
end

function Renderer:_tint(name)
    local tint = self.tints[name] or self:_average("cells", name)
    self.tints[name] = tint
    return tint
end

function Renderer:_palette(name)
    local palette = self.palettes[name]
    if palette then return palette end

    local data = love.image.newImageData(self:_image("cells", name))
    palette = {}

    for y = 0, data:getHeight() - 1 do
        for x = 0, data:getWidth() - 1 do
            local r, g, b, a = data:getPixel(x, y)
            if a > 0.5 then palette[#palette + 1] = utils.toHex(r, g, b) end
        end
    end

    data:release()
    self.palettes[name] = palette
    return palette
end

function Renderer:_queue(list, cell, x, y, progress, dying)
    local size, fade = 1, 0
    if cell.grow then size = utils.lerp(cell.grow, 1, progress) end

    local path = cell.path
    if path and #path > 1 then
        if (cell.own or 0) > 1 then
            local t = progress * (#path - 1)
            local i = math.min(math.floor(t), #path - 2)
            local a, b = path[i + 1], path[i + 2]
            x = utils.lerp(a[1], b[1], t - i)
            y = utils.lerp(a[2], b[2], t - i)
            if dying then size = utils.lerp(cell.grow or 1, cell.shrink or 0, math.max(0, t - (#path - 2))) end
        else
            local a, b = path[1], path[#path]
            x = utils.lerp(a[1], b[1], progress)
            y = utils.lerp(a[2], b[2], progress)
            if dying then size = utils.lerp(cell.grow or 1, cell.shrink or 0, progress) end
        end
    end

    local view = self.view
    if x < view.left or x > view.right or y < view.top or y > view.bottom then return end

    if cell.exploded then
        fade = self.particles:blast(cell, progress, self:_palette(cell.texture))
        if fade >= 1 then return end
        size = 1 + fade * blast.grow
    end

    if cell.spark then self.particles:spark(cell) end

    push(list, cell, x, y, cell.rotation - (cell.turn or 0) * (1 - progress), size, fade)
end

function Renderer:_collect(simulator, progress, layer)
    local queue, rest, tail = self.queue, self.rest, self.tail
    local grid, camera, hidden = simulator.grid, self.camera, self.hidden
    local cells, width = grid.stacks[layer], grid.width
    queue.n, rest.n, tail.n = 0, 0, 0

    local margin = self:_reach(simulator)
    local viewWidth, viewHeight = camera.size()
    local halfWidth, halfHeight = viewWidth / 2 / camera.zoom, viewHeight / 2 / camera.zoom
    local view = self.view
    view.left = math.floor((camera.x - halfWidth) / tile)
    view.right = math.floor((camera.x + halfWidth) / tile) + 2
    view.top = math.floor((camera.y - halfHeight) / tile)
    view.bottom = math.floor((camera.y + halfHeight) / tile) + 2

    local minX, maxX = math.max(1, view.left - margin), math.min(grid.width, view.right + margin)
    local minY, maxY = math.max(1, view.top - margin), math.min(grid.height, view.bottom + margin)

    for _, cell in ipairs(layer == main and simulator.dying or none) do
        local visible = cell.x >= minX and cell.x <= maxX and cell.y >= minY and cell.y <= maxY
        if visible then self:_queue(cell.born and tail or queue, cell, cell.x, cell.y, progress, true) end
    end

    for y = minY, maxY do
        local row = (y - 1) * width
        for x = minX, maxX do
            local cell = cells[row + x]
            if cell and not hidden[cell] then self:_queue(cell.born and queue or rest, cell, x, y, progress, false) end
        end
    end

    append(queue, rest)
    append(queue, tail)
end

function Renderer:_drawEffects(cell, x, y, size, offset)
    if offset ~= 0 then return end

    for effect, value in pairs(cell.effects) do
        effect:draw(self, value, x, y, size, offset)
    end
end

function Renderer:_drawCell(cell, x, y, angle, size, offset)
    local effects, tint = cell.effects, offset == 0 and cell.tint and cell:tint()

    if effects then
        for effect, value in pairs(effects) do
            tint = offset == 0 and effect:tint(value) or tint
        end
    end

    if tint then
        local r, g, b, a = love.graphics.getColor()

        love.graphics.setColor(utils.fromHex(tint, a))
        cell:draw(self, x, y, angle, size, offset)
        love.graphics.setColor(r, g, b, a)
    else
        cell:draw(self, x, y, angle, size, offset)
    end
    if effects then self:_drawEffects(cell, x, y, size, offset) end
end

function Renderer:_drawCells(offset)
    local queue = self.queue

    for i = 1, queue.n, stride do
        local cell, x, y, angle, size, fade = queue[i], queue[i + 1], queue[i + 2], queue[i + 3], queue[i + 4], queue[i + 5]

        if fade == 0 then
            self:_drawCell(cell, x, y, angle, size, offset)
        else
            local r, g, b, a = love.graphics.getColor()

            love.graphics.setColor(r, g, b, a * (1 - fade))
            self:_drawCell(cell, x, y, angle, size, offset)
            love.graphics.setColor(r, g, b, a)
        end
    end
end

function Renderer:_fitBackground(grid)
    local back = self.back
    if back.cols == grid.width and back.rows == grid.height then return end

    back.cols, back.rows = grid.width, grid.height
    self.backgroundQuad:setViewport(0, 0, grid.width * back.width, grid.height * back.height, back.width, back.height)
end

function Renderer:_drawBorder(grid)
    local border = self.border
    local texture, size = self:_sprite(grid.border.texture)

    if border.texture ~= texture or border.cols ~= grid.width or border.rows ~= grid.height then
        local right, bottom = grid.width + 1, grid.height + 1

        border.texture, border.cols, border.rows = texture, grid.width, grid.height
        border.batch:setTexture(texture)
        border.batch:clear()
        for x = 0, right do
            place(border.batch, size, x, 0)
            place(border.batch, size, x, bottom)
        end
        for y = 1, grid.height do
            place(border.batch, size, 0, y)
            place(border.batch, size, right, y)
        end
    end

    love.graphics.draw(border.batch)
end

function Renderer:_drawTile(name, slot)
    local texture = self.textures.ui[name]
    local scale = self.sizes[texture].scale

    love.graphics.setColor(utils.fromHex(Markers.hue(slot)))
    love.graphics.draw(texture, (slot.x - 1) * tile, (slot.y - 1) * tile, 0, scale, scale)
end

function Renderer:_eachSlot(markers, visit)
    for _, marker in ipairs(markers) do
        if marker.kind == "placeable" then visit(marker) end
    end
    love.graphics.setColor(utils.fromHex(colors.white))
end

function Renderer:_drawPlaceables(markers)
    self:_eachSlot(markers, function(slot)
        love.graphics.setColor(utils.fromHex(colors.dark))
        love.graphics.rectangle("fill", (slot.x - 1) * tile, (slot.y - 1) * tile, tile, tile)
        self:_drawTile("placeable", slot)
    end)
end

function Renderer:_drawOverlays(markers, grid)
    self:_eachSlot(markers, function(slot)
        if grid:get(slot.x, slot.y) then self:_drawTile("placeable_overlay", slot) end
    end)
end

function Renderer:_fit(text, font, size)
    local width, height = text:measure(font)
    local ideal = size / mark.reference
    local refWidth, refHeight = text:measure(self:font(mark.reference, "linear"))

    return width > 0 and refWidth * ideal / width or 1, refHeight * ideal / height
end

function Renderer:_label(item, color, alpha)
    local label = self.labels[item]
    if label and label.text == item.text and label.color == color and label.alpha == alpha then return label end

    label = {
        text = item.text,
        color = color,
        alpha = alpha,
        rich = RichText.new(self, item.text, { utils.fromHex(color, alpha) }, alpha)
    }
    self.labels[item] = label
    return label
end

function Renderer:_drawLayer(simulator, progress)
    local profile, start = self.profile, love.timer.getTime()

    profile.collect = 0

    for _, layer in ipairs(layers) do
        if layer == main or simulator.grid.extra > 0 then
            self.queue = self.queues[layer]
            if not simulator.pending then
                local collected = love.timer.getTime()

                self:_collect(simulator, progress, layer)
                profile.collect = profile.collect + (love.timer.getTime() - collected) * 1000
            end

            local height = shadow.heights[layer]

            if height and self.shadows and self.camera.zoom >= self.shade then
                love.graphics.setShader(self.shadowShader)
                love.graphics.setColor(utils.fromHex(0x000000, shadow.alpha))
                self:_drawCells(shadow.distance * tile * height)
                love.graphics.setShader()
                love.graphics.setColor(utils.fromHex(colors.white))
            end
            if layer == main then self:_drawBorder(simulator.grid) end
            self:_drawCells(0)
        end
    end
    profile.layer = (love.timer.getTime() - start) * 1000
end

function Renderer:_drawFlat(grid, held)
    local map = self.map
    local width, height = grid.width, grid.height

    if map.grid ~= grid or map.border ~= grid.border or map.width ~= width or map.height ~= height then
        local border = self:_tint(grid.border.texture)

        map.data = love.image.newImageData(width + 2, height + 2)
        for x = 0, width + 1 do
            paint(map.data, x, 0, border)
            paint(map.data, x, height + 1, border)
        end
        for y = 1, height do
            paint(map.data, 0, y, border)
            paint(map.data, width + 1, y, border)
        end

        map.image = love.graphics.newImage(map.data)
        map.image:setFilter("nearest", "nearest")
        map.grid, map.border, map.width, map.height, map.version, map.last = grid, grid.border, width, height, nil, {}
    end

    if map.version ~= grid.version and not held then
        local data, last = map.data, map.last

        for i = 1, width * height do
            local cell
            for k = #grid.order, 1, -1 do
                cell = grid.order[k][i]
                if cell then break end
            end
            local tint = cell and self:_tint(getmetatable(cell).texture) or clear

            if last[i] ~= tint then
                last[i] = tint
                paint(data, (i - 1) % width + 1, math.floor((i - 1) / width) + 1, tint)
            end
        end

        map.image:replacePixels(data)
        map.version = grid.version
    end

    love.graphics.setColor(utils.fromHex(colors.white))
    love.graphics.draw(map.image, -tile, -tile, 0, tile, tile)
end

function Renderer:_drawFar(simulator, progress)
    local cache, grid, camera = self.cache, simulator.grid, self.camera
    local width, height = Display.size()
    if not simulator.pending then cache.version = grid.version end
    local key = table.concat({ tostring(grid), cache.version or 0, camera.x, camera.y, camera.zoom, Display.scale, width, height, tostring(self.shadows), self.shade }, ",")

    if cache.width ~= width or cache.height ~= height then
        if cache.canvas then cache.canvas:release() end
        cache.canvas = love.graphics.newCanvas(width, height)
        cache.width, cache.height, cache.key = width, height, nil
    end

    if cache.key ~= key or #self.particles.blasts > 0 then
        local previous = love.graphics.getCanvas()

        love.graphics.setCanvas(cache.canvas)
        love.graphics.clear(0, 0, 0, 0)
        self:_drawLayer(simulator, progress)
        love.graphics.setCanvas(previous)
        cache.key = key
    end

    love.graphics.push()
    love.graphics.origin()
    love.graphics.setBlendMode("alpha", "premultiplied")
    love.graphics.setColor(utils.fromHex(colors.white))
    love.graphics.draw(cache.canvas)
    love.graphics.setBlendMode("alpha")
    love.graphics.pop()
end

function Renderer:_drawWorld(simulator, progress, markers)
    local grid, back = simulator.grid, self.back
    local distant, minimal = self.camera.zoom < self.far, self.camera.zoom < self.flat

    if distant or not self.animated then progress = 1 end

    love.graphics.setColor(utils.fromHex(colors.dark))
    love.graphics.rectangle("fill", 0, 0, grid.width * tile, grid.height * tile)

    if minimal then
        love.graphics.setColor(back.tint)
        love.graphics.rectangle("fill", 0, 0, grid.width * tile, grid.height * tile)
    else
        self:_fitBackground(grid)
        love.graphics.setColor(utils.fromHex(colors.white))
        love.graphics.draw(back.texture, self.backgroundQuad, 0, 0, 0, tile / back.width, tile / back.height)
    end

    self:_drawPlaceables(markers)
    if minimal then
        self:_drawFlat(grid, simulator.pending)
    elseif distant then
        self:_drawFar(simulator, progress)
    else
        self:_drawLayer(simulator, progress)
    end
    if not simulator:started() then self:_drawOverlays(markers, grid) end
end

function Renderer:font(size, filter)
    if self.fontScale ~= Display.scale then self.fonts, self.fontScale = {}, Display.scale end

    filter = filter or "nearest"
    local key = filter .. size
    local font = self.fonts[key]
    if not font then
        font = love.graphics.newFont(self:_path("font", "regular.ttf"), size, "normal", Display.dpi())
        font:setFilter(filter, filter)
        self.fonts[key] = font
    end
    return font
end

function Renderer:dominant(name)
    if not self:_path("cells", name .. ".png") then return end

    local color = self.dominants[name]
    if color then return color end

    local counts, best = {}, 0
    for _, hex in ipairs(self:_palette(name)) do
        local count = (counts[hex] or 0) + 1
        counts[hex] = count
        if count > best then best, color = count, hex end
    end

    self.dominants[name] = color
    return color
end

function Renderer:drawSprite(name, x, y, angle, scale, offset, folder)
    local frame = self:_frame(name, folder)
    local factor = frame.scale * scale

    love.graphics.draw(frame.texture, frame.quad, (x - 0.5) * tile + offset, (y - 0.5) * tile + offset,
        angle * math.pi / 2, factor, factor, frame.x, frame.y)
end

function Renderer:drawCell(name, x, y, size)
    local frame = self:_frame(name)
    local scale = frame.scale * size / tile

    love.graphics.draw(frame.texture, frame.quad, x + size / 2, y + size / 2, 0, scale, scale, frame.x, frame.y)
end

function Renderer:_print(text, x, y, scale, anchor)
    text = tostring(text)
    local size = math.max(1, math.floor(tag.font * self.camera.targetZoom + 0.5))
    local font = self:font(size)
    local unit = scale * tag.font / size
    local previousFont = love.graphics.getFont()
    local r, g, b, a = love.graphics.getColor()
    local shadow = tag.shadow.offset * scale
    local margin = anchor.margin * scale
    local px, py = (x - 0.5 + anchor.x * scale) * tile - margin, (y - 0.5 + anchor.y * scale) * tile - margin
    local width, lines = font:getWrap(text, math.huge)
    local pivotX, pivotY = width * anchor.pivot, (font:getBaseline() + (#lines - 1) * font:getHeight()) * anchor.pivot

    love.graphics.setFont(font)
    love.graphics.setColor(utils.fromHex(0x000000, tag.shadow.alpha * a))
    love.graphics.printf(text, px + shadow, py + shadow, width, anchor.align, 0, unit, unit, pivotX, pivotY)
    love.graphics.setColor(r, g, b, a)
    love.graphics.printf(text, px, py, width, anchor.align, 0, unit, unit, pivotX, pivotY)
    love.graphics.setFont(previousFont)
end

function Renderer:drawTag(text, x, y, _, scale, offset)
    if offset == 0 then self:_print(text, x, y, scale, tag.anchors.corner) end
end

function Renderer:drawLabel(text, x, y, _, scale, offset)
    if offset == 0 then self:_print(text, x, y, scale, tag.anchors.center) end
end

function Renderer:drawCount(text, x, y, _, scale, offset)
    if offset == 0 then self:_print(text, x, y, scale, tag.anchors.count) end
end

function Renderer:drawStored(content, x, y, turn, scale, offset, upright)
    if offset ~= 0 then return end

    self:drawSprite(content.class:preview(content.props or none), x, y, upright and 0 or content.rotation + turn, scale, 0)
    for effect, value in pairs(content.effects or none) do
        effect:draw(self, value, x, y, scale, 0)
    end
end

function Renderer:drawGhost(name, gx, gy, rotation, alpha)
    love.graphics.push()
    self.camera:apply()

    love.graphics.setColor(utils.fromHex(colors.white, alpha))
    self:drawSprite(name, gx, gy, rotation, 1, 0)

    love.graphics.pop()
    love.graphics.setColor(utils.fromHex(colors.white))
end

function Renderer:drawSlot(x, y, color, alpha)
    local texture = self.textures.ui.placeable
    local scale = self.sizes[texture].scale

    love.graphics.push()
    self.camera:apply()

    love.graphics.setColor(utils.fromHex(color, alpha))
    love.graphics.draw(texture, (x - 1) * tile, (y - 1) * tile, 0, scale, scale)

    love.graphics.pop()
    love.graphics.setColor(utils.fromHex(colors.white))
end

function Renderer:drawGhosts(cells, ox, oy, alpha)
    love.graphics.push()
    self.camera:apply()

    if self.shadows then
        love.graphics.setColor(utils.fromHex(0x000000, shadow.alpha * alpha))
        for _, cell in ipairs(cells) do
            self:drawSprite(cell.class:preview(cell.props), cell.x + ox, cell.y + oy, cell.rotation, 1, shadow.distance * tile * shadow.heights.held)
        end
    end

    love.graphics.setColor(utils.fromHex(colors.white, alpha))
    for _, cell in ipairs(cells) do
        self:drawSprite(cell.class:preview(cell.props), cell.x + ox, cell.y + oy, cell.rotation, 1, 0)
    end

    love.graphics.pop()
    love.graphics.setColor(utils.fromHex(colors.white))
end

function Renderer:drawBox(x1, y1, x2, y2, color)
    local x, y = (x1 - 1) * tile, (y1 - 1) * tile
    local width, height = (x2 - x1 + 1) * tile, (y2 - y1 + 1) * tile

    love.graphics.push()
    self.camera:apply()

    love.graphics.setColor(utils.fromHex(color, box.fill))
    love.graphics.rectangle("fill", x, y, width, height)
    love.graphics.setColor(utils.fromHex(color, box.line))
    love.graphics.setLineWidth(box.width / self.camera.zoom)
    love.graphics.rectangle("line", x, y, width, height)
    love.graphics.setLineWidth(1)

    love.graphics.pop()
    love.graphics.setColor(utils.fromHex(colors.white))
end

function Renderer:drawMarkers(markers, alpha, ox, oy)
    alpha, ox, oy = alpha or 1, ox or 0, oy or 0

    local previousFont = love.graphics.getFont()

    love.graphics.push()
    self.camera:apply()

    for _, item in ipairs(markers) do
        local x, y = (item.x + ox - 0.5) * tile, (item.y + oy - 0.5) * tile
        local color = item.color or colors.white
        local angle = (item.rotation or 0) * math.pi / 2

        if item.kind == "box" then
            love.graphics.setColor(utils.fromHex(color, mark.box.alpha * alpha))
            love.graphics.setLineWidth(mark.box.width / self.camera.zoom)
            love.graphics.rectangle("line", (item.x + ox - 1) * tile, (item.y + oy - 1) * tile,
                item.width * tile, item.height * tile)
            love.graphics.setLineWidth(1)
        elseif item.kind == "label" then
            local text = self:_label(item, color, alpha).rich
            local tint = { utils.fromHex(0x000000, mark.shadow.alpha * alpha) }
            local size = 2 ^ math.ceil(math.log(math.max(1, mark.font * self.camera.zoom)) / math.log(2))
            local unit = mark.font / size
            local align = aligns[item.align or 0]
            local font = self:font(size, "linear")
            local fitX, fitY = self:_fit(text, font, size)

            love.graphics.setFont(font)
            drawLabel(text, x + mark.shadow.offset, y + mark.shadow.offset, angle, unit, align, fitX, fitY, tint)
            drawLabel(text, x, y, angle, unit, align, fitX, fitY)
        elseif item.kind ~= "placeable" then
            local texture = self.textures.markers[names[item.kind]]
            local size = self.sizes[texture]

            love.graphics.setColor(utils.fromHex(colors.white, alpha))
            love.graphics.draw(texture, x, y, angle, size.scale, size.scale, size.x, size.y)
        end
    end

    love.graphics.pop()
    love.graphics.setFont(previousFont)
    love.graphics.setColor(utils.fromHex(colors.white))
end

function Renderer:missingTextures()
    local names = {}
    for name in pairs(self.missing) do names[#names + 1] = name end

    table.sort(names)
    return names
end

function Renderer:loadTextures()
    self.sizes = setmetatable({}, weak)
    self.missing = {}
    self.fonts = {}
    self.atlas = Atlas.new(constants.renderer.atlas)
    self.frames = { cells = {}, effects = {} }
    self.textures = {
        cells = self:_textures("cells"),
        ui = self:_textures("ui"),
        markers = self:_textures("markers"),
        effects = self:_textures("effects"),
        particles = self:_textures("particles")
    }
    self.particles.systems = {}
    Panel.skin(self.textures.ui.panel)

    local background = self.textures.ui.background
    local width, height = background:getDimensions()
    background:setWrap("repeat", "repeat")

    self.back = {
        texture = background,
        width = width,
        height = height,
        tint = self:_average("ui", "background"),
        cols = 0,
        rows = 0
    }
    self.border = {
        batch = love.graphics.newSpriteBatch(self.textures.cells.ghost),
        cols = 0,
        rows = 0
    }

    self.tints = {}
    self.palettes = {}
    self.dominants = {}
    self.map = {}
    self.cache.key = nil
    if self.classes then self:preload(self.classes) end
end

function Renderer:preload(classes, first, last)
    self.classes = classes
    for i = first or 1, last or #classes do
        self:_frame(classes[i].texture)
    end
end

function Renderer:draw(simulator, progress, markers)
    love.graphics.clear(utils.fromHex(colors.dark))
    love.graphics.push()
    love.graphics.origin()
    love.graphics.scale(Display.scale)
    self.camera:apply()

    self:_drawWorld(simulator, progress, markers)
    self.particles:draw()

    love.graphics.pop()
end

function Renderer:capture(simulator, markers, area)
    local width, height = (area.x2 - area.x1 + 1) * tile, (area.y2 - area.y1 + 1) * tile
    local limit = love.graphics.getSystemLimits().texturesize
    local scale = math.min(shots.scale, limit / math.max(width, height), math.sqrt(shots.pixels / (width * height)))
    local canvas = love.graphics.newCanvas(math.floor(width * scale), math.floor(height * scale), { dpiscale = 1 })
    local live, previous = self.camera, love.graphics.getCanvas()
    local camera = Camera.new({ size = function() return width, height end })

    camera.x, camera.y, camera.zoom = (area.x1 - 1) * tile + width / 2, (area.y1 - 1) * tile + height / 2, 1
    self.camera = camera

    love.graphics.setCanvas(canvas)
    love.graphics.push()
    love.graphics.origin()
    love.graphics.scale(scale)

    love.graphics.push()
    camera:apply()
    self:_drawWorld(simulator, 1, markers)
    love.graphics.pop()
    self:drawMarkers(markers)

    love.graphics.pop()
    love.graphics.setCanvas(previous)
    self.camera = live

    return canvas:newImageData()
end

return Renderer
