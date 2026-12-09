-- Noxen District UI shell for EvA
-- UI-only template: controls intentionally do not modify gameplay or bypass game systems.
local EvA = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/h1rasse/EvA-LuaR.Lib/main/EvA.lua"
))()

local Window = EvA:CreateWindow({
    Title = "Noxen District",
    Subtitle = "EvA interface",
    Icon = "eva-logo",
    Folder = "Noxen_District_EvA",
    GuiName = "NoxenDistrictEvA",
    ToggleKey = Enum.KeyCode.RightShift,
    Theme = "Midnight",
    Search = true,
    Settings = true,
})

local function previewNotice(title)
    Window:Notify({
        Title = title,
        Content = "UI preview only — belum terhubung ke gameplay.",
        Type = "Info",
        Duration = 3,
    })
end

local function addPreviewToggle(module, title, flag)
    return module:Toggle({
        Title = title,
        Flag = flag,
        Callback = function()
            previewNotice(title)
        end,
    })
end

local Visuals = Window:Tab({ Title = "Visuals", Icon = "eye" })
local VisualModule = Visuals:Module({
    Title = "Visual options",
    Description = "Kontrol visual untuk template UI EvA.",
    Opened = true,
})
addPreviewToggle(VisualModule, "Player highlights", "PreviewPlayerHighlights")
addPreviewToggle(VisualModule, "Player names", "PreviewPlayerNames")
addPreviewToggle(VisualModule, "Generators", "PreviewGenerators")
addPreviewToggle(VisualModule, "Generator progress", "PreviewGeneratorProgress")
addPreviewToggle(VisualModule, "Windows and pallets", "PreviewWindowsPallets")
addPreviewToggle(VisualModule, "Exits and hooks", "PreviewExitsHooks")
addPreviewToggle(VisualModule, "Zombies and traps", "PreviewZombiesTraps")

local Combat = Window:Tab({ Title = "Combat", Icon = "crosshair" })
local CombatModule = Combat:Module({
    Title = "Combat options",
    Description = "Placeholder UI saja; tidak mengubah input atau target game.",
    Opened = true,
})
addPreviewToggle(CombatModule, "Parry assistant", "PreviewParryAssistant")
addPreviewToggle(CombatModule, "Target assistant", "PreviewTargetAssistant")
addPreviewToggle(CombatModule, "Face direction check", "PreviewFaceCheck")
CombatModule:Slider({
    Title = "Parry distance preview",
    Min = 1,
    Max = 30,
    Default = 13,
    Flag = "PreviewParryDistance",
    Callback = function() end,
})

local Movement = Window:Tab({ Title = "Movement", Icon = "move" })
local MovementModule = Movement:Module({
    Title = "Movement options",
    Description = "Placeholder kontrol movement untuk pengembangan game sendiri.",
    Opened = true,
})
addPreviewToggle(MovementModule, "Fast gesture", "PreviewFastGesture")
addPreviewToggle(MovementModule, "Invisibility dive", "PreviewInvisibilityDive")
addPreviewToggle(MovementModule, "Invisibility flow", "PreviewInvisibilityFlow")
addPreviewToggle(MovementModule, "Auto moonwalk", "PreviewAutoMoonwalk")
addPreviewToggle(MovementModule, "No pickup slow", "PreviewNoPickupSlow")

local World = Window:Tab({ Title = "World", Icon = "sun" })
local WorldModule = World:Module({
    Title = "World options",
    Description = "Placeholder pengaturan environment.",
    Opened = true,
})
addPreviewToggle(WorldModule, "Fullbright", "PreviewFullbright")
addPreviewToggle(WorldModule, "No fog", "PreviewNoFog")
WorldModule:Slider({
    Title = "Field of view preview",
    Min = 40,
    Max = 120,
    Default = 70,
    Flag = "PreviewFieldOfView",
    Callback = function() end,
})

local Settings = Window:Tab({ Title = "Utilities", Icon = "settings" })
local UtilityModule = Settings:Module({
    Title = "Utilities",
    Description = "Konfigurasi dan informasi script.",
    Opened = true,
})
UtilityModule:Paragraph({
    Title = "Noxen District × EvA",
    Content = "Template UI ini hanya menyediakan layout. Hubungkan callback ke mekanik game milikmu sendiri.",
})
UtilityModule:Button({
    Title = "Show status",
    Callback = function()
        Window:Notify({
            Title = "Noxen District",
            Content = "EvA UI berjalan normal.",
            Type = "Success",
            Duration = 3,
        })
    end,
})

Window:Notify({
    Title = "Noxen District",
    Content = "UI shell EvA berhasil dimuat.",
    Type = "Success",
    Duration = 4,
})
