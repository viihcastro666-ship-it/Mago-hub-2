if not game:IsLoaded() then game.Loaded:Wait() end

-- Cache de Serviços
local Players      = game:GetService("Players")
local VirtualInput = game:GetService("VirtualInputManager")
local RunService   = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService  = game:GetService("HttpService")
local Stats        = game:GetService("Stats")
local SoundService = game:GetService("SoundService")
local Lighting     = game:GetService("Lighting")
local LocalPlayer  = Players.LocalPlayer

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- ==================== ESTADO GLOBAL ====================
local Omni = {
    Flags = { 
        NoCooldown = false, 
        BringTargets = {}, 
        AutoRespawn = false, 
        AntiRagdoll = false,
        BringDistance = 5,
        BringAll = false
    },
    Spam = {
        Ativo = false,
        Intervalo = 0.1,
        Modo = "both"
    },
    SelectedPlayer = ""
}

-- ==================== FUNÇÕES CORE ====================
local function GetPlayerNames()
    local names = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(names, p.Name) end
    end
    return names
end

local function pressKey(k)
    pcall(function()
        VirtualInput:SendKeyEvent(true, Enum.KeyCode[k], false, game)
        task.wait(0.01)
        VirtualInput:SendKeyEvent(false, Enum.KeyCode[k], false, game)
    end)
end

