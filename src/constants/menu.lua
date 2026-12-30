local info = require("src/constants/version").version

local function percent(value)
    return value .. "%"
end

local rows = {
    font = { text = 24 },
    reset = {
        texture = "rotator_180",
        size = 40,
        margin = 24
    },
    row = {
        width = 640,
        height = 48,
        gap = 12,
        bottom = 24,
        heading = 32,
        reset = 28,
        pad = 16,
        margin = 16
    },
    bar = {
        height = 88,
        side = 180
    },
    tab = {
        height = 40,
        pad = 16,
        gap = 8,
        font = 16,
        drop = 2,
        icon = { size = 20, gap = 8 }
    },
    tabs = {
        { title = "General", icon = "tab_general", scene = "options", page = "main" },
        { title = "Graphics", icon = "tab_graphics", scene = "options", page = "graphics" },
        { title = "Audio", icon = "tab_audio", scene = "options", page = "audio" },
        { title = "Keybinds", icon = "tab_keybinds", scene = "keybinds" },
        { title = "Controller", icon = "tab_controller", scene = "options", page = "input" },
        { title = "Controller Binds", icon = "tab_binds", scene = "binds" }
    },
    steps = { q = -1, e = 1 },
    detail = {
        width = 300,
        min = 480,
        gap = 16,
        pad = 16,
        font = { title = 24, text = 16 }
    }
}

local function page(list)
    for _, row in ipairs(list) do
        row.inert = row.kind == "heading"
        row.height = row.inert and rows.row.heading or rows.row.height
    end
    return { rows = list }
end

local options = {
    main = "main",
    steps = { left = -1, right = 1 },
    reset = {
        title = "Reset",
        description = "Restores the options on this tab to their defaults.",
        prompt = {
            title = "Reset Options",
            message = "Restore this tab's options to their defaults?",
            confirm = "Reset"
        }
    },
    link = {
        arrow = 40,
        gap = 12,
        none = "None",
        enabled = "%d enabled",
        failed = "%d failed",
        conflicts = "%d conflicting"
    },
    slider = {
        min = 60,
        gap = 16,
        track = 4,
        handle = { width = 8, height = 22 }
    },
    choice = {
        width = 240,
        arrow = 40,
        values = { false, true },
        names = { "Off", "On" },
        list = {
            height = 32,
            indent = 24,
            arrow = 20,
            font = 16
        }
    }
}
options.pages = {
    main = page({
        {
            title = "Content",
            kind = "heading"
        },
        {
            title = "Texture Packs",
            description = "Enable, disable, and reorder your texture packs.",
            kind = "link",
            scene = "packs",
            source = "texturePacks"
        },
        {
            title = "Mods",
            description = "Enable, disable, and reorder your mods.",
            kind = "link",
            scene = "mods",
            source = "mods"
        },
        {
            title = "Simulation",
            kind = "heading"
        },
        {
            key = "tickSpeed",
            title = "Tick Speed",
            description = "The rate at which the simulator steps.",
            kind = "slider",
            min = 1,
            max = 128,
            format = function(value) return value == 1 and "1 tick/s" or value .. " ticks/s" end
        },
        {
            title = "Other",
            kind = "heading"
        },
        {
            key = "exportK3",
            title = "Export as K3",
            description = "Exports contraptions using K3 first, unless a cell, property, or marker is used in the contraption that it does not support.",
            kind = "toggle"
        },
        {
            key = "checkUpdates",
            title = "Check for Updates",
            description = "Checks GitHub for a newer release upon launch.",
            kind = "toggle"
        },
        {
            key = "debug",
            title = "Debug Mode",
            description = "Shows developer tools, overlays, and useful debugging statistics.",
            kind = "toggle"
        }
    }),
    graphics = page({
        {
            title = "Display",
            kind = "heading"
        },
        {
            key = "fullscreen",
            title = "Fullscreen",
            description = "Toggles fullscreen mode.",
            kind = "toggle"
        },
        {
            key = "vsync",
            title = "VSync",
            description = "Syncs the framerate to your display's refresh rate to prevent screen tearing.",
            kind = "toggle"
        },
        {
            key = "uiScale",
            title = "UI Scale",
            description = "The scale of the interface.",
            kind = "slider",
            min = 50,
            max = 200,
            deferred = true,
            format = percent
        },
        {
            key = "showFps",
            title = "Show FPS",
            description = "Displays the frame rate on screen within the Editor.",
            kind = "toggle"
        },
        {
            title = "Effects",
            kind = "heading"
        },
        {
            key = "animatedBackground",
            title = "Animated Background",
            description = "Animates the grid background behind menus like this one.",
            kind = "toggle"
        },
        {
            key = "cellAnimation",
            title = "Cell Animation",
            description = "Animates cell movement and rotation.",
            kind = "toggle"
        },
        {
            key = "cellShadows",
            title = "Cell Shadows",
            description = "Draws shadows under cells.",
            kind = "toggle"
        },
        {
            key = "explosions",
            title = "Explosions",
            description = "Draws particles when cells explode.",
            kind = "toggle"
        },
        {
            title = "Zoom",
            kind = "heading"
        },
        {
            key = "animationZoom",
            title = "Animation Zoom",
            description = "Cells stop being animated when zoomed out past this level.",
            kind = "slider",
            min = 0,
            max = 100,
            format = percent,
            over = "flatZoom"
        },
        {
            key = "shadowZoom",
            title = "Shadow Zoom",
            description = "Shadows stop being drawn when zoomed out past this level.",
            kind = "slider",
            min = 0,
            max = 100,
            format = percent
        },
        {
            key = "flatZoom",
            title = "Detail Zoom",
            description = "Cells are drawn as flat colors when zoomed out past this level. It can't be higher than Animation Zoom.",
            kind = "slider",
            min = 0,
            max = 100,
            format = percent,
            under = "animationZoom"
        }
    }),
    input = page({
        {
            title = "Cursor",
            kind = "heading"
        },
        {
            key = "cursorSpeed",
            title = "Cursor Speed",
            description = "How fast the stick moves the cursor.",
            kind = "slider",
            min = 50,
            max = 200,
            format = percent
        },
        {
            key = "cursorSnap",
            title = "Cursor Snapping",
            description = "Settles the cursor onto the middle of a cell when the stick is let go.",
            kind = "toggle"
        },
        {
            title = "Feedback",
            kind = "heading"
        },
        {
            key = "rumble",
            title = "Vibration",
            description = "How strongly the controller vibrates.",
            kind = "slider",
            min = 0,
            max = 100,
            format = percent
        },
        {
            key = "buttonHints",
            title = "Button Prompts",
            description = "Shows what each button does while a controller is in use.",
            kind = "toggle"
        },
        {
            key = "buttonIcons",
            title = "Button Icons",
            description = "Which controller's buttons are drawn. Auto follows the one in use.",
            kind = "choice",
            values = { "auto", "xbox", "playstation", "nintendo", "steam" },
            names = { "Auto", "Xbox", "PlayStation", "Nintendo", "Steam Deck" }
        }
    }),
    audio = page({
        {
            title = "Volume",
            kind = "heading"
        },
        {
            key = "musicVolume",
            title = "Music Volume",
            description = "The volume of the music.",
            kind = "slider",
            min = 0,
            max = 100,
            format = percent
        },
        {
            key = "sfxVolume",
            title = "SFX Volume",
            description = "The volume of sound effects.",
            kind = "slider",
            min = 0,
            max = 100,
            format = percent
        },
        {
            title = "Playback",
            kind = "heading"
        },
        {
            key = "musicSpeed",
            title = "Music Speed",
            description = "The playback speed of the music.",
            kind = "slider",
            min = 50,
            max = 200,
            format = percent
        }
    })
}

