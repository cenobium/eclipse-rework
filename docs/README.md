# Eclipse documentation

Library, layout and API. Everything the original Eclipse library exposed is present, the additions from the rework are marked new.

## Files

- `Eclipse.lua` - library source, one drawing based renderer.
- `Example.lua` - showcase script.
- `docs/README.md` - this file.

## Load

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/cenobium/eclipse-rework/main/Eclipse.lua"))({
    cheatname = "MyHub",
    gamename = "Da Hood",
    fileext = ".txt",
})

Library:init()
```

The menu opens on the first run, so it works on phones where there is no keyboard. `Library:SetOpen(false)` hides it, the default toggle key is `End` (`Library.toggleKey`), and `Library:Unload()` closes and removes everything, including the ScreenGui and the movement freeze.

`cheatname`, `gamename` and `fileext` decide the config folder and the watermark text. `Library:init()` builds the ScreenGui, cursor, tooltips, watermark, indicators and input hooks, and is safe to call twice. The library also lands in `getgenv().eclipse`.

## Window

```lua
local Window = Library.NewWindow({
    title = "My UI",
    size = UDim2.new(0, 560, 0, 300),
    position = UDim2.new(0.5, -280, 0.5, -150),
})
```

Default size is 560x300, centered. `position` is optional.

Tabs are added left to right, sections take side `1` (left column) or `2` (right column):

```lua
local Main = Window:AddTab("Main")
local General = Main:AddSection("General", 1)
local Extra = Main:AddSection("Extra", 2)
```

`Library:CreateSettingsTab(Window)` adds the complete settings tab: configs, interface toggles, bind, indicators, theme presets and every theme color.

## Layout numbers

`Library.metrics` is read when a window is built. Change it before `NewWindow` if you want another density.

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

- `Library.bounds` is true by default. Windows are clamped inside the camera viewport, the title bar can never be dragged off screen.
- Each window owns two columns, each half the group area, marked as a clip volume. Sections stack in their column and anything outside the column is culled instead of drawing over the window edge.
- `Window:Scroll(side, delta)` scrolls one column, the wheel handler calls it for the column under the cursor.
- `Window:LayoutColumns()` re-clamps scroll, positions sections and updates the thumbs. It runs on tab change, size change and scroll.
- Scroll range is `[view - content, 0]`, so a column whose content fits does not move.

## Controls

Every control takes `text`, `flag`, `tooltip`, `order`, `enabled`, `callback` and returns itself, so calls chain.

Touch taps count as clicks, touch drags move sliders and the window header, and the pointer position is shared, so the same script drives phones and PC without changes.

### Toggle

```lua
local toggle = General:AddToggle({
    text = "Enabled",
    flag = "enabled",
    state = false,
    callback = function(bool) print(bool) end,
})

toggle:SetState(true)
```

Addons dock on the same row and share the flag namespace:

```lua
General:AddToggle({text = "ESP", flag = "esp"}):AddColor({
    text = "ESP Color",
    flag = "espcolor",
    color = Color3.fromRGB(124, 97, 196),
})

General:AddToggle({text = "Aim", flag = "aim"}):AddBind({
    text = "Aim Key",
    flag = "aimkey",
    bind = Enum.KeyCode.Q,
    mode = "hold",
    nomouse = true,
})

General:AddToggle({text = "Speed", flag = "speed"}):AddSlider({
    text = "Amount",
    flag = "speedvalue",
    min = 16,
    max = 120,
    value = 24,
    increment = 2,
})
```

### Slider

```lua
General:AddSlider({
    text = "Field of View",
    flag = "fov",
    min = 40,
    max = 120,
    value = 70,
    increment = 5,
    suffix = "deg",
    callback = function(value) workspace.CurrentCamera.FieldOfView = value end,
})
```

Ctrl click types a value. The plus and minus zones step by `increment`, or by 10 with left shift held.

### Button

```lua
General:AddButton({text = "Run", flag = "run", callback = function() print("run") end})