-- ==================== SISTEMA DE TEMAS ====================
local CustomThemes = {
    ["PurpleHaze"] = { TextColor = Color3.fromRGB(230, 210, 255), Background = Color3.fromRGB(25, 15, 35), Topbar = Color3.fromRGB(40, 25, 60), Shadow = Color3.fromRGB(15, 10, 20), NotificationBackground = Color3.fromRGB(35, 20, 50), NotificationActionsBackground = Color3.fromRGB(180, 100, 255), TabBackground = Color3.fromRGB(60, 40, 90), TabStroke = Color3.fromRGB(147, 51, 234), TabBackgroundSelected = Color3.fromRGB(200, 120, 255), TabTextColor = Color3.fromRGB(220, 200, 250), SelectedTabTextColor = Color3.fromRGB(40, 20, 60), ElementBackground = Color3.fromRGB(40, 25, 60), ElementBackgroundHover = Color3.fromRGB(60, 40, 90), SecondaryElementBackground = Color3.fromRGB(35, 20, 50), ElementStroke = Color3.fromRGB(100, 60, 150), SecondaryElementStroke = Color3.fromRGB(80, 50, 120), SliderBackground = Color3.fromRGB(60, 40, 90), SliderProgress = Color3.fromRGB(180, 100, 255), SliderStroke = Color3.fromRGB(220, 140, 255), ToggleBackground = Color3.fromRGB(40, 25, 60), ToggleEnabled = Color3.fromRGB(180, 100, 255), ToggleDisabled = Color3.fromRGB(80, 50, 120), ToggleEnabledStroke = Color3.fromRGB(200, 120, 255), ToggleDisabledStroke = Color3.fromRGB(120, 70, 160), ToggleEnabledOuterStroke = Color3.fromRGB(160, 80, 220), ToggleDisabledOuterStroke = Color3.fromRGB(50, 30, 70), DropdownSelected = Color3.fromRGB(60, 40, 90), DropdownUnselected = Color3.fromRGB(40, 25, 60), InputBackground = Color3.fromRGB(35, 20, 50), InputStroke = Color3.fromRGB(120, 70, 170), PlaceholderColor = Color3.fromRGB(140, 100, 180) },
    ["Marrom"] = { TextColor = Color3.fromRGB(240, 220, 200), Background = Color3.fromRGB(60, 40, 30), Topbar = Color3.fromRGB(80, 50, 40), Shadow = Color3.fromRGB(40, 25, 20), NotificationBackground = Color3.fromRGB(50, 35, 25), NotificationActionsBackground = Color3.fromRGB(120, 80, 60), TabBackground = Color3.fromRGB(90, 60, 50), TabStroke = Color3.fromRGB(100, 70, 60), TabBackgroundSelected = Color3.fromRGB(160, 120, 100), TabTextColor = Color3.fromRGB(240, 220, 200), SelectedTabTextColor = Color3.fromRGB(60, 40, 30), ElementBackground = Color3.fromRGB(70, 50, 40), ElementBackgroundHover = Color3.fromRGB(80, 60, 50), SecondaryElementBackground = Color3.fromRGB(55, 40, 30), ElementStroke = Color3.fromRGB(100, 70, 60), SecondaryElementStroke = Color3.fromRGB(90, 60, 50), SliderBackground = Color3.fromRGB(160, 100, 70), SliderProgress = Color3.fromRGB(180, 120, 90), SliderStroke = Color3.fromRGB(200, 140, 110), ToggleBackground = Color3.fromRGB(50, 35, 25), ToggleEnabled = Color3.fromRGB(160, 100, 70), ToggleDisabled = Color3.fromRGB(80, 60, 50), ToggleEnabledStroke = Color3.fromRGB(180, 120, 90), ToggleDisabledStroke = Color3.fromRGB(100, 80, 70), ToggleEnabledOuterStroke = Color3.fromRGB(120, 90, 80), ToggleDisabledOuterStroke = Color3.fromRGB(60, 45, 35), DropdownSelected = Color3.fromRGB(80, 60, 50), DropdownUnselected = Color3.fromRGB(60, 45, 35), InputBackground = Color3.fromRGB(55, 40, 30), InputStroke = Color3.fromRGB(90, 70, 60), PlaceholderColor = Color3.fromRGB(160, 140, 120) },
    ["NeonVibe"] = { TextColor = Color3.fromRGB(255, 0, 255), Background = Color3.fromRGB(15, 0, 15), Topbar = Color3.fromRGB(30, 0, 30), ElementBackground = Color3.fromRGB(40, 0, 40), ElementStroke = Color3.fromRGB(255, 0, 255), ToggleEnabled = Color3.fromRGB(0, 255, 255) },
    ["Emerald"] = { TextColor = Color3.fromRGB(200, 255, 200), Background = Color3.fromRGB(0, 20, 10), Topbar = Color3.fromRGB(0, 40, 20), ElementBackground = Color3.fromRGB(0, 30, 15), ElementStroke = Color3.fromRGB(50, 200, 100), ToggleEnabled = Color3.fromRGB(50, 255, 150) },
    ["BloodMoon"] = { TextColor = Color3.fromRGB(255, 50, 50), Background = Color3.fromRGB(15, 0, 0), Topbar = Color3.fromRGB(40, 0, 0), ElementBackground = Color3.fromRGB(25, 0, 0), ElementStroke = Color3.fromRGB(150, 0, 0), ToggleEnabled = Color3.fromRGB(255, 0, 0) },
    ["DeepSea"] = { TextColor = Color3.fromRGB(150, 200, 255), Background = Color3.fromRGB(0, 10, 25), Topbar = Color3.fromRGB(0, 20, 50), ElementBackground = Color3.fromRGB(0, 15, 35), ElementStroke = Color3.fromRGB(0, 100, 255), ToggleEnabled = Color3.fromRGB(0, 150, 255) },
    ["GoldEdition"] = { TextColor = Color3.fromRGB(255, 215, 0), Background = Color3.fromRGB(20, 20, 0), Topbar = Color3.fromRGB(40, 40, 0), ElementBackground = Color3.fromRGB(30, 30, 5), ElementStroke = Color3.fromRGB(255, 215, 0), ToggleEnabled = Color3.fromRGB(255, 255, 100) },
    ["Vantablack"] = { TextColor = Color3.fromRGB(200, 200, 200), Background = Color3.fromRGB(5, 5, 5), Topbar = Color3.fromRGB(15, 15, 15), ElementBackground = Color3.fromRGB(10, 10, 10), ElementStroke = Color3.fromRGB(40, 40, 40), ToggleEnabled = Color3.fromRGB(255, 255, 255) },
    ["ToxicLava"] = { TextColor = Color3.fromRGB(150, 255, 0), Background = Color3.fromRGB(20, 10, 0), Topbar = Color3.fromRGB(40, 20, 0), ElementBackground = Color3.fromRGB(30, 15, 0), ElementStroke = Color3.fromRGB(255, 100, 0), ToggleEnabled = Color3.fromRGB(150, 255, 0) },
    ["Frostbite"] = { TextColor = Color3.fromRGB(200, 240, 255), Background = Color3.fromRGB(30, 45, 60), Topbar = Color3.fromRGB(50, 70, 90), ElementBackground = Color3.fromRGB(40, 60, 80), ElementStroke = Color3.fromRGB(150, 220, 255), ToggleEnabled = Color3.fromRGB(200, 255, 255) },
    ["RetroWave"] = { TextColor = Color3.fromRGB(255, 100, 200), Background = Color3.fromRGB(20, 0, 40), Topbar = Color3.fromRGB(40, 0, 80), ElementBackground = Color3.fromRGB(30, 0, 60), ElementStroke = Color3.fromRGB(255, 0, 255), ToggleEnabled = Color3.fromRGB(0, 255, 255) },
    ["Cyberpunk"] = { TextColor = Color3.fromRGB(0, 255, 255), Background = Color3.fromRGB(10, 0, 20), Topbar = Color3.fromRGB(20, 0, 40), Shadow = Color3.fromRGB(5, 0, 10), NotificationBackground = Color3.fromRGB(15, 0, 30), NotificationActionsBackground = Color3.fromRGB(255, 0, 255), TabBackground = Color3.fromRGB(30, 0, 60), TabStroke = Color3.fromRGB(255, 0, 255), TabBackgroundSelected = Color3.fromRGB(0, 255, 255), TabTextColor = Color3.fromRGB(200, 200, 200), SelectedTabTextColor = Color3.fromRGB(0, 0, 0), ElementBackground = Color3.fromRGB(20, 0, 40), ElementBackgroundHover = Color3.fromRGB(40, 0, 80), SecondaryElementBackground = Color3.fromRGB(15, 0, 30), ElementStroke = Color3.fromRGB(255, 0, 255), SecondaryElementStroke = Color3.fromRGB(200, 0, 200), SliderBackground = Color3.fromRGB(255, 0, 255), SliderProgress = Color3.fromRGB(0, 255, 255), SliderStroke = Color3.fromRGB(255, 100, 255), ToggleBackground = Color3.fromRGB(20, 0, 40), ToggleEnabled = Color3.fromRGB(0, 255, 255), ToggleDisabled = Color3.fromRGB(100, 0, 100), ToggleEnabledStroke = Color3.fromRGB(0, 200, 200), ToggleDisabledStroke = Color3.fromRGB(150, 0, 150), ToggleEnabledOuterStroke = Color3.fromRGB(0, 150, 150), ToggleDisabledOuterStroke = Color3.fromRGB(80, 0, 80), DropdownSelected = Color3.fromRGB(40, 0, 80), DropdownUnselected = Color3.fromRGB(20, 0, 40), InputBackground = Color3.fromRGB(25, 0, 50), InputStroke = Color3.fromRGB(255, 0, 255), PlaceholderColor = Color3.fromRGB(150, 150, 150) },
    ["Matrix"] = { TextColor = Color3.fromRGB(0, 255, 0), Background = Color3.fromRGB(0, 10, 0), Topbar = Color3.fromRGB(0, 20, 0), Shadow = Color3.fromRGB(0, 5, 0), NotificationBackground = Color3.fromRGB(0, 15, 0), NotificationActionsBackground = Color3.fromRGB(0, 255, 0), TabBackground = Color3.fromRGB(0, 30, 0), TabStroke = Color3.fromRGB(0, 200, 0), TabBackgroundSelected = Color3.fromRGB(0, 255, 0), TabTextColor = Color3.fromRGB(0, 200, 0), SelectedTabTextColor = Color3.fromRGB(0, 0, 0), ElementBackground = Color3.fromRGB(0, 20, 0), ElementBackgroundHover = Color3.fromRGB(0, 40, 0), SecondaryElementBackground = Color3.fromRGB(0, 15, 0), ElementStroke = Color3.fromRGB(0, 100, 0), SecondaryElementStroke = Color3.fromRGB(0, 80, 0), SliderBackground = Color3.fromRGB(0, 100, 0), SliderProgress = Color3.fromRGB(0, 255, 0), SliderStroke = Color3.fromRGB(50, 255, 50), ToggleBackground = Color3.fromRGB(0, 20, 0), ToggleEnabled = Color3.fromRGB(0, 255, 0), ToggleDisabled = Color3.fromRGB(0, 50, 0), ToggleEnabledStroke = Color3.fromRGB(50, 255, 50), ToggleDisabledStroke = Color3.fromRGB(0, 80, 0), ToggleEnabledOuterStroke = Color3.fromRGB(0, 150, 0), ToggleDisabledOuterStroke = Color3.fromRGB(0, 30, 0), DropdownSelected = Color3.fromRGB(0, 40, 0), DropdownUnselected = Color3.fromRGB(0, 20, 0), InputBackground = Color3.fromRGB(0, 25, 0), InputStroke = Color3.fromRGB(0, 100, 0), PlaceholderColor = Color3.fromRGB(0, 150, 0) },
    ["Sunset"] = { TextColor = Color3.fromRGB(255, 240, 200), Background = Color3.fromRGB(60, 30, 60), Topbar = Color3.fromRGB(80, 40, 80), Shadow = Color3.fromRGB(40, 20, 40), NotificationBackground = Color3.fromRGB(70, 35, 70), NotificationActionsBackground = Color3.fromRGB(255, 100, 50), TabBackground = Color3.fromRGB(100, 50, 100), TabStroke = Color3.fromRGB(255, 150, 50), TabBackgroundSelected = Color3.fromRGB(255, 200, 50), TabTextColor = Color3.fromRGB(255, 220, 180), SelectedTabTextColor = Color3.fromRGB(80, 40, 20), ElementBackground = Color3.fromRGB(80, 40, 80), ElementBackgroundHover = Color3.fromRGB(100, 60, 100), SecondaryElementBackground = Color3.fromRGB(60, 30, 60), ElementStroke = Color3.fromRGB(255, 100, 50), SecondaryElementStroke = Color3.fromRGB(200, 80, 40), SliderBackground = Color3.fromRGB(255, 100, 50), SliderProgress = Color3.fromRGB(255, 200, 50), SliderStroke = Color3.fromRGB(255, 150, 100), ToggleBackground = Color3.fromRGB(60, 30, 60), ToggleEnabled = Color3.fromRGB(255, 100, 50), ToggleDisabled = Color3.fromRGB(100, 60, 100), ToggleEnabledStroke = Color3.fromRGB(255, 150, 100), ToggleDisabledStroke = Color3.fromRGB(150, 80, 150), ToggleEnabledOuterStroke = Color3.fromRGB(200, 100, 50), ToggleDisabledOuterStroke = Color3.fromRGB(80, 40, 80), DropdownSelected = Color3.fromRGB(100, 60, 100), DropdownUnselected = Color3.fromRGB(60, 30, 60), InputBackground = Color3.fromRGB(70, 35, 70), InputStroke = Color3.fromRGB(255, 120, 60), PlaceholderColor = Color3.fromRGB(200, 180, 150) },
    ["Midnight"] = { TextColor = Color3.fromRGB(200, 220, 255), Background = Color3.fromRGB(10, 15, 30), Topbar = Color3.fromRGB(15, 25, 50), Shadow = Color3.fromRGB(5, 10, 20), NotificationBackground = Color3.fromRGB(12, 20, 40), NotificationActionsBackground = Color3.fromRGB(50, 100, 200), TabBackground = Color3.fromRGB(20, 35, 70), TabStroke = Color3.fromRGB(60, 120, 200), TabBackgroundSelected = Color3.fromRGB(70, 130, 230), TabTextColor = Color3.fromRGB(180, 200, 240), SelectedTabTextColor = Color3.fromRGB(255, 255, 255), ElementBackground = Color3.fromRGB(15, 25, 50), ElementBackgroundHover = Color3.fromRGB(25, 45, 90), SecondaryElementBackground = Color3.fromRGB(12, 20, 40), ElementStroke = Color3.fromRGB(40, 80, 160), SecondaryElementStroke = Color3.fromRGB(30, 60, 120), SliderBackground = Color3.fromRGB(40, 80, 160), SliderProgress = Color3.fromRGB(70, 150, 255), SliderStroke = Color3.fromRGB(100, 180, 255), ToggleBackground = Color3.fromRGB(15, 25, 50), ToggleEnabled = Color3.fromRGB(50, 150, 255), ToggleDisabled = Color3.fromRGB(50, 60, 100), ToggleEnabledStroke = Color3.fromRGB(100, 180, 255), ToggleDisabledStroke = Color3.fromRGB(80, 90, 120), ToggleEnabledOuterStroke = Color3.fromRGB(60, 120, 200), ToggleDisabledOuterStroke = Color3.fromRGB(30, 40, 60), DropdownSelected = Color3.fromRGB(25, 45, 90), DropdownUnselected = Color3.fromRGB(15, 25, 50), InputBackground = Color3.fromRGB(20, 30, 60), InputStroke = Color3.fromRGB(50, 100, 180), PlaceholderColor = Color3.fromRGB(120, 140, 180) },
    ["Dracula"] = { TextColor = Color3.fromRGB(248, 248, 242), Background = Color3.fromRGB(40, 42, 54), Topbar = Color3.fromRGB(68, 71, 90), Shadow = Color3.fromRGB(30, 32, 42), NotificationBackground = Color3.fromRGB(50, 52, 64), NotificationActionsBackground = Color3.fromRGB(255, 121, 198), TabBackground = Color3.fromRGB(68, 71, 90), TabStroke = Color3.fromRGB(189, 147, 249), TabBackgroundSelected = Color3.fromRGB(189, 147, 249), TabTextColor = Color3.fromRGB(248, 248, 242), SelectedTabTextColor = Color3.fromRGB(40, 42, 54), ElementBackground = Color3.fromRGB(50, 52, 64), ElementBackgroundHover = Color3.fromRGB(60, 62, 74), SecondaryElementBackground = Color3.fromRGB(45, 47, 59), ElementStroke = Color3.fromRGB(98, 114, 164), SecondaryElementStroke = Color3.fromRGB(68, 71, 90), SliderBackground = Color3.fromRGB(68, 71, 90), SliderProgress = Color3.fromRGB(189, 147, 249), SliderStroke = Color3.fromRGB(255, 121, 198), ToggleBackground = Color3.fromRGB(50, 52, 64), ToggleEnabled = Color3.fromRGB(80, 250, 123), ToggleDisabled = Color3.fromRGB(68, 71, 90), ToggleEnabledStroke = Color3.fromRGB(139, 233, 253), ToggleDisabledStroke = Color3.fromRGB(98, 114, 164), ToggleEnabledOuterStroke = Color3.fromRGB(255, 121, 198), ToggleDisabledOuterStroke = Color3.fromRGB(68, 71, 90), DropdownSelected = Color3.fromRGB(60, 62, 74), DropdownUnselected = Color3.fromRGB(50, 52, 64), InputBackground = Color3.fromRGB(45, 47, 59), InputStroke = Color3.fromRGB(98, 114, 164), PlaceholderColor = Color3.fromRGB(98, 114, 164) },
    ["Monokai"] = { TextColor = Color3.fromRGB(248, 248, 242), Background = Color3.fromRGB(39, 40, 34), Topbar = Color3.fromRGB(60, 61, 55), Shadow = Color3.fromRGB(25, 26, 20), NotificationBackground = Color3.fromRGB(49, 50, 44), NotificationActionsBackground = Color3.fromRGB(249, 38, 114), TabBackground = Color3.fromRGB(78, 78, 72), TabStroke = Color3.fromRGB(174, 129, 255), TabBackgroundSelected = Color3.fromRGB(166, 226, 46), TabTextColor = Color3.fromRGB(248, 248, 242), SelectedTabTextColor = Color3.fromRGB(39, 40, 34), ElementBackground = Color3.fromRGB(49, 50, 44), ElementBackgroundHover = Color3.fromRGB(59, 60, 54), SecondaryElementBackground = Color3.fromRGB(44, 45, 39), ElementStroke = Color3.fromRGB(117, 113, 94), SecondaryElementStroke = Color3.fromRGB(78, 78, 72), SliderBackground = Color3.fromRGB(78, 78, 72), SliderProgress = Color3.fromRGB(174, 129, 255), SliderStroke = Color3.fromRGB(253, 151, 31), ToggleBackground = Color3.fromRGB(49, 50, 44), ToggleEnabled = Color3.fromRGB(166, 226, 46), ToggleDisabled = Color3.fromRGB(78, 78, 72), ToggleEnabledStroke = Color3.fromRGB(102, 217, 239), ToggleDisabledStroke = Color3.fromRGB(117, 113, 94), ToggleEnabledOuterStroke = Color3.fromRGB(249, 38, 114), ToggleDisabledOuterStroke = Color3.fromRGB(60, 61, 55), DropdownSelected = Color3.fromRGB(59, 60, 54), DropdownUnselected = Color3.fromRGB(49, 50, 44), InputBackground = Color3.fromRGB(44, 45, 39), InputStroke = Color3.fromRGB(117, 113, 94), PlaceholderColor = Color3.fromRGB(117, 113, 94) },
    ["Nord"] = { TextColor = Color3.fromRGB(236, 239, 244), Background = Color3.fromRGB(46, 52, 64), Topbar = Color3.fromRGB(59, 66, 82), Shadow = Color3.fromRGB(30, 35, 43), NotificationBackground = Color3.fromRGB(53, 59, 73), NotificationActionsBackground = Color3.fromRGB(136, 192, 208), TabBackground = Color3.fromRGB(67, 76, 94), TabStroke = Color3.fromRGB(129, 161, 193), TabBackgroundSelected = Color3.fromRGB(129, 161, 193), TabTextColor = Color3.fromRGB(216, 222, 233), SelectedTabTextColor = Color3.fromRGB(46, 52, 64), ElementBackground = Color3.fromRGB(59, 66, 82), ElementBackgroundHover = Color3.fromRGB(67, 76, 94), SecondaryElementBackground = Color3.fromRGB(53, 59, 73), ElementStroke = Color3.fromRGB(76, 86, 106), SecondaryElementStroke = Color3.fromRGB(67, 76, 94), SliderBackground = Color3.fromRGB(67, 76, 94), SliderProgress = Color3.fromRGB(136, 192, 208), SliderStroke = Color3.fromRGB(163, 190, 140), ToggleBackground = Color3.fromRGB(59, 66, 82), ToggleEnabled = Color3.fromRGB(163, 190, 140), ToggleDisabled = Color3.fromRGB(67, 76, 94), ToggleEnabledStroke = Color3.fromRGB(180, 142, 173), ToggleDisabledStroke = Color3.fromRGB(76, 86, 106), ToggleEnabledOuterStroke = Color3.fromRGB(208, 135, 112), ToggleDisabledOuterStroke = Color3.fromRGB(59, 66, 82), DropdownSelected = Color3.fromRGB(67, 76, 94), DropdownUnselected = Color3.fromRGB(59, 66, 82), InputBackground = Color3.fromRGB(53, 59, 73), InputStroke = Color3.fromRGB(76, 86, 106), PlaceholderColor = Color3.fromRGB(76, 86, 106) },
    ["Gruvbox"] = { TextColor = Color3.fromRGB(235, 219, 178), Background = Color3.fromRGB(40, 40, 40), Topbar = Color3.fromRGB(60, 56, 54), Shadow = Color3.fromRGB(29, 32, 33), NotificationBackground = Color3.fromRGB(50, 48, 47), NotificationActionsBackground = Color3.fromRGB(250, 189, 47), TabBackground = Color3.fromRGB(80, 73, 69), TabStroke = Color3.fromRGB(211, 134, 155), TabBackgroundSelected = Color3.fromRGB(184, 187, 38), TabTextColor = Color3.fromRGB(213, 196, 161), SelectedTabTextColor = Color3.fromRGB(40, 40, 40), ElementBackground = Color3.fromRGB(50, 48, 47), ElementBackgroundHover = Color3.fromRGB(60, 56, 54), SecondaryElementBackground = Color3.fromRGB(45, 43, 42), ElementStroke = Color3.fromRGB(102, 92, 84), SecondaryElementStroke = Color3.fromRGB(80, 73, 69), SliderBackground = Color3.fromRGB(80, 73, 69), SliderProgress = Color3.fromRGB(211, 134, 155), SliderStroke = Color3.fromRGB(142, 192, 124), ToggleBackground = Color3.fromRGB(50, 48, 47), ToggleEnabled = Color3.fromRGB(184, 187, 38), ToggleDisabled = Color3.fromRGB(80, 73, 69), ToggleEnabledStroke = Color3.fromRGB(250, 189, 47), ToggleDisabledStroke = Color3.fromRGB(102, 92, 84), ToggleEnabledOuterStroke = Color3.fromRGB(131, 165, 152), ToggleDisabledOuterStroke = Color3.fromRGB(60, 56, 54), DropdownSelected = Color3.fromRGB(60, 56, 54), DropdownUnselected = Color3.fromRGB(50, 48, 47), InputBackground = Color3.fromRGB(45, 43, 42), InputStroke = Color3.fromRGB(102, 92, 84), PlaceholderColor = Color3.fromRGB(102, 92, 84) },
    ["OneDark"] = { TextColor = Color3.fromRGB(171, 178, 191), Background = Color3.fromRGB(30, 33, 39), Topbar = Color3.fromRGB(40, 44, 52), Shadow = Color3.fromRGB(20, 23, 29), NotificationBackground = Color3.fromRGB(35, 39, 46), NotificationActionsBackground = Color3.fromRGB(224, 108, 117), TabBackground = Color3.fromRGB(53, 59, 69), TabStroke = Color3.fromRGB(97, 175, 239), TabBackgroundSelected = Color3.fromRGB(152, 195, 121), TabTextColor = Color3.fromRGB(171, 178, 191), SelectedTabTextColor = Color3.fromRGB(40, 44, 52), ElementBackground = Color3.fromRGB(40, 44, 52), ElementBackgroundHover = Color3.fromRGB(53, 59, 69), SecondaryElementBackground = Color3.fromRGB(35, 39, 46), ElementStroke = Color3.fromRGB(75, 82, 99), SecondaryElementStroke = Color3.fromRGB(53, 59, 69), SliderBackground = Color3.fromRGB(53, 59, 69), SliderProgress = Color3.fromRGB(97, 175, 239), SliderStroke = Color3.fromRGB(209, 154, 102), ToggleBackground = Color3.fromRGB(40, 44, 52), ToggleEnabled = Color3.fromRGB(152, 195, 121), ToggleDisabled = Color3.fromRGB(53, 59, 69), ToggleEnabledStroke = Color3.fromRGB(86, 182, 194), ToggleDisabledStroke = Color3.fromRGB(75, 82, 99), ToggleEnabledOuterStroke = Color3.fromRGB(198, 120, 221), ToggleDisabledOuterStroke = Color3.fromRGB(40, 44, 52), DropdownSelected = Color3.fromRGB(53, 59, 69), DropdownUnselected = Color3.fromRGB(40, 44, 52), InputBackground = Color3.fromRGB(35, 39, 46), InputStroke = Color3.fromRGB(75, 82, 99), PlaceholderColor = Color3.fromRGB(92, 99, 112) },
    ["Solarized"] = { TextColor = Color3.fromRGB(131, 148, 150), Background = Color3.fromRGB(0, 43, 54), Topbar = Color3.fromRGB(7, 54, 66), Shadow = Color3.fromRGB(0, 30, 37), NotificationBackground = Color3.fromRGB(10, 64, 78), NotificationActionsBackground = Color3.fromRGB(211, 54, 130), TabBackground = Color3.fromRGB(20, 84, 99), TabStroke = Color3.fromRGB(42, 161, 152), TabBackgroundSelected = Color3.fromRGB(133, 153, 0), TabTextColor = Color3.fromRGB(147, 161, 161), SelectedTabTextColor = Color3.fromRGB(0, 43, 54), ElementBackground = Color3.fromRGB(7, 54, 66), ElementBackgroundHover = Color3.fromRGB(20, 84, 99), SecondaryElementBackground = Color3.fromRGB(10, 64, 78), ElementStroke = Color3.fromRGB(88, 110, 117), SecondaryElementStroke = Color3.fromRGB(20, 84, 99), SliderBackground = Color3.fromRGB(20, 84, 99), SliderProgress = Color3.fromRGB(42, 161, 152), SliderStroke = Color3.fromRGB(38, 139, 210), ToggleBackground = Color3.fromRGB(7, 54, 66), ToggleEnabled = Color3.fromRGB(133, 153, 0), ToggleDisabled = Color3.fromRGB(20, 84, 99), ToggleEnabledStroke = Color3.fromRGB(181, 137, 0), ToggleDisabledStroke = Color3.fromRGB(88, 110, 117), ToggleEnabledOuterStroke = Color3.fromRGB(220, 50, 47), ToggleDisabledOuterStroke = Color3.fromRGB(7, 54, 66), DropdownSelected = Color3.fromRGB(20, 84, 99), DropdownUnselected = Color3.fromRGB(7, 54, 66), InputBackground = Color3.fromRGB(10, 64, 78), InputStroke = Color3.fromRGB(88, 110, 117), PlaceholderColor = Color3.fromRGB(88, 110, 117) },
    ["TokyoNight"] = { TextColor = Color3.fromRGB(169, 177, 214), Background = Color3.fromRGB(26, 27, 38), Topbar = Color3.fromRGB(36, 40, 59), Shadow = Color3.fromRGB(16, 17, 28), NotificationBackground = Color3.fromRGB(31, 35, 52), NotificationActionsBackground = Color3.fromRGB(247, 118, 142), TabBackground = Color3.fromRGB(52, 59, 88), TabStroke = Color3.fromRGB(122, 162, 247), TabBackgroundSelected = Color3.fromRGB(187, 154, 247), TabTextColor = Color3.fromRGB(192, 202, 245), SelectedTabTextColor = Color3.fromRGB(26, 27, 38), ElementBackground = Color3.fromRGB(36, 40, 59), ElementBackgroundHover = Color3.fromRGB(52, 59, 88), SecondaryElementBackground = Color3.fromRGB(31, 35, 52), ElementStroke = Color3.fromRGB(65, 72, 104), SecondaryElementStroke = Color3.fromRGB(52, 59, 88), SliderBackground = Color3.fromRGB(52, 59, 88), SliderProgress = Color3.fromRGB(122, 162, 247), SliderStroke = Color3.fromRGB(158, 206, 106), ToggleBackground = Color3.fromRGB(36, 40, 59), ToggleEnabled = Color3.fromRGB(158, 206, 106), ToggleDisabled = Color3.fromRGB(52, 59, 88), ToggleEnabledStroke = Color3.fromRGB(224, 175, 104), ToggleDisabledStroke = Color3.fromRGB(65, 72, 104), ToggleEnabledOuterStroke = Color3.fromRGB(187, 154, 247), ToggleDisabledOuterStroke = Color3.fromRGB(36, 40, 59), DropdownSelected = Color3.fromRGB(52, 59, 88), DropdownUnselected = Color3.fromRGB(36, 40, 59), InputBackground = Color3.fromRGB(31, 35, 52), InputStroke = Color3.fromRGB(65, 72, 104), PlaceholderColor = Color3.fromRGB(86, 95, 137) },
    ["RedBlack"] = { TextColor = Color3.fromRGB(255, 200, 200), Background = Color3.fromRGB(20, 0, 0), Topbar = Color3.fromRGB(40, 0, 0), Shadow = Color3.fromRGB(10, 0, 0), NotificationBackground = Color3.fromRGB(30, 0, 0), NotificationActionsBackground = Color3.fromRGB(255, 0, 0), TabBackground = Color3.fromRGB(60, 0, 0), TabStroke = Color3.fromRGB(180, 0, 0), TabBackgroundSelected = Color3.fromRGB(220, 0, 0), TabTextColor = Color3.fromRGB(255, 180, 180), SelectedTabTextColor = Color3.fromRGB(255, 255, 255), ElementBackground = Color3.fromRGB(40, 0, 0), ElementBackgroundHover = Color3.fromRGB(60, 0, 0), SecondaryElementBackground = Color3.fromRGB(30, 0, 0), ElementStroke = Color3.fromRGB(120, 0, 0), SecondaryElementStroke = Color3.fromRGB(80, 0, 0), SliderBackground = Color3.fromRGB(60, 0, 0), SliderProgress = Color3.fromRGB(220, 0, 0), SliderStroke = Color3.fromRGB(255, 50, 50), ToggleBackground = Color3.fromRGB(40, 0, 0), ToggleEnabled = Color3.fromRGB(220, 0, 0), ToggleDisabled = Color3.fromRGB(60, 0, 0), ToggleEnabledStroke = Color3.fromRGB(255, 50, 50), ToggleDisabledStroke = Color3.fromRGB(100, 0, 0), ToggleEnabledOuterStroke = Color3.fromRGB(180, 0, 0), ToggleDisabledOuterStroke = Color3.fromRGB(40, 0, 0), DropdownSelected = Color3.fromRGB(60, 0, 0), DropdownUnselected = Color3.fromRGB(40, 0, 0), InputBackground = Color3.fromRGB(30, 0, 0), InputStroke = Color3.fromRGB(120, 0, 0), PlaceholderColor = Color3.fromRGB(150, 0, 0) },
    ["MagoSpecial"] = { TextColor = Color3.fromRGB(255, 255, 255), Background = Color3.fromRGB(10, 0, 30), Topbar = Color3.fromRGB(50, 0, 100), Shadow = Color3.fromRGB(0, 0, 0), NotificationBackground = Color3.fromRGB(20, 0, 50), NotificationActionsBackground = Color3.fromRGB(255, 255, 0), TabBackground = Color3.fromRGB(30, 0, 70), TabStroke = Color3.fromRGB(255, 255, 0), TabBackgroundSelected = Color3.fromRGB(255, 255, 0), TabTextColor = Color3.fromRGB(255, 255, 255), SelectedTabTextColor = Color3.fromRGB(0, 0, 0), ElementBackground = Color3.fromRGB(20, 0, 60), ElementBackgroundHover = Color3.fromRGB(40, 0, 100), SecondaryElementBackground = Color3.fromRGB(15, 0, 40), ElementStroke = Color3.fromRGB(255, 255, 0), SecondaryElementStroke = Color3.fromRGB(200, 200, 0), SliderBackground = Color3.fromRGB(40, 0, 100), SliderProgress = Color3.fromRGB(255, 255, 0), SliderStroke = Color3.fromRGB(255, 255, 255), ToggleBackground = Color3.fromRGB(20, 0, 60), ToggleEnabled = Color3.fromRGB(255, 255, 0), ToggleDisabled = Color3.fromRGB(50, 0, 100), ToggleEnabledStroke = Color3.fromRGB(255, 255, 255), ToggleDisabledStroke = Color3.fromRGB(100, 100, 0), ToggleEnabledOuterStroke = Color3.fromRGB(255, 255, 0), ToggleDisabledOuterStroke = Color3.fromRGB(20, 0, 60), DropdownSelected = Color3.fromRGB(40, 0, 100), DropdownUnselected = Color3.fromRGB(20, 0, 60), InputBackground = Color3.fromRGB(15, 0, 50), InputStroke = Color3.fromRGB(255, 255, 0), PlaceholderColor = Color3.fromRGB(200, 200, 200) }
}

