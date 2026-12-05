Every `.lua` file in a mod's `cells` folder is registered as a cell. Folders named `abstract` are skipped, so they can hold base classes. Classes can also be registered from code with [`api.cells.add`](API-Reference#apicellsaddclass).

## Contents

- [A minimal cell](#a-minimal-cell)
- [Categories](#categories)
- [Properties](#properties)
- [Subticks](#subticks)
- [Common patterns](#common-patterns)
- [Inheriting](#inheriting)
- [Layers](#layers)
- [Talking to other cells](#talking-to-other-cells)

## A minimal cell

`mods/mymod/cells/Eraser.lua`

```lua
local BaseCell = require("content/cells/abstract/BaseCell")

local Eraser = setmetatable({
    name = "eraser",
    title = "Eraser",
    description = "Deletes the cells around it every tick.",
    categories = { "machines" },
    subtick = { "generator" }
}, { __index = BaseCell })
Eraser.__index = Eraser

function Eraser:update()
    self:neighbors(1, function(cell)
        if cell then cell:kill() end
    end)
end

return Eraser
```

This registers `mymod:eraser`. It updates in subtick `9` and removes whatever is on the four tiles around it.

> [!TIP]
> Everything a cell can define is listed on the [BaseCell](BaseCell) page.

## Categories

`categories` takes one or more IDs. A category can be named anything. It does not have to match the mod ID.

| ID | resolves to |
| --- | --- |
| `"movers"` | built-in category |
| `"machines"` | `mymod:machines`, added by this mod with `api.categories.add` |
| `"othermod:machines"` | another mod's category, by full ID |

> [!IMPORTANT]
> A category that does not exist is an error, and the mod fails to load.

### Subcategories

A category can be listed under another one with `parent`, which takes the parent's full ID. Cells in a subcategory also show up in its parent, so a cell only needs to name the most specific category. Name the parent as well to also list the cell in the parent's own row.

```lua
api.categories.add({
    id = "drills",
    title = "Drills",
    icon = "mymod/drill",
    parent = "movers"
})
```

## Properties

Properties show up in the property panel and are saved with contraptions. The type of `default` sets the kind.

```lua
properties = {
    { id = "range", title = "Range", default = 8, min = 1, max = 32 },
    { id = "loud", title = "Loud", default = false },
    { id = "label", title = "Label", default = "hi", limit = 16 }
}
```

| type of `default` | input | requires |
| --- | --- | --- |
| `number` | stepper | `min` and `max`. `min` is at least 0 and `default` is between them. Add `swatches`, a list of hex colors, to pick by color swatch instead. The value is the 1-based position in the list. Add `names`, a table from value to text, to show a name instead of the number, like `{ [0] = "Off" }`. When every value from `min` to `max` has a name, the input becomes a dropdown, so use it for modes so nobody has to know what the numbers mean. Add `icons = true` to show each option's `preview` texture in the dropdown |
| `boolean` | toggle | nothing |
| `string` | text field | `limit`, the maximum length |
| `table` | none | an empty table as `default`. holds a cell as `{ class, rotation, props }`, like Storage does |

Read values from `self.props`:

```lua
function Eraser:update()
    if self.props.loud then print(self.props.label) end
end
```

## Subticks

A tick runs its subticks in ascending order, and a cell's `update` runs in the subticks listed in its `subtick`. Use the names of the built-in subticks, like `subtick = { "mover" }`, to run alongside them. A name stands for its position in the list below, starting at `0`, so a number works too, and only the order matters: `34.5` runs after movers and before nudgers without renumbering anything.

| subtick | cells |
| --- | --- |
| `thawer` | thawers |
| `freezer` | freezers |
| `effectGiver` | effect givers |
| `effectRemover` | perpetual stoppers |
| `goo` | where goo freezes its cells |
| `pipe` | pipes |
| `trueGear` | true gears |
| `dumpster` | dumpsters, cross dumpsters |
| `superTimewarper`, `timewarper` | super timewarpers, timewarpers |
| `worm` | worms |
| `transformer` | transformers, transmutators |
| `midas` | midas |
| `superMirror`, `mirror`, `curvedMirror` | super mirrors, mirrors, curved mirrors |
| `crystalX`, `crystalDiagonal`, `crystalY` | crystals along the horizontal axis, along the diagonals, along the vertical axis |
| `gem` | gems |
| `cyclerCW`, `cyclerCCW` | clockwise cyclers, counter-clockwise cyclers (paracyclers use both) |
| `superIntaker`, `intaker` | super intakers, intakers |
| `memoryGenerator` | memory generators |
| `shifter` | shifters |
| `hyperGenerator` | hyper generators, supra generators |
| `superGenerator` | super generators |
| `generator` | generators, physical generators |
| `memoryReplicator` | memory replicators |
| `superReplicator` | super replicators |
| `replicator` | replicators |
| `maker`, `recursor` | makers, recursors |
| `perpetual` | where perpetual rotations and flips are applied |
| `superFlipper`, `flipper` | super flippers, flippers |
| `superRotator`, `rotator`, `spin` | super rotators, rotators, the spin of rotator movers |
| `flipGear` | flip gears |
| `gearCW`, `gearCCW`, `gear180`, `gearRNG` | clockwise gears, counter-clockwise gears, 180 gears, random gears |
| `orbiter` | sawblade orbiters |
| `superRedirector`, `redirector` | super redirectors, redirectors |
| `orientator` | orientators and aligners |
| `inertia` | inertia |
| `vacuum`, `superImpulsor` | vacuums, super impulsors |
| `timeImpulse`, `timeImpulsor` | where time impulsors' countdowns run out, time impulsors |
| `impulsor`, `grapulsor` | impulsors, grapulsors |
| `superFan`, `fan` | super fans, fans |
| `randulsor`, `superRepulsor` | randulsors, super repulsors |
| `timeRepulse`, `timeRepulsor` | where time repulsors' countdowns run out, time repulsors |
| `repulsor` | repulsors, crush repulsors |
| `magnetX`, `magnetY` | magnets, split by axis |
| `puller` | pullers, advancers, luggers, hoisters |
| `trawler` | trawlers |
| `grabber` | grabbers, heavers |
| `thruster` | thrusters, skewers |
| `superMover` | super movers, super crushers |
| `mover` | movers, birds, the push of rotator movers |
| `slicer` | tunnellers |
| `nudger` | nudgers, missiles, CelLoves |
| `sentry` | sentries and turrets |
| `player` | players |
| `drag` | input pushables and input sliders |
| `fearful` | fearful enemies, fearful allies |
| `gravity` | where gravity pulls its cells, one direction per pass |
| `gate` | gates |
| `coinExtractor` | coin extractors |
| `spread`, `decay` | life, split into spreading and dying |
| `settlestorage` | settlestorages |
| `compel` | where compelled cells die, and goo wears off |

## Common patterns

Most cells override one or two methods. These are the usual ones, taken from the built-in cells.

| you want a cell that | use |
| --- | --- |
| acts every tick | `subtick` and `update` |
| moves on its own | `drive`, `directional` and `update` with `push` |
| deletes what moves into it | `eats` |
| can only be pushed in some directions | `pushable` |
| helps or resists pushes | `force` |
| looks different when flipped | `twin`, or `faces` when only the rotation changes |
| reacts to being swapped by a mirror | `swapped` |
| must run row by row, like gears | `sweep` |

**Deletes cells that move into it**, like Trash:

```lua
function Trash:eats()
    return true
end
```

**Pushes itself forward every tick**, like Mover:

```lua
local Mover = setmetatable({
    name = "mover",
    subtick = { "mover" },
    drive = { push = true, pull = true },
    directional = true
}, { __index = BaseCell })
Mover.__index = Mover

function Mover:update()
    self:push()
end
```

**Resists being pushed**, like Weight:

```lua
function Weight:force()
    return -1
end
```

## Inheriting

A cell can inherit from any cell, including built-in ones. This one is a Mover that counts its updates and shows the number on its sprite.

```lua
local Mover = require("content/cells/movers/Mover")

local Counter = setmetatable({
    name = "counter",
    title = "Counter",
    description = "A mover that shows how many times it has updated.",
    categories = { "movers" }
}, { __index = Mover })
Counter.__index = Counter

function Counter:update()
    Mover.update(self)
    self.ticks = (self.ticks or 0) + 1
end

function Counter:draw(renderer, ...)
    Mover.draw(self, renderer, ...)
    renderer:drawTag(self.ticks or 0, ...)
end
```

Call the parent's method directly, like `Mover.update` above, to keep its behavior and add to it. Everything you don't override, like `subtick` and `drive`, comes from the parent.

## Layers

A cell sits on the foreground unless its class sets `layer`. Put a cell on the `"overlay"` layer to let it sit on top of another cell, and implement [`bars`](BaseCell#basecellbarsdx-dy-action-mover) and [`eats`](BaseCell#basecelleatsdx-dy-action-mover) to decide what can enter its tile. See [Layers](Layers).

## Talking to other cells

Cells are plain tables. Check that a method exists before calling it.

```lua
self:surrounding(self.props.range, function(cell)
    if cell and cell.wake then cell:wake() end
end)
```

> [!NOTE]
> `surrounding` calls the callback with `nil` for empty tiles, so always check `cell` first.
