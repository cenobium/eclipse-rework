# API

Everything the original Eclipse library exposed, plus the fields the rework added. Method names and argument shapes are unchanged unless a line says otherwise.

## library

Returned by the module and stored at `getgenv().eclipse`.

| member | signature | notes |
| --- | --- | --- |
| init | `library:init()` | builds the ScreenGui, cursor, tooltips, watermark, indicators and input hooks. Idempotent |
| Unload | `library:Unload()` | fires `unloaded`, disconnects connections, removes drawings, clears `getgenv().eclipse` |
| NewWindow | `library.NewWindow(data)` | `{title, size, position}`. Default size 560x300, centered |
| NewIndicator | `library.NewIndicator(data)` | `{title, enabled, position, values}` |
| CreateSettingsTab | `library:CreateSettingsTab(menu)` | config, interface, indicators and theme tabs |
| SetOpen | `library:SetOpen(bool)` | shows or hides every window, toggles the custom cursor and movement freeze |
| SetTheme | `library:SetTheme(theme)` | copies keys that exist in `library.theme` and repaints |
| UpdateThemeColors | `library:UpdateThemeColors()` | repaint pass over every themed drawing |
| SendNotification | `library:SendNotification(message, time, color)` | stacked, tweened, auto removing |
| GetConfig | `library:GetConfig(name)` | raw config contents or nil |
| LoadConfig | `library:LoadConfig(name)` | applies flags through the option objects |
| SaveConfig | `library:SaveConfig(name)` | writes to `cheatname/gamename/configs` |
| GetFlag | `library:GetFlag(flag)` | new, reads `library.flags[flag]` |
| SetFlag | `library:SetFlag(flag, value)` | new, routes to the option setter for the class, returns false when the flag is unknown |

### fields

| field | type | notes |
| --- | --- | --- |
| windows, indicators, options, notifications | table | registries |
| flags | table | flag values written by every option |
| theme, themes | table | active palette, seven presets |
| images | table | gradientp45, gradientp90, colorhue, colortrans, sat, val |
| metrics | table | layout constants, see README |
| utility | table | draw and math helpers |
| Render | table | renderer, new in the rework |
| stats | table | fps, ping, sendkbps, receivekbps |
| zindexOrder | table | indicator 950 up to cursor 1500 |
| bounds | boolean | viewport clamping, default true |
| open, hasInit, opening | boolean | state |
| cheatname, gamename, fileext | string | config paths and watermark |
| toggleKey | KeyCode | default End |
| LocalPlayer | Player | new, shortcut to Players.LocalPlayer |
| draggingSlider, CurrentTooltip | object | live drag and tooltip state |
| button1down, button1up, mousemove, wheel, unloaded | signal | library signals |
| keyIndicator, targetIndicator, watermark | object | built in init |
| tooltipObjects | table | tooltip drawings |

## window

| member | signature |
| --- | --- |
| AddTab | `window:AddTab(text, order)` |
| SetOpen | `window:SetOpen(bool)` |
| UpdateTabs | `window:UpdateTabs()` |
| SetPosition | `window:SetPosition(UDim2)` new, clamps |
| SetSize | `window:SetSize(UDim2)` new, clamps and relayouts |
| ApplyBounds | `window:ApplyBounds()` new |
| Scroll | `window:Scroll(side, delta)` new, side 1 or 2 |
| LayoutColumns | `window:LayoutColumns()` new, re-clamps scroll, positions sections, updates thumbs |

Fields: `title`, `tabs`, `selectedTab`, `open`, `objects`, `columns`, `colorpicker`, `dropdown`.

## tab

| member | signature |
| --- | --- |
| AddSection | `tab:AddSection(text, side, order)` |
| SetText | `tab:SetText(str)` |
| Select | `tab:Select()` |
| UpdateSections | `tab:UpdateSections()` |
| Layout | `tab:Layout()` new, stacks sections per column and publishes content height |

Fields: `text`, `order`, `callback`, `selected`, `sections`, `content`.

## section