-- ==================== INTERFACE RAYFIELD ====================
local Window = Rayfield:CreateWindow({
    Name = "🧙‍♂️ MAGO PRIME HUB",
    LoadingTitle = "CONVOCANDO O MAGO...",
    LoadingSubtitle = "by ManoCapii & KIMI",
    ConfigurationSaving = { Enabled = true, FolderName = "MagoPrime" },
    Theme = CustomThemes["PurpleHaze"] -- Tema padrão PurpleHaze
})

local TabCombat = Window:CreateTab("Combat & Spam", "bolt")
local TabBring  = Window:CreateTab("Bring System", "target")
local TabServer = Window:CreateTab("Server & Net", "activity")
local TabVisual = Window:CreateTab("Visual & Lag", "eye")
local TabThemes = Window:CreateTab("Temas", "palette")
local TabInfo   = Window:CreateTab("Informações", "info")

-- --- COMBAT & SPAM ---
TabCombat:CreateToggle({
    Name = "No Cooldown (Atributos)",
    CurrentValue = false,
    Callback = function(v) Omni.Flags.NoCooldown = v end
})

TabCombat:CreateToggle({
    Name = "🔥 ATIVAR SPAM (TECLAS)",
    CurrentValue = false,
    Callback = function(v) Omni.Spam.Ativo = v end
})

