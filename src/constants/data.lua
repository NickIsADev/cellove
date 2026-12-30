local toolbar = require("src/constants/toolbar").toolbar
local markers = require("src/constants/markers").markers

local hues = {}
for _, preset in ipairs(markers.presets) do
    hues[preset.id] = preset.color
end

return {
    settings = {
        path = "settings.cfg",
        defaults = {
            tickSpeed = 5,
            fullscreen = false,
            vsync = true,
            uiScale = 100,
            showFps = true,
            animatedBackground = true,
            cellAnimation = true,
            cellShadows = true,
            explosions = true,
            animationZoom = 30,
            shadowZoom = 30,
            flatZoom = 8,
            musicVolume = 50,
            musicSpeed = 100,
            sfxVolume = 70,
            checkUpdates = true,
            classicOnly = false,
            exportK3 = false,
            debug = false,
            cursorSpeed = 100,
            cursorSnap = true,
            rumble = 70,
            buttonHints = true,
            buttonIcons = "auto",
            packs = "",
            mods = "",
            toolbar = table.concat(toolbar.layout, ","),
            seen = ""
        }
    },

    contraptions = {
        root = "contraptions",
        extension = ".cellove",
        pattern = "^(.+)%.[cC][eE][lL][lL][oO][vV][eE]$",
        prefix = { raw = "cl0:", deflate = "cl1:" },
        compression = "deflate",
        level = 9,
        alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$%()*+-;=?@^_{|}~,./:",
        kinds = markers.kinds,
        colorFlag = 64,
        turnFlag = 128,
        alignFlag = 256,
        rotated = { arrow = true, diagonal_arrow = true },
        custom = { code = 63, kinds = {} },
        maxName = 40,
        forbidden = "[\\/:*?\"<>|%c]",
        defaultName = "Contraption",
        importName = "Imported Contraption",
        errors = {
            prefix = "That's not a CelLove contraption.",
            corrupt = "Oh no! The contraption data is corrupted.",
            empty = "There's nothing in your clipboard to import.",
            unreadable = "The file couldn't be read."
        }
    },

    k3 = {
        prefix = "K3",
        borders = { 1, 41, 12, 205, 51, 141, 150, 151, 152, 126, 176, 428, 929, 930, 1186, 931, 932, 1156, 1171, 933, 934, 1174, 938, 939, 940, 941 },
        alphabet = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!$%&+-.=?^{}/#_*':,@~|",
        markers = {
            [117] = "x",
            [118] = "warning",
            [119] = "check",
            [120] = "question",
            [121] = "arrow",
            [122] = "diagonal_arrow",
            [680] = "exclamation",
            [681] = "stop",
            [682] = "like",
            [683] = "dislike",
            [708] = "label"
        },
        label = "?",
        layers = { foreground = 0, overlay = 1 },
        held = { property = "stored", id = 1, rotation = 2 },
        placeables = {
            { id = "placeable", color = hues.white },
            { id = "placeableW", color = hues.white },
            { id = "placeableR", color = hues.red },
            { id = "placeableO", color = hues.orange },
            { id = "placeableY", color = hues.yellow },
            { id = "placeableG", color = hues.green },
            { id = "placeableC", color = hues.cyan },
            { id = "placeableB", color = hues.blue },
            { id = "placeableP", color = hues.purple }
        },
        compression = "zlib",
        tokens = { layer = "\\", placeable = "]", property = "[", quote = "<", wide = "(", long = ")" }
    },

    stamps = {
        root = "stamps",
        width = 560,
        height = 520,
        margin = 24,
        pad = 12,
        gap = 8,
        dim = 0.6,
        font = { title = 22, empty = 20 },
        folder = {
            size = 40,
            title = "Stamps Folder",
            description = "Opens the stamps folder."
        },
        exit = {
            size = 40,
            title = "Close",
            description = "Closes the stamps menu."
        },
        row = {
            height = 64,
            pad = 12,
            icon = 32,
            delete = 32,
            lineGap = 4,
            font = { name = 18, detail = 14 }
        },
        text = {
            title = "Stamps",
            empty = "No stamps yet...",
            invalid = "Unreadable file",
            detail = "%dx%d grid - %d cells",
            remove = { title = "Delete", description = "Deletes the stamp." },
            delete = {
                title = "Delete Stamp",
                message = "Delete \"%s\"? This can't be undone.",
                confirm = "Delete"
            }
        }
    },

    progress = { path = "progress.txt" }
}