| member | signature |
| --- | --- |
| AddToggle | `section:AddToggle(data)` |
| AddSlider | `section:AddSlider(data)` |
| AddButton | `section:AddButton(data)` |
| AddSeparator | `section:AddSeparator(data)` |
| AddColor | `section:AddColor(data)` |
| AddBox | `section:AddBox(data)` |
| AddBind | `section:AddBind(data)` |
| AddList | `section:AddList(data)` |
| AddText | `section:AddText(data)` |
| SetText | `section:SetText(str)` |
| SetEnabled | `section:SetEnabled(bool)` |
| UpdateOptions | `section:UpdateOptions()` |

Fields: `text`, `side`, `order`, `enabled`, `baseY`, `options`, `objects`.

## options

Common data keys: `text`, `flag`, `tooltip`, `order`, `enabled`, `callback`, `risky`, `confirm`, `mode`, `bind`, `nomouse`, `value`, `min`, `max`, `increment`, `suffix`, `values`, `selected`, `multi`, `color`, `trans`, `state`.

| class | methods |
| --- | --- |
| toggle | `SetState(bool, nocallback)`, `SetText(str)`, `UpdateOptions()`, `AddColor(data)`, `AddBind(data)`, `AddSlider(data)`, `AddList(data)` |
| slider | `SetValue(number, nocallback)`, `SetText(str)` |
| button | `SetText(str)`, `AddButton(data)`, `UpdateOptions()` |
| separator | `SetText(str)` |
| color | `SetColor(Color3, nocallback)`, `SetTrans(number, nocallback)`, `SetOpen(bool)`, `SetText(str)` |
| box | `SetInput(str, nocallback)`, `SetText(str)`, `CaptureFocus(clear)`, `ReleaseFocus(apply)` |
| bind | `SetBind(keybind)`, `SetKeyText(str)`, `SetText(str)` |
| list | `Select(value, nocallback)`, `AddValue(value)`, `RemoveValue(value)`, `ClearValues()`, `SetText(str)` |
| text | `SetText(str)` |

Sliders support ctrl click to type a value, and the plus and minus zones step by `increment`, or by 10 while left shift is held.

Lists open the window dropdown. `multi = true` collects a table of selections.

Colors open the window color picker, which follows the drawing they are attached to.

## indicator

| member | signature |
| --- | --- |
| AddValue | `indicator:AddValue({key, value, order, enabled})` |
| GetValue | `indicator:GetValue(index or key)` |
| SetEnabled | `indicator:SetEnabled(bool)` |
| SetPosition | `indicator:SetPosition(UDim2)` |
| Update | `indicator:Update()` |

Values expose `SetValue(str)`, `SetKey(str)`, `SetEnabled(bool)`, `Remove()`.

## utility

| method | notes |
| --- | --- |
| Connection(signal, func) | connects and tracks the connection for Unload |
| Instance(class, properties) | pcall safe Instance.new |
| HasProperty(object, property) | property probe |
| ToRGB, AddRGB | color helpers |
| ConvertNumberRange(value, oldMin, oldMax, newMin, newMax) | range mapping |
| UDim2ToVector2(udim2, baseVector2) | layout math |
| Lerp(a, b, c) | interpolation |
| Tween(object, property, value, duration, direction, style) | returns a handle with `Completed` and `Cancel` |
| DetectTableChange(indexCallback, newIndexCallback) | proxy factory |
| MouseOver(object) | hit test against a Drawing object |
| GetHoverObject() | top most hovered square |
| Draw(class, properties) | creates a drawing through the renderer |
| Theme(name, offset) | theme color with an rgb offset |

## renderer

New in the rework, exposed as `library.Render`.

| method | notes |
| --- | --- |
| New(class, properties) | returns a drawing object |
| Layout(drawing) | resolves UDim2 against the parent, then recurses |
| Visibility(drawing) | own flag, then parent chain, then clip test |
| Refresh(drawing) | visibility for the drawing and its subtree |
| Remove(drawing) | detaches and frees the Drawing |
| UpdateVisibility(drawing) | alias kept for callers |

Drawing objects accept any Drawing property by assignment. `ThemeColor` and `ThemeColorOffset` map to theme colors, `Clip` turns a square into a clip volume for its children, `Parent` reparents and relayouts.