TabCombat:CreateDropdown({
    Name = "Modo de Teclas",
    Options = {"both", "one", "two", "three", "four", "123", "124", "134", "234", "all"},
    CurrentOption = {"both"},
    Callback = function(opt) Omni.Spam.Modo = opt[1] end,
})

TabCombat:CreateSlider({
    Name = "Velocidade do Spam",
    Range = {0.01, 1.0},
    Increment = 0.01,
    CurrentValue = 0.1,
    Callback = function(val) Omni.Spam.Intervalo = val end
})

-- --- BRING SYSTEM ---
local PDropdown = TabBring:CreateDropdown({
    Name = "Selecionar Vítima",
    Options = GetPlayerNames(),
    CurrentOption = {""},
    Callback = function(opt) Omni.SelectedPlayer = opt[1] end,
})

TabBring:CreateButton({ 
    Name = "Atualizar Lista", 
    Callback = function() 
        PDropdown:Set(GetPlayerNames()) 
        Rayfield:Notify({Title = "Mago Prime", Content = "Lista de jogadores atualizada!", Duration = 2})
    end 
})

TabBring:CreateToggle({
    Name = "Bring Persistente",
    CurrentValue = false,
    Callback = function(v)
        if Omni.SelectedPlayer ~= "" then 
            Omni.Flags.BringTargets[Omni.SelectedPlayer] = v 
            Rayfield:Notify({Title = "Mago Prime", Content = "Bring em " .. Omni.SelectedPlayer .. (v and " Ativado" or " Desativado"), Duration = 2})
        end
    end
})