General:AddButton({text = "Reset", confirm = true, callback = function() print("confirmed") end})
    :AddButton({text = "Save", callback = function() print("save") end})
```

`confirm = true` needs a second click inside three seconds.

### Color

```lua
General:AddColor({
    text = "Color",
    flag = "color",
    color = Color3.fromRGB(124, 97, 196),
    trans = 0,
    callback = function(color, alpha) print(color, alpha) end,
})
```

Opens the window color picker with hue and alpha strips.

### Bind

```lua
General:AddBind({
    text = "Open / Close",
    flag = "togglebind",
    bind = Enum.KeyCode.RightShift,
    mode = "toggle",
    nomouse = true,
    callback = function(bool) print(bool) end,
})
```

`mode = "toggle"` flips on press, `mode = "hold"` fires every frame while held. `nomouse` blocks mouse buttons from being bound. Setting a bind while building the menu does not run its callback, only a real key press does.

### List

```lua
local list = General:AddList({
    text = "Weapon",
    flag = "weapon",
    values = {"Revolver", "Shotgun", "SMG"},
    selected = "Revolver",
    callback = function(value) print(value) end,
})

list:AddValue("Silencer")
list:RemoveValue("SMG")
list:ClearValues()
```

`multi = true` collects a table instead of a single value.

### Box

```lua
General:AddBox({text = "Config Name", flag = "configinput", callback = function(text) print(text) end})
```

### Separator, Text

```lua
General:AddSeparator({text = "Actions"})
General:AddText({text = "Hold left ctrl on a slider to type a value."})
```

## Reading and writing flags

```lua
print(Library:GetFlag("enabled"))
Library:SetFlag("enabled", true)
Library:SetFlag("fov", 90)
```

`Library.flags` holds every live value. `Library.options` maps a flag to the control object, so `Library.options.fov:SetValue(90)` works too.

## Notifications and indicators

```lua
Library:SendNotification("Loaded", 3)
Library:SendNotification("Failed", 5, Color3.new(1, 0, 0))

local Stats = Library.NewIndicator({title = "Stats", position = UDim2.new(0, 15, 0, 300), enabled = true})
local FPS = Stats:AddValue({key = "FPS :", value = "0"})
FPS:SetValue("240")
FPS:SetEnabled(true)
```

Built in indicators: `Library.keyIndicator` and `Library.targetIndicator`.

## Configs

```lua
Library:SaveConfig("main")
Library:LoadConfig("main")
print(Library:GetConfig("main"))
```

Files live in `cheatname / gamename / configs`. `CreateSettingsTab` wires Create, Save, Load and Delete with the same calls.

## Themes

```lua
for _, preset in next, Library.themes do
    print(preset.name)
end

