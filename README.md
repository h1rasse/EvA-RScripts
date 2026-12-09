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

`Dummy.lua` berisi smoke test untuk widget dasar. Library hasil build ada di `EvA.lua`. Versi siap pakai berada di `EvA.lua`; repository sengaja hanya menyimpan hasil bundle agar tetap ringkas.

## Atribusi dan lisensi

EvA menyertakan dan memodifikasi kode OasisUI yang dibuat oleh Mold53. Kode upstream digunakan berdasarkan MIT License. Teks lisensi asli disimpan di [`third-party/OASISUI-MIT.txt`](third-party/OASISUI-MIT.txt), sedangkan ringkasan perubahan ada di [`NOTICE.md`](NOTICE.md).

## Logo EvA

Repository ini menyertakan dua logo original dengan latar transparan. Rekomendasi untuk icon kecil adalah [`assets/eva-logo-spark-512.png`](assets/eva-logo-spark-512.png); alternatif monogram ada di [`assets/eva-logo-monogram-512.png`](assets/eva-logo-monogram-512.png). Upload salah satu file sebagai Roblox Image, lalu gunakan asset ID-nya pada `Dummy.lua` dengan format `rbxassetid://ASSET_ID`.