TabBring:CreateToggle({
    Name = "Bring All (Trazer Todos)",
    CurrentValue = false,
    Callback = function(v) 
        Omni.Flags.BringAll = v 
        Rayfield:Notify({Title = "Mago Prime", Content = "Bring All " .. (v and "Ativado" or "Desativado"), Duration = 3})
    end
})

TabBring:CreateSlider({
    Name = "Distância do Bring (Studs)",
    Range = {1, 50},
    Increment = 1,
    CurrentValue = 5,
    Callback = function(val) Omni.Flags.BringDistance = val end
})

-- Atualização automática da lista a cada 15 segundos
task.spawn(function()
    while task.wait(15) do
        PDropdown:Set(GetPlayerNames())
    end
end)

-- --- SERVER & NET ---
local NetLabel = TabServer:CreateParagraph({Title = "Net Stats", Content = "Ping: ... | FPS: ..."})

TabServer:CreateButton({
    Name = "🚀 Server Hop (Público)",
    Callback = function()
        local ApiUrl = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
        pcall(function()
            local request = game:HttpGet(ApiUrl)
            local data = HttpService:JSONDecode(request)
            if data and data.data then
                for _, server in pairs(data.data) do
                    if server.id ~= game.JobId and server.playing < server.maxPlayers then
                        TeleportService:TeleportToPlaceInstance(game.PlaceId, server.id, LocalPlayer)
                        break
                    end
                end
            end
        end)
    end
})