Library:SetTheme(Library.themes[2].theme)
Library.theme["Accent"] = Color3.fromRGB(0, 247, 255)
Library:UpdateThemeColors()
```

Presets: Default, Midnight, Nekocheat, Nekocheat Blue, Fatality, Gamesense, Twitch.

## API

### library

| member | signature | notes |
| --- | --- | --- |
| init | `Library:init()` | ScreenGui, cursor, tooltips, watermark, indicators, input |
| Unload | `Library:Unload()` | fires `unloaded`, disconnects, removes drawings |
| NewWindow | `Library.NewWindow(data)` | `{title, size, position}` |
| NewIndicator | `Library.NewIndicator(data)` | `{title, enabled, position, values}` |
| CreateSettingsTab | `Library:CreateSettingsTab(window)` | full settings tab |
| SetOpen | `Library:SetOpen(bool)` | all windows, cursor, movement freeze |
| SetTheme | `Library:SetTheme(theme)` | copies keys that exist then repaints |
| UpdateThemeColors | `Library:UpdateThemeColors()` | repaint pass |
| SendNotification | `Library:SendNotification(message, time, color)` | stacked and auto removed |
| GetConfig, SaveConfig, LoadConfig | `Library:GetConfig(name)` etc | config folder IO |
| GetFlag, SetFlag | `Library:GetFlag(flag)`, `Library:SetFlag(flag, value)` | new |
| LocalPlayer | `Library.LocalPlayer` | new shortcut |
| pointer | `Library.pointer` | new, last pointer position |
| metrics | `Library.metrics` | layout constants |
| bounds | `Library.bounds` | viewport clamping |
| Render | `Library.Render` | renderer |

### window

| member | signature |
| --- | --- |
| AddTab | `Window:AddTab(text, order)` |
| SetOpen | `Window:SetOpen(bool)` |
| SetPosition | `Window:SetPosition(UDim2)` new, clamps |
| SetSize | `Window:SetSize(UDim2)` new, clamps and relayouts |
| ApplyBounds | `Window:ApplyBounds()` new |
| Scroll | `Window:Scroll(side, delta)` new |
| LayoutColumns | `Window:LayoutColumns()` new |
| UpdateTabs | `Window:UpdateTabs()` |

### tab, section

| member | signature |
| --- | --- |
| AddSection | `Tab:AddSection(text, side, order)` |
| Select, SetText, Layout | `Tab:Select()`, `Tab:SetText(str)`, `Tab:Layout()` |
| AddToggle, AddSlider, AddButton, AddSeparator, AddColor, AddBox, AddBind, AddList, AddText | `Section:Add...(data)` |
| SetText, SetEnabled, UpdateOptions | `Section:SetText(str)`, `Section:SetEnabled(bool)`, `Section:UpdateOptions()` |

### option objects

| class | methods |
| --- | --- |
| toggle | `SetState(bool, nocallback)`, `SetText`, `UpdateOptions`, `AddColor`, `AddBind`, `AddSlider`, `AddList` |
| slider | `SetValue(number, nocallback)`, `SetText` |
| button | `SetText`, `AddButton`, `UpdateOptions` |
| separator | `SetText` |
| color | `SetColor(Color3, nocallback)`, `SetTrans(number, nocallback)`, `SetOpen(bool)`, `SetText` |
| box | `SetInput(str, nocallback)`, `SetText`, `CaptureFocus(clear)`, `ReleaseFocus(apply)` |
| bind | `SetBind(keybind, quiet)`, `SetKeyText(str)`, `SetText` |
| list | `Select(value, nocallback)`, `AddValue`, `RemoveValue`, `ClearValues`, `SetText` |
| text | `SetText` |

### indicator

`AddValue({key, value, order, enabled})`, `GetValue(index or key)`, `SetEnabled(bool)`, `SetPosition(UDim2)`, `Update()`.

Values expose `SetValue(str)`, `SetKey(str)`, `SetEnabled(bool)`, `Remove()`.

### utility

`Connection`, `Instance`, `HasProperty`, `ToRGB`, `AddRGB`, `ConvertNumberRange`, `UDim2ToVector2`, `Lerp`, `Tween`, `DetectTableChange`, `MouseOver`, `GetHoverObject`, `Draw`, `Theme`.

### renderer

`Render:New(class, properties)`, `Render:Layout(drawing)`, `Render:Visibility(drawing)`, `Render:Refresh(drawing)`, `Render:Remove(drawing)`.

Drawings accept any Drawing property by assignment. Reading a property returns the internal state first and the Drawing object after that. `ThemeColor` and `ThemeColorOffset` map to palette entries, `Clip` turns a square into a clip volume for its children, `Parent` reparents and relayouts.

## Assets

Four images are pulled from `portallol/luna` on first init and cached under `cheatname/assets`:

| key | source | used for |
| --- | --- | --- |
| gradientp45 | modules/gradient45.png | toggle and color swatch overlay |
| gradientp90 | modules/gradient90.png | sliders, buttons, notifications |
| colorhue | modules/lgbtqshit.png | hue strip |
| colortrans | modules/trans.png | alpha strip |

The picker saturation and value layers are the original embedded bitmaps, inlined as `Library.images.sat` and `Library.images.val`, so no extra download is needed.

## Notes

Configs need executor file APIs, clipboard actions need clipboard APIs, and drawing needs a Drawing capable executor.
