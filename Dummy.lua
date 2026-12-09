local EvA = loadstring(game:HttpGet("https://raw.githubusercontent.com/h1rasse/EvA-LuaR.Lib/main/EvA.lua"))()

local Window = EvA:CreateWindow({
    Title = "EvA UI Library",
    Subtitle = "Best Client",
    Icon = "rbxthumb://type=Asset&id=106254504402429&w=420&h=420",
    Folder = "EvA_DarkPurple",
    GuiName = "EvA",
    ToggleKey = Enum.KeyCode.RightShift,
    Theme = "Midnight",
    Search = true,
    Settings = true,
})

local Main = Window:Tab({ Title = "Main", Icon = "rbxthumb://type=Asset&id=106254504402429&w=420&h=420" })
local Controls = Main:Module({
    Title = "Controls",
    Description = "Smoke test untuk komponen dasar EvA.",
    Flag = "Controls",
    Opened = true,
})

Controls:Label({ Title = "EvA berhasil dimuat pada PC maupun perangkat touch." })
Controls:Button({
    Title = "Test notification",
    Icon = "bell",
    Callback = function()
        Window:Notify({
            Title = "EvA",
            Content = "Button berhasil ditekan.",
            Type = "Success",
            Duration = 3,
        })
    end,
})
Controls:Toggle({
    Title = "Toggle",
    Default = true,
    Flag = "DummyToggle",
    Callback = function(value)
        Window:Notify({
            Title = "Toggle",
            Content = value and "Aktif" or "Nonaktif",
            Type = value and "Success" or "Warning",
            Duration = 2,
        })
    end,
})
Controls:Slider({
    Title = "Slider",
    Min = 0,
    Max = 100,
    Default = 50,
    Flag = "DummySlider",
    Callback = function(value) end,
})
Controls:Dropdown({
    Title = "Dropdown",
    Values = { "Alpha", "Beta", "Gamma" },
    Default = "Alpha",
    Flag = "DummyDropdown",
    Callback = function(value) end,
})
Controls:Input({
    Title = "Text input",
    Placeholder = "Tulis sesuatu...",
    Default = "Delta",
    Flag = "DummyInput",
    Callback = function(value)
        Window:Notify({ Title = "Input", Content = value, Duration = 2 })
    end,
})
Controls:ColorPicker({
    Title = "Accent color",
    Default = Color3.fromRGB(61, 224, 208),
    Flag = "DummyColor",
    Callback = function(color) end,
})

local Settings = Window:Tab({ Title = "Extras", Icon = "settings" })
local Utilities = Settings:Module({ Title = "Utilities", Opened = true })
Utilities:Paragraph({
    Title = "Keyboard",
    Content = "Tekan RightShift untuk menampilkan atau menyembunyikan window.",
})
Utilities:Button({
    Title = "Save config",
    Callback = function()
        Window.Config:Save("Dummy")
        Window:Notify({ Title = "Config", Content = "Config tersimpan.", Type = "Success" })
    end,
})
Utilities:Button({
    Title = "Load config",
    Callback = function()
        Window.Config:Load("Dummy")
        Window:Notify({ Title = "Config", Content = "Config dimuat.", Type = "Info" })
    end,
})
