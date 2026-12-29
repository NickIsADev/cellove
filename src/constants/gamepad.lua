return {
    gamepad = {
        deadzone = 0.2,
        threshold = 0.5,
        squeeze = 0.12,
        hold = 0.35,
        cursor = {
            speed = 900,
            curve = 2,
            margin = 64,
            snap = 14,
            texture = "gamepad/cursor",
            tip = 1,
            scale = 2
        },
        double = { time = 0.4, distance = 8 },
        pan = 1000,
        zoom = 3,
        scroll = 12,
        repeats = { delay = 0.35, rate = 0.09 },
        crank = {
            step = math.pi / 4,
            reach = 0.7,
            radius = 44,
            glow = 84,
            mark = { size = 4, active = 8 },
            icon = 40,
            margin = 40,
            font = { tick = 24, label = 16 },
            label = "tick"
        },
        rumble = {
            place = { 0, 0.3, 0.05 },
            erase = { 0.3, 0, 0.06 },
            tick = { 0, 0.25, 0.03 },
            step = { 0.2, 0.2, 0.04 },
            destroy = { 0.8, 0.5, 0.15 },
            unlock = { 0.3, 0.3, 0.1 },
            coin = { 0, 0.5, 0.08 }
        },
        wheel = {
            page = 8,
            radius = 120,
            slot = 40,
            growth = 0.5,
            glow = 210,
            corner = { pad = 12, length = 14, width = 3 },
            pager = {
                button = "dpad",
                icon = 24,
                gap = 6,
                arrow = "arrow",
                size = 20,
                text = "%d/%d"
            },
            idle = 0.6,
            font = 16
        },
        badge = {
            size = 20,
            offset = 6
        },
        ring = {
            delay = 0.15,
            pad = 3,
            width = 2,
            alpha = { idle = 0.25, fill = 1 }
        },
        hints = {
            font = 16,
            icon = 20,
            gap = 6,
            spacing = 16,
            margin = 8,
            alpha = 0.7
        },
        textures = "gamepad/",
        triggers = { triggerleft = "lefttrigger", triggerright = "righttrigger" },
        directions = {
            dpup = {
                x = 0,
                y = -1,
                key = "up"
            },
            dpdown = {
                x = 0,
                y = 1,
                key = "down"
            },
            dpleft = {
                x = -1,
                y = 0,
                key = "left"
            },
            dpright = {
                x = 1,
                y = 0,
                key = "right"
            }
        },
        reserved = { guide = true },
        physical = {
            keypressed = true,
            mousepressed = true,
            mousemoved = true,
            wheelmoved = true
        },
        fallback = "xbox",
        platforms = {
            {
                id = "playstation",
                vendor = 0x054C,
                names = { "playstation", "dualsense", "dualshock", "ps%d", "sony" }
            },
            {
                id = "nintendo",
                vendor = 0x057E,
                names = { "nintendo", "joy%-con", "switch", "pro controller" }
            },
            {
                id = "steam",
                vendor = 0x28DE,
                names = { "steam deck" }
            }
        },
        grid = { editor = true, puzzle = true },
        keyboard = {
            key = { size = 36, gap = 4 },
            font = 16,
            pad = 12,
            margin = 12,
            start = "g",
            shifted = {
                ["1"] = "!",
                ["2"] = "@",
                ["3"] = "#",
                ["4"] = "$",
                ["5"] = "%",
                ["6"] = "^",
                ["7"] = "&",
                ["8"] = "*",
                ["9"] = "(",
                ["0"] = ")",
                ["-"] = "_",
                ["="] = "+",
                [";"] = ":",
                ["'"] = "\"",
                [","] = "<",
                ["."] = ">",
                ["/"] = "?"
            },
            rows = {
                { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "=", { "Bksp", "backspace", 2 } },
                { "q", "w", "e", "r", "t", "y", "u", "i", "o", "p", "[", "]", { "Done", "done", 2 } },
                { "a", "s", "d", "f", "g", "h", "j", "k", "l", ";", "'", { "Shift", "shift", 3 } },
                { "z", "x", "c", "v", "b", "n", "m", ",", ".", "/", { "Space", "space", 4 } }
            }
        }
    }
}
