# EvA-LuaR.Lib

EvA adalah library UI Lua untuk Roblox.
## Penggunaan

```lua
local EvA = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/h1rasse/EvA-LuaR.Lib/main/EvA.lua"
))()

local Window = EvA:CreateWindow({
    Title = "EvA",
    Subtitle = "Universal",
    Folder = "EvA",
    GuiName = "EvA",
    ToggleKey = Enum.KeyCode.RightShift,
})

local Tab = Window:Tab({ Title = "Main", Icon = "home" })
local Module = Tab:Module({
    Title = "Example",
    Description = "Contoh module EvA.",
    Opened = true,
})

Module:Toggle({
    Title = "Enabled",
    Flag = "ExampleEnabled",
    Callback = function(enabled)
        print("Enabled:", enabled)
    end,
})
```

`Dummy.lua` berisi smoke test untuk widget dasar. Library hasil build ada di `EvA.lua`. Versi siap pakai berada di `EvA.lua`; repository sengaja hanya menyimpan hasil bundle agar tetap ringkas.
