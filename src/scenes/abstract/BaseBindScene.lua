local RowScene = require("src/scenes/abstract/RowScene")
local Audio = require("src/engine/audio/Audio")
local constants = require("src/constants")
local utils = require("src/utils")

local layout = constants.rows
local colors = constants.ui.colors

local BaseBindScene = setmetatable({}, { __index = RowScene })
BaseBindScene.__index = BaseBindScene

function BaseBindScene:_build(data, config, store, capture)
    self:setup(data, config)
    self.store = store
    self.capture = capture
    self.drawers = {
        heading = self._drawHeading,
        bind = self._drawEntry
    }

    local rows = {}
    local group
    for _, spec in ipairs(store.list) do
        if not spec.fixed then
            if spec.group ~= group then
                group = spec.group
                rows[#rows + 1] = {
                    kind = "heading",
                    title = group,
                    height = config.heading,
                    inert = true
                }
            end
            rows[#rows + 1] = {
                kind = "bind",
                id = spec.id,
                title = spec.title,
                description = spec.description,
                height = layout.row.height
            }
        end
    end
    self:_setRows(rows)
end

function BaseBindScene:_drawHeading(_, row, x, y, _, height)
    local font = self.renderer:font(layout.font.text)

    love.graphics.setFont(font)
    love.graphics.setColor(utils.fromHex(colors.muted))
    love.graphics.print(row.title, x, y + (height - font:getHeight()) / 2)
end

function BaseBindScene:_resetBox(x, y, width, height)
    local size = layout.row.reset
    return x + width - layout.row.pad - size, y + (height - size) / 2, size, size
end

function BaseBindScene:_edge(x, width, row)
    local reset = self.store:changed(row.id) and layout.row.reset + layout.row.pad or 0
    return x + width - layout.row.pad - reset
end

function BaseBindScene:_drawEntry(index, row, x, y, width, height)
    self:_drawBind(index, row, x, y, width, height)
    if not self.store:changed(row.id) then return end

    local icon = self.renderer.textures.cells[layout.reset.texture]
    local left, top, size = self:_resetBox(x, y, width, height)
    local over = utils.inside(love.mouse.getX(), love.mouse.getY(), left, top, size, size)

    love.graphics.setColor(utils.fromHex(colors.white, over and 1 or 0.6))
    love.graphics.draw(icon, left, top, 0, size / icon:getWidth(), size / icon:getHeight())
end

function BaseBindScene:_overReset(index, row, x, y)
    return row.id and self.store:changed(row.id) and utils.inside(x, y, self:_resetBox(self.list:bounds(index)))
end

function BaseBindScene:_describe(row, index, x, y)
    if self:_overReset(index, row, x, y) then return self.spec.restore.title, self.spec.restore.description end

    local titles = row.id and self.store:conflicts(row.id) or {}
    return row.title, #titles > 0 and string.format(self.spec.conflict, table.concat(titles, ", ")) or row.description
end

function BaseBindScene:_press(index, row, x, y)
    if row.kind ~= "bind" then return end

    if self:_overReset(index, row, x, y) then
        Audio.play("click")
        return self.store:restore(row.id)
    end

    self.listening = row.id
    self.capture:open(row)
    Audio.play("click")
end

function BaseBindScene:_stop()
    self.listening = nil
    self.capture:close()
end

function BaseBindScene:targets(add)
    RowScene.targets(self, add)
    if self.prompt.active then return end

    self.list:targets(add, function(x, y, width, height, row)
        if row.kind == "bind" and self.store:changed(row.id) then return self:_resetBox(x, y, width, height) end
    end)
end

function BaseBindScene:_restore()
    self.store:reset()
end

function BaseBindScene:enter(...)
    self:_stop()
    RowScene.enter(self, ...)
end

function BaseBindScene:draw()
    self.capture:draw(function() RowScene.draw(self) end)
end

function BaseBindScene:mousepressed(...)
    if self.listening then return self:_stop() end

    RowScene.mousepressed(self, ...)
end

return BaseBindScene
