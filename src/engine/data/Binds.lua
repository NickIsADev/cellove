local constants = require("src/constants")
local utils = require("src/utils")

local config = constants.binds

local function pair(button)
    return button:match("^(%w+)%+(%w+)$")
end

local Binds = {}
Binds.__index = Binds

function Binds.new(data)
    local self = setmetatable({}, Binds)
    self.settings = data.settings
    self.list = config.list
    self.specs = {}

    for _, spec in ipairs(self.list) do
        self.specs[spec.id] = spec
        if not spec.fixed then
            self.settings:define(config.prefix .. spec.id, spec.button)
            self.settings:define(config.prefix .. spec.id .. config.held, spec.hold == true)
        end
    end
    return self
end

function Binds:_shared(a, b)
    for _, ids in pairs(config.contexts) do
        if utils.has(ids, a) and utils.has(ids, b) then return true end
    end
end

function Binds:get(id)
    local spec = self.specs[id]
    return spec.fixed and spec.button or self.settings:get(config.prefix .. id)
end

function Binds:held(id)
    local spec = self.specs[id]
    if spec.fixed then return spec.hold == true end
    return self.settings:get(config.prefix .. id .. config.held)
end

function Binds:context(name)
    local specs = {}

    for index, id in ipairs(config.contexts[name]) do
        specs[index] = self.specs[id]
    end
    return specs
end

function Binds:has(context, id)
    return utils.has(config.contexts[context], id)
end

function Binds:find(context, button)
    local tap, hold

    for _, spec in ipairs(self:context(context)) do
        if self:get(spec.id) == button then
            if self:held(spec.id) then hold = spec else tap = spec end
        end
    end
    return tap, hold
end

function Binds:chord(context, button, held)
    for _, spec in ipairs(self:context(context)) do
        local a, b = pair(self:get(spec.id))
        local other = a == button and b or b == button and a
        if other and held[other] then return spec, other end
    end
end

function Binds:combines(context, button)
    for _, spec in ipairs(self:context(context)) do
        local a, b = pair(self:get(spec.id))
        if a == button or b == button then return true end
    end
    return false
end

function Binds:conflicts(id)
    local titles, spec = {}, self.specs[id]

    for _, other in ipairs(self.list) do
        local clash = other ~= spec and not other.fixed and self:held(other.id) == self:held(id) and self:get(other.id) == self:get(id)
        if clash and self:_shared(id, other.id) then titles[#titles + 1] = other.title end
    end
    return titles
end

function Binds:changed(id)
    local spec = self.specs[id]
    return self:get(id) ~= spec.button or self:held(id) ~= (spec.hold == true)
end

function Binds:restore(id)
    local spec = self.specs[id]
    self:bind(id, spec.button, spec.hold)
end

function Binds:bind(id, button, hold)
    self.settings:set(config.prefix .. id, button)
    self.settings:set(config.prefix .. id .. config.held, hold == true)
end

function Binds:reset()
    for _, spec in ipairs(self.list) do
        if not spec.fixed then self:restore(spec.id) end
    end
end

return Binds
