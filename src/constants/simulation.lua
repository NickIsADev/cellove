return {
    directions = {
        [0] = {1, 0},  -- right
        [1] = {0, 1},  -- down
        [2] = {-1, 0}, -- left
        [3] = {0, -1}  -- up
    },

    directionNames = { [0] = "right", "down", "left", "up" },

    ring = {
        { 1, 0 }, { 1, 1 }, { 0, 1 }, { -1, 1 }, { -1, 0 }, { -1, -1 }, { 0, -1 }, { 1, -1 }
    },

    flip = {
        reflections = {
            [0] = { 1, 0, 0, -1 },
            [1] = { 0, 1, 1, 0 },
            [2] = { -1, 0, 0, 1 },
            [3] = { 0, -1, -1, 0 }
        },
        shift = { straight = 2, diagonal = 1, antidiagonal = 3 }
    },

    simulator = {
        history = {
            budget = 200000,
            min = 2,
            max = 64,
            seeds = 1000000000
        },
        subticks = {
            "thawer",
            "freezer",
            "effectGiver",
            "effectRemover",
            "goo",
            "pipe",
            "trueGear",
            "dumpster",
            "superTimewarper",
            "timewarper",
            "worm",
            "transformer",
            "midas",
            "superMirror",
            "mirror",
            "curvedMirror",
            "crystalX",
            "crystalDiagonal",
            "crystalY",
            "gem",
            "cyclerCW",
            "cyclerCCW",
            "superIntaker",
            "intaker",
            "memoryGenerator",
            "shifter",
            "hyperGenerator",
            "superGenerator",
            "generator",
            "memoryReplicator",
            "superReplicator",
            "replicator",
            "maker",
            "recursor",
            "perpetual",
            "superFlipper",
            "flipper",
            "superRotator",
            "rotator",
            "spin",
            "flipGear",
            "gearCW",
            "gearCCW",
            "gear180",
            "gearRNG",
            "orbiter",
            "superRedirector",
            "redirector",
            "orientator",
            "inertia",
            "vacuum",
            "superImpulsor",
            "timeImpulse",
            "timeImpulsor",
            "impulsor",
            "grapulsor",
            "superFan",
            "fan",
            "randulsor",
            "superRepulsor",
            "timeRepulse",
            "timeRepulsor",
            "repulsor",
            "magnetX",
            "magnetY",
            "driller",
            "puller",
            "trawler",
            "grabber",
            "thruster",
            "superMover",
            "mover",
            "slicer",
            "nudger",
            "sentry",
            "player",
            "drag",
            "fearful",
            "gravity",
            "gate",
            "coinExtractor",
            "spread",
            "decay",
            "settlestorage",
            "compel"
        },
        passes = { 0, 2, 3, 1 },
        axes = {
            [0] = 0,   -- horizontal
            [2] = 1.5, -- diagonal
            [3] = 0.5, -- diagonal
            [1] = 1    -- vertical
        },
        corners = {
            [0] = 3.5,
            [2] = 1.5,
            [3] = 0.5,
            [1] = 2.5
        },
        sweeps = {
            straight = {
                [0] = {
                    x = 1,
                    y = -1,
                    columns = true
                },
                [2] = {
                    x = -1,
                    y = -1,
                    columns = true
                },
                [3] = { x = 1, y = -1 },
                [1] = { x = 1, y = 1 }
            },
            diagonal = {
                [0] = { x = 1, y = -1 },
                [2] = { x = -1, y = 1 },
                [3] = { x = 1, y = 1 },
                [1] = { x = -1, y = -1 }
            }
        },
        scan = 3,
        controls = {
            { direction = 0, keys = { "d", "right" } },
            { direction = 2, keys = { "a", "left" } },
            { direction = 3, keys = { "w", "up" } },
            { direction = 1, keys = { "s", "down" } }
        },
        fire = { "z", "return", "kpenter" },
        chunk = { size = 16, stride = 65536 },
        budget = 0.006,
        hops = 100,
        crossings = 5,
        flushes = 5,
        interval = 0.2
    },

    grid = {
        default = { width = 25, height = 25 },
        border = "wall",
        layers = { "background", "foreground", "overlay" },
        layer = "foreground",
        limits = { min = 1, max = 500 },
        tile = 40
    },

    camera = {
        speed = 600,
        ease = 8,
        threshold = 4,
        zoom = {
            default = 1,
            step = 1.25,
            min = 0.02,
            max = 10,
            ease = 15,
            settle = 0.001
        }
    }
}
