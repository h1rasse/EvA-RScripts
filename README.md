# EvA-LuaR.Lib

EvA adalah library UI Lua untuk Roblox yang diadaptasi dari [OasisUI](https://github.com/Mold53/OasisUI). Adaptasi ini mengganti branding menjadi EvA dan mempertahankan sistem window, tab, module, widget, theme, config, notification, keybind, serta dukungan touch dari upstream.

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

`Dummy.lua` berisi smoke test untuk widget dasar. Library hasil build ada di `EvA.lua`. Sumber modular ada di `vendor/EvAUI/src`, dan dapat dibuild ulang dengan `node vendor/EvAUI/bundle.mjs`.

## Atribusi dan lisensi

EvA menyertakan dan memodifikasi kode OasisUI yang dibuat oleh Mold53. Kode upstream digunakan berdasarkan MIT License. Teks lisensi asli disimpan di [`vendor/EvAUI/OASISUI-LICENSE`](vendor/EvAUI/OASISUI-LICENSE), sedangkan ringkasan perubahan ada di [`NOTICE.md`](NOTICE.md).
