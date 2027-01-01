local function fit(width, limit)
    local size = 1
    while size < width do size = size * 2 end
    return math.min(size, limit)
end

local Atlas = {}
Atlas.__index = Atlas

function Atlas.new(data)
    local self = setmetatable({}, Atlas)
    self.limit = math.min(data.size, love.graphics.getSystemLimits().texturesize)
    self.columns = data.columns
    self.x, self.y, self.shelf = 0, 0, 0
    return self
end

function Atlas:_create(width)
    self.size = fit(width * self.columns, self.limit)
    local blank = love.image.newImageData(self.size, self.size)

    self.image = love.graphics.newImage(blank)
    blank:release()
end

function Atlas:add(pixels)
    local width, height = pixels:getDimensions()
    local w, h = width + 2, height + 2
    if pixels:getFormat() ~= "rgba8" then return end
    if not self.image then self:_create(w) end

    if self.x + w > self.size then self.x, self.y, self.shelf = 0, self.y + self.shelf, 0 end
    if w > self.size or self.y + h > self.size then return end

    local padded = love.image.newImageData(w, h)
    padded:paste(pixels, 1, 1, 0, 0, width, height)
    padded:paste(pixels, 1, 0, 0, 0, width, 1)
    padded:paste(pixels, 1, h - 1, 0, height - 1, width, 1)
    padded:paste(pixels, 0, 1, 0, 0, 1, height)
    padded:paste(pixels, w - 1, 1, width - 1, 0, 1, height)
    self.image:replacePixels(padded, 1, 1, self.x, self.y)
    padded:release()

    local quad = love.graphics.newQuad(self.x + 1, self.y + 1, width, height, self.size, self.size)
    self.x, self.shelf = self.x + w, math.max(self.shelf, h)
    return quad
end

return Atlas
