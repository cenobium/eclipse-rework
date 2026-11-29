local BASE = 'https://raw.githubusercontent.com/cenobium/eclipse-rework/main/src/parts/'

local parts = {
    '01_core.lua',
    '02_window.lua',
    '03_toggle.lua',
    '04_slider.lua',
    '05_widgets.lua',
    '06_list.lua',
    '07_init.lua',
}

local source = {}

for index, name in next, parts do
    source[index] = game:HttpGet(BASE .. name)
end

return loadstring(table.concat(source))()
