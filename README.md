# Eclipse

A rework of the Eclipse drawing based UI library from `Eazvy/UILibs`, rebuilt for a 560x300 window with bounded drag and clipped, scrolling columns.

## Files

- `Eclipse.lua` - the library source. Load it to build your own interface.
- `Example.lua` - a working showcase with tabs, sections and every control type.
- `docs/README.md` - API, layout numbers and bounds behavior.
- `LICENSE` - MIT.

## Run the showcase

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/cenobium/eclipse-rework/main/Example.lua"))()
```

## Load the library in your own script

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/cenobium/eclipse-rework/main/Eclipse.lua"))({
    cheatname = "MyHub",
    gamename = "Da Hood",
})

Library:init()

local Window = Library.NewWindow({
    title = "My UI",
    size = UDim2.new(0, 560, 0, 300),
})

local Main = Window:AddTab("Main")
local General = Main:AddSection("General", 1)

General:AddToggle({text = "Example", flag = "example"}):AddSlider({
    text = "Value",
    flag = "value",
    min = 0,
    max = 100,
    value = 50,
})

Library:CreateSettingsTab(Window)
```

See [the documentation](docs/README.md) for every control, the row heights and the bounds rules.

The window cannot be dragged outside the viewport, columns clip their content and scroll on the mouse wheel, and `Library.metrics` holds the numbers the 560x300 layout is built from.
