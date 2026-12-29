local constants = require("src/constants")

local config = constants.gamepad.rumble

local Rumble = {}
Rumble.__index = Rumble

function Rumble.new(settings)
    local self = setmetatable({}, Rumble)
    self.settings = settings
    return self
end

function Rumble:play(joystick, name)
    local pulse, strength = config[name], self.settings:get("rumble") / 100
    if not pulse or strength == 0 or not joystick:isVibrationSupported() then return end

    joystick:setVibration(pulse[1] * strength, pulse[2] * strength, pulse[3])
end

return Rumble