TabServer:CreateButton({ 
    Name = "📋 Copiar Place ID", 
    Callback = function() 
        if setclipboard then 
            setclipboard(tostring(game.PlaceId)) 
            Rayfield:Notify({Title = "Mago Prime", Content = "Place ID copiado!", Duration = 2})
        end
    end 
})

TabServer:CreateButton({ 
    Name = "📍 Copiar Coordenadas", 
    Callback = function() 
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root and setclipboard then
            local pos = root.Position
            setclipboard(string.format("%.2f, %.2f, %.2f", pos.X, pos.Y, pos.Z))
            Rayfield:Notify({Title = "Mago Prime", Content = "Coordenadas copiadas!", Duration = 2})
        end
    end 
})

TabServer:CreateButton({ 
    Name = "🔄 Rejoin Server", 
    Callback = function() 
        TeleportService:Teleport(game.PlaceId, LocalPlayer) 
    end 
})

-- --- VISUAL & LAG ---
TabVisual:CreateButton({
    Name = "🌑 Tirar Sombras",
    Callback = function()
        Lighting.GlobalShadows = false
        Rayfield:Notify({Title = "Mago Prime", Content = "Sombras removidas!", Duration = 2})
    end
})

TabVisual:CreateButton({
    Name = "💡 Fullbright",
    Callback = function()
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Rayfield:Notify({Title = "Mago Prime", Content = "Fullbright ativado!", Duration = 2})
    end
})

