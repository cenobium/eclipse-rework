local startupArgs = ({...})[1] or {}

if getgenv().eclipse ~= nil then
    getgenv().eclipse:Unload()
end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService('Players')
local Http = game:GetService('HttpService')
local RunService = game:GetService('RunService')
local InputService = game:GetService('UserInputService')
local TweenService = game:GetService('TweenService')
local Stats = game:GetService('Stats')
local ActionService = game:GetService('ContextActionService')
local Lighting = game:GetService('Lighting')
local LocalPlayer = Players.LocalPlayer

local floor, ceil, clamp = math.floor, math.ceil, math.clamp
local c3 = Color3.new
local fromrgb = Color3.fromRGB
local fromhsv = Color3.fromHSV
local v2 = Vector2.new
local ud2 = UDim2.new
local newInstance = Instance.new

local Signal = {}
Signal.__index = Signal

function Signal.new()
    return setmetatable({handlers = {}}, Signal)
end

function Signal:Connect(func)
    local handle = {connected = true}
    handle.Disconnect = function()
        if handle.connected then
            handle.connected = false
            self.handlers[handle] = nil
        end
    end
    self.handlers[handle] = func
    return handle
end

function Signal:Fire(...)
    for handle, func in next, self.handlers do
        if handle.connected then
            func(...)
        end
    end
end

function Signal:Wait()
    local thread = coroutine.running()
    local handle
    handle = self:Connect(function(...)
        handle:Disconnect()
        task.spawn(thread, ...)
    end)
end

local M = {
    width = 560,
    height = 300,
    header = 22,
    tabbar = 18,
    pad = 4,
    gap = 6,
    sectionHead = 15,
    sectionGap = 7,
    row = {
        toggle = 16,
        slider = 18,
        list = 18,
        button = 18,
        box = 30,
        bind = 16,
        separator = 16,
        text = 16,
        addon = 16,
    },
}

local library = {
    windows = {},
    indicators = {},
    flags = {},
    options = {},
    connections = {},
    drawings = {},
    instances = {},
    utility = {},
    notifications = {},
    tweens = {},
    theme = {},
    themes = {},
    images = {
        gradientp90 = 'https://raw.githubusercontent.com/portallol/luna/main/modules/gradient90.png',
        gradientp45 = 'https://raw.githubusercontent.com/portallol/luna/main/modules/gradient45.png',
        colorhue = 'https://raw.githubusercontent.com/portallol/luna/main/modules/lgbtqshit.png',
        colortrans = 'https://raw.githubusercontent.com/portallol/luna/main/modules/trans.png',
    },
    metrics = M,
    numberStrings = {
        Zero = 0, One = 1, Two = 2, Three = 3, Four = 4,
        Five = 5, Six = 6, Seven = 7, Eight = 8, Nine = 9,
    },
    zindexOrder = {
        indicator = 950,
        window = 1000,
        colorpicker = 1100,
        dropdown = 1200,
        watermark = 1300,
        notification = 1400,
        cursor = 1500,
    },
    stats = {fps = 0, ping = 0, sendkbps = 0, receivekbps = 0},
    signal = Signal,
    open = false,
    opening = false,
    hasInit = false,
    cheatname = startupArgs.cheatname or 'Eclipse',
    gamename = startupArgs.gamename or 'Universal',
    fileext = startupArgs.fileext or '.txt',
    bounds = true,
    LocalPlayer = LocalPlayer,
    pointer = nil,
    draggingSlider = nil,
    CurrentTooltip = nil,
}

local THEME_KEYS = {
    'Accent', 'Background', 'Border', 'Border 1', 'Border 2', 'Border 3',
    'Primary Text', 'Group Background', 'Selected Tab Background',
    'Unselected Tab Background', 'Selected Tab Text', 'Unselected Tab Text',
    'Section Background', 'Option Text 1', 'Option Text 2', 'Option Text 3',
    'Option Border 1', 'Option Border 2', 'Option Background',
    'Risky Text', 'Risky Text Enabled',
}

local function makeTheme(accent, background, border1, border2, group, optionbg, text3)
    return {
        ['Accent'] = accent,
        ['Background'] = background,
        ['Border'] = fromrgb(0, 0, 0),
        ['Border 1'] = border1,
        ['Border 2'] = border2,
        ['Border 3'] = fromrgb(10, 10, 10),
        ['Primary Text'] = fromrgb(235, 235, 235),
        ['Group Background'] = group,
        ['Selected Tab Background'] = group,
        ['Unselected Tab Background'] = background,
        ['Selected Tab Text'] = fromrgb(245, 245, 245),
        ['Unselected Tab Text'] = fromrgb(145, 145, 145),
        ['Section Background'] = background,
        ['Option Text 1'] = fromrgb(245, 245, 245),
        ['Option Text 2'] = fromrgb(195, 195, 195),
        ['Option Text 3'] = text3 or fromrgb(145, 145, 145),
        ['Option Border 1'] = border1,
        ['Option Border 2'] = fromrgb(0, 0, 0),
        ['Option Background'] = optionbg,
        ['Risky Text'] = fromrgb(175, 21, 21),
        ['Risky Text Enabled'] = fromrgb(255, 41, 41),
    }
end

library.themes = {
    {name = 'Default', theme = makeTheme(fromrgb(124, 97, 196), fromrgb(17, 17, 17), fromrgb(47, 47, 47), fromrgb(17, 17, 17), fromrgb(17, 17, 17), fromrgb(35, 35, 35))},
    {name = 'Midnight', theme = makeTheme(fromrgb(103, 89, 179), fromrgb(22, 22, 31), fromrgb(50, 50, 50), fromrgb(24, 25, 37), fromrgb(24, 25, 37), fromrgb(24, 25, 37))},
    {name = 'Nekocheat', theme = makeTheme(fromrgb(226, 30, 112), fromrgb(18, 18, 18), fromrgb(60, 60, 60), fromrgb(18, 18, 18), fromrgb(18, 18, 18), fromrgb(23, 23, 23), fromrgb(255, 255, 255))},
    {name = 'Nekocheat Blue', theme = makeTheme(fromrgb(0, 247, 255), fromrgb(18, 18, 18), fromrgb(60, 60, 60), fromrgb(18, 18, 18), fromrgb(18, 18, 18), fromrgb(23, 23, 23), fromrgb(255, 255, 255))},
    {name = 'Fatality', theme = makeTheme(fromrgb(197, 7, 83), fromrgb(25, 19, 53), fromrgb(60, 53, 93), fromrgb(29, 23, 66), fromrgb(29, 23, 66), fromrgb(29, 23, 66))},
    {name = 'Gamesense', theme = makeTheme(fromrgb(147, 184, 26), fromrgb(17, 17, 17), fromrgb(47, 47, 47), fromrgb(17, 17, 17), fromrgb(17, 17, 17), fromrgb(35, 35, 35))},
    {name = 'Twitch', theme = makeTheme(fromrgb(169, 112, 255), fromrgb(14, 14, 14), fromrgb(45, 45, 45), fromrgb(31, 31, 35), fromrgb(31, 31, 35), fromrgb(24, 24, 27), fromrgb(160, 170, 175))},
}

for key, value in next, library.themes[1].theme do
    library.theme[key] = value
end

local blacklistedKeys = {
    Enum.KeyCode.Unknown,
    Enum.KeyCode.W,
    Enum.KeyCode.A,
    Enum.KeyCode.S,
    Enum.KeyCode.D,
    Enum.KeyCode.Slash,
    Enum.KeyCode.Tab,
    Enum.KeyCode.Escape,
}

local keyNames = {
    [Enum.KeyCode.LeftControl] = 'LCTRL',
    [Enum.KeyCode.RightControl] = 'RCTRL',
    [Enum.KeyCode.LeftShift] = 'LSHIFT',
    [Enum.KeyCode.RightShift] = 'RSHIFT',
    [Enum.UserInputType.MouseButton1] = 'MB1',
    [Enum.UserInputType.MouseButton2] = 'MB2',
    [Enum.UserInputType.MouseButton3] = 'MB3',
}

library.button1down = Signal.new()
library.button1up = Signal.new()
library.mousemove = Signal.new()
library.unloaded = Signal.new()
library.wheel = Signal.new()

local button1down, button1up, mousemove, wheel = library.button1down, library.button1up, library.mousemove, library.wheel
local mb1down = false

local utility = library.utility
local Render = {}

do
    function utility:Connection(signal, func)
        local connection = signal:Connect(func)
        table.insert(library.connections, connection)
        return connection
    end

    function utility:Instance(class, properties)
        local instance = newInstance(class)
        for property, value in next, properties or {} do
            pcall(function()
                instance[property] = value
            end)
        end
        return instance
    end

    function utility:HasProperty(object, property)
        return ({pcall(function() return object[property] end)})[1]
    end

    function utility:ToRGB(color)
        return color.R * 255, color.G * 255, color.B * 255
    end

    function utility:AddRGB(a, b)
        local r1, g1, b1 = self:ToRGB(a)
        local r2, g2, b2 = self:ToRGB(b)
        return fromrgb(clamp(r1 + r2, 0, 255), clamp(g1 + g2, 0, 255), clamp(b1 + b2, 0, 255))
    end

    function utility:ConvertNumberRange(value, oldMin, oldMax, newMin, newMax)
        return (((value - oldMin) * (newMax - newMin)) / (oldMax - oldMin)) + newMin
    end

    function utility:UDim2ToVector2(udim2, base)
        return v2(
            udim2.X.Offset + self:ConvertNumberRange(udim2.X.Scale, 0, 1, 0, base.X),
            udim2.Y.Offset + self:ConvertNumberRange(udim2.Y.Scale, 0, 1, 0, base.Y)
        )
    end

    function utility:Lerp(a, b, c)
        return a + (b - a) * c
    end

    function utility:Tween(object, property, value, duration, direction, style)
        if not self:HasProperty(object, property) then
            return
        end

        if library.tweens[object] and library.tweens[object][property] then
            library.tweens[object][property]:Cancel()
        end

        local startValue = object[property]
        if startValue == nil and object._ then
            startValue = object._[property]
        end
        if startValue == nil then
            startValue = value
        end
        local alpha = 0
        local handle = {Completed = Signal.new()}

        library.tweens[object] = library.tweens[object] or {}
        library.tweens[object][property] = handle

        handle.Connection = self:Connection(RunService.RenderStepped, function(step)
            alpha = alpha + (step / math.max(duration, 0.001))
            if alpha >= 1 or object == nil then
                handle:Cancel()
            end
            pcall(function()
                local progress = TweenService:GetValue(alpha, style or Enum.EasingStyle.Linear, direction or Enum.EasingDirection.In)
                if typeof(startValue) == 'number' then
                    object[property] = self:Lerp(startValue, value, progress)
                else
                    object[property] = startValue:Lerp(value, progress)
                end
            end)
        end)

        function handle:Cancel()
            handle.Connection:Disconnect()
            handle.Completed:Fire()
            library.tweens[object][property] = nil
        end

        return handle
    end

    function utility:DetectTableChange(indexCallback, newIndexCallback)
        local proxy = newproxy(true)
        local meta = getmetatable(proxy)
        meta.__index = indexCallback
        meta.__newindex = newIndexCallback
        return proxy
    end

    function utility:MouseOver(object)
        local mouse = library.pointer or InputService:GetMouseLocation()
        local size = object.Size or object.TextBounds
        return (
            mouse.X >= object.Position.X and mouse.Y >= object.Position.Y and
            mouse.X <= object.Position.X + size.X and mouse.Y <= object.Position.Y + size.Y
        )
    end

    function utility:GetHoverObject()
        local hovered = {}
        for _, drawing in next, library.drawings do
            if drawing.Object.Visible and drawing.Class == 'Square' and drawing._.Transparency ~= 1 and self:MouseOver(drawing.Object) then
                table.insert(hovered, drawing.Object)
            end
        end
        table.sort(hovered, function(a, b)
            return a.ZIndex > b.ZIndex
        end)
        return hovered[1]
    end

    function utility:Theme(name, offset)
        return self:AddRGB(library.theme[name] or fromrgb(255, 0, 255), fromrgb(offset or 0, offset or 0, offset or 0))
    end
end

do
    local drawMeta = {}

    local function baseOf(drawing)
        local parent = drawing._.Parent
        if parent == nil then
            return workspace.CurrentCamera.ViewportSize
        end
        if parent.Class == 'Text' then
            return parent.Object.TextBounds
        end
        return parent.Object.Size
    end

    local function contentOf(drawing)
        if drawing.Class == 'Text' then
            return drawing.Object.TextBounds
        elseif drawing.Class == 'Circle' then
            return v2(drawing.Object.Radius * 2, drawing.Object.Radius * 2)
        elseif drawing.Class == 'Line' or drawing.Class == 'Quad' then
            return v2(0, 0)
        end
        return drawing.Object.Size
    end

    local function clipped(drawing)
        if drawing.Class ~= 'Square' and drawing.Class ~= 'Image' and drawing.Class ~= 'Text' and drawing.Class ~= 'Circle' then
            return false
        end

        local bounds = drawing._.Parent
        local position = drawing.Object.Position
        local size = contentOf(drawing)
        local x = position.X
        local y = position.Y

        if drawing._.Center then
            x = x - size.X / 2
        end

        while bounds do
            if bounds._.Clip then
                local bx = bounds.Object.Position.X
                local by = bounds.Object.Position.Y
                local bw = bounds.Object.Size.X
                local bh = bounds.Object.Size.Y
                if y + size.Y <= by or y >= by + bh or x + size.X <= bx or x >= bx + bw then
                    return true
                end
            end
            bounds = bounds._.Parent
        end

        return false
    end

    function Render:Refresh(drawing)
        Render:Visibility(drawing)
        for child in next, drawing.Children do
            Render:Refresh(child)
        end
    end

    function Render:Visibility(drawing)
        local visible = drawing._.Visible ~= false
        local parent = drawing._.Parent

        while parent do
            if parent._.Visible == false then
                visible = false
                break
            end
            parent = parent._.Parent
        end

        if visible and clipped(drawing) then
            visible = false
        end

        drawing.Object.Visible = visible
    end

    function Render:UpdateVisibility(drawing)
        Render:Visibility(drawing)
    end

    function Render:Layout(drawing)
        local parent = drawing._.Parent
        local base = workspace.CurrentCamera.ViewportSize
        local origin = v2(0, 0)

        if parent then
            base = baseOf(drawing)
            origin = parent.Object.Position
        end

        if drawing.Class == 'Square' or drawing.Class == 'Image' then
            local size = drawing._.Size
            if typeof(size) == 'Vector2' then
                drawing.Object.Size = size
            else
                drawing.Object.Size = utility:UDim2ToVector2(size, base)
            end
        end

        if drawing.Class == 'Square' or drawing.Class == 'Image' or drawing.Class == 'Text' or drawing.Class == 'Circle' then
            local offset = drawing._.Position
            if typeof(offset) == 'Vector2' then
                drawing.Object.Position = origin + offset
            else
                drawing.Object.Position = origin + utility:UDim2ToVector2(offset, base)
            end
        end

        Render:Visibility(drawing)

        for child in next, drawing.Children do
            Render:Layout(child)
        end
    end

    function Render:Remove(drawing)
        for child in next, drawing.Children do
            Render:Remove(child)
        end

        local parent = drawing._.Parent
        if parent then
            parent.Children[drawing] = nil
            drawing._.Parent = nil
        end

        library.drawings[drawing.Object] = nil
        pcall(function() drawing.Object:Remove() end)
    end

    local function apply(drawing, key, value)
        local state = drawing._

        if key == 'Parent' then
            if state.Parent then
                state.Parent.Children[drawing] = nil
            end
            state.Parent = value
            if value then
                value.Children[drawing] = true
            end
            Render:Layout(drawing)
            return
        end

        if key == 'Size' then
            if drawing.Class == 'Text' then
                pcall(function() drawing.Object.Size = value end)
                Render:Layout(drawing)
                return
            end
            state.Size = value
            Render:Layout(drawing)
            return
        end

        if key == 'Position' then
            state.Position = value
            Render:Layout(drawing)
            return
        end

        if key == 'Visible' then
            state.Visible = value
            Render:Refresh(drawing)
            return
        end

        if key == 'Clip' then
            state.Clip = value
            Render:Refresh(drawing)
            return
        end

        if key == 'ThemeColor' then
            state.ThemeColor = value
            if value and library.theme[value] then
                pcall(function() drawing.Object.Color = utility:Theme(value, state.ThemeColorOffset) end)
            end
            return
        end

        if key == 'ThemeColorOffset' then
            state.ThemeColorOffset = value
            if state.ThemeColor and library.theme[state.ThemeColor] then
                pcall(function() drawing.Object.Color = utility:Theme(state.ThemeColor, value) end)
            end
            return
        end

        if key == 'Transparency' then
            state.Transparency = value
            pcall(function() drawing.Object.Transparency = value end)
            return
        end

        if key == 'Center' then
            state.Center = value
            pcall(function() drawing.Object.Center = value end)
            Render:Layout(drawing)
            return
        end

        state[key] = value
        pcall(function() drawing.Object[key] = value end)
    end

    drawMeta.__index = function(self, key)
        local state = rawget(self, '_')

        if state then
            local value = state[key]
            if value ~= nil then
                return value
            end
        end

        local object = rawget(self, 'Object')

        if object then
            local ok, value = pcall(function()
                return object[key]
            end)
            if ok then
                return value
            end
        end

        return nil
    end

    drawMeta.__newindex = function(self, key, value)
        apply(self, key, value)
    end

    function Render:New(class, properties)
        local drawing = setmetatable({}, drawMeta)

        rawset(drawing, 'Class', class)
        rawset(drawing, 'Object', Drawing.new(class))
        rawset(drawing, 'Children', {})
        rawset(drawing, 'Remove', function(self)
            Render:Remove(self)
        end)
        rawset(drawing, 'Update', function(self)
            Render:Layout(self)
        end)
        rawset(drawing, '_', {
            Size = ud2(0, 0, 0, 0),
            Position = ud2(0, 0, 0, 0),
            Visible = true,
            Clip = false,
            Center = false,
            Transparency = 0,
            ThemeColorOffset = 0,
            Hover = false,
            Parent = nil,
            MouseButton1Down = Signal.new(),
            MouseButton2Down = Signal.new(),
            MouseButton1Up = Signal.new(),
            MouseButton2Up = Signal.new(),
            MouseEnter = Signal.new(),
            MouseLeave = Signal.new(),
        })

        if class == 'Square' then
            pcall(function() drawing.Object.Filled = true end)
        end

        pcall(function() drawing.Object.Visible = true end)

        library.drawings[drawing.Object] = drawing

        for key, value in next, properties or {} do
            drawing[key] = value
        end

        Render:Layout(drawing)
        return drawing
    end
