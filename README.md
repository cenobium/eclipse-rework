# Eclipse Rework

Rework of the Eclipse UI library that ships inside `Eazvy/UILibs` (`Librarys/Eclipse/Example`). The example does not contain the library: it loads the real source from the alternate URL `raw.githubusercontent.com/dohmai/Tokyo/main/Libraries/UI`. That file, plus its companion `Libraries/ESP`, is the material this rework is built from.

The library is standalone. It downloads only its own gradient and picker bitmaps at runtime.

## What changed

- Window default size is 560x300. Rows, section headers, tab strip and padding were re-measured for that footprint.
- Drag is bounded: the window cannot leave the viewport, and `window:SetPosition` / `window:SetSize` re-clamp on use.
- Columns clip their content. Anything that leaves a column is culled instead of drawing over the window edge.
- Columns scroll on the mouse wheel, clamped to content height, with a thin thumb that hides when content fits.
- Every option is drawn through one renderer with a single state table, so theme switches, clipping and visibility cascade correctly.
- Duplicate and dead code from the original is gone: the doubled `button:SetText`, the toggle key read before it was set, the unused ESP glue.
- No comments, no emoji, no filler strings in the source.

## Layout

```
src/Eclipse.lua          loader, fetches the parts and runs them as one chunk
src/parts/01_core.lua    bootstrap, signal, theme, utility, renderer
src/parts/02_window.lua  window, tabs, sections, color picker, dropdown
src/parts/03_toggle.lua  toggle and its addons
src/parts/04_slider.lua  slider attached to a toggle
src/parts/05_widgets.lua standalone slider, button, separator, color, box, bind, text
src/parts/06_list.lua    list and dropdown glue
src/parts/07_init.lua    init, input, notifications, indicators, watermark, settings, unload
examples/Example.lua     every option type wired up
docs/API.md              full API surface
tools/build.py           writes dist/Eclipse.lua from the parts
tools/check.py           structural validator
```

The parts are plain concatenation, in the order listed. Splitting is byte exact, `tools/build.py` reproduces the single file the loader would assemble at runtime.

## Load

```lua
local library = loadstring(game:HttpGet('https://raw.githubusercontent.com/cenobium/eclipse-rework/main/src/Eclipse.lua'))({
    cheatname = 'Example',
    gamename = 'Da Hood',
})

library:init()

local menu = library.NewWindow({
    title = 'Eclipse | Example',
    size = UDim2.new(0, 560, 0, 300),
})

local tab = menu:AddTab('Combat')
local section = tab:AddSection('Aim', 1)

section:AddToggle({text = 'Silent Aim', flag = 'silentaim'}):AddSlider({
    text = 'Speed',
    flag = 'aimspeed',
    min = 1,
    max = 50,
    value = 12,
})

library:CreateSettingsTab(menu)
```

`dist/Eclipse.lua` is the same library as one file if you prefer to host a single artifact.

## Metrics

`library.metrics` holds the numbers the window is built from. Change them before `NewWindow` for a different density.

| key | value | meaning |
| --- | --- | --- |
| width | 560 | default window width |
| height | 300 | default window height |
| header | 22 | title bar |
| tabbar | 18 | tab strip |
| gap | 6 | window edge padding |
| sectionHead | 15 | section header |
| sectionGap | 7 | space between sections |
| row.toggle | 16 | toggle row |
| row.slider | 18 | slider inside a toggle |
| row.list | 18 | list inside a toggle |
| row.button | 18 | button row |
| row.box | 30 | text box row |
| row.bind | 16 | bind row |
| row.separator | 16 | separator |

## Bounds

- `library.bounds = true` by default. Every window is clamped inside the camera viewport, so the title bar can never be dragged off screen.
- Each window has two columns, each half the group area and marked `Clip`. Sections stack per column relative to that column scroll.
- `window:Scroll(side, delta)` scrolls one column; the wheel handler calls it for the column under the cursor.
- `window:LayoutColumns()` re-clamps scroll, positions sections and updates the thumbs. It runs on tab change, size change and scroll.
- Scroll range is `[view - content, 0]`, so a column whose content fits does not move at all.

## Assets

The library pulls four images from `portallol/luna` on first `init()` and caches them under `cheatname/assets`:

| key | source file | used for |
| --- | --- | --- |
| gradientp45 | modules/gradient45.png | toggle and color swatch overlay |
| gradientp90 | modules/gradient90.png | sliders, buttons, notifications |
| colorhue | modules/lgbtqshit.png | color picker hue strip |
| colortrans | modules/trans.png | color picker alpha strip |

Copies of the originals, plus the Eclipse preview screenshot and the ESP character images from `tatar0071/IonHub`, are saved in this workspace outside the repository. The saturation and value layers of the picker are the original embedded bitmaps, recovered from the source and inlined as `library.images.sat` and `library.images.val`, so the picker needs no extra download.

## Verification

`python3 tools/build.py` then `python3 tools/check.py dist/Eclipse.lua examples/Example.lua` parses strings, long strings and comments, then validates block nesting and bracket balance.

That is what ran here. There is no Roblox or Luau runtime in this workspace, so nothing was rendered: layout, bounds and option behavior are verified by construction and by the structural check, not by execution. Load it in an executor before relying on it.
