return {
    binds = {
        prefix = "gamepad.",
        held = ".hold",
        reset = {
            title = "Reset",
            description = "Restores every controller bind to its default.",
            prompt = {
                title = "Reset Controller Binds",
                message = "Restore all controller binds to their defaults?",
                confirm = "Reset"
            }
        },
        restore = {
            title = "Reset",
            description = "Restores this controller bind to its default."
        },
        icon = 28,
        hold = {
            text = "Hold",
            font = 16,
            gap = 6
        },
        conflict = "Also used by: %s",
        capture = {
            time = 2,
            hold = 0.5,
            icon = 80,
            slot = 112,
            corner = { length = 16, width = 3 },
            pulse = { speed = 4, size = 3 },
            bar = { width = 160, height = 4 },
            cancel = { button = "dpad", icon = 20, gap = 6 },
            text = {
                idle = "Tap or hold a button",
                tap = "Tap",
                hold = "Hold",
                cancel = "Cancel"
            }
        },
        contexts = {
            menu = { "select", "back", "remove", "confirm", "tabPrev", "tabNext" },
            editor = { "place", "erase", "undo", "reset", "rotateCCW", "rotateCW", "cellWheel", "toolWheel", "edit", "pick", "zoomOut", "zoomIn", "toggle", "step", "library", "save", "screenshot", "pause" },
            puzzle = { "place", "toggle", "step", "reset", "zoomOut", "zoomIn", "screenshot", "pause" },
            playing = { "move", "fire", "click", "zoomOut", "zoomIn", "toggle", "reset", "pause" },
            wheel = { "cancel" },
            keyboard = { "type", "backspace", "space", "shift", "caretLeft", "caretRight", "done" }
        },
        list = {
            {
                id = "place",
                group = "Editing",
                title = "Place / Grab",
                description = "Places the selected cell, or grabs one in a puzzle.",
                button = "a",
                mouse = 1,
                hint = "Place"
            },
            {
                id = "erase",
                group = "Editing",
                title = "Erase",
                description = "Removes the cell under the cursor.",
                button = "x",
                mouse = 2,
                hint = "Erase"
            },
            {
                id = "pick",
                group = "Editing",
                title = "Pick Cell",
                description = "Selects the cell under the cursor.",
                button = "leftstick",
                mouse = 3,
                hint = "Pick"
            },
            {
                id = "undo",
                group = "Editing",
                title = "Undo / Cancel",
                description = "Cancels the selection, or reverts the last change.",
                button = "b",
                cancel = true,
                hint = "Undo"
            },
            {
                id = "rotateCCW",
                group = "Editing",
                title = "Rotate Counterclockwise",
                description = "Rotates the selected cell counterclockwise.",
                button = "leftshoulder",
                hint = "Rotate"
            },
            {
                id = "rotateCW",
                group = "Editing",
                title = "Rotate Clockwise",
                description = "Rotates the selected cell clockwise.",
                button = "rightshoulder",
                hint = "Rotate"
            },
            {
                id = "cellWheel",
                group = "Editing",
                title = "Cell Wheel",
                description = "Opens the cell wheel.",
                button = "leftshoulder",
                hold = true,
                wheel = "cells",
                hint = "Cells"
            },
            {
                id = "toolWheel",
                group = "Editing",
                title = "Tool Wheel",
                description = "Opens the tool wheel.",
                button = "rightshoulder",
                hold = true,
                wheel = "tools",
                hint = "Tools"
            },
            {
                id = "edit",
                group = "Editing",
                title = "Edit Cell",
                description = "Edits the properties of the cell under the cursor.",
                button = "rightstick",
                hint = "Edit"
            },
            {
                id = "library",
                group = "Editing",
                title = "Cell Library",
                description = "Opens the cell library.",
                button = "back",
                hint = "Library"
            },
            {
                id = "toggle",
                group = "Simulation",
                title = "Play / Pause",
                description = "Runs or pauses the simulation.",
                button = "y",
                hint = "Play"
            },
            {
                id = "step",
                group = "Simulation",
                title = "Step Crank",
                description = "Spin the left stick to step forward or back.",
                button = "y",
                hold = true,
                crank = true,
                hint = "Crank"
            },
            {
                id = "reset",
                group = "Simulation",
                title = "Reset",
                description = "Restores the grid to before the simulation started.",
                button = "b",
                hold = true,
                hint = "Reset"
            },
            {
                id = "fire",
                group = "Players",
                title = "Fire",
                description = "Makes player cells fire.",
                button = "a",
                key = "return",
                hint = "Fire"
            },
            {
                id = "click",
                group = "Players",
                title = "Click",
                description = "Clicks the cell under the cursor.",
                button = "x",
                mouse = 1,
                hint = "Click"
            },
            {
                id = "zoomOut",
                group = "View",
                title = "Zoom Out",
                description = "Zooms out.",
                button = "lefttrigger",
                zoom = -1,
                hint = "Zoom"
            },
            {
                id = "zoomIn",
                group = "View",
                title = "Zoom In",
                description = "Zooms in.",
                button = "righttrigger",
                zoom = 1,
                hint = "Zoom"
            },
            {
                id = "screenshot",
                group = "General",
                title = "Screenshot",
                description = "Saves a screenshot of the grid.",
                button = "back+start"
            },
            {
                id = "save",
                group = "General",
                title = "Save",
                description = "Saves the contraption.",
                button = "leftstick+rightstick"
            },
            {
                id = "pause",
                group = "General",
                title = "Menu",
                description = "Opens the pause menu.",
                button = "start",
                key = "escape",
                hint = "Menu"
            },
            {
                id = "select",
                button = "a",
                fixed = true,
                mouse = 1,
                hint = "Select"
            },
            {
                id = "back",
                button = "b",
                fixed = true,
                key = "escape",
                hint = "Back"
            },
            {
                id = "remove",
                button = "x",
                fixed = true,
                mouse = 2
            },
            {
                id = "confirm",
                button = "start",
                fixed = true,
                key = "return"
            },
            {
                id = "tabPrev",
                button = "leftshoulder",
                fixed = true,
                key = "q"
            },
            {
                id = "tabNext",
                button = "rightshoulder",
                fixed = true,
                key = "e"
            },
            {
                id = "move",
                button = "leftmove",
                fixed = true,
                hint = "Move"
            },
            {
                id = "cancel",
                button = "b",
                fixed = true,
                radial = "cancel",
                hint = "Cancel"
            },
            {
                id = "type",
                button = "a",
                fixed = true,
                keyboard = "press",
                hint = "Type"
            },
            {
                id = "backspace",
                button = "b",
                fixed = true,
                key = "backspace",
                hint = "Erase"
            },
            {
                id = "space",
                button = "y",
                fixed = true,
                text = " ",
                hint = "Space"
            },
            {
                id = "shift",
                button = "leftstick",
                fixed = true,
                keyboard = "shift",
                hint = "Shift"
            },
            {
                id = "caretLeft",
                button = "leftshoulder",
                fixed = true,
                key = "left",
                hint = "Caret"
            },
            {
                id = "caretRight",
                button = "rightshoulder",
                fixed = true,
                key = "right",
                hint = "Caret"
            },
            {
                id = "done",
                button = "start",
                fixed = true,
                keyboard = "close",
                hint = "Done"
            }
        }
    }
}