end

function utility:Draw(class, properties)
    return Render:New(class, properties)
end

library.Render = Render
local INLINE_SAT = 'iVBORw0KGgoAAAANSUhEUgAAAaQAAAGkCAQAAADURZm+AAAABGdBTUEAALGPC/xhBQAAACBjSFJNAAB6JQAAgIMAAPn/AACA6QAAdTAAAOpgAAA6mAAAF2+SX8VGAAAAAmJLR0QA/4ePzL8AAAAJcEhZcwAACxMAAAsTAQCanBgAAAAHdElNRQflBwwSLzK3wl3KAAADrElEQVR42u3TORLCMBBFwT+6/50hMqXSZgonBN0BWCDGYPwqeSWVZPWYVHd0Pc5H86v9areu4Sz9u7XZXT/vvtZtu6dtJtYw525iGya05afnWW17ltPE8fzfTZy/yf3vmCes59xf0Sf/42l3lnvGOyyH+y/bo/X689wCPCYkEBIICYQECAmEBEICIQFCAiGBkEBIgJBASCAkEBIgJBASCAmEBAgJhARCAiEBQgIhgZAAIYGQQEggJEBIICQQEggJEBIICYQEQgKEBEICIYGQACGBkEBIICRASCAkEBIICRASCAmEBAgJhARCAiEBQgIhgZBASICQQEggJBASICQQEggJhAQICYQEQgIhAUICIYGQQEguAQgJhARCAoQEQgIhgZAAIYGQQEggJEBIICQQEggJEBIICYQEQgKEBEICIYGQACGBkEBIgJBASCAkEBIgJBASCAmEBAgJhARCAiEBQgIhgZBASICQQEggJBASICQQEggJhAQICYQEQgKEBEICIYGQACGBkEBIICRASCAkEBIICRASCAmEBEIChARCAiGBkAAhgZBASCAkQEggJBASICQQEggJhAQICYQEQgIhAUICIYGQQEiAkEBIICQQEiAkEBIICYQECAmEBEIChARCAiGBkAAhgZBASCAkQEggJBASCAkQEggJhARCAoQEQgIhgZAAIYGQQEggJEBIICQQEiAkEBIICYQECAmEBEICIQFCAiGBkEBIgJBASCAkEBIgJBASCAmEBAgJhARCAiEBQgIhgZAAIYGQQEggJEBIICQQEggJEBIICYQEQgKEBEICIYGQACGBkEBIICRASCAkEBIgJBASCAmEBAgJhARCAiEBQgIhgZBASICQQEggJBASICQQEggJhAQICYQEQgIhAUICIYGQACGBkEBIICRASCAkEBIICRASCAmEBEIChARCAiGBkAAhgZBASCAkQEggJBASCAkQEggJhAQICYQEQgIhAUICIYGQQEiAkEBIICQQEiAkEBIICYQECAmEBEICIQFCAiGBkEBILgEICYQEQgKEBEICIYGQACGBkEBIICRASCAkEBIICRASCAmEBEIChARCAiGBkAAhgZBASICQQEggJBASICQQEggJhAQICYQEQgIhAUICIYGQQEiAkEBIICQQEiAkEBIICYQECAmEBEIChARCAiGBkAAhgZBASCAkQEggJBASCAkQEggJhARCAoQEQgIhgZAAIYGQQEggJEBIICQQEiAkEBL8lzft9AVFFzN+ywAAACV0RVh0ZGF0ZTpjcmVhdGUAMjAyMS0wNy0xMlQxODo0Nzo1MCswMDowMIxlM90AAAAldEVYdGRhdGU6bW9kaWZ5ADIwMjEtMDctMTJUMTg6NDc6NTArMDA6MDD9OIthAAAAAElFTkSuQmCC'
local INLINE_VAL = 'iVBORw0KGgoAAAANSUhEUgAAAaQAAAGkCAQAAADURZm+AAAABGdBTUEAALGPC/xhBQAAACBjSFJNAAB6JQAAgIMAAPn/AACA6QAAdTAAAOpgAAA6mAAAF2+SX8VGAAAAAmJLR0QA/4ePzL8AAAAJcEhZcwAACxMAAAsTAQCanBgAAAAHdElNRQflBwwSLyBEeyyCAAAD4klEQVR42u3YwQnAQAhFQTek/5pz9eBtEYzMlBD4PDcRADDBieMjwK3HJwBDghFepx0oEhgSOO0ARQJDAqcdKBJgSGBI4I0EhgQ47cCQwJDAGwlQJDAkcNqBIgGKBIoEhgROO0CRQJFAkQBDAqcdGBI47QBFAkUCQwKnHaBIoEigSKBIgCKBIYHTDhQJUCQwJHDagSIBigSGBE47UCRAkcCQwGkHKBIoEigSGBLgtANDAkMCbyTAkMBpB4oEigQoEhgSOO1AkQBDAqcdKBIoEqBIYEjgtANFUiRQJFAkMCTAaQeKBIoEigQYEjjtQJFAkQBFAkMCpx0oEmBI4LQDRQJFAhQJDAmcdqBIgCKBIoEhAU47UCRQJFAkwJDAaQeKBIYEOO1AkUCRYHuRTAmcduC0A0UCFAkUCQwJnHaAIoEigSKBIQFOO2gvkimBIoE3EhgS4LQDRQJDAqcdoEigSKBIYEiAIYEhwXx+NoAigSGB0w5QJDAkMCQwJKDiZwMoEhgSOO0ARQJFgnlFMiVw2oHTDhQJUCRQJDAkcNoBVZFMCRQJvJHAkACnHSgSKBIoElANSZPAaQdOOzAkwGkHigSGBIYEGBK08LMBFAkUCRQJMCQwJDAkWMjPBlAkMCRw2gG5SKYEigTeSGBIgNMOFAkMCQwJMCRo4WcDKBIYEjjtgFwkUwJFAm8kMCTAaQeKBIoEigRUQ9IkcNqB0w4MCXDagSKBIsHCIpkSOO3AaQeKBCgSKBIYEhgSYEjQws8GUCQwJHDaAblIpgSKBN5IYEiA0w4UCQwJDAkwJGjhZwMoEhgSOO0ARQJDAkMCQwIqfjaAIoEigSIBhgROO5hXJFMCpx047UCRAEUCRQJDAqcdUBXJlECRwBsJDAlw2oEigSKBIgGGBIYEhgSL+dkAigSGBE47QJHAkMBpB4oEGBIYEhgSrOZnAygSKBIoEmBI4LQDRQJFAhQJDAmcdrC8SKYEigTeSGBIgNMOFAkMCZx2gCKBIoEigSEBTjtQJFAkUCTAkMBpB4oEigQoEhgSOO1AkQBDAqcdKBKgSKBIYEjgtAMUCRQJFAkMCXDagSKBIoEiAYYETjtQJFAkQJHAkMBpB4oEGBI47UCRQJEARQJDAqcdoEigSGBI4LQDFAkUCRQJFAkwJHDagSKBIQFOOzAkMCTwRgIMCZx2oEigSIAigSKBIYHTzkcARQJFAkMCnHZgSGBI4I0EGBI47UCRQJEAQwKnHSgSKBKgSGBI4LQDRQIUCRQJDAmcdoAigSGB0w5QJFAkUCQwJMBpB4oEhgROO0CRwJDAkMAbCVAkMCT4gw/reQYigE05fAAAACV0RVh0ZGF0ZTpjcmVhdGUAMjAyMS0wNy0xMlQxODo0NzozMiswMDowMN2VK3MAAAAldEVYdGRhdGU6bW9kaWZ5ADIwMjEtMDctMTJUMTg6NDc6MzIrMDA6MDCsyJPPAAAAAElFTkSuQmCC'

local function decode(data)
    if syn and syn.crypt and syn.crypt.base64 then
        return syn.crypt.base64.decode(data)
    end
    return data
end

local function bindTooltip(option)
    utility:Connection(option.objects.holder.MouseEnter, function()
        local objects = library.tooltipObjects
        if objects == nil then
            return
        end
        objects.background.Visible = (option.tooltip ~= nil and option.tooltip ~= '') and true or false
        objects.riskyText.Visible = option.risky == true
        objects.text.Position = option.risky and ud2(0, 62, 0, 0) or ud2(0, 3, 0, 0)
        objects.text.Text = tostring(option.tooltip)
        library.CurrentTooltip = option
    end)
    utility:Connection(option.objects.holder.MouseLeave, function()
        local objects = library.tooltipObjects
        if objects == nil then
            return
        end
        if library.CurrentTooltip == option then
            library.CurrentTooltip = nil
            objects.background.Visible = false
        end
    end)
end

local function acceptFlag(option)
    if option.flag then
        library.options[option.flag] = option
    end
end

local function hoverBorder(option, active)
    utility:Connection(option.objects.holder.MouseEnter, function()
        option.objects.border1.ThemeColor = 'Accent'
    end)
    utility:Connection(option.objects.holder.MouseLeave, function()
        option.objects.border1.ThemeColor = (active and active() and 'Accent') or 'Option Border 1'
    end)
end

local function outputText(slider)
    return string.format('%.14g', slider.value) .. tostring(slider.suffix)
end

local function setSliderValue(slider, value, nocallback)
    if typeof(value) ~= 'number' then
        return
    end

    local newValue = clamp(slider.increment * floor(value / slider.increment), slider.min, slider.max)
    local size, position

    if slider.min >= 0 then
        size = ud2((newValue - slider.min) / (slider.max - slider.min), 0, 1, 0)
        position = ud2(0, 0, 0, 0)
    else
        size = ud2(newValue / (slider.max - slider.min), 0, 1, 0)
        position = ud2((0 - slider.min) / (slider.max - slider.min), 0, 0, 0)
    end

    utility:Tween(slider.objects.slider, 'Size', size, .05, Enum.EasingDirection.Out, Enum.EasingStyle.Quad)
    utility:Tween(slider.objects.slider, 'Position', position, .05, Enum.EasingDirection.Out, Enum.EasingStyle.Quad)

    slider.value = newValue

    if slider.flag then
        library.flags[slider.flag] = newValue
    end

    slider.objects.text.Text = slider.format(slider)
    slider.objects.text.ThemeColor = ((slider.min < 0 and newValue == 0 or newValue == slider.min) and (slider.risky and 'Risky Text' or 'Option Text 3')) or (slider.risky and 'Risky Text Enabled' or 'Option Text 1')

    if not nocallback then
        slider.callback(newValue)
    end
end

local function bindSliderInput(slider)
    utility:Connection(slider.objects.holder.MouseButton1Down, function()
        slider.dragging = true
        library.draggingSlider = slider
    end)

    utility:Connection(button1up, function()
        slider.dragging = false
        if library.draggingSlider == slider then
            library.draggingSlider = nil
        end
        slider.objects.border1.ThemeColor = slider.objects.holder._.Hover and 'Accent' or 'Option Border 1'
    end)
end

local function fitToViewport(requested)
    local viewport = workspace.CurrentCamera.ViewportSize
    local width = requested.X.Scale ~= 0 and viewport.X * requested.X.Scale or requested.X.Offset
    local height = requested.Y.Scale ~= 0 and viewport.Y * requested.Y.Scale or requested.Y.Offset
    local maxWidth = math.max(240, viewport.X - 40)
    local maxHeight = math.max(160, viewport.Y - 40)
    local scale = math.min(1, maxWidth / width, maxHeight / height)

    if scale < 1 then
        width = floor(width * scale)
        height = floor(height * scale)
    end

    return ud2(0, width, 0, height)
end

