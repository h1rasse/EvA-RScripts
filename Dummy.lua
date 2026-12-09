local Lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/h1rasse/EvA-LuaR.Lib/main/EvA.lua"))()

local windowOk, Window = pcall(function() return Lib:CreateWindow({
    Title = "EvA UI Library",
    Size = UDim2.fromOffset(620, 500),
    Mobile = true,
    Keybind = Enum.KeyCode.RightShift,
    ConfigName = "EvA_Dummy",
    ThemeName = "GlassDark"
}) end)

if not windowOk or not Window then
    warn("[EvA] CreateWindow gagal: " .. tostring(Window))
    local playerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    local errorGui = Instance.new("ScreenGui")
    errorGui.Name = "EvA_Diagnostic"
    errorGui.DisplayOrder = 9999
    errorGui.ResetOnSpawn = false
    errorGui.Parent = playerGui
    local errorLabel = Instance.new("TextLabel")
    errorLabel.Size = UDim2.fromOffset(330, 90)
    errorLabel.Position = UDim2.fromScale(0.5, 0.5)
    errorLabel.AnchorPoint = Vector2.new(0.5, 0.5)
    errorLabel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    errorLabel.TextColor3 = Color3.fromRGB(255, 120, 120)
    errorLabel.TextWrapped = true
    errorLabel.Text = "EvA CreateWindow error:\n" .. tostring(Window)
    errorLabel.Parent = errorGui
    return
end

local Main = Window:CreateTab({Name = "Main", Icon = "lucide:home"})
local Controls = Main:CreateSection({Name = "Controls", Icon = "lucide:sliders-horizontal"})

Controls:CreateLabel("Dummy ini menguji komponen EvA pada PC dan mobile.")
Controls:CreateButton({
    Name = "Notification",
    Text = "Test",
    Icon = "lucide:bell",
    Callback = function()
        Window:Notify({Title = "EvA", Content = "Button berhasil ditekan.", Type = "info", Icon = "lucide:bell", Duration = 3})
    end
})
Controls:CreateToggle({
    Name = "Toggle",
    Default = true,
    Flag = "DummyToggle",
    Callback = function(value)
        Window:Notify({Title = "Toggle", Content = value and "Aktif" or "Nonaktif", Type = value and "success" or "warn", Duration = 2})
    end
})
Controls:CreateSlider({
    Name = "Slider",
    Min = 0,
    Max = 100,
    Default = 50,
    Rounding = 1,
    Flag = "DummySlider",
    Callback = function(value) end
})
Controls:CreateDropdown({
    Name = "Single Dropdown",
    Values = {"Alpha", "Beta", "Gamma"},
    Default = "Alpha",
    Flag = "DummySingleDropdown",
    Callback = function(value) end
})
Controls:CreateDropdown({
    Name = "Multi Dropdown",
    Values = {"Red", "Green", "Blue"},
    Multi = true,
    Flag = "DummyMultiDropdown",
    Callback = function(values) end
})
Controls:CreateTextBox({
    Name = "TextBox",
    Placeholder = "Tulis sesuatu...",
    Default = "Delta",
    Flag = "DummyTextBox",
    Callback = function(value)
        Window:Notify({Title = "TextBox", Content = value, Type = "info", Duration = 2})
    end
})
Controls:CreateKeybind({
    Name = "Keybind",
    Default = Enum.KeyCode.RightShift,
    Flag = "DummyKeybind",
    Callback = function(key) end
})
Controls:CreateColorPicker({
    Name = "ColorPicker",
    Default = Color3.fromRGB(112, 93, 255),
    Flag = "DummyColor",
    Callback = function(color) end
})

local Extras = Window:CreateTab({Name = "Extras", Icon = "lucide:settings"})
local ExtraSection = Extras:CreateSection("Utilities")
ExtraSection:CreateLabel("Tekan RightShift untuk hide/show window.")
ExtraSection:CreateButton({
    Name = "Info Notification",
    Text = "Info",
    Callback = function()
        Window:Notify({Title = "Info", Content = "EvA berjalan normal di executor Delta.", Type = "info"})
    end
})
ExtraSection:CreateButton({
    Name = "Warning Notification",
    Text = "Warn",
    Callback = function()
        Window:Notify({Title = "Warning", Content = "Contoh notifikasi warning.", Type = "warn"})
    end
})
ExtraSection:CreateButton({
    Name = "Error Notification",
    Text = "Error",
    Callback = function()
        Window:Notify({Title = "Error", Content = "Contoh notifikasi error.", Type = "error"})
    end
})
ExtraSection:CreateButton({
    Name = "Save Config",
    Text = "Save",
    Callback = function()
        local ok, message = Window:SaveConfig()
        Window:Notify({Title = "Config", Content = ok and "Config tersimpan." or tostring(message), Type = ok and "success" or "error"})
    end
})
ExtraSection:CreateButton({
    Name = "Load Config",
    Text = "Load",
    Callback = function()
        local ok, message = Window:LoadConfig()
        Window:Notify({Title = "Config", Content = ok and "Config dimuat." or tostring(message), Type = ok and "success" or "warn"})
    end
})

Window:Notify({Title = "EvA siap", Content = "Dummy UI berhasil dimuat. Gunakan RightShift untuk toggle.", Type = "success", Duration = 5})