TabVisual:CreateSlider({
    Name = "Mudar Hora",
    Range = {0, 24},
    Increment = 1,
    CurrentValue = 12,
    Callback = function(val) Lighting.ClockTime = val end
})

TabVisual:CreateButton({
    Name = "⚡ Anti-Lag (Otimizar)",
    Callback = function()
        for _, v in pairs(game:GetDescendants()) do
            if v:IsA("BasePart") and not v:IsA("MeshPart") then
                v.Material = Enum.Material.SmoothPlastic
            elseif v:IsA("Decal") or v:IsA("Texture") then
                v:Destroy()
            end
        end
        Rayfield:Notify({Title = "Mago Prime", Content = "Otimização Anti-Lag aplicada!", Duration = 3})
    end
})

-- --- TEMAS ---
local AllThemesList = {}
for name, _ in pairs(CustomThemes) do table.insert(AllThemesList, name) end
table.sort(AllThemesList)

TabThemes:CreateDropdown({
    Name = "Tema da Interface",
    Options = AllThemesList,
    CurrentOption = {"PurpleHaze"},
    Callback = function(opt)
        local selected = opt[1]
        if CustomThemes[selected] then
            Window.ModifyTheme(CustomThemes[selected])
            Rayfield:Notify({Title = "Mago Prime", Content = "Tema alterado para " .. selected, Duration = 2})
        end
    end
})