function library.NewWindow(data)
    local size = fitToViewport(data.size or ud2(0, M.width, 0, M.height))

    local window = {
        title = data.title or '',
        size = size,
        position = data.position or ud2(0.5, -size.X.Offset / 2, 0.5, -size.Y.Offset / 2),
        tabs = {},
        selectedTab = nil,
        open = false,
        objects = {},
        columns = {},
        colorpicker = {objects = {}, color = c3(1, 0, 0), trans = 0, selected = nil},
        dropdown = {objects = {values = {}}, max = 5, selected = nil},
    }

    table.insert(library.windows, window)

    local objs = window.objects
    local z = library.zindexOrder.window

    objs.background = utility:Draw('Square', {
        Size = window.size,
        Position = window.position,
        ThemeColor = 'Background',
        ZIndex = z,
    })

    objs.innerBorder = utility:Draw('Square', {
        Size = ud2(1, 2, 1, 2),
        Position = ud2(0, -1, 0, -1),
        ThemeColor = 'Border 1',
        ZIndex = z - 1,
        Parent = objs.background,
    })

    objs.outerBorder = utility:Draw('Square', {
        Size = ud2(1, 2, 1, 2),
        Position = ud2(0, -1, 0, -1),
        ThemeColor = 'Border 3',
        ZIndex = z - 2,
        Parent = objs.innerBorder,
    })

    objs.topBorder = utility:Draw('Square', {
        Size = ud2(1, 0, 0, 1),
        ThemeColor = 'Accent',
        ZIndex = z + 1,
        Parent = objs.background,
    })

    objs.header = utility:Draw('Square', {
        Size = ud2(1, 0, 0, M.header),
        ThemeColor = 'Group Background',
        ZIndex = z + 1,
        Parent = objs.background,
    })

    objs.title = utility:Draw('Text', {
        Position = ud2(0, 7, 0, 2),
        ThemeColor = 'Primary Text',
        Text = window.title,
        Size = 13,
        Font = 2,
        ZIndex = z + 2,
        Outline = true,
        Parent = objs.header,
    })

    objs.tabBar = utility:Draw('Square', {
        Size = ud2(1, 0, 0, M.tabbar),
        Position = ud2(0, 0, 0, M.header),
        ThemeColor = 'Background',
        ZIndex = z + 1,
        Parent = objs.background,
    })

    objs.groupBackground = utility:Draw('Square', {
        Size = ud2(1, -8, 1, -(M.header + M.tabbar + M.gap)),
        Position = ud2(0, 4, 0, M.header + M.tabbar),
        ThemeColor = 'Group Background',
        ZIndex = z + 5,
        Parent = objs.background,
    })

    objs.groupBorder = utility:Draw('Square', {
        Size = ud2(1, 2, 1, 2),
        Position = ud2(0, -1, 0, -1),
        ThemeColor = 'Border 1',
        ZIndex = z + 4,
        Parent = objs.groupBackground,
    })

    objs.groupOuterBorder = utility:Draw('Square', {
        Size = ud2(1, 2, 1, 2),
        Position = ud2(0, -1, 0, -1),
        ThemeColor = 'Border 3',
        ZIndex = z + 3,
        Parent = objs.groupBorder,
    })

    local function makeColumn(side, position, size, thumbPosition)
        local holder = utility:Draw('Square', {
            Size = size,
            Position = position,
            Transparency = 0,
            ZIndex = z + 6,
            Clip = true,
            Parent = objs.groupBackground,
        })

        local thumb = utility:Draw('Square', {
            Size = ud2(0, 3, 0, 20),
            Position = thumbPosition,
            ThemeColor = 'Border 1',
            ZIndex = z + 7,
            Visible = false,
            Parent = objs.groupBackground,
        })

        window.columns[side] = {
            holder = holder,
            thumb = thumb,
            thumbX = thumbPosition,
            scroll = 0,
            content = 0,
        }
    end

    makeColumn(1, ud2(0, 2, 0, 2), ud2(.5, -3, 1, -4), ud2(.5, -8))
    makeColumn(2, ud2(.5, 1, 0, 2), ud2(.5, -3, 1, -4), ud2(1, -6))

    objs.drag = utility:Draw('Square', {
        Size = ud2(1, 0, 1, 0),
        Transparency = 0,
        ZIndex = z + 3,
        Parent = objs.header,
    })

    local dragging, mouseStart, windowStart

    utility:Connection(objs.drag.MouseButton1Down, function(position)
        dragging = true
        mouseStart = ud2(0, position.X, 0, position.Y)
        windowStart = objs.background.Position
    end)

    utility:Connection(button1up, function()
        dragging = false
    end)

    utility:Connection(mousemove, function(position)
        if dragging and window.open then
            objs.background.Position = windowStart + ud2(0, position.X, 0, position.Y) - mouseStart
            window:ApplyBounds()
        elseif not window.open then
            dragging = false
        end
    end)

    function window:ApplyBounds()
        if not library.bounds then
            return
        end
        local viewport = workspace.CurrentCamera.ViewportSize
        local size = objs.background.Object.Size
        local position = objs.background.Object.Position
        local maxX = math.max(0, viewport.X - size.X)
        local maxY = math.max(0, viewport.Y - size.Y)
        local x = clamp(position.X, 0, maxX)
        local y = clamp(position.Y, 0, maxY)
        if x ~= position.X or y ~= position.Y then
            objs.background.Position = ud2(0, x, 0, y)
        end
    end

    function window:SetPosition(position)
        if typeof(position) == 'UDim2' then
            objs.background.Position = position
            self:ApplyBounds()
        end
    end

    function window:SetSize(size)
        if typeof(size) == 'UDim2' then
            objs.background.Size = size
            self:ApplyBounds()
            for side = 1, 2 do
                self.columns[side].scroll = 0
            end
            if self.selectedTab then
                self.selectedTab:Layout()
            end
        end
    end

    function window:Scroll(side, delta)
        local column = self.columns[side]
        if column == nil then
            return
        end
        local view = column.holder.Object.Size.Y
        local lowest = math.min(0, view - column.content)
        column.scroll = clamp(column.scroll + delta, lowest, 0)
        self:LayoutColumns()
    end

    function window:LayoutColumns()
        for side = 1, 2 do
            local column = self.columns[side]
            local view = column.holder.Object.Size.Y
            local lowest = math.min(0, view - column.content)
            column.scroll = clamp(column.scroll, lowest, 0)

            if self.selectedTab then
                for _, section in next, self.selectedTab.sections do
                    if section.side == side and section.enabled then
                        section.objects.background.Position = ud2(0, 0, 0, (section.baseY or 0) + column.scroll)
                    end
                end
            end

            if column.content > view then
                local height = math.max(14, (view * view) / column.content)
                local travel = view - height
                local offset = 2 + ((-column.scroll / (column.content - view)) * travel)
                column.thumb.Visible = true
                column.thumb.Size = ud2(0, 3, 0, height)
                column.thumb.Position = ud2(column.thumbX.X.Scale, column.thumbX.X.Offset, 0, offset)
            else
                column.thumb.Visible = false
            end
        end
    end

    function window:SetOpen(bool)
        if typeof(bool) ~= 'boolean' then
            return
        end
        self.open = bool
        objs.background.Visible = bool
    end

    function window:AddTab(text, order)
        local tab = {
            text = text,
            order = order or #self.tabs + 1,
            callback = function() end,
            selected = false,
            sections = {},
            objects = {},
            content = {0, 0},
        }

        table.insert(self.tabs, tab)

        local tabz = library.zindexOrder.window + 5
        local tabObjects = tab.objects

        tabObjects.background = utility:Draw('Square', {
            Size = ud2(0, 50, 1, 0),
            ThemeColor = 'Unselected Tab Background',
            ZIndex = tabz,
            Parent = objs.tabBar,
        })

        tabObjects.innerBorder = utility:Draw('Square', {
            Size = ud2(1, 2, 1, 2),
            Position = ud2(0, -1, 0, -1),
            ThemeColor = 'Border 1',
            ZIndex = tabz - 1,
            Parent = tabObjects.background,
        })

        tabObjects.outerBorder = utility:Draw('Square', {
            Size = ud2(1, 2, 1, 2),
            Position = ud2(0, -1, 0, -1),
            ThemeColor = 'Border 3',
            ZIndex = tabz - 2,
            Parent = tabObjects.innerBorder,
        })

        tabObjects.topBorder = utility:Draw('Square', {
            Size = ud2(1, 0, 0, 1),
            ThemeColor = 'Unselected Tab Background',
            ZIndex = tabz + 1,
            Parent = tabObjects.background,
        })

        tabObjects.text = utility:Draw('Text', {
            ThemeColor = 'Unselected Tab Text',
            Text = text,
            Size = 13,
            Font = 2,
            Outline = true,
            Center = true,
            ZIndex = tabz + 1,
            Parent = tabObjects.background,
        })

        utility:Connection(tabObjects.background.MouseButton1Down, function()
            tab:Select()
        end)

        function tab:Layout()
            table.sort(self.sections, function(a, b)
                return a.order < b.order
            end)

            local height = {0, 0}

            for _, section in next, self.sections do
                section.objects.background.Visible = section.enabled and self.selected
                if section.enabled then
                    section:UpdateOptions()
                    section.baseY = height[section.side]
                    height[section.side] = height[section.side] + section.objects.background.Object.Size.Y + M.sectionGap
                end
                section:SetText(section.text)
            end

            self.content = height

            if self.selected then
                window.columns[1].content = height[1]
                window.columns[2].content = height[2]
                window:LayoutColumns()
            end
        end

        function tab:UpdateSections()
            self:Layout()
        end

        function tab:SetText(str)
            if typeof(str) == 'string' then
                self.text = str
                self.objects.text.Text = str
                window:UpdateTabs()
            end
        end

        function tab:Select()
            window.selectedTab = tab
            window:UpdateTabs()
            for _, other in next, window.tabs do
                if other.callback then
                    other.callback(other == tab)
                end
            end
        end

        function tab:AddSection(sectionText, side, sectionOrder)
            local section = {
                text = tostring(sectionText),
                side = side == nil and 1 or clamp(side, 1, 2),
                order = sectionOrder or #self.sections + 1,
                enabled = true,
                baseY = 0,
                options = {},
                objects = {},
            }

            table.insert(self.sections, section)

            local sectionz = library.zindexOrder.window + 15
            local sectionObjects = section.objects

            sectionObjects.background = utility:Draw('Square', {
                ThemeColor = 'Section Background',
                ZIndex = sectionz,
                Parent = window.columns[section.side].holder,
            })

            sectionObjects.border = utility:Draw('Square', {
                Size = ud2(1, 2, 1, 2),
                Position = ud2(0, -1, 0, -1),
                ThemeColor = 'Border 1',
                ZIndex = sectionz - 1,
                Parent = sectionObjects.background,
            })

            sectionObjects.accent = utility:Draw('Square', {
                Size = ud2(0, 2, 1, 0),
                ThemeColor = 'Accent',
                ZIndex = sectionz + 1,
                Parent = sectionObjects.background,
            })

            sectionObjects.headLine = utility:Draw('Square', {
                Size = ud2(0, 20, 0, 1),
                Position = ud2(0, 60, 0, M.sectionHead - 1),
                ThemeColor = 'Accent',
                ZIndex = sectionz + 1,
                Parent = sectionObjects.background,
            })

            sectionObjects.textLabel = utility:Draw('Text', {
                Position = ud2(0, 7, 0, 0),
                ThemeColor = 'Primary Text',
                Size = 12,
                Font = 2,
                Outline = true,
                ZIndex = sectionz + 1,
                Parent = sectionObjects.background,
            })

            sectionObjects.optionholder = utility:Draw('Square', {
                Size = ud2(1, -6, 1, -(M.sectionHead + 2)),
                Position = ud2(0, 3, 0, M.sectionHead),
                Transparency = 0,
                ZIndex = sectionz + 1,
                Parent = sectionObjects.background,
            })

            function section:SetText(str)
                self.text = tostring(str)
                self.objects.textLabel.Text = self.text
                local width = self.objects.background.Object.Size.X - self.objects.textLabel.TextBounds.X - 14
                self.objects.headLine.Size = ud2(0, math.max(width, 0), 0, 1)
                self.objects.headLine.Position = ud2(1, -(width + 5), 0, M.sectionHead - 1)
            end

            function section:UpdateOptions()
                table.sort(self.options, function(a, b)
                    return a.order < b.order
                end)

                local height = 0

                for _, option in next, self.options do
                    option.objects.holder.Visible = option.enabled and self.enabled
                    if option.enabled then
                        option.objects.holder.Position = ud2(0, 0, 0, height)
                        height = height + option.objects.holder.Object.Size.Y
                    end
                end

                self.objects.background.Size = ud2(1, 0, 0, M.sectionHead + height + 4)
            end

            function section:SetEnabled(bool)
                if typeof(bool) == 'boolean' then
                    self.enabled = bool
                    tab:Layout()
                end
            end

            function section:AddToggle(data)
                local toggle = {
                    class = 'toggle',
                    flag = data.flag,
                    text = '',
                    tooltip = '',
                    order = #self.options + 1,
                    state = false,
                    risky = false,
                    callback = function() end,
                    enabled = true,
                    options = {},
                    objects = {},
                }

                for key, value in next, data do
                    if key ~= 'objects' then
                        toggle[key] = value
                    end
                end

                table.insert(self.options, toggle)
                acceptFlag(toggle)

                if toggle.flag then
                    library.flags[toggle.flag] = toggle.state
                end

                local z = library.zindexOrder.window + 25
                local objs = toggle.objects

                objs.holder = utility:Draw('Square', {
                    Parent = self.objects.optionholder,
                    Size = ud2(1, 0, 0, M.row.toggle),
                    Transparency = 0,
                    ZIndex = z + 5,
                })

                objs.background = utility:Draw('Square', {
                    Parent = objs.holder,
                    Size = ud2(0, 8, 0, 8),
                    Position = ud2(0, 3, 0, 4),
                    ThemeColor = 'Option Background',
                    ZIndex = z + 3,
                })

                objs.gradient = utility:Draw('Image', {
                    Parent = objs.background,
                    Size = ud2(1, 0, 1, 0),
                    Data = library.images.gradientp45,
                    Transparency = .25,
                    ZIndex = z + 4,
                })

                objs.border1 = utility:Draw('Square', {
                    Parent = objs.background,
                    Size = ud2(1, 2, 1, 2),
                    Position = ud2(0, -1, 0, -1),
                    ThemeColor = 'Option Border 1',
                    ZIndex = z + 2,
                })

                objs.border2 = utility:Draw('Square', {
                    Parent = objs.border1,
                    Size = ud2(1, 2, 1, 2),
                    Position = ud2(0, -1, 0, -1),
                    ThemeColor = 'Option Border 2',
                    ZIndex = z + 1,
                })

                objs.text = utility:Draw('Text', {
                    Parent = objs.holder,
                    Position = ud2(0, 16, 0, 1),
                    ThemeColor = 'Option Text 3',
                    Size = 12,
                    Font = 2,
                    Outline = true,
                    ZIndex = z + 1,
                })

                hoverBorder(toggle, function()
                    return toggle.state
                end)

                utility:Connection(objs.holder.MouseButton1Down, function()
                    toggle:SetState(not toggle.state)
                end)

                function toggle:SetState(bool, nocallback)
                    if typeof(bool) ~= 'boolean' then
                        return
                    end
                    self.state = bool
                    if self.flag then
                        library.flags[self.flag] = bool
                    end
                    self.objects.border1.ThemeColor = bool and 'Accent' or (self.objects.holder._.Hover and 'Accent' or 'Option Border 1')
                    self.objects.text.ThemeColor = bool and (self.risky and 'Risky Text Enabled' or 'Option Text 1') or (self.risky and 'Risky Text' or 'Option Text 3')
                    self.objects.background.ThemeColor = bool and 'Accent' or 'Option Background'
                    self.objects.background.ThemeColorOffset = bool and -55 or 0
                    if not nocallback then
                        self.callback(bool)
                    end
                end

                function toggle:SetText(str)
                    if typeof(str) == 'string' then
                        self.text = str
                        self.objects.text.Text = str
                    end
                end

                function toggle:UpdateOptions()
                    table.sort(self.options, function(a, b)
                        return a.order < b.order
                    end)

                    local x, y = 0, 0

                    for _, option in next, self.options do
                        option.objects.holder.Visible = option.enabled
                        if option.enabled then
                            if option.class == 'color' or option.class == 'bind' then
                                option.objects.holder.Position = ud2(1, -(option.objects.holder.Object.Size.X + x), 0, 0)
                                x = x + option.objects.holder.Object.Size.X
                            elseif option.class == 'slider' or option.class == 'list' then
                                option.objects.holder.Position = ud2(0, 0, 1, -(option.objects.holder.Object.Size.Y + y))
                                y = y + option.objects.holder.Object.Size.Y
                            end
                        end
                    end

                    self.objects.holder.Size = ud2(1, 0, 0, M.row.toggle + y)
                    section:UpdateOptions()
                end

                function toggle:AddColor(data)
                    local color = {
                        class = 'color',
                        flag = data.flag,
                        text = '',
                        tooltip = '',
                        order = #self.options + 1,
                        callback = function() end,
                        color = c3(1, 1, 1),
                        trans = 0,
                        open = false,
                        enabled = true,
                        objects = {},
                    }

                    for key, value in next, data do
                        if key ~= 'objects' then
                            color[key] = value
                        end
                    end

                    table.insert(self.options, color)
                    acceptFlag(color)

                    if color.flag then
                        library.flags[color.flag] = color.color
                    end

                    local cz = library.zindexOrder.window + 25
                    local colorObjects = color.objects

                    colorObjects.holder = utility:Draw('Square', {
                        Parent = self.objects.holder,
                        Size = ud2(0, 20, 0, M.row.addon),
                        Transparency = 0,
                        ZIndex = cz + 6,
                    })

                    colorObjects.background = utility:Draw('Square', {
                        Parent = colorObjects.holder,
                        Size = ud2(0, 13, 0, 8),
                        Position = ud2(0, 3, 0, 4),
                        ZIndex = cz + 3,
                    })

                    colorObjects.gradient = utility:Draw('Image', {
                        Parent = colorObjects.background,
                        Size = ud2(1, 0, 1, 0),
                        Data = library.images.gradientp45,
                        Transparency = .25,
                        ZIndex = cz + 4,
                    })

                    colorObjects.border1 = utility:Draw('Square', {
                        Parent = colorObjects.background,
                        Size = ud2(1, 2, 1, 2),
                        Position = ud2(0, -1, 0, -1),
                        ThemeColor = 'Option Border 1',
                        ZIndex = cz + 2,
                    })

                    colorObjects.border2 = utility:Draw('Square', {
                        Parent = colorObjects.border1,
                        Size = ud2(1, 2, 1, 2),
                        Position = ud2(0, -1, 0, -1),
                        ThemeColor = 'Option Border 2',
                        ZIndex = cz + 1,
                    })

                    utility:Connection(colorObjects.holder.MouseEnter, function()
                        colorObjects.border1.ThemeColor = 'Accent'
                    end)

                    utility:Connection(colorObjects.holder.MouseLeave, function()
                        colorObjects.border1.ThemeColor = color.open and 'Accent' or 'Option Border 1'
                    end)

                    utility:Connection(colorObjects.holder.MouseButton1Down, function()
                        color:SetOpen(not color.open)
                    end)

                    function color:SetColor(accent, nocallback)
                        if typeof(accent) ~= 'Color3' then
                            return
                        end
                        local h, s, v = accent:ToHSV()
                        accent = fromhsv(h, clamp(s, .005, .995), clamp(v, .005, .995))
                        self.color = accent
                        self.objects.background.Color = accent
                        if self.flag then
                            library.flags[self.flag] = accent
                        end
                        if self.open then
                            window.colorpicker:Visualize(self.color, self.trans)
                        end
                        if not nocallback then
                            self.callback(accent, self.trans)
                        end
                    end

                    function color:SetTrans(alpha, nocallback)
                        if typeof(alpha) ~= 'number' then
                            return
                        end
                        self.trans = alpha
                        if self.open then
                            window.colorpicker:Visualize(self.color, self.trans)
                        end
                        if not nocallback then
                            self.callback(self.color, alpha)
                        end
                    end

                    function color:SetOpen(bool)
                        if typeof(bool) ~= 'boolean' then
                            return
                        end
                        self.open = bool
                        if bool then
                            if window.colorpicker.selected and window.colorpicker.selected ~= self then
                                window.colorpicker.selected.open = false
                            end
                            window.colorpicker.selected = self
                            window.colorpicker.objects.background.Parent = self.objects.background
                            window.colorpicker.objects.background.Visible = true
                            window.colorpicker:Visualize(self.color, self.trans)
                        elseif window.colorpicker.selected == self then
                            window.colorpicker.selected = nil
                            window.colorpicker.objects.background.Parent = window.objects.background
                            window.colorpicker.objects.background.Visible = false
                        end
                    end

                    function color:SetText(str)
                        if typeof(str) == 'string' then
                            self.text = str
                        end
                    end

                    bindTooltip(color)
                    color:SetColor(color.color, true)
                    self:UpdateOptions()
                    return color
                end

                function toggle:AddBind(data)
                    local bind = {
                        class = 'bind',
                        flag = data.flag,
                        text = '',
                        tooltip = '',
                        bind = 'none',
                        mode = 'toggle',
                        order = #self.options + 1,
                        callback = function() end,
                        keycallback = function() end,
                        value = nil,
                        noindicator = false,
                        invertindicator = false,
                        nomouse = false,
                        state = false,
                        enabled = true,
                        binding = false,
                        objects = {},
                    }

                    for key, value in next, data do
                        if key ~= 'objects' then
                            bind[key] = value
                        end
                    end

                    table.insert(self.options, bind)
                    acceptFlag(bind)

                    local bz = library.zindexOrder.window + 25
                    local bindObjects = bind.objects

                    bindObjects.holder = utility:Draw('Square', {
                        Parent = self.objects.holder,
                        Size = ud2(0, 0, 0, M.row.bind),
                        Transparency = 0,
                        ZIndex = bz + 6,
                    })

                    bindObjects.keyText = utility:Draw('Text', {
                        Parent = bindObjects.holder,
                        Position = ud2(0, 2, 0, 2),
                        ThemeColor = 'Option Text 3',
                        Size = 12,
                        Font = 2,
                        Outline = true,
                        ZIndex = bz + 1,
                    })

                    utility:Connection(bindObjects.holder.MouseEnter, function()
                        bindObjects.keyText.ThemeColor = 'Accent'
                    end)

                    utility:Connection(bindObjects.holder.MouseLeave, function()
                        bindObjects.keyText.ThemeColor = bind.binding and 'Accent' or 'Option Text 3'
                    end)

                    utility:Connection(bindObjects.holder.MouseButton1Down, function()
                        if not bind.binding then
                            bind:SetKeyText('...')
                            bind.binding = true
                        end
                    end)

                    local holdConnection
                    local name = 'NONE'

                    function bind:SetBind(keybind, quiet)
                        if holdConnection then
                            holdConnection:Disconnect()
                            holdConnection = nil
                            if bind.flag then
                                library.flags[bind.flag] = false
                            end
                            if not quiet then
                                bind.callback(false)
                            end
                        end

                        name = 'NONE'
                        self.bind = keybind or 'none'

                        if self.bind == 'none' or self.bind == Enum.KeyCode.Backspace then
                            self.bind = 'none'
                            self.state = true
                            if self.flag then
                                library.flags[self.flag] = true
                            end
                            if not quiet then
                                self.callback(true)
                            end
                            self:SetKeyText('NONE')
                            return
                        end

                        name = (keyNames[self.bind] or self.bind.Name or tostring(self.bind)):upper()
                        self.state = false
                        if self.flag then
                            library.flags[self.flag] = false
                        end
                        if not quiet then
                            self.callback(false)
                            self.keycallback(self.bind)
                        end
                        self:SetKeyText(name)
                        bindObjects.keyText.ThemeColor = bindObjects.holder._.Hover and 'Accent' or 'Option Text 3'
                    end

                    function bind:SetKeyText(str)
                        bindObjects.keyText.Text = '[' .. tostring(str) .. ']'
                        bindObjects.keyText.Position = ud2(0, 2, 0, 2)
                        bindObjects.holder.Size = ud2(0, bindObjects.keyText.TextBounds.X + 6, 0, M.row.bind)
                        toggle:UpdateOptions()
                    end

                    function bind:SetText(str)
                        if typeof(str) == 'string' then
                            self.text = str
                        end
                    end


                    utility:Connection(InputService.InputBegan, function(input)
                        if InputService:GetFocusedTextBox() then
                            return
                        elseif bind.binding then
                            local startBind = table.find({Enum.UserInputType.MouseButton1, Enum.UserInputType.MouseButton2, Enum.UserInputType.MouseButton3}, input.UserInputType) and not bind.nomouse
                            bind:SetBind(startBind and input.UserInputType or (not table.find(blacklistedKeys, input.KeyCode)) and input.KeyCode or nil)
                            bind.binding = false
                        elseif bind.bind == 'none' then
                            bind.state = true
                            if bind.flag then
                                library.flags[bind.flag] = true
                            end
                        elseif (input.KeyCode == bind.bind or input.UserInputType == bind.bind) then
                            if bind.mode == 'toggle' then
                                bind.state = not bind.state
                                if bind.flag then
                                    library.flags[bind.flag] = bind.state
                                end
                                bind.callback(bind.state)
                            elseif bind.mode == 'hold' then
                                if bind.flag then
                                    library.flags[bind.flag] = true
                                end
                                holdConnection = utility:Connection(RunService.RenderStepped, function()
                                    bind.callback(true)
                                end)
                            end
                        end
                    end)

                    utility:Connection(InputService.InputEnded, function(input)
                        if bind.bind ~= 'none' and (input.KeyCode == bind.bind or input.UserInputType == bind.bind) then
                            if holdConnection then
                                holdConnection:Disconnect()
                                holdConnection = nil
                                if bind.flag then
                                    library.flags[bind.flag] = false
                                end
                                bind.callback(false)
                            end
                        end
                    end)

                    bindTooltip(bind)
                    bind:SetBind(bind.bind, true)
                    self:UpdateOptions()
                    return bind
                end

                function toggle:AddSlider(data)
                    local slider = {
                        class = 'slider',
                        flag = data.flag,
                        suffix = '',
                        tooltip = '',
                        order = #self.options + 1,
                        value = 0,
                        min = 0,
                        max = 100,
                        increment = 1,
                        callback = function() end,
                        enabled = true,
                        dragging = false,
                        risky = false,
                        objects = {},
                    }

                    for key, value in next, data do
                        if key ~= 'objects' and key ~= 'dragging' then
                            slider[key] = value
                        end
                    end

                    table.insert(self.options, slider)
                    acceptFlag(slider)

                    if slider.flag then
                        library.flags[slider.flag] = slider.value
                    end

                    local sz = library.zindexOrder.window + 25
                    local sliderObjects = slider.objects

                    sliderObjects.holder = utility:Draw('Square', {
                        Parent = self.objects.holder,
                        Size = ud2(1, 0, 0, M.row.slider),
                        Transparency = 0,
                        ZIndex = sz + 6,
                    })

                    sliderObjects.background = utility:Draw('Square', {
                        Parent = sliderObjects.holder,
                        Size = ud2(1, -6, 0, 12),
                        Position = ud2(0, 3, 0, 3),
                        ThemeColor = 'Option Background',
                        ZIndex = sz + 2,
                    })

                    sliderObjects.slider = utility:Draw('Square', {
                        Parent = sliderObjects.background,
                        Size = ud2(0, 0, 1, 0),
                        ThemeColor = 'Accent',
                        ZIndex = sz + 3,
                    })

                    sliderObjects.border1 = utility:Draw('Square', {
                        Parent = sliderObjects.background,
                        Size = ud2(1, 2, 1, 2),
                        Position = ud2(0, -1, 0, -1),
                        ThemeColor = 'Option Border 1',
                        ZIndex = sz + 1,
                    })

                    sliderObjects.border2 = utility:Draw('Square', {
                        Parent = sliderObjects.border1,
                        Size = ud2(1, 2, 1, 2),
                        Position = ud2(0, -1, 0, -1),
                        ThemeColor = 'Option Border 2',
                        ZIndex = sz,
                    })

                    sliderObjects.gradient = utility:Draw('Image', {
                        Parent = sliderObjects.background,
                        Size = ud2(1, 0, 1, 0),
                        Data = library.images.gradientp90,
                        Transparency = .65,
                        ZIndex = sz + 4,
                    })

                    sliderObjects.text = utility:Draw('Text', {
                        Parent = sliderObjects.background,
                        Position = ud2(.5, 0, 0, -1),
                        ThemeColor = 'Option Text 3',
                        Size = 12,
                        Font = 2,
                        Outline = true,
                        Center = true,
                        ZIndex = sz + 5,
                    })

                    slider.format = function(self)
                        return outputText(self) .. '/' .. tostring(self.max) .. tostring(self.suffix)
                    end

                    hoverBorder(slider, function()
                        return slider.dragging
                    end)

                    bindSliderInput(slider)

                    function slider:SetValue(value, nocallback)
                        setSliderValue(self, value, nocallback)
                    end

                    function slider:SetText(str)
                        if typeof(str) == 'string' then
                            self.text = str
                            self:SetValue(self.value, true)
                        end
                    end

                    bindTooltip(slider)
                    slider:SetValue(slider.value, true)
                    self:UpdateOptions()
                    return slider
                end

                function toggle:AddList(data)
                    local list = {
                        class = 'list',
                        flag = data.flag,
                        text = '',
                        selected = '',
                        tooltip = '',
                        order = #self.options + 1,
                        callback = function() end,
                        enabled = true,
                        multi = false,
                        open = false,
                        values = {},
                        objects = {},
                    }

                    for key, value in next, data do
                        if key ~= 'objects' then
                            list[key] = value
                        end
                    end

                    table.insert(self.options, list)
                    acceptFlag(list)

                    if list.flag then
                        library.flags[list.flag] = list.selected
                    end

                    local lz = library.zindexOrder.window + 25
                    local listObjects = list.objects

                    listObjects.holder = utility:Draw('Square', {
                        Parent = self.objects.holder,
                        Size = ud2(1, 0, 0, M.row.list),
                        Transparency = 0,
                        ZIndex = lz + 6,
                    })

                    listObjects.background = utility:Draw('Square', {
                        Parent = listObjects.holder,
                        Size = ud2(1, -6, 0, 14),
                        Position = ud2(0, 3, 0, 2),
                        ThemeColor = 'Option Background',
                        ZIndex = lz + 2,
                    })

                    listObjects.border1 = utility:Draw('Square', {
                        Parent = listObjects.background,
                        Size = ud2(1, 2, 1, 2),
                        Position = ud2(0, -1, 0, -1),
                        ThemeColor = 'Option Border 1',
                        ZIndex = lz + 1,
                    })

                    listObjects.border2 = utility:Draw('Square', {
                        Parent = listObjects.border1,
                        Size = ud2(1, 2, 1, 2),
                        Position = ud2(0, -1, 0, -1),
                        ThemeColor = 'Option Border 2',
                        ZIndex = lz,
                    })

                    listObjects.gradient = utility:Draw('Image', {
                        Parent = listObjects.background,
                        Size = ud2(1, 0, 1, 0),
                        Data = library.images.gradientp90,
                        Transparency = .65,
                        ZIndex = lz + 4,
                    })

                    listObjects.inputText = utility:Draw('Text', {
                        Parent = listObjects.background,
                        Position = ud2(0, 4, 0, -1),
                        ThemeColor = 'Option Text 2',
                        Text = 'none',
                        Size = 12,
                        Font = 2,
                        Outline = true,
                        ZIndex = lz + 5,
                    })

                    listObjects.openText = utility:Draw('Text', {
                        Parent = listObjects.background,
                        Position = ud2(1, -10, 0, -1),
                        ThemeColor = 'Option Text 3',
                        Text = '+',
                        Size = 12,
                        Font = 2,
                        Outline = true,
                        ZIndex = lz + 5,
                    })

                    utility:Connection(listObjects.holder.MouseEnter, function()
                        listObjects.border1.ThemeColor = 'Accent'
                    end)

                    utility:Connection(listObjects.holder.MouseLeave, function()
                        listObjects.border1.ThemeColor = list.open and 'Accent' or 'Option Border 1'
                    end)

                    utility:Connection(listObjects.holder.MouseButton1Down, function()
                        if list.open then
                            list.open = false
                            listObjects.openText.Text = '+'
                            if window.dropdown.selected == list then
                                window.dropdown.selected = nil
                                window.dropdown.objects.background.Visible = false
                            end
                        else
                            if window.dropdown.selected then
                                window.dropdown.selected.open = false
                            end
                            list.open = true
                            listObjects.openText.Text = '-'
                            window.dropdown.selected = list
                            window.dropdown.objects.background.Parent = listObjects.holder
                            window.dropdown.objects.background.Visible = true
                            window.dropdown:Refresh()
                        end
                    end)

                    function list:Select(option, nocallback)
                        if typeof(option) == 'table' then
                            option = self.multi and option or (#option == 0 and nil or option[1])
                        elseif self.multi then
                            option = {option}
                        end

                        if option == nil then
                            return
                        end

                        self.selected = option
                        local text
                        if typeof(option) == 'table' then
                            text = #option == 0 and 'none' or table.concat(option, ', ')
                        else
                            text = tostring(option)
                        end

                        local label = self.objects.inputText
                        label.Text = text

                        if label.TextBounds.X > self.objects.background.Object.Size.X - 12 then
                            local characters = {}
                            for index = 1, #text do
                                characters[index] = text:sub(index, index)
                            end
                            for index = 1, #characters do
                                label.Text = table.concat(characters, '', 1, index)
                                if label.TextBounds.X > self.objects.background.Object.Size.X - 12 then
                                    label.Text = label.Text:sub(1, math.max(1, #label.Text - 4)) .. '...'
                                    break
                                end
                            end
                        end

                        if self.flag then
                            library.flags[self.flag] = self.selected
                        end

                        if not nocallback then
                            self.callback(self.selected)
                        end
                    end

                    function list:AddValue(value)
                        table.insert(self.values, tostring(value))
                        if window.dropdown.selected == list then
                            window.dropdown:Refresh()
                        end
                    end

                    function list:RemoveValue(value)
                        local found = table.find(self.values, tostring(value))
                        if found then
                            table.remove(self.values, found)
                            if window.dropdown.selected == list then
                                window.dropdown:Refresh()
                            end
                        end
                    end

                    function list:ClearValues()
                        table.clear(self.values)
                        if window.dropdown.selected == list then
                            window.dropdown:Refresh()
                        end
                    end

                    function list:SetText(str)
                        if typeof(str) == 'string' then
                            self.text = str
                        end
                    end

                    bindTooltip(list)
                    list:Select((data.value or data.selected) or (list.multi and 'none' or list.values[1]), true)
                    self:UpdateOptions()
                    return list
                end

                bindTooltip(toggle)
                toggle:SetText(toggle.text)
                toggle:SetState(toggle.state, true)
                self:UpdateOptions()
                return toggle
            end

            function section:AddSlider(data)
                local slider = {
                    class = 'slider',
                    flag = data.flag,
                    text = '',
                    tooltip = '',
                    suffix = '',
                    order = #self.options + 1,
                    value = 0,
                    min = 0,
                    max = 100,
                    increment = 1,
                    callback = function() end,
                    enabled = true,
                    dragging = false,
                    risky = false,
                    objects = {},
                }

                for key, value in next, data do
                    if key ~= 'objects' and key ~= 'dragging' then
                        slider[key] = value
                    end
                end

                table.insert(self.options, slider)
                acceptFlag(slider)

                if slider.flag then
                    library.flags[slider.flag] = slider.value
                end

                local z = library.zindexOrder.window + 25
                local objs = slider.objects

                objs.holder = utility:Draw('Square', {
                    Parent = self.objects.optionholder,
                    Size = ud2(1, 0, 0, M.row.box - 4),
                    Transparency = 0,
                    ZIndex = z + 4,
                })

                objs.background = utility:Draw('Square', {
                    Parent = objs.holder,
                    Size = ud2(1, -6, 0, 12),
                    Position = ud2(0, 3, 1, -14),
                    ThemeColor = 'Option Background',
                    ZIndex = z + 2,
                })

                objs.slider = utility:Draw('Square', {
                    Parent = objs.background,
                    Size = ud2(0, 0, 1, 0),
                    ThemeColor = 'Accent',
                    ZIndex = z + 3,
                })

                objs.border1 = utility:Draw('Square', {
                    Parent = objs.background,
                    Size = ud2(1, 2, 1, 2),
                    Position = ud2(0, -1, 0, -1),
                    ThemeColor = 'Option Border 1',
                    ZIndex = z + 1,
                })

                objs.border2 = utility:Draw('Square', {
                    Parent = objs.border1,
                    Size = ud2(1, 2, 1, 2),
                    Position = ud2(0, -1, 0, -1),
                    ThemeColor = 'Option Border 2',
                    ZIndex = z,
                })

                objs.gradient = utility:Draw('Image', {
                    Parent = objs.background,
                    Size = ud2(1, 0, 1, 0),
                    Data = library.images.gradientp90,
                    Transparency = .65,
                    ZIndex = z + 4,
                })

                objs.text = utility:Draw('Text', {
                    Parent = objs.holder,
                    Position = ud2(0, 3, 0, 1),
                    ThemeColor = 'Option Text 3',
                    Size = 12,
                    Font = 2,
                    Outline = true,
                    ZIndex = z + 1,
                })

                objs.plusDetector = utility:Draw('Square', {
                    Parent = objs.holder,
                    Size = ud2(0, 13, 0, 13),
                    Position = ud2(1, -28, 0, 1),
                    Transparency = 0,
                    ZIndex = z + 5,
                })

                objs.minusDetector = utility:Draw('Square', {
                    Parent = objs.holder,
                    Size = ud2(0, 13, 0, 13),
                    Position = ud2(1, -14, 0, 1),
                    Transparency = 0,
                    ZIndex = z + 5,
                })

                objs.plusText = utility:Draw('Text', {
                    Parent = objs.plusDetector,
                    Position = ud2(.5, 0, 0, -1),
                    ThemeColor = 'Option Text 3',
                    Text = '+',
                    Size = 12,
                    Font = 2,
                    Outline = true,
                    Center = true,
                    ZIndex = z + 4,
                })

                objs.minusText = utility:Draw('Text', {
                    Parent = objs.minusDetector,
                    Position = ud2(.5, 0, 0, -1),
                    ThemeColor = 'Option Text 3',
                    Text = '-',
                    Size = 12,
                    Font = 2,
                    Outline = true,
                    Center = true,
                    ZIndex = z + 4,
                })

                hoverBorder(slider, function()
                    return slider.dragging
                end)

                utility:Connection(objs.plusDetector.MouseButton1Down, function()
                    slider:SetValue(slider.value + (InputService:IsKeyDown(Enum.KeyCode.LeftShift) and 10 or slider.increment))
                end)

                utility:Connection(objs.minusDetector.MouseButton1Down, function()
                    slider:SetValue(slider.value - (InputService:IsKeyDown(Enum.KeyCode.LeftShift) and 10 or slider.increment))
                end)

                slider.format = function(self)
                    return self.text .. ': ' .. outputText(self)
                end

                bindSliderInput(slider)

                function slider:SetValue(value, nocallback)
                    setSliderValue(self, value, nocallback)
                end

                function slider:SetText(str)
                    if typeof(str) == 'string' then
                        self.text = str
                        self:SetValue(self.value, true)
                    end
                end

                bindTooltip(slider)
                slider:SetValue(slider.value, true)
                self:UpdateOptions()
                return slider
            end

            function section:AddButton(data)
                local button = {
                    class = 'button',
                    flag = data.flag,
                    text = '',
                    tooltip = '',
                    order = #self.options + 1,
                    callback = function() end,
                    confirm = false,
                    enabled = true,
                    risky = false,
                    subbuttons = {},
                    objects = {},
                }

                for key, value in next, data do
                    if key ~= 'objects' then
                        button[key] = value
                    end
                end

                table.insert(self.options, button)
                acceptFlag(button)

                local z = library.zindexOrder.window + 25
                local objs = button.objects

                objs.holder = utility:Draw('Square', {
                    Parent = self.objects.optionholder,
                    Size = ud2(1, 0, 0, M.row.button),
                    Transparency = 0,
                    ZIndex = z + 4,
                })

                objs.background = utility:Draw('Square', {
                    Parent = objs.holder,
                    Size = ud2(1, -6, 0, 14),
                    Position = ud2(0, 3, 0, 2),
                    ThemeColor = 'Option Background',
                    ZIndex = z + 2,
                })

                objs.border1 = utility:Draw('Square', {
                    Parent = objs.background,
                    Size = ud2(1, 2, 1, 2),
                    Position = ud2(0, -1, 0, -1),
                    ThemeColor = 'Option Border 1',
                    ZIndex = z + 1,
                })

                objs.border2 = utility:Draw('Square', {
                    Parent = objs.border1,
                    Size = ud2(1, 2, 1, 2),
                    Position = ud2(0, -1, 0, -1),
                    ThemeColor = 'Option Border 2',
                    ZIndex = z,
                })

                objs.gradient = utility:Draw('Image', {
                    Parent = objs.background,
                    Size = ud2(1, 0, 1, 0),
                    Data = library.images.gradientp90,
                    Transparency = .65,
                    ZIndex = z + 3,
                })

                objs.text = utility:Draw('Text', {
                    Parent = objs.background,
                    Position = ud2(.5, 0, 0, -1),
                    ThemeColor = 'Option Text 3',
                    Size = 12,
                    Font = 2,
                    Outline = true,
                    Center = true,
                    ZIndex = z + 4,
                })

                utility:Connection(objs.holder.MouseEnter, function()
                    objs.border1.ThemeColor = 'Accent'
                end)

                utility:Connection(objs.holder.MouseLeave, function()
                    objs.border1.ThemeColor = 'Option Border 1'
                    objs.text.ThemeColor = button.risky and 'Risky Text' or 'Option Text 3'
                    objs.background.ThemeColor = 'Option Background'
                    objs.background.ThemeColorOffset = 0
                end)

                local clicked, counting = false, false

                utility:Connection(objs.holder.MouseButton1Down, function()
                    objs.text.ThemeColor = button.risky and 'Risky Text Enabled' or 'Option Text 2'
                    objs.background.ThemeColor = 'Accent'
                    objs.background.ThemeColorOffset = -95

                    task.spawn(function()
                        if button.confirm then
                            if clicked then
                                clicked = false
                                counting = false
                                objs.text.Text = button.text
                                button.callback()
                                return
                            end
                            clicked = true
                            counting = true
                            for index = 3, 1, -1 do
                                if not counting then
                                    break
                                end
                                objs.text.Text = 'Confirm ' .. button.text .. '? ' .. tostring(index)
                                task.wait(1)
                            end
                            clicked = false
                            counting = false
                            objs.text.Text = button.text
                        else
                            button.callback()
                        end
                    end)
                end)

                utility:Connection(objs.holder.MouseButton1Up, function()
                    objs.text.ThemeColor = button.risky and 'Risky Text' or 'Option Text 3'
                    objs.background.ThemeColor = 'Option Background'
                    objs.background.ThemeColorOffset = 0
                end)

                function button:UpdateOptions()
                    local count = 1 + #self.subbuttons
                    local width = (1 / count) - .005
                    self.objects.background.Size = ud2(width, -4, 0, 14)
                    for index, sub in next, self.subbuttons do
                        sub.objects.holder.Size = ud2(width, 0, 1, 0)
                        sub.objects.holder.Position = ud2(index * width + .01, 0, 0, 0)
                    end
                end

                function button:SetText(str)
                    if typeof(str) == 'string' then
                        self.text = str
                        self.objects.text.Text = str
                    end
                end

                function button:AddButton(subData)
                    local sub = {
                        class = 'button',
                        flag = subData.flag,
                        text = '',
                        tooltip = '',
                        order = #self.subbuttons + 1,
                        callback = function() end,
                        confirm = false,
                        enabled = true,
                        objects = {},
                    }

                    for key, value in next, subData do
                        if key ~= 'objects' then
                            sub[key] = value
                        end
                    end

                    table.insert(self.subbuttons, sub)
                    acceptFlag(sub)

                    local subz = library.zindexOrder.window + 25
                    local subObjects = sub.objects

                    subObjects.holder = utility:Draw('Square', {
                        Parent = self.objects.holder,
                        Size = ud2(1, 0, 1, 0),
                        Transparency = 0,
                        ZIndex = subz + 5,
                    })

                    subObjects.background = utility:Draw('Square', {
                        Parent = subObjects.holder,
                        Size = ud2(1, -4, 1, -4),
                        Position = ud2(0, 2, 0, 2),
                        ThemeColor = 'Option Background',
                        ZIndex = subz + 2,
                    })

                    subObjects.border1 = utility:Draw('Square', {
                        Parent = subObjects.background,
                        Size = ud2(1, 2, 1, 2),
                        Position = ud2(0, -1, 0, -1),
                        ThemeColor = 'Option Border 1',
                        ZIndex = subz + 1,
                    })

                    subObjects.gradient = utility:Draw('Image', {
                        Parent = subObjects.background,
                        Size = ud2(1, 0, 1, 0),
                        Data = library.images.gradientp90,
                        Transparency = .65,
                        ZIndex = subz + 3,
                    })

                    subObjects.text = utility:Draw('Text', {
                        Parent = subObjects.background,
                        Position = ud2(.5, 0, 0, -1),
                        ThemeColor = 'Option Text 3',
                        Size = 12,
                        Font = 2,
                        Outline = true,
                        Center = true,
                        ZIndex = subz + 4,
                    })

                    utility:Connection(subObjects.holder.MouseEnter, function()
                        subObjects.border1.ThemeColor = 'Accent'
                    end)

                    utility:Connection(subObjects.holder.MouseLeave, function()
                        subObjects.border1.ThemeColor = 'Option Border 1'
                        subObjects.text.ThemeColor = 'Option Text 3'
                        subObjects.background.ThemeColor = 'Option Background'
                        subObjects.background.ThemeColorOffset = 0
                    end)

                    utility:Connection(subObjects.holder.MouseButton1Up, function()
                        subObjects.text.ThemeColor = 'Option Text 3'
                        subObjects.background.ThemeColor = 'Option Background'
                        subObjects.background.ThemeColorOffset = 0
                    end)

                    local clicked, counting = false, false

                    utility:Connection(subObjects.holder.MouseButton1Down, function()
                        subObjects.text.ThemeColor = 'Option Text 2'
                        subObjects.background.ThemeColor = 'Accent'
                        subObjects.background.ThemeColorOffset = -95

                        task.spawn(function()
                            if sub.confirm then
                                if clicked then
                                    clicked = false
                                    counting = false
                                    subObjects.text.Text = sub.text
                                    sub.callback()
                                    return
                                end
                                clicked = true
                                counting = true
                                for index = 3, 1, -1 do
                                    if not counting then
                                        break
                                    end
                                    subObjects.text.Text = 'Confirm ' .. sub.text .. '? ' .. tostring(index)
                                    task.wait(1)
                                end
                                clicked = false
                                counting = false
                                subObjects.text.Text = sub.text
                            else
                                sub.callback()
                            end
                        end)
                    end)

                    function sub:SetText(str)
                        if typeof(str) == 'string' then
                            self.text = str
                            self.objects.text.Text = str
                        end
                    end

                    bindTooltip(sub)
                    sub:SetText(sub.text)
                    self:UpdateOptions()
                    return sub
                end

                bindTooltip(button)
                button:SetText(button.text)
                self:UpdateOptions()
                return button
            end

            function section:AddSeparator(data)
                local separator = {
                    class = 'separator',
                    flag = data.flag,
                    text = '',
                    tooltip = '',
                    order = #self.options + 1,
                    enabled = true,
                    objects = {},
                }

                for key, value in next, data do
                    if key ~= 'objects' then
                        separator[key] = value
                    end
                end

                table.insert(self.options, separator)
                acceptFlag(separator)

                local z = library.zindexOrder.window + 25
                local objs = separator.objects

                objs.holder = utility:Draw('Square', {
                    Parent = self.objects.optionholder,
                    Size = ud2(1, 0, 0, M.row.separator),
                    Transparency = 0,
                    ZIndex = z + 1,
                })

                objs.text = utility:Draw('Text', {
                    Parent = objs.holder,
                    Position = ud2(0, 3, 0, 1),
                    ThemeColor = 'Option Text 3',
                    Size = 12,
                    Font = 2,
                    Outline = true,
                    ZIndex = z + 2,
                })

                objs.line = utility:Draw('Square', {
                    Parent = objs.holder,
                    Size = ud2(1, -6, 0, 1),
                    Position = ud2(0, 3, 0, 14),
                    ThemeColor = 'Option Border 1',
                    ZIndex = z + 1,
                })

                function separator:SetText(str)
                    if typeof(str) == 'string' then
                        self.text = str
                        self.objects.text.Text = str
                    end
                end

                separator:SetText(separator.text)
                self:UpdateOptions()
                return separator
            end

            function section:AddColor(data)
                local color = {
                    class = 'color',
                    flag = data.flag,
                    text = '',
                    tooltip = '',
                    order = #self.options + 1,
                    callback = function() end,
                    color = c3(1, 1, 1),
                    trans = 0,
                    open = false,
                    enabled = true,
                    objects = {},
                }

                for key, value in next, data do
                    if key ~= 'objects' then
                        color[key] = value
                    end
                end

                table.insert(self.options, color)
                acceptFlag(color)

                if color.flag then
                    library.flags[color.flag] = color.color
                end

                local z = library.zindexOrder.window + 25
                local objs = color.objects

                objs.holder = utility:Draw('Square', {
                    Parent = self.objects.optionholder,
                    Size = ud2(1, 0, 0, M.row.button - 2),
                    Transparency = 0,
                    ZIndex = z + 4,
                })

                objs.label = utility:Draw('Text', {
                    Parent = objs.holder,
                    Position = ud2(0, 3, 0, 1),
                    ThemeColor = 'Option Text 3',
                    Size = 12,
                    Font = 2,
                    Outline = true,
                    ZIndex = z + 1,
                })

                objs.background = utility:Draw('Square', {
                    Parent = objs.holder,
                    Size = ud2(1, -6, 0, 14),
                    Position = ud2(0, 3, 0, 14),
                    ZIndex = z + 2,
                })

                objs.holder.Size = ud2(1, 0, 0, 30)

                objs.gradient = utility:Draw('Image', {
                    Parent = objs.background,
                    Size = ud2(1, 0, 1, 0),
                    Data = library.images.gradientp45,
                    Transparency = .25,
                    ZIndex = z + 3,
                })

                objs.border1 = utility:Draw('Square', {
                    Parent = objs.background,
                    Size = ud2(1, 2, 1, 2),
                    Position = ud2(0, -1, 0, -1),
                    ThemeColor = 'Option Border 1',
                    ZIndex = z + 1,
                })

                objs.border2 = utility:Draw('Square', {
                    Parent = objs.border1,
                    Size = ud2(1, 2, 1, 2),
                    Position = ud2(0, -1, 0, -1),
                    ThemeColor = 'Option Border 2',
                    ZIndex = z,
                })

                utility:Connection(objs.holder.MouseEnter, function()
                    objs.border1.ThemeColor = 'Accent'
                end)

                utility:Connection(objs.holder.MouseLeave, function()
                    objs.border1.ThemeColor = color.open and 'Accent' or 'Option Border 1'
                end)

                utility:Connection(objs.holder.MouseButton1Down, function()
                    color:SetOpen(not color.open)
                end)

                function color:SetColor(accent, nocallback)
                    if typeof(accent) ~= 'Color3' then
                        return
                    end
                    local h, s, v = accent:ToHSV()
                    accent = fromhsv(h, clamp(s, .005, .995), clamp(v, .005, .995))
                    self.color = accent
                    self.objects.background.Color = accent
                    if self.flag then
                        library.flags[self.flag] = accent
                    end
                    if self.open then
                        window.colorpicker:Visualize(self.color, self.trans)
                    end
                    if not nocallback then
                        self.callback(accent, self.trans)
                    end
                end

                function color:SetTrans(alpha, nocallback)
                    if typeof(alpha) ~= 'number' then
                        return
                    end
                    self.trans = alpha
                    if self.open then
                        window.colorpicker:Visualize(self.color, self.trans)
                    end
                    if not nocallback then
                        self.callback(self.color, alpha)
                    end
                end

                function color:SetOpen(bool)
                    if typeof(bool) ~= 'boolean' then
                        return
                    end
                    self.open = bool
                    if bool then
                        if window.colorpicker.selected and window.colorpicker.selected ~= self then
                            window.colorpicker.selected.open = false
                        end
                        window.colorpicker.selected = self
                        window.colorpicker.objects.background.Parent = self.objects.background
                        window.colorpicker.objects.background.Visible = true
                        window.colorpicker:Visualize(self.color, self.trans)
                    elseif window.colorpicker.selected == self then
                        window.colorpicker.selected = nil
                        window.colorpicker.objects.background.Parent = window.objects.background
                        window.colorpicker.objects.background.Visible = false
                    end
                end

                function color:SetText(str)
                    if typeof(str) == 'string' then
                        self.text = str
                        self.objects.label.Text = str
                    end
                end

                bindTooltip(color)
                color:SetText(color.text)
                color:SetColor(color.color, true)
                color:SetTrans(color.trans, true)
                self:UpdateOptions()
                return color
            end

            function section:AddBox(data)
                local box = {
                    class = 'box',
                    flag = data.flag,
                    text = '',
                    tooltip = '',
                    order = #self.options + 1,
                    input = '',
                    placeholder = '',
                    callback = function() end,
                    enabled = true,
                    focused = false,
                    objects = {},
                }

                for key, value in next, data do
                    if key ~= 'objects' then
                        box[key] = value
                    end
                end

                table.insert(self.options, box)
                acceptFlag(box)

                local z = library.zindexOrder.window + 25
                local objs = box.objects

                objs.holder = utility:Draw('Square', {
                    Parent = self.objects.optionholder,
                    Size = ud2(1, 0, 0, M.row.box),
                    Transparency = 0,
                    ZIndex = z + 4,
                })

                objs.label = utility:Draw('Text', {
                    Parent = objs.holder,
                    Position = ud2(0, 3, 0, 1),
                    ThemeColor = 'Option Text 3',
                    Size = 12,
                    Font = 2,
                    Outline = true,
                    ZIndex = z + 1,
                })

                objs.background = utility:Draw('Square', {
                    Parent = objs.holder,
                    Size = ud2(1, -6, 0, 14),
                    Position = ud2(0, 3, 0, 14),
                    ThemeColor = 'Option Background',
                    ZIndex = z + 2,
                })

                objs.border1 = utility:Draw('Square', {
                    Parent = objs.background,
                    Size = ud2(1, 2, 1, 2),
                    Position = ud2(0, -1, 0, -1),
                    ThemeColor = 'Option Border 1',
                    ZIndex = z + 1,
                })

                objs.border2 = utility:Draw('Square', {
                    Parent = objs.border1,
                    Size = ud2(1, 2, 1, 2),
                    Position = ud2(0, -1, 0, -1),
                    ThemeColor = 'Option Border 2',
                    ZIndex = z,
                })

                objs.inputText = utility:Draw('Text', {
                    Parent = objs.background,
                    Position = ud2(0, 4, 0, -1),
                    ThemeColor = 'Option Text 2',
                    Size = 12,
                    Font = 2,
                    Outline = true,
                    ZIndex = z + 3,
                })

                utility:Connection(objs.holder.MouseEnter, function()
                    objs.border1.ThemeColor = 'Accent'
                end)

                utility:Connection(objs.holder.MouseLeave, function()
                    objs.border1.ThemeColor = box.focused and 'Accent' or 'Option Border 1'
                end)

                utility:Connection(objs.holder.MouseButton1Down, function()
                    if box.focused then
                        box:ReleaseFocus(true)
                    else
                        box:CaptureFocus(false)
                    end
                end)

                function box:SetInput(str, nocallback)
                    self.input = tostring(str)
                    self.objects.inputText.Text = self.input
                    if self.flag then
                        library.flags[self.flag] = self.input
                    end
                    if not nocallback then
                        self.callback(self.input)
                    end
                end

                function box:SetText(str)
                    if typeof(str) == 'string' then
                        self.text = str
                        self.objects.label.Text = str
                    end
                end

                function box:CaptureFocus(clear)
                    if clear then
                        self:SetInput('')
                    end
                    self.focused = true
                    self.objects.border1.ThemeColor = 'Accent'
                    self.objects.inputText.Text = self.input .. '_'
                end

                function box:ReleaseFocus(apply)
                    self.focused = false
                    self.objects.border1.ThemeColor = self.objects.holder._.Hover and 'Accent' or 'Option Border 1'
                    self.objects.inputText.Text = self.input
                    if apply then
                        self:SetInput(self.input)
                    end
                end

                utility:Connection(InputService.InputBegan, function(input)
                    if not box.focused then
                        return
                    end
                    if input.KeyCode == Enum.KeyCode.Backspace then
                        box:SetInput(box.input:sub(1, -2), true)
                        box.objects.inputText.Text = box.input .. '_'
                    elseif input.KeyCode == Enum.KeyCode.Return then
                        box:ReleaseFocus(true)
                    end
                end)

                utility:Connection(InputService.InputChanged, function(input)
                    if not box.focused or input.UserInputType ~= Enum.UserInputType.Keyboard then
                        return
                    end
                    local character = input.KeyCode.Name
                    if #character == 1 then
                        box:SetInput(box.input .. character:lower(), true)
                        box.objects.inputText.Text = box.input .. '_'
                    elseif character == 'Space' then
                        box:SetInput(box.input .. ' ', true)
                        box.objects.inputText.Text = box.input .. '_'
                    end
                end)

                bindTooltip(box)
                box:SetText(box.text)
                box:SetInput(box.input, true)
                self:UpdateOptions()
                return box
            end

            function section:AddBind(data)
                local bind = {
                    class = 'bind',
                    flag = data.flag,
                    text = '',
                    tooltip = '',
                    bind = 'none',
                    mode = 'toggle',
                    order = #self.options + 1,
                    callback = function() end,
                    keycallback = function() end,
                    nomouse = false,
                    noindicator = false,
                    state = false,
                    enabled = true,
                    binding = false,
                    objects = {},
                }

                for key, value in next, data do
                    if key ~= 'objects' then
                        bind[key] = value
                    end
                end

                table.insert(self.options, bind)
                acceptFlag(bind)

                local z = library.zindexOrder.window + 25
                local objs = bind.objects

                objs.holder = utility:Draw('Square', {
                    Parent = self.objects.optionholder,
                    Size = ud2(1, 0, 0, M.row.bind),
                    Transparency = 0,
                    ZIndex = z + 4,
                })

                objs.label = utility:Draw('Text', {
                    Parent = objs.holder,
                    Position = ud2(0, 3, 0, 1),
                    ThemeColor = 'Option Text 2',
                    Size = 12,
                    Font = 2,
                    Outline = true,
                    ZIndex = z + 1,
                })

                objs.keyText = utility:Draw('Text', {
                    Parent = objs.holder,
                    Position = ud2(1, -50, 0, 1),
                    ThemeColor = 'Option Text 3',
                    Size = 12,
                    Font = 2,
                    Outline = true,
                    ZIndex = z + 1,
                })

                utility:Connection(objs.holder.MouseEnter, function()
                    objs.keyText.ThemeColor = 'Accent'
                end)

                utility:Connection(objs.holder.MouseLeave, function()
                    objs.keyText.ThemeColor = bind.binding and 'Accent' or 'Option Text 3'
                end)

                utility:Connection(objs.holder.MouseButton1Down, function()
                    if not bind.binding then
                        bind:SetKeyText('...')
                        bind.binding = true
                    end
                end)

                local holdConnection

                function bind:SetBind(keybind, quiet)
                    if holdConnection then
                        holdConnection:Disconnect()
                        holdConnection = nil
                        if bind.flag then
                            library.flags[bind.flag] = false
                        end
                        if not quiet then
                            bind.callback(false)
                        end
                    end

                    local name = 'NONE'
                    self.bind = keybind or 'none'

                    if self.bind == 'none' or self.bind == Enum.KeyCode.Backspace then
                        self.bind = 'none'
                        self.state = true
                        if self.flag then
                            library.flags[self.flag] = true
                        end
                        if not quiet then
                            self.callback(true)
                        end
                        self:SetKeyText('NONE')
                        return
                    end

                    name = (keyNames[self.bind] or self.bind.Name or tostring(self.bind)):upper()
                    self.state = false
                    if self.flag then
                        library.flags[self.flag] = false
                    end
                    if not quiet then
                        self.callback(false)
                        self.keycallback(self.bind)
                    end
                    self:SetKeyText(name)
                    objs.keyText.ThemeColor = objs.holder._.Hover and 'Accent' or 'Option Text 3'
                end

                function bind:SetKeyText(str)
                    objs.keyText.Text = '[' .. tostring(str) .. ']'
                    objs.keyText.Position = ud2(1, -(objs.keyText.TextBounds.X + 4), 0, 1)
                end

                function bind:SetText(str)
                    if typeof(str) == 'string' then
                        self.text = str
                        self.objects.label.Text = str
                    end
                end

                utility:Connection(InputService.InputBegan, function(input)
                    if InputService:GetFocusedTextBox() then
                        return
                    elseif bind.binding then
                        local mouse = table.find({Enum.UserInputType.MouseButton1, Enum.UserInputType.MouseButton2, Enum.UserInputType.MouseButton3}, input.UserInputType) and not bind.nomouse
                        bind:SetBind(mouse and input.UserInputType or (not table.find(blacklistedKeys, input.KeyCode)) and input.KeyCode or nil)
                        bind.binding = false
                    elseif bind.bind == 'none' then
                        bind.state = true
                        if bind.flag then
                            library.flags[bind.flag] = true
                        end
                    elseif (input.KeyCode == bind.bind or input.UserInputType == bind.bind) then
                        if bind.mode == 'toggle' then
                            bind.state = not bind.state
                            if bind.flag then
                                library.flags[bind.flag] = bind.state
                            end
                            bind.callback(bind.state)
                        elseif bind.mode == 'hold' then
                            if bind.flag then
                                library.flags[bind.flag] = true
                            end
                            holdConnection = utility:Connection(RunService.RenderStepped, function()
                                bind.callback(true)
                            end)
                        end
                    end
                end)

                utility:Connection(InputService.InputEnded, function(input)
                    if bind.bind ~= 'none' and (input.KeyCode == bind.bind or input.UserInputType == bind.bind) then
                        if holdConnection then
                            holdConnection:Disconnect()
                            holdConnection = nil
                            if bind.flag then
                                library.flags[bind.flag] = false
                            end
                            bind.callback(false)
                        end
                    end
                end)

                bindTooltip(bind)
                bind:SetText(bind.text)
                bind:SetBind(bind.bind, true)
                self:UpdateOptions()
                return bind
            end

            function section:AddList(data)
                local list = {
                    class = 'list',
                    flag = data.flag,
                    text = '',
                    selected = '',
                    tooltip = '',
                    order = #self.options + 1,
                    callback = function() end,
                    enabled = true,
                    multi = false,
                    open = false,
                    values = {},
                    objects = {},
                }

                for key, value in next, data do
                    if key ~= 'objects' then
                        list[key] = value
                    end
                end

                table.insert(self.options, list)
                acceptFlag(list)

                if list.flag then
                    library.flags[list.flag] = list.selected
                end

                local z = library.zindexOrder.window + 25
                local objs = list.objects

                objs.holder = utility:Draw('Square', {
                    Parent = self.objects.optionholder,
                    Size = ud2(1, 0, 0, 32),
                    Transparency = 0,
                    ZIndex = z + 4,
                })

                objs.background = utility:Draw('Square', {
                    Parent = objs.holder,
                    Size = ud2(1, -6, 0, 14),
                    Position = ud2(0, 3, 0, 16),
                    ThemeColor = 'Option Background',
                    ZIndex = z + 2,
                })

                objs.border1 = utility:Draw('Square', {
                    Parent = objs.background,
                    Size = ud2(1, 2, 1, 2),
                    Position = ud2(0, -1, 0, -1),
                    ThemeColor = 'Option Border 1',
                    ZIndex = z + 1,
                })

                objs.border2 = utility:Draw('Square', {
                    Parent = objs.border1,
                    Size = ud2(1, 2, 1, 2),
                    Position = ud2(0, -1, 0, -1),
                    ThemeColor = 'Option Border 2',
                    ZIndex = z,
                })

                objs.gradient = utility:Draw('Image', {
                    Parent = objs.background,
                    Size = ud2(1, 0, 1, 0),
                    Data = library.images.gradientp90,
                    Transparency = .65,
                    ZIndex = z + 4,
                })

                objs.inputText = utility:Draw('Text', {
                    Parent = objs.background,
                    Position = ud2(0, 4, 0, -1),
                    ThemeColor = 'Option Text 2',
                    Text = 'none',
                    Size = 12,
                    Font = 2,
                    Outline = true,
                    ZIndex = z + 5,
                })

                objs.openText = utility:Draw('Text', {
                    Parent = objs.background,
                    Position = ud2(1, -10, 0, -1),
                    ThemeColor = 'Option Text 3',
                    Text = '+',
                    Size = 12,
                    Font = 2,
                    Outline = true,
                    ZIndex = z + 5,
                })

                utility:Connection(objs.holder.MouseEnter, function()
                    objs.border1.ThemeColor = 'Accent'
                end)

                utility:Connection(objs.holder.MouseLeave, function()
                    objs.border1.ThemeColor = list.open and 'Accent' or 'Option Border 1'
                end)

                utility:Connection(objs.holder.MouseButton1Down, function()
                    if list.open then
                        list.open = false
                        objs.openText.Text = '+'
                        if window.dropdown.selected == list then
                            window.dropdown.selected = nil
                            window.dropdown.objects.background.Visible = false
                        end
                    else
                        if window.dropdown.selected then
                            window.dropdown.selected.open = false
                        end
                        list.open = true
                        objs.openText.Text = '-'
                        window.dropdown.selected = list
                        window.dropdown.objects.background.Parent = objs.holder
                        window.dropdown.objects.background.Visible = true
                        window.dropdown:Refresh()
                    end
                end)

                function list:Select(option, nocallback)
                    if typeof(option) == 'table' then
                        option = self.multi and option or (#option == 0 and nil or option[1])
                    elseif self.multi then
                        option = {option}
                    end

                    if option == nil then
                        return
                    end

                    self.selected = option
                    local text
                    if typeof(option) == 'table' then
                        text = #option == 0 and 'none' or table.concat(option, ', ')
                    else
                        text = tostring(option)
                    end

                    local label = self.objects.inputText
                    label.Text = text

                    if label.TextBounds.X > self.objects.background.Object.Size.X - 12 then
                        local characters = {}
                        for index = 1, #text do
                            characters[index] = text:sub(index, index)
                        end
                        for index = 1, #characters do
                            label.Text = table.concat(characters, '', 1, index)
                            if label.TextBounds.X > self.objects.background.Object.Size.X - 12 then
                                label.Text = label.Text:sub(1, math.max(1, #label.Text - 4)) .. '...'
                                break
                            end
                        end
                    end

                    if self.flag then
                        library.flags[self.flag] = self.selected
                    end

                    if not nocallback then
                        self.callback(self.selected)
                    end
                end

                function list:AddValue(value)
                    table.insert(self.values, tostring(value))
                    if window.dropdown.selected == list then
                        window.dropdown:Refresh()
                    end
                end

                function list:RemoveValue(value)
                    local found = table.find(self.values, tostring(value))
                    if found then
                        table.remove(self.values, found)
                        if window.dropdown.selected == list then
                            window.dropdown:Refresh()
                        end
                    end
                end

                function list:ClearValues()
                    table.clear(self.values)
                    if window.dropdown.selected == list then
                        window.dropdown:Refresh()
                    end
                end

                function list:SetText(str)
                    if typeof(str) == 'string' then
                        self.text = str
                    end
                end

                bindTooltip(list)
                list:Select((data.value or data.selected) or (list.multi and 'none' or list.values[1]), true)
                self:UpdateOptions()
                return list
            end

            function section:AddText(data)
                local text = {
                    class = 'text',
                    flag = data.flag,
                    text = data.text or '',
                    tooltip = '',
                    order = #self.options + 1,
                    enabled = true,
                    objects = {},
                }

                for key, value in next, data do
                    if key ~= 'objects' then
                        text[key] = value
                    end
                end

                table.insert(self.options, text)
                acceptFlag(text)

                local z = library.zindexOrder.window + 25
                local objs = text.objects

                objs.holder = utility:Draw('Square', {
                    Parent = self.objects.optionholder,
                    Size = ud2(1, 0, 0, M.row.text),
                    Transparency = 0,
                    ZIndex = z + 1,
                })

                objs.text = utility:Draw('Text', {
                    Parent = objs.holder,
                    Position = ud2(0, 3, 0, 0),
                    ThemeColor = 'Option Text 2',
                    Size = 12,
                    Font = 2,
                    Outline = true,
                    ZIndex = z + 2,
                })

                function text:SetText(str)
                    if typeof(str) == 'string' then
                        self.text = str
                        self.objects.text.Text = str
                        self.objects.holder.Size = ud2(1, 0, 0, self.objects.text.TextBounds.Y + 6)
                        section:UpdateOptions()
                    end
                end

                bindTooltip(text)
                text:SetText(text.text)
                self:UpdateOptions()
                return text
            end

            tab:Layout()
            return section
        end

        if window.selectedTab == nil then
            tab:Select()
        end

        window:UpdateTabs()
        return tab
    end

    function window:UpdateTabs()
        table.sort(self.tabs, function(a, b)
            return a.order < b.order
        end)

        local position = 0

        for _, tab in next, self.tabs do
            local tabObjects = tab.objects
            tab.selected = tab == self.selectedTab
            tabObjects.background.ThemeColor = tab.selected and 'Selected Tab Background' or 'Unselected Tab Background'
            tabObjects.background.Size = ud2(0, tabObjects.text.TextBounds.X + 16, 1, 0)
            tabObjects.background.Position = ud2(0, position, 0, 0)
            tabObjects.text.ThemeColor = tab.selected and 'Selected Tab Text' or 'Unselected Tab Text'
            tabObjects.text.Position = ud2(.5, 0, 0, 2)
            tabObjects.topBorder.ThemeColor = tab.selected and 'Accent' or 'Unselected Tab Background'
            position = position + tabObjects.background.Size.X.Offset + 1
            tab:Layout()
        end
    end

    do
        local picker = window.colorpicker
        local pickerObjects = picker.objects
        local pickerz = library.zindexOrder.colorpicker

        pickerObjects.background = utility:Draw('Square', {
            Visible = false,
            Size = ud2(0, 200, 0, 250),
            Position = ud2(1, -204, 1, -256),
            ThemeColor = 'Background',
            ZIndex = pickerz,
            Parent = objs.background,
            Clip = true,
        })

        pickerObjects.border1 = utility:Draw('Square', {
            Size = ud2(1, 2, 1, 2),
            Position = ud2(0, -1, 0, -1),
            ThemeColor = 'Border 1',
            ZIndex = pickerz - 1,
            Parent = pickerObjects.background,
        })

        pickerObjects.border2 = utility:Draw('Square', {
            Size = ud2(1, 2, 1, 2),
            Position = ud2(0, -1, 0, -1),
            ThemeColor = 'Border 3',
            ZIndex = pickerz - 2,
            Parent = pickerObjects.border1,
        })

        pickerObjects.statusText = utility:Draw('Text', {
            Position = ud2(0, 5, 0, 3),
            ThemeColor = 'Option Text 1',
            Text = 'Editing : Unknown',
            Size = 12,
            Font = 2,
            Outline = true,
            ZIndex = pickerz + 1,
            Parent = pickerObjects.background,
        })

        pickerObjects.mainColor = utility:Draw('Square', {
            Size = ud2(0, 175, 0, 175),
            Position = ud2(0, 5, 0, 22),
            Color = c3(1, 0, 0),
            ZIndex = pickerz + 2,
            Parent = pickerObjects.background,
        })

        pickerObjects.sat = utility:Draw('Image', {
            Size = ud2(1, 0, 1, 0),
            Data = decode(INLINE_SAT),
            ZIndex = pickerz + 3,
            Parent = pickerObjects.mainColor,
        })

        pickerObjects.val = utility:Draw('Image', {
            Size = ud2(1, 0, 1, 0),
            Data = decode(INLINE_VAL),
            ZIndex = pickerz + 4,
            Parent = pickerObjects.mainColor,
        })

        pickerObjects.colorBorder = utility:Draw('Square', {
            Size = ud2(1, 2, 1, 2),
            Position = ud2(0, -1, 0, -1),
            ThemeColor = 'Border',
            ZIndex = pickerz + 1,
            Parent = pickerObjects.mainColor,
        })

        pickerObjects.mainDetector = utility:Draw('Square', {
            Size = ud2(1, 0, 1, 0),
            Transparency = 0,
            ZIndex = pickerz + 10,
            Parent = pickerObjects.mainColor,
        })

        pickerObjects.hue = utility:Draw('Image', {
            Size = ud2(0, 175, 0, 10),
            Position = ud2(0, 5, 0, 202),
            Data = library.images.colorhue,
            ZIndex = pickerz + 2,
            Parent = pickerObjects.background,
        })

        pickerObjects.hueBorder = utility:Draw('Square', {
            Size = ud2(1, 2, 1, 2),
            Position = ud2(0, -1, 0, -1),
            ThemeColor = 'Border',
            ZIndex = pickerz + 1,
            Parent = pickerObjects.hue,
        })

        pickerObjects.hueDetector = utility:Draw('Square', {
            Size = ud2(1, 0, 1, 0),
            Transparency = 0,
            ZIndex = pickerz + 10,
            Parent = pickerObjects.hue,
        })

        pickerObjects.hueSlider = utility:Draw('Square', {
            Size = ud2(0, 1, 1, 0),
            Color = c3(1, 1, 1),
            ZIndex = pickerz + 4,
            Parent = pickerObjects.hue,
        })

        pickerObjects.transColor = utility:Draw('Square', {
            Size = ud2(0, 10, 0, 175),
            Position = ud2(0, 184, 0, 22),
            Color = c3(1, 0, 0),
            ZIndex = pickerz + 2,
            Parent = pickerObjects.background,
        })

        pickerObjects.trans = utility:Draw('Image', {
            Size = ud2(1, 0, 1, 0),
            Data = library.images.colortrans,
            ZIndex = pickerz + 3,
            Parent = pickerObjects.transColor,
        })

        pickerObjects.transBorder = utility:Draw('Square', {
            Size = ud2(1, 2, 1, 2),
            Position = ud2(0, -1, 0, -1),
            ThemeColor = 'Border',
            ZIndex = pickerz + 1,
            Parent = pickerObjects.transColor,
        })

        pickerObjects.transDetector = utility:Draw('Square', {
            Size = ud2(1, 0, 1, 0),
            Transparency = 0,
            ZIndex = pickerz + 10,
            Parent = pickerObjects.transColor,
        })

        pickerObjects.pointer = utility:Draw('Square', {
            Size = ud2(0, 3, 0, 3),
            Position = ud2(0, 0, 0, 0),
            Color = c3(1, 1, 1),
            ZIndex = pickerz + 6,
            Parent = pickerObjects.mainColor,
        })

        pickerObjects.pointerBorder = utility:Draw('Square', {
            Size = ud2(1, 2, 1, 2),
            Position = ud2(0, -1, 0, -1),
            Color = c3(0, 0, 0),
            ZIndex = pickerz + 5,
            Parent = pickerObjects.pointer,
        })

        local draggingHue, draggingSat, draggingTrans = false, false, false

        local function updateSatVal(position)
            if picker.selected == nil then
                return
            end
            local hue = select(1, picker.selected.color:ToHSV())
            local width = pickerObjects.mainColor.Object.Size.X
            local height = pickerObjects.mainColor.Object.Size.Y
            local x = clamp((position.X - pickerObjects.mainColor.Object.Position.X) / width, 0, .995)
            local y = clamp((position.Y - pickerObjects.mainColor.Object.Position.Y) / height, 0, .995)
            local color = fromhsv(hue, 1 - x, 1 - y)
            picker.selected:SetColor(color)
            picker:Visualize(color, picker.selected.trans)
        end

        local function updateHue(position)
            if picker.selected == nil then
                return
            end
            local _, sat, val = picker.selected.color:ToHSV()
            local width = pickerObjects.hue.Object.Size.X
            local x = clamp((position.X - pickerObjects.hue.Object.Position.X) / width, 0, .995)
            local color = fromhsv(1 - x, sat, val)
            picker.selected:SetColor(color)
            picker:Visualize(color, picker.selected.trans)
        end

        local function updateTrans(position)
            if picker.selected == nil then
                return
            end
            local height = pickerObjects.transColor.Object.Size.Y
            local y = clamp((position.Y - pickerObjects.transColor.Object.Position.Y) / height, 0, .995)
            picker.selected:SetTrans(y)
            picker:Visualize(picker.selected.color, y)
        end

        utility:Connection(pickerObjects.mainDetector.MouseButton1Down, function(position)
            draggingSat = true
            updateSatVal(position)
        end)

        utility:Connection(pickerObjects.hueDetector.MouseButton1Down, function(position)
            draggingHue = true
            updateHue(position)
        end)

        utility:Connection(pickerObjects.transDetector.MouseButton1Down, function(position)
            draggingTrans = true
            updateTrans(position)
        end)

        utility:Connection(mousemove, function(position)
            if not library.open then
                return
            end
            if draggingSat then
                updateSatVal(position)
            elseif draggingHue then
                updateHue(position)
            elseif draggingTrans then
                updateTrans(position)
            end
        end)

        utility:Connection(button1up, function()
            draggingSat = false
            draggingHue = false
            draggingTrans = false
        end)

        function picker:Visualize(color, alpha)
            if typeof(color) ~= 'Color3' or typeof(alpha) ~= 'number' then
                return
            end
            local h, s, v = color:ToHSV()
            h = h == 0 and 1 or h
            self.color = color
            self.trans = alpha
            pickerObjects.mainColor.Color = fromhsv(h, 1, 1)
            pickerObjects.transColor.Color = fromhsv(h, s, v)
            pickerObjects.hueSlider.Position = ud2(1 - h, 0, 0, 0)
            pickerObjects.pointer.Position = ud2(1 - s, 0, 1 - v, 0)
            local label = 'Editing : Unknown'
            if self.selected then
                if self.selected.text and self.selected.text ~= '' then
                    label = tostring(self.selected.text)
                elseif self.selected.flag and self.selected.flag ~= '' then
                    label = tostring(self.selected.flag)
                end
            end
            pickerObjects.statusText.Text = label
        end

        picker:Visualize(picker.color, picker.trans)
    end

    do
        local dropdown = window.dropdown
        local dropdownObjects = dropdown.objects
        local dropdownz = library.zindexOrder.dropdown

        dropdownObjects.background = utility:Draw('Square', {
            Visible = false,
            Size = ud2(1, -3, 0, 50),
            Position = ud2(0, 3, 1, 0),
            ThemeColor = 'Background',
            ZIndex = dropdownz,
            Parent = objs.background,
        })

        dropdownObjects.border1 = utility:Draw('Square', {
            Size = ud2(1, 2, 1, 2),
            Position = ud2(0, -1, 0, -1),
            ThemeColor = 'Border 1',
            ZIndex = dropdownz - 1,
            Parent = dropdownObjects.background,
        })

        dropdownObjects.border2 = utility:Draw('Square', {
            Size = ud2(1, 2, 1, 2),
            Position = ud2(0, -1, 0, -1),
            ThemeColor = 'Border 3',
            ZIndex = dropdownz - 2,
            Parent = dropdownObjects.border1,
        })

        function dropdown:Refresh()
            local list = self.selected
            if list == nil then
                return
            end

            for index, value in next, list.values do
                local row = self.objects.values[index]
                if row == nil then
                    row = {}
                    row.background = utility:Draw('Square', {
                        Size = ud2(1, -4, 0, 14),
                        ThemeColor = 'Option Background',
                        ZIndex = dropdownz + 1,
                        Parent = dropdownObjects.background,
                    })
                    row.text = utility:Draw('Text', {
                        Position = ud2(0, 3, 0, 0),
                        ThemeColor = 'Option Text 2',
                        Text = tostring(value),
                        Size = 12,
                        Font = 2,
                        Outline = true,
                        ZIndex = dropdownz + 2,
                        Parent = row.background,
                    })
                    utility:Connection(row.background.MouseButton1Down, function()
                        local current = self.selected
                        if current == nil then
                            return
                        end
                        local selectedValue = current.values[index]
                        local nextSelected
                        if current.multi then
                            nextSelected = {}
                            for _, entry in next, current.selected do
                                if entry ~= 'none' then
                                    table.insert(nextSelected, entry)
                                end
                            end
                            local found = table.find(nextSelected, selectedValue)
                            if found then
                                table.remove(nextSelected, found)
                            else
                                table.insert(nextSelected, selectedValue)
                            end
                        else
                            nextSelected = selectedValue
                        end
                        current:Select(nextSelected)
                        if not current.multi then
                            current.open = false
                            current.objects.openText.Text = '+'
                            self.selected = nil
                            dropdownObjects.background.Visible = false
                        end
                        for otherIndex, otherValue in next, current.values do
                            local otherRow = self.objects.values[otherIndex]
                            if otherRow then
                                local isSelected = typeof(nextSelected) == 'table' and table.find(nextSelected, otherValue) or nextSelected == otherValue
                                otherRow.background.Transparency = isSelected and 1 or 0
                            end
                        end
                    end)
                    self.objects.values[index] = row
                end
            end

            for index, value in next, list.values do
                local row = self.objects.values[index]
                if row then
                    local isSelected = typeof(list.selected) == 'table' and table.find(list.selected, value) or list.selected == value
                    row.background.Transparency = isSelected and 1 or 0
                end
            end

            local y = 2
            for index, row in next, self.objects.values do
                local value = list.values[index]
                row.background.Visible = value ~= nil
                if value ~= nil then
                    row.background.Position = ud2(0, 2, 0, y)
                    row.text.Text = value
                    y = y + row.background.Object.Size.Y + 2
                end
            end

            dropdownObjects.background.Size = ud2(1, -6, 0, y)
        end

        dropdown:Refresh()
    end

    window:SetOpen(library.open)
    return window
end
function library:Unload()
    library.unloaded:Fire()
    ActionService:UnbindAction('EclipseFreezeMovement')

    if self.screenGui then
        pcall(function()
            self.screenGui:Destroy()
        end)
        self.screenGui = nil
    end
    for _, connection in next, self.connections do
        connection:Disconnect()
    end
    for object in next, self.drawings do
        pcall(function() object:Remove() end)
    end
    table.clear(self.drawings)
    table.clear(self.connections)
    getgenv().eclipse = nil
end

function library:SetTheme(theme)
    for key, value in next, theme do
        if library.theme[key] ~= nil or theme == library.theme then
            self.theme[key] = value
        end
    end
    self:UpdateThemeColors()
end

function library:UpdateThemeColors()
    for _, drawing in next, library.drawings do
        if drawing._.ThemeColor and library.theme[drawing._.ThemeColor] then
            pcall(function()
                drawing.Object.Color = utility:Theme(drawing._.ThemeColor, drawing._.ThemeColorOffset)
            end)
        end
    end
end

function library:GetFlag(flag)
    return self.flags[flag]
end

function library:SetFlag(flag, value)
    local option = self.options[flag]
    if option == nil then
        return false
    end
    if option.class == 'toggle' then
        option:SetState(value == true)
    elseif option.class == 'slider' then
        option:SetValue(tonumber(value) or option.value)
    elseif option.class == 'bind' then
        option:SetBind(value)
    elseif option.class == 'color' then
        option:SetColor(value)
    elseif option.class == 'list' then
        option:Select(value)
    elseif option.class == 'box' then
        option:SetInput(value)
    end
    return true
end

function library:GetConfig(name)
    if not isfile then
        return nil
    end
    local path = self.cheatname .. '/' .. self.gamename .. '/configs/' .. name .. self.fileext
    if isfile(path) then
        return readfile(path)
    end
end

function library:LoadConfig(name)
    local config = self:GetConfig(name)
    if not config then
        self:SendNotification('Error loading config: not found (' .. tostring(name) .. ')', 5, c3(1, 0, 0))
        return
    end

    local success, err = pcall(function()
        library.setByConfig = true
        for flag, value in next, Http:JSONDecode(config) do
            local option = library.options[flag]
            if option then
                if option.class == 'toggle' then
                    option:SetState(value == 1)
                elseif option.class == 'slider' then
                    option:SetValue(tonumber(value) or option.value)
                elseif option.class == 'bind' then
                    option:SetBind(value == 'none' and nil or (utility:HasProperty(Enum.KeyCode, value) and Enum.KeyCode[value] or Enum.UserInputType[value]))
                elseif option.class == 'color' then
                    option:SetColor(c3(value[1] or 1, value[2] or 1, value[3] or 1))
                    option:SetTrans(value[4] or 0)
                elseif option.class == 'list' then
                    option:Select(value)
                elseif option.class == 'box' then
                    option:SetInput(value)
                end
            end
        end
        library.setByConfig = false
    end)

    if success then
        self:SendNotification('Loaded config: ' .. name, 3, c3(0, 1, 0))
    else
        library.setByConfig = false
        self:SendNotification('Error loading config: ' .. tostring(err), 5, c3(1, 0, 0))
    end
end

function library:SaveConfig(name)
    if not self:GetConfig(name) then
        self:SendNotification('Error saving config: create it first (' .. tostring(name) .. ')', 5, c3(1, 0, 0))
        return
    end

    local success, err = pcall(function()
        local config = {}
        for flag, option in next, self.options do
            if option.class == 'toggle' then
                config[flag] = option.state and 1 or 0
            elseif option.class == 'slider' then
                config[flag] = option.value
            elseif option.class == 'bind' then
                config[flag] = typeof(option.bind) == 'string' and option.bind or option.bind.Name
            elseif option.class == 'color' then
                config[flag] = {option.color.R, option.color.G, option.color.B, option.trans}
            elseif option.class == 'list' then
                config[flag] = option.selected
            elseif option.class == 'box' then
                config[flag] = option.input
            end
        end
        writefile(self.cheatname .. '/' .. self.gamename .. '/configs/' .. name .. self.fileext, Http:JSONEncode(config))
    end)

    if success then
        self:SendNotification('Saved config: ' .. name, 3, c3(0, 1, 0))
    else
        self:SendNotification('Error saving config: ' .. tostring(err), 5, c3(1, 0, 0))
    end
end

function library:init()
    if self.hasInit then
        return
    end

    local tooltipObjects = {}
    self.tooltipObjects = tooltipObjects

    pcall(function()
        makefolder(self.cheatname)
        makefolder(self.cheatname .. '/assets')
        makefolder(self.cheatname .. '/' .. self.gamename)
        makefolder(self.cheatname .. '/' .. self.gamename .. '/configs')
    end)

    for name, url in next, self.images do
        pcall(function()
            if typeof(url) ~= 'string' or url:sub(1, 4) ~= 'http' then
                return
            end
            local cachePath = self.cheatname .. '/assets/' .. name .. '.oh'
            if not (isfile and isfile(cachePath)) then
                if writefile then
                    writefile(cachePath, game:HttpGet(url))
                end
            end
            if readfile then
                self.images[name] = readfile(cachePath)
            end
        end)
    end

    local screenGui = newInstance('ScreenGui')
    if syn and syn.protect_gui then
        syn.protect_gui(screenGui)
    end
    screenGui.Parent = game:GetService('CoreGui')
    screenGui.Enabled = false
    self.screenGui = screenGui

    utility:Connection(library.unloaded, function()
        screenGui:Destroy()
    end)

    self.cursor1 = utility:Draw('Triangle', {Filled = true, Color = c3(1, 1, 1), ZIndex = self.zindexOrder.cursor})
    self.cursor2 = utility:Draw('Triangle', {Filled = true, Color = fromrgb(85, 85, 85), ZIndex = self.zindexOrder.cursor - 1})
    self.cursor1.Visible = false
    self.cursor2.Visible = false

    local function updateCursor(position)
        self.cursor1.Visible = self.open
        self.cursor2.Visible = self.open
        if self.open then
            position = position or library.pointer or InputService:GetMouseLocation()
            self.cursor1.PointA = position
            self.cursor1.PointB = position + v2(14, 4)
            self.cursor1.PointC = position + v2(4, 14)
            self.cursor2.PointA = position + v2(1, 1)
            self.cursor2.PointB = position + v2(15, 5)
            self.cursor2.PointC = position + v2(5, 15)
        end
    end

    library.pointer = InputService:GetMouseLocation()

    local function pointerOf(input)
        local inputType = input.UserInputType
        if inputType == Enum.UserInputType.MouseMovement or inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.MouseButton2 or inputType == Enum.UserInputType.Touch then
            library.pointer = v2(input.Position.X, input.Position.Y)
            return library.pointer
        end
        return library.pointer or InputService:GetMouseLocation()
    end

    function self:SetOpen(bool)
        if typeof(bool) ~= 'boolean' then
            return
        end
        self.open = bool
        screenGui.Enabled = bool

        if bool and library.flags.disablemenumovement then
            ActionService:BindAction('EclipseFreezeMovement', function()
                return Enum.ContextActionResult.Sink
            end, false, unpack(Enum.PlayerActions:GetEnumItems()))
        else
            ActionService:UnbindAction('EclipseFreezeMovement')
        end

        updateCursor()

        for _, window in next, self.windows do
            window:SetOpen(bool)
        end

        self.CurrentTooltip = nil
        tooltipObjects.background.Visible = false
    end

    function self:SendNotification(message, time, color)
        if typeof(message) ~= 'string' then
            return
        end
        time = typeof(time) == 'number' and time or 5

        local notification = {}
        self.notifications[notification] = true

        local z = self.zindexOrder.notification

        notification.holder = utility:Draw('Square', {
            Position = ud2(0, 0, 0, 80),
            Transparency = 0,
        })

        notification.background = utility:Draw('Square', {
            Size = ud2(1, 0, 1, 0),
            Position = ud2(0, -400, 0, 0),
            ThemeColor = 'Background',
            ZIndex = z,
            Parent = notification.holder,
        })

        notification.border1 = utility:Draw('Square', {
            Size = ud2(1, 2, 1, 2),
            Position = ud2(0, -1, 0, -1),
            ThemeColor = 'Border 1',
            ZIndex = z - 1,
            Parent = notification.background,
        })

        notification.border2 = utility:Draw('Square', {
            Size = ud2(1, 2, 1, 2),
            Position = ud2(0, -1, 0, -1),
            ThemeColor = 'Border 3',
            ZIndex = z - 2,
            Parent = notification.border1,
        })

        notification.gradient = utility:Draw('Image', {
            Size = ud2(1, 0, 1, 0),
            Data = self.images.gradientp90,
            Transparency = .5,
            ZIndex = z + 1,
            Parent = notification.background,
        })

        notification.accent = utility:Draw('Square', {
            Size = ud2(0, 3, 1, -2),
            Position = ud2(0, 0, 0, 1),
            ThemeColor = color == nil and 'Accent' or nil,
            ZIndex = z + 2,
            Parent = notification.background,
        })

        notification.text = utility:Draw('Text', {
            Position = ud2(0, 10, 0, 1),
            ThemeColor = 'Primary Text',
            Text = message,
            Size = 13,
            Font = 2,
            Outline = true,
            ZIndex = z + 2,
            Parent = notification.background,
        })

        if color then
            notification.accent.Color = color
        end

        function notification:Remove()
            library.notifications[notification] = nil
            self.holder:Remove()
            library:UpdateNotifications()
        end

        task.spawn(function()
            self:UpdateNotifications()
            notification.background.Size = ud2(0, notification.text.TextBounds.X + 22, 0, 20)
            task.wait()
            utility:Tween(notification.background, 'Position', ud2(0, 0, 0, 0), .1)
            task.wait(time)
            for _, value in next, notification do
                if typeof(value) == 'table' or typeof(value) == 'userdata' then
                    pcall(function()
                        utility:Tween(value, 'Transparency', 0, .15)
                    end)
                end
            end
            utility:Connection(utility:Tween(notification.background, 'Position', ud2(0, -400, 0, 0), .25).Completed, function()
                notification:Remove()
            end)
        end)
    end

    function self:UpdateNotifications()
        local index = 0
        for notification in next, self.notifications do
            utility:Tween(notification.holder, 'Position', ud2(0, 0, 0, 80 + (index * 28)), .15)
            index = index + 1
        end
    end

    function self.NewIndicator(data)
        local indicator = {
            title = data.title or 'indicator',
            enabled = data.enabled or false,
            position = data.position or ud2(0, 15, 0, 300),
            values = {},
            objects = {},
            spacing = '   ',
        }

        table.insert(self.indicators, indicator)

        local z = self.zindexOrder.indicator
        local objs = indicator.objects

        objs.background = utility:Draw('Square', {
            Size = ud2(0, 200, 0, 16),
            Position = indicator.position,
            ThemeColor = 'Background',
            ZIndex = z,
        })

        objs.border1 = utility:Draw('Square', {
            Size = ud2(1, 2, 1, 2),
            Position = ud2(0, -1, 0, -1),
            ThemeColor = 'Border 1',
            ZIndex = z - 1,
            Parent = objs.background,
        })

        objs.border2 = utility:Draw('Square', {
            Size = ud2(1, 2, 1, 2),
            Position = ud2(0, -1, 0, -1),
            ThemeColor = 'Border 3',
            ZIndex = z - 2,
            Parent = objs.border1,
        })

        objs.topBorder = utility:Draw('Square', {
            Size = ud2(1, 0, 0, 1),
            ThemeColor = 'Accent',
            ZIndex = z + 1,
            Parent = objs.background,
        })

        objs.textLabel = utility:Draw('Text', {
            Position = ud2(.5, 0, 0, 1),
            ThemeColor = 'Primary Text',
            Text = indicator.title,
            Size = 13,
            Font = 2,
            Outline = true,
            Center = true,
            ZIndex = z + 2,
            Parent = objs.background,
        })

        function indicator:Update()
            local width = 125
            local y = 0

            table.sort(self.values, function(a, b)
                return a.order < b.order
            end)

            for _, value in next, self.values do
                value.objects.keyLabel.Text = tostring(value.key)
                value.objects.valueLabel.Text = tostring(value.value)
                value.objects.valueLabel.Position = ud2(1, -(value.objects.valueLabel.TextBounds.X + 3), 0, 0)
                value.objects.background.Position = ud2(0, 0, 1, 3 + y)
                value.objects.background.Visible = value.enabled

                if value.enabled then
                    y = y + 16 + 3
                    local needed = value.objects.keyLabel.TextBounds.X + 10 + value.objects.valueLabel.TextBounds.X
                    if needed > width then
                        width = needed
                    end
                end
            end

            self.objects.background.Size = ud2(0, width + 8, 0, 16)
            self.objects.background.Position = self.position
        end

        function indicator:AddValue(valueData)
            local value = {
                key = valueData.key or '',
                value = valueData.value or '',
                order = valueData.order or #self.values + 1,
                enabled = valueData.enabled == nil and true or valueData.enabled,
                objects = {},
            }

            table.insert(self.values, value)

            local vz = library.zindexOrder.indicator
            local valueObjects = value.objects

            valueObjects.background = utility:Draw('Square', {
                Size = ud2(1, 0, 0, 16),
                ThemeColor = 'Background',
                ZIndex = vz,
                Parent = objs.background,
            })

            valueObjects.border1 = utility:Draw('Square', {
                Size = ud2(1, 2, 1, 2),
                Position = ud2(0, -1, 0, -1),
                ThemeColor = 'Border 1',
                ZIndex = vz - 1,
                Parent = valueObjects.background,
            })

            valueObjects.border2 = utility:Draw('Square', {
                Size = ud2(1, 2, 1, 2),
                Position = ud2(0, -1, 0, -1),
                ThemeColor = 'Border 3',
                ZIndex = vz - 2,
                Parent = valueObjects.border1,
            })

            valueObjects.keyLabel = utility:Draw('Text', {
                Position = ud2(0, 3, 0, 1),
                ThemeColor = 'Option Text 2',
                Size = 13,
                Font = 2,
                Outline = true,
                ZIndex = vz + 2,
                Parent = valueObjects.background,
            })

            valueObjects.valueLabel = utility:Draw('Text', {
                Position = ud2(0, 0, 0, 1),
                ThemeColor = 'Option Text 2',
                Size = 13,
                Font = 2,
                Outline = true,
                ZIndex = vz + 2,
                Parent = valueObjects.background,
            })

            function value:Remove()
                local found = table.find(indicator.values, value)
                if found then
                    table.remove(indicator.values, found)
                end
                self.objects.background:Remove()
                indicator:Update()
            end

            function value:SetEnabled(bool)
                if typeof(bool) == 'boolean' then
                    self.enabled = bool
                    indicator:Update()
                end
            end

            function value:SetValue(str)
                self.value = tostring(str)
                indicator:Update()
            end

            function value:SetKey(str)
                self.key = tostring(str)
                indicator:Update()
            end

            self:Update()
            return value
        end

        function indicator:GetValue(index)
            if typeof(index) == 'number' then
                return self.values[index]
            end
            for _, value in next, self.values do
                if value.key == index then
                    return value
                end
            end
        end

        function indicator:SetEnabled(bool)
            if typeof(bool) == 'boolean' then
                self.enabled = bool
                self.objects.background.Visible = bool
                self:Update()
            end
        end

        function indicator:SetPosition(position)
            if typeof(position) == 'UDim2' then
                self.position = position
                self.objects.background.Position = position
            end
        end

        for key, value in next, data.values or {} do
            indicator:AddValue({key = tostring(key), value = tostring(value)})
        end

        indicator:SetEnabled(indicator.enabled)
        return indicator
    end

    utility:Connection(InputService.InputBegan, function(input, gameProcessed)
        if not self.hasInit then
            return
        end

        if input.KeyCode == (self.toggleKey or Enum.KeyCode.End) and not library.opening and not gameProcessed then
            self:SetOpen(not self.open)
            task.spawn(function()
                library.opening = true
                task.wait(.15)
                library.opening = false
            end)
        end

        if not library.open then
            return
        end

        local mousePosition = pointerOf(input)
        local hoverObject = utility:GetHoverObject()
        local hoverDrawing = hoverObject and library.drawings[hoverObject]
        local primary = input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch

        updateCursor(mousePosition)

        if primary then
            mb1down = true
            button1down:Fire()
            if hoverDrawing then
                hoverDrawing.MouseButton1Down:Fire(mousePosition)
            end
            if library.draggingSlider then
                local background = library.draggingSlider.objects.background.Object
                local relative = mousePosition - background.Position
                library.draggingSlider:SetValue(utility:ConvertNumberRange(relative.X, 0, background.Size.X, library.draggingSlider.min, library.draggingSlider.max))
            end
        elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
            if hoverDrawing then
                hoverDrawing.MouseButton2Down:Fire(mousePosition)
            end
        end
    end)

    utility:Connection(InputService.InputEnded, function(input)
        if not self.hasInit or not library.open then
            return
        end

        local mousePosition = pointerOf(input)
        local hoverObject = utility:GetHoverObject()
        local hoverDrawing = hoverObject and library.drawings[hoverObject]
        local primary = input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch

        if primary then
            mb1down = false
            button1up:Fire()
            if hoverDrawing then
                hoverDrawing.MouseButton1Up:Fire(mousePosition)
            end
        elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
            if hoverDrawing then
                hoverDrawing.MouseButton2Up:Fire(mousePosition)
            end
        end
    end)

    utility:Connection(InputService.InputChanged, function(input)
        if not library.open then
            return
        end

        if input.UserInputType == Enum.UserInputType.MouseWheel then
            local mousePosition = InputService:GetMouseLocation()
            for _, window in next, library.windows do
                if window.open then
                    for side = 1, 2 do
                        local column = window.columns[side]
                        if column and utility:MouseOver(column.holder.Object) then
                            window:Scroll(side, input.Position.Z * 20)
                        end
                    end
                end
                window:ApplyBounds()
            end
            return
        end

        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        local mousePosition = pointerOf(input)
        mousemove:Fire(mousePosition)
        updateCursor(mousePosition)

        if self.CurrentTooltip then
            tooltipObjects.background.Position = ud2(0, mousePosition.X + 14, 0, mousePosition.Y + 14)
            tooltipObjects.background.Size = ud2(0, tooltipObjects.text.TextBounds.X + 8 + (self.CurrentTooltip.risky and 58 or 0), 0, tooltipObjects.text.TextBounds.Y + 4)
        end

        local hoverObject = utility:GetHoverObject()

        for _, drawing in next, library.drawings do
            local hover = hoverObject == drawing.Object
            if hover and not drawing._.Hover then
                drawing._.Hover = true
                drawing.MouseEnter:Fire(mousePosition)
            elseif not hover and drawing._.Hover then
                drawing._.Hover = false
                drawing.MouseLeave:Fire(mousePosition)
            end
        end

        if mb1down and library.draggingSlider then
            local background = library.draggingSlider.objects.background.Object
            local relative = mousePosition - background.Position
            library.draggingSlider:SetValue(utility:ConvertNumberRange(relative.X, 0, background.Size.X, library.draggingSlider.min, library.draggingSlider.max))
        end
    end)

    do
        local z = library.zindexOrder.window + 3000

        tooltipObjects.background = utility:Draw('Square', {
            ThemeColor = 'Group Background',
            ZIndex = z,
            Visible = false,
        })

        tooltipObjects.border1 = utility:Draw('Square', {
            Size = ud2(1, 2, 1, 2),
            Position = ud2(0, -1, 0, -1),
            ThemeColor = 'Border 1',
            ZIndex = z - 1,
            Parent = tooltipObjects.background,
        })

        tooltipObjects.border2 = utility:Draw('Square', {
            Size = ud2(1, 4, 1, 4),
            Position = ud2(0, -2, 0, -2),
            ThemeColor = 'Border 3',
            ZIndex = z - 2,
            Parent = tooltipObjects.border1,
        })

        tooltipObjects.text = utility:Draw('Text', {
            Position = ud2(0, 3, 0, 0),
            ThemeColor = 'Primary Text',
            Size = 13,
            Font = 2,
            Outline = true,
            ZIndex = z + 1,
            Parent = tooltipObjects.background,
        })

        tooltipObjects.riskyText = utility:Draw('Text', {
            Position = ud2(0, 3, 0, 0),
            ThemeColor = 'Risky Text Enabled',
            Text = '[RISKY]',
            Size = 13,
            Font = 2,
            Outline = true,
            ZIndex = z + 1,
            Parent = tooltipObjects.background,
        })
    end

    do
        self.watermark = {
            objects = {},
            text = {
                {self.cheatname, true},
                {'Private', true},
                {self.gamename, true},
                {'0 fps', true},
                {'0ms', true},
                {'00:00:00', true},
                {'Jan 1, 2026', true},
            },
            lock = 'custom',
            position = ud2(0, 0, 0, 0),
            refreshrate = 25,
        }

        local objs = self.watermark.objects
        local z = self.zindexOrder.watermark

        objs.background = utility:Draw('Square', {
            Visible = false,
            Size = ud2(0, 200, 0, 17),
            Position = ud2(0, 0, 0, 0),
            ThemeColor = 'Background',
            ZIndex = z,
        })

        objs.border1 = utility:Draw('Square', {
            Size = ud2(1, 2, 1, 2),
            Position = ud2(0, -1, 0, -1),
            ThemeColor = 'Border 1',
            ZIndex = z - 1,
            Parent = objs.background,
        })

        objs.border2 = utility:Draw('Square', {
            Size = ud2(1, 2, 1, 2),
            Position = ud2(0, -1, 0, -1),
            ThemeColor = 'Border 3',
            ZIndex = z - 2,
            Parent = objs.border1,
        })

        objs.topBar = utility:Draw('Square', {
            Size = ud2(1, 0, 0, 1),
            ThemeColor = 'Accent',
            ZIndex = z + 1,
            Parent = objs.background,
        })

        objs.text = utility:Draw('Text', {
            Position = ud2(.5, 0, 0, 2),
            ThemeColor = 'Primary Text',
            Text = '',
            Size = 13,
            Font = 2,
            Outline = true,
            Center = true,
            ZIndex = z + 1,
            Parent = objs.background,
        })

        function self.watermark:Update()
            self.objects.background.Visible = library.flags.watermark_enabled == true
            if not library.flags.watermark_enabled then
                return
            end

            local date = os.date('%b %d, %Y', os.time())
            self.text[4][1] = library.stats.fps .. ' fps'
            self.text[5][1] = floor(library.stats.ping) .. 'ms'
            self.text[6][1] = os.date('%X', os.time())
            self.text[7][1] = date

            local parts = {}
            for _, entry in next, self.text do
                if entry[2] then
                    table.insert(parts, entry[1])
                end
            end

            self.objects.text.Text = table.concat(parts, ' | ')
            self.objects.background.Size = ud2(0, self.objects.text.TextBounds.X + 12, 0, 18)

            local size = self.objects.background.Object.Size
            local viewport = workspace.CurrentCamera.ViewportSize

            self.position = (
                self.lock == 'Top Right' and ud2(0, viewport.X - size.X - 15, 0, 15) or
                self.lock == 'Top Left' and ud2(0, 15, 0, 15) or
                self.lock == 'Bottom Right' and ud2(0, viewport.X - size.X - 15, 0, viewport.Y - size.Y - 15) or
                self.lock == 'Bottom Left' and ud2(0, 15, 0, viewport.Y - size.Y - 15) or
                self.lock == 'Top' and ud2(0, viewport.X / 2 - size.X / 2, 0, 15) or
                ud2((library.flags.watermark_x or 0) / 100, 0, (library.flags.watermark_y or 0) / 100, 0)
            )

            self.objects.background.Position = self.position
        end
    end

    local lastRefresh = tick()
    local statsService = game:GetService('Stats')

    utility:Connection(RunService.RenderStepped, function(step)
        library.stats.fps = floor(1 / step)
        local pingItem = statsService.Network.ServerStatsItem['Data Ping']
        if pingItem then
            library.stats.ping = pingItem:GetValue()
        end
        library.stats.sendkbps = statsService.DataSendKbps
        library.stats.receivekbps = statsService.DataReceiveKbps

        if (tick() - lastRefresh) * 1000 > self.watermark.refreshrate then
            lastRefresh = tick()
            self.watermark:Update()
        end
    end)

    self.keyIndicator = self.NewIndicator({title = 'Keybinds', position = ud2(0, 15, 0, 300), enabled = true})
    self.targetIndicator = self.NewIndicator({title = 'Target Info', position = ud2(0, 15, 0, 330), enabled = false})
    self.targetName = self.targetIndicator:AddValue({key = 'Name     :', value = 'nil'})
    self.targetDisplay = self.targetIndicator:AddValue({key = 'DName    :', value = 'nil'})
    self.targetHealth = self.targetIndicator:AddValue({key = 'Health   :', value = '0'})
    self.targetDistance = self.targetIndicator:AddValue({key = 'Distance :', value = '0m'})
    self.targetTool = self.targetIndicator:AddValue({key = 'Weapon   :', value = 'nil'})

    self.toggleKey = self.toggleKey or Enum.KeyCode.End

    self:UpdateThemeColors()
    self.hasInit = true
    self:SetOpen(true)
end

function library:CreateSettingsTab(menu)
    local settingsTab = menu:AddTab('Settings', 999)
    local configSection = settingsTab:AddSection('Config', 1)
    local interfaceSection = settingsTab:AddSection('Interface', 1)
    local indicatorSection = settingsTab:AddSection('Indicators', 2)
    local themeSection = settingsTab:AddSection('Theme', 2)

    configSection:AddBox({text = 'Config Name', flag = 'configinput'})
    configSection:AddList({text = 'Config', flag = 'selectedconfig', values = {}})

    local function refreshConfigs()
        if not listfiles then
            return
        end
        pcall(function()
            library.options.selectedconfig:ClearValues()
            for _, name in next, listfiles(library.cheatname .. '/' .. library.gamename .. '/configs') do
                local extension = '.' .. name:match('%.([^%.]+)$')
                if extension == library.fileext then
                    library.options.selectedconfig:AddValue(name:gsub('%.[^%.]+$', ''))
                end
            end
        end)
    end

    configSection:AddButton({text = 'Load', confirm = true, callback = function()
        library:LoadConfig(library.flags.selectedconfig)
    end}):AddButton({text = 'Save', confirm = true, callback = function()
        library:SaveConfig(library.flags.selectedconfig)
    end})

    configSection:AddButton({text = 'Create', confirm = true, callback = function()
        if library:GetConfig(library.flags.configinput) then
            library:SendNotification("Config '" .. tostring(library.flags.configinput) .. "' already exists", 5, c3(1, 0, 0))
            return
        end
        pcall(function()
            writefile(library.cheatname .. '/' .. library.gamename .. '/configs/' .. library.flags.configinput .. library.fileext, Http:JSONEncode({}))
        end)
        refreshConfigs()
    end}):AddButton({text = 'Delete', confirm = true, callback = function()
        if library:GetConfig(library.flags.selectedconfig) then
            pcall(function()
                delfile(library.cheatname .. '/' .. library.gamename .. '/configs/' .. library.flags.selectedconfig .. library.fileext)
            end)
            refreshConfigs()
        end
    end})

    refreshConfigs()

    interfaceSection:AddBind({text = 'Open / Close', flag = 'togglebind', nomouse = true, bind = library.toggleKey, callback = function(keybind)
        library.toggleKey = keybind
    end})

    interfaceSection:AddToggle({text = 'Freeze Movement', flag = 'disablemenumovement', state = false})

    interfaceSection:AddButton({text = 'Rejoin Server', confirm = true, callback = function()
        game:GetService('TeleportService'):TeleportToPlaceInstance(game.PlaceId, game.JobId)
    end})

    interfaceSection:AddButton({text = 'Rejoin Game', confirm = true, callback = function()
        game:GetService('TeleportService'):Teleport(game.PlaceId)
    end})

    interfaceSection:AddButton({text = 'Copy Join Script', callback = function()
        if setclipboard then
            setclipboard(([[game:GetService("TeleportService"):TeleportToPlaceInstance(%s, "%s")]]):format(game.PlaceId, game.JobId))
        end
    end})

    interfaceSection:AddButton({text = 'Unload', confirm = true, callback = function()
        library:Unload()
    end})

    indicatorSection:AddToggle({text = 'Watermark', flag = 'watermark_enabled', state = true})
    indicatorSection:AddSlider({text = 'Custom X', flag = 'watermark_x', suffix = '%', min = 0, max = 100, increment = .1, value = 1})
    indicatorSection:AddSlider({text = 'Custom Y', flag = 'watermark_y', suffix = '%', min = 0, max = 100, increment = .1, value = 2})
    indicatorSection:AddSeparator({text = 'Keybinds'})
    indicatorSection:AddToggle({text = 'Enabled', flag = 'keybind_indicator', state = true, callback = function(bool)
        library.keyIndicator:SetEnabled(bool)
    end})
    indicatorSection:AddSlider({text = 'Position X', flag = 'keybind_indicator_x', min = 0, max = 100, increment = .1, value = .1, callback = function()
        library.keyIndicator:SetPosition(ud2(library.flags.keybind_indicator_x / 100, 0, library.flags.keybind_indicator_y / 100, 0))
    end})
    indicatorSection:AddSlider({text = 'Position Y', flag = 'keybind_indicator_y', min = 0, max = 100, increment = .1, value = 45, callback = function()
        library.keyIndicator:SetPosition(ud2(library.flags.keybind_indicator_x / 100, 0, library.flags.keybind_indicator_y / 100, 0))
    end})

    local themeNames = {'Custom'}
    for _, preset in next, library.themes do
        table.insert(themeNames, preset.name)
    end

    local setByPreset = false

    themeSection:AddList({text = 'Presets', flag = 'preset_theme', values = themeNames, callback = function(name)
        if name == 'Custom' then
            return
        end
        setByPreset = true
        for _, preset in next, library.themes do
            if preset.name == name then
                for key, value in next, preset.theme do
                    if library.theme[key] ~= nil then
                        library.theme[key] = value
                    end
                end
                library:UpdateThemeColors()
                break
            end
        end
        setByPreset = false
    end}):Select('Default')

    for key, value in next, library.theme do
        themeSection:AddColor({text = key, flag = 'theme_' .. key, color = value, callback = function(color)
            library.theme[key] = color
            library:UpdateThemeColors()
            if not setByPreset and not library.setByConfig and library.options.preset_theme then
                library.options.preset_theme:Select('Custom')
            end
        end})
    end

    return settingsTab
end

library.images.sat = INLINE_SAT
library.images.val = INLINE_VAL

getgenv().eclipse = library

return library