return {
    menu = {
        title = {
            lines = { "CelLove", "Machine" },
            logo = { scale = 0.85, gap = 16 },
            bob = { speed = 2, height = 10 },
            y = 0.28,
            font = {
                min = 32,
                max = 64,
                step = 8,
                width = 12,
                height = 8
            }
        },
        button = {
            size = 100,
            gap = 56,
            y = 0.64,
            font = 16,
            label = { gap = 20 },
            list = {
                {
                    id = "sandbox",
                    folder = "cells",
                    texture = "mover",
                    title = "Sandbox",
                    scene = "contraptions"
                },
                {
                    id = "puzzles",
                    folder = "ui",
                    texture = "puzzle",
                    title = "Puzzles",
                    scene = "puzzles"
                },
                {
                    id = "options",
                    folder = "ui",
                    texture = "settings",
                    title = "Options",
                    scene = "options"
                }
            }
        },
        splash = {
            size = 20,
            shadow = 2,
            color = 0xFFE94D,
            angle = -0.2,
            pulse = { speed = 5, amount = 0.06 },
            list = {
                "push! push! push!",
                "debloated!",
                "CMMM+MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
                "quack!",
                "yes, it's written in Lua.",
                "a full rewrite of CelLua!",
                "powered by Love2D!",
                "cells... they're everywhere!",
                "thank you Sam Hogan!",
                "feel free to contribute!",
                "tick tock, tick tock!",
                "i wonder if you can build a computer with this",
                "hmm... what does this cell do?",
                "it's like Minecraft redstone!",
                "machine? engine? simulator?",
                "infinite possibilities!",
                "yippee kyyay!",
                "fast!",
                "batteries ARE included :)",
                "moddable!",
                "behold the funcularity"
            }
        },
        credits = {
            button = {
                size = 40,
                margin = 12,
                alpha = { idle = 0.5, hover = 0.75 },
                title = "Credits",
                description = "See developers and contributors."
            },
            panel = {
                width = 440,
                pad = 28,
                gap = 16,
                row = 48,
                logo = 40,
                dim = 0.6,
                cap = 0.875,
                font = {
                    title = 32,
                    role = 14,
                    name = 20,
                    hint = 12
                }
            },
            title = "Credits",
            hint = "Click anywhere to close",
            entries = {
                { role = "Programming", name = "troptopreal" },
                { role = "UI Design", name = "troptopreal" },
                { role = "Textures", name = "KyYay" },
                { role = "Music/SFX", name = "KyYay" },
                { role = "Cell Machine", name = "Sam Hogan" }
            }
        },
        version = {
            text = {
                number = "v" .. info.number,
                build = "build " .. info.build,
                outdated = "Update available: v%s"
            },
            font = 12,
            margin = 12,
            alpha = { number = 0.7, build = 0.4, warning = 0.9 }
        },
        discord = {
            size = 40,
            gap = 8,
            alpha = { idle = 0.5, hover = 0.75 },
            title = "Discord",
            description = "Join our Discord server!",
            url = "https://discord.gg/sgyE9DmZXP"
        },
        quit = {
            size = 40,
            margin = 12,
            alpha = { idle = 0.5, hover = 0.75 },
            title = "Quit",
            description = "Closes the game."
        }
    },

    rows = rows,
    options = options,

    selector = {
        title = { text = "Contraptions", size = 40 },
        width = 580,
        margin = 16,
        gap = 12,
        top = {
            ratio = 0.16,
            min = 64,
            room = 320
        },
        bar = {
            size = 40,
            gap = 8,
            group = 16,
            inset = 8,
            font = 16
        },
        row = {
            height = 80,
            pad = 16,
            icon = 40,
            lineGap = 6,
            font = { name = 20, detail = 16 }
        },
        icons = { valid = "mover", invalid = "trash", missing = "ghost" },
        buttons = {
            {
                id = "new",
                group = 1,
                folder = "ui",
                texture = "add",
                title = "New",
                description = "Creates a new contraption."
            },
            {
                id = "import",
                group = 1,
                folder = "cells",
                texture = "generator",
                rotation = math.pi / 2,
                title = "Import",
                description = "Imports a contraption from the clipboard."
            },
            {
                id = "folder",
                group = 1,
                folder = "ui",
                texture = "folder",
                title = "Folder",
                description = "Opens the contraptions folder."
            },
            {
                id = "open",
                group = 2,
                folder = "cells",
                texture = "mover",
                title = "Open",
                description = "Opens the selected contraption."
            },
            {
                id = "puzzle",
                group = 2,
                folder = "ui",
                texture = "puzzle",
                title = "Load as Puzzle",
                description = "Plays the selected contraption as a puzzle."
            },
            {
                id = "rename",
                group = 2,
                folder = "ui",
                texture = "pencil",
                title = "Rename",
                description = "Renames the selected contraption."
            },
            {
                id = "export",
                group = 2,
                folder = "cells",
                texture = "generator",
                rotation = -math.pi / 2,
                title = "Export",
                description = "Copies the selected contraption to the clipboard."
            },
            {
                id = "delete",
                group = 2,
                folder = "cells",
                texture = "trash",
                title = "Delete",
                description = "Deletes the selected contraption."
            }
        },
        text = {
            empty = "Nothing to show here...",
            invalid = "Unreadable file",
            detail = "%dx%d grid - %d cells",
            date = "%d/%m/%Y %H:%M",
            count = { one = "%d contraption", other = "%d contraptions" },
            width = "Width",
            height = "Height",
            border = "Border",
            new = {
                title = "New Contraption",
                message = "Name your contraption.",
                confirm = "Create"
            },
            import = {
                title = "Import Contraption",
                message = "Name the imported contraption.",
                confirm = "Import"
            },
            rename = {
                title = "Rename Contraption",
                message = "Enter a new name.",
                confirm = "Rename"
            },
            delete = {
                title = "Delete Contraption",
                message = "Delete \"%s\"? This can't be undone.",
                confirm = "Delete"
            },
            missing = {
                title = "Missing Cells",
                message = "This contraption uses cells from mods that aren't loaded (%s). Editing or saving it will permanently erase those cells.",
                confirm = "Open"
            },
            toast = {
                imported = "Imported \"%s\"",
                renamed = "Renamed \"%s\" to \"%s\"",
                copied = "Copied \"%s\" to the clipboard",
                deleted = "Deleted \"%s\"",
                saved = "Saved \"%s\"",
                notSaved = "Couldn't save \"%s\"",
                saveFailed = "Couldn't write the file."
            }
        }
    }
}