-- --- INFORMAÇÕES & CRÉDITOS ---
TabInfo:CreateParagraph({
    Title = "🧙‍♂️ MAGO PRIME HUB",
    Content = "O hub definitivo para quem busca o poder do Mago. Otimizado para performance e estilo."
})

TabInfo:CreateParagraph({
    Title = "Créditos",
    Content = "• ManoCapi - Desenvolvimento Base\n• KIMI - Assistente de Programação & Otimização\n• Gemini - Arquitetura de Sistemas"
})

TabInfo:CreateParagraph({
    Title = "Versão",
    Content = "v1.0 - Mago Prime Edition\nTema Padrão: PurpleHaze\nStatus: GG MAGO"
})

-- ==================== LOOPS DE EXECUÇÃO ====================

-- Loop de Spam e Cooldown
task.spawn(function()
    while true do
        task.wait(Omni.Spam.Intervalo)
        
        if Omni.Flags.NoCooldown then
            pcall(function()
                local items = LocalPlayer.Backpack:GetChildren()
                if LocalPlayer.Character then 
                    for _, v in pairs(LocalPlayer.Character:GetChildren()) do 
                        table.insert(items, v) 
                    end
                end
                for _, item in pairs(items) do
                    if item:IsA("Tool") then 
                        item:SetAttribute("CD", 0)
                        item:SetAttribute("Cooldown", 0)
                    end
                end
            end)
        end
        
        if Omni.Spam.Ativo then
            local m = Omni.Spam.Modo
            if m == "all" then
                task.spawn(function() pressKey("One"); pressKey("Two"); pressKey("Three"); pressKey("Four") end)
            elseif m == "both" then
                task.spawn(function() pressKey("One"); pressKey("Two") end)
            elseif m == "123" then
                task.spawn(function() pressKey("One"); pressKey("Two"); pressKey("Three") end)
            elseif m == "124" then
                task.spawn(function() pressKey("One"); pressKey("Two"); pressKey("Four") end)
            elseif m == "134" then
                task.spawn(function() pressKey("One"); pressKey("Three"); pressKey("Four") end)
            elseif m == "234" then
                task.spawn(function() pressKey("Two"); pressKey("Three"); pressKey("Four") end)
            elseif m == "one" then
                pressKey("One")
            elseif m == "two" then
                pressKey("Two")
            elseif m == "three" then
                pressKey("Three")
            elseif m == "four" then
                pressKey("Four")
            end
        end
    end
end)

-- Loop de Bring
RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    
    if not root then return end

    -- Bring All
    if Omni.Flags.BringAll then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                p.Character.HumanoidRootPart.CFrame = root.CFrame * CFrame.new(0, 0, -Omni.Flags.BringDistance)
            end
        end
    else
        -- Bring Targets
        for name, enabled in pairs(Omni.Flags.BringTargets) do
            if enabled then
                local t = Players:FindFirstChild(name)
                if t and t.Character and t.Character:FindFirstChild("HumanoidRootPart") then
                    t.Character.HumanoidRootPart.CFrame = root.CFrame * CFrame.new(0, 0, -Omni.Flags.BringDistance)
                end
            end
        end
    end
end)

-- Loop de Stats (Ping/FPS)
task.spawn(function()
    while task.wait(1) do
        pcall(function()
            local ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
            local fps = math.floor(1 / RunService.RenderStepped:Wait())
            NetLabel:Set({Title = "Net Stats", Content = string.format("Ping: %dms | FPS: %d", ping, fps)})
        end)
    end
end)

Rayfield:Notify({
    Title = "🧙‍♂️ MAGO PRIME",
    Content = "Hub carregado! GG MAGO.",
    Duration = 5,
    Image = "zap"
})
