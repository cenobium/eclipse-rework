local library = loadstring(game:HttpGet('https://raw.githubusercontent.com/cenobium/eclipse-rework/main/Eclipse.lua'))({
    cheatname = 'Example',
    gamename = 'Da Hood',
})

library:init()

local menu = library.NewWindow({
    title = 'Eclipse | Example',
    size = UDim2.new(0, 560, 0, 300),
})

local combat = menu:AddTab('Combat')
local player = menu:AddTab('Player')
local visuals = menu:AddTab('Visuals')
local misc = menu:AddTab('Misc')
library:CreateSettingsTab(menu)

local aiming = combat:AddSection('Aim', 1)
local weapon = combat:AddSection('Weapon', 2)

aiming:AddToggle({
    text = 'Silent Aim',
    flag = 'silentaim',
    callback = function(bool)
        print('silentaim', bool)
    end,
}):AddColor({
    text = 'Silent Aim',
    flag = 'silentaimcolor',
    color = Color3.fromRGB(124, 97, 196),
})

aiming:AddToggle({text = 'Sensitivity', flag = 'sens'}):AddSlider({
    text = 'Speed',
    flag = 'aimspeed',
    min = 1,
    max = 50,
    value = 12,
    increment = 1,
})

aiming:AddSlider({
    text = 'Field of View',
    flag = 'fov',
    min = 40,
    max = 120,
    value = 70,
    suffix = 'deg',
    increment = 5,
    callback = function(value)
        workspace.CurrentCamera.FieldOfView = value
    end,
})

aiming:AddBind({text = 'Aim Key', flag = 'aimkey', bind = Enum.KeyCode.Q, mode = 'hold', nomouse = true})

weapon:AddList({
    text = 'Weapon',
    flag = 'weapon',
    values = {'Revolver', 'Shotgun', 'SMG', 'Silencer'},
    selected = 'Revolver',
})

weapon:AddBox({text = 'Loadout Name', flag = 'loadout'})
weapon:AddSeparator({text = 'Actions'})
weapon:AddButton({text = 'Save Loadout', flag = 'saveloadout'}):AddButton({text = 'Reset', flag = 'resetloadout', confirm = true})

local movement = player:AddSection('Movement', 1)
local exploits = player:AddSection('Exploits', 2)

movement:AddToggle({text = 'Speed', flag = 'speed'}):AddSlider({
    text = 'Amount',
    flag = 'speedvalue',
    min = 16,
    max = 120,
    value = 24,
    increment = 2,
})

movement:AddToggle({text = 'Bunny Hop', flag = 'bhop'})
movement:AddToggle({text = 'Anti Fling', flag = 'antifling'})

exploits:AddToggle({
    text = 'Noclip',
    flag = 'noclip',
    callback = function(bool)
        local character = library.LocalPlayer.Character
        if character and character:FindFirstChild('HumanoidRootPart') then
            character.HumanoidRootPart.CanCollide = not bool
        end
    end,
})

exploits:AddText({text = 'Hold left ctrl on a slider to type a value.'})
exploits:AddSeparator({text = 'Fake Lag'})
exploits:AddToggle({text = 'Enabled', flag = 'fakelag'})
exploits:AddSlider({text = 'Delay', flag = 'fakelagdelay', min = 0, max = 1, value = 0, increment = .05})

local world = visuals:AddSection('World', 1)
local esp = visuals:AddSection('ESP', 2)

world:AddToggle({text = 'Fullbright', flag = 'fullbright'}):AddSlider({
    text = 'Level',
    flag = 'brightness',
    min = 1,
    max = 5,
    value = 2,
    increment = .1,
})

world:AddColor({text = 'Fog Color', flag = 'fogcolor', color = Color3.fromRGB(124, 97, 196)})

esp:AddToggle({text = 'Enabled', flag = 'esp'}):AddBind({text = 'ESP', flag = 'espbind', bind = Enum.KeyCode.X})
esp:AddToggle({text = 'Boxes', flag = 'espboxes'}):AddColor({
    text = 'Boxes',
    flag = 'espboxcolor',
    color = Color3.fromRGB(124, 97, 196),
})
esp:AddToggle({text = 'Names', flag = 'espnames'})
esp:AddSlider({text = 'Max Distance', flag = 'espdistance', min = 0, max = 1000, value = 500, increment = 10})

local teleport = misc:AddSection('Teleport', 1)
local safe = misc:AddSection('Locations', 2)

teleport:AddList({
    text = 'Player',
    flag = 'targetplayer',
    values = {'none'},
})

local function refreshPlayers()
    local list = library.options.targetplayer
    list:ClearValues()
    for _, other in next, game:GetService('Players'):GetPlayers() do
        if other ~= game:GetService('Players').LocalPlayer then
            list:AddValue(other.Name)
        end
    end
end

refreshPlayers()
game:GetService('Players').PlayerAdded:Connect(refreshPlayers)
game:GetService('Players').PlayerRemoving:Connect(refreshPlayers)

teleport:AddButton({
    text = 'Teleport To',
    callback = function()
        local target = game:GetService('Players'):FindFirstChild(tostring(library.flags.targetplayer))
        local character = library.LocalPlayer.Character
        if target and target.Character and character then
            local targetRoot = target.Character:FindFirstChild('HumanoidRootPart')
            local root = character:FindFirstChild('HumanoidRootPart')
            if targetRoot and root then
                root.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
            end
        end
    end,
})

safe:AddList({
    text = 'Zone',
    flag = 'zone',
    values = {'Bank', 'Casino', 'School', 'Playground'},
})

safe:AddButton({
    text = 'Teleport',
    callback = function()
        local zones = {
            Bank = Vector3.new(-417, 23, -285),
            Casino = Vector3.new(-1006, 25, -158),
            School = Vector3.new(-653, 22, 256),
            Playground = Vector3.new(-244, 22, -797),
        }
        local destination = zones[tostring(library.flags.zone)]
        local character = library.LocalPlayer.Character
        if destination and character and character:FindFirstChild('HumanoidRootPart') then
            character.HumanoidRootPart.CFrame = CFrame.new(destination)
        end
    end,
})

safe:AddSeparator({text = 'Window'})
safe:AddButton({text = 'Reset Size', callback = function()
    menu:SetSize(UDim2.new(0, library.metrics.width, 0, library.metrics.height))
end})
safe:AddBind({
    text = 'Open / Close',
    flag = 'menukey',
    bind = Enum.KeyCode.RightShift,
    nomouse = true,
    callback = function()
        library:SetOpen(not library.open)
    end,
})

library:SendNotification('Eclipse loaded, press RightShift', 4)
