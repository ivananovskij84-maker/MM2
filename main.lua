-- =======================================================
-- GAG22 MM2 HUB v10.1.0 WINTER EDITION | NO KEY + FAST TP
-- =======================================================
local CG = game:GetService("CoreGui")
local Plrs = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local RS = game:GetService("RunService")
local WS = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local VU = game:GetService("VirtualUser")

local LP = Plrs.LocalPlayer or Plrs:GetPropertyChangedSignal("LocalPlayer"):Wait()
local setclip = setclipboard or toclipboard or set_clipboard or (syn and syn.write_clipboard) or function() end

local CURRENT_VERSION = "v10.1.0-WINTER"
local PREVIOUS_VERSION = "v10.0.0"

local WINTER_CONFIG = {
    BrandName = "GAG22.WINTER // MM2 HUB",
    TelegramUrl = "https://t.me/GAG2212",
    SnowEnabled = true,
    SnowCount = 26
}

local REMOTE_CHANGELOG_URL = ""

local CHANGELOG_DATA = {
    version = CURRENT_VERSION,
    previous = PREVIOUS_VERSION,
    title = "GAG22 MM2 HUB — WINTER UPDATE (" .. PREVIOUS_VERSION .. " -> " .. CURRENT_VERSION .. ")",
    items = {
        {tag = "KEY", text = "Система ключей полностью удалена — все функции открыты без ключей, порталов и проверок"},
        {tag = "WINTER", text = "Новогодний зимний интерфейс: ледяной голубой, морозный циан, праздничный рубин и золото + снегопад"},
        {tag = "TP", text = "Ускорены телепорты: мгновенная смена CFrame, убраны лишние задержки при ТП к Murderer и GunDrop"},
        {tag = "FARM", text = "Фарм-меню и логика сбора монет сохранены без изменений, чтобы ничего не сломать"}
    }
}

-- =======================================================
-- WINTER UI HELPERS & THEME
-- =======================================================
local Theme = {
    BgMain = Color3.fromRGB(9, 17, 29),
    BgElevated = Color3.fromRGB(14, 25, 41),
    BgCard = Color3.fromRGB(18, 32, 52),
    BgCardHover = Color3.fromRGB(24, 42, 67),
    BgInput = Color3.fromRGB(11, 21, 35),
    Border = Color3.fromRGB(48, 86, 124),
    BorderGlow = Color3.fromRGB(125, 226, 255),
    Accent = Color3.fromRGB(95, 215, 255),
    Accent2 = Color3.fromRGB(155, 195, 255),
    Success = Color3.fromRGB(55, 235, 175),
    Warn = Color3.fromRGB(255, 195, 70),
    Danger = Color3.fromRGB(255, 75, 105),
    Gold = Color3.fromRGB(255, 215, 95),
    Frost = Color3.fromRGB(215, 244, 255),
    Text = Color3.fromRGB(242, 250, 255),
    TextMuted = Color3.fromRGB(155, 182, 208),
}

local function I(cls, props, parent)
    local obj = Instance.new(cls)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    if parent then
        obj.Parent = parent
    end
    return obj
end

local function C(r, p)
    return I("UICorner", {CornerRadius = UDim.new(0, r)}, p)
end

local function S(color, thickness, p, transparency)
    return I("UIStroke", {
        Color = color,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, p)
end

local function Grad(c1, c2, rot, p)
    return I("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, c1),
            ColorSequenceKeypoint.new(1, c2)
        }),
        Rotation = rot or 0
    }, p)
end

local function AddGarland(parentFrame, heightOffset)
    local garland = I("Frame", {
        Size = UDim2.new(1, -24, 0, 10),
        Position = UDim2.new(0, 12, 0, heightOffset or 0),
        BackgroundTransparency = 1,
        ZIndex = 6
    }, parentFrame)
    I("Frame", {
        Size = UDim2.new(1, 0, 0, 1.5),
        Position = UDim2.new(0, 0, 0, 2),
        BackgroundColor3 = Color3.fromRGB(120, 165, 200),
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0
    }, garland)
    local bulbColors = {
        Theme.Danger,
        Theme.Gold,
        Theme.Success,
        Theme.Accent,
        Theme.Frost
    }
    local count = 16
    for i = 0, count - 1 do
        local ratio = i / math.max(1, count - 1)
        local bulb = I("Frame", {
            Size = UDim2.new(0, 6, 0, 6),
            Position = UDim2.new(ratio, -3, 0, 3),
            BackgroundColor3 = bulbColors[(i % #bulbColors) + 1],
            BorderSizePixel = 0
        }, garland)
        C(100, bulb)
        task.spawn(function()
            while bulb and bulb.Parent do
                task.wait(0.45 + (i % 5) * 0.14)
                if bulb and bulb.Parent then
                    TS:Create(bulb, TweenInfo.new(0.35, Enum.EasingStyle.Sine), {
                        BackgroundTransparency = (i % 2 == 0) and 0.55 or 0.05
                    }):Play()
                end
            end
        end)
    end
end

local function AttachSnowfall(targetFrame, flakeCount)
    if not WINTER_CONFIG.SnowEnabled or not targetFrame then return end
    local snowHolder = I("Frame", {
        Name = "WinterSnowflakes",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 4
    }, targetFrame)

    local rng = Random.new()
    local total = flakeCount or WINTER_CONFIG.SnowCount
    for idx = 1, total do
        task.spawn(function()
            task.wait(rng:NextNumber(0, 2.5))
            while snowHolder and snowHolder.Parent do
                local sizePx = rng:NextInteger(3, 7)
                local startX = rng:NextNumber(0.02, 0.98)
                local driftX = math.clamp(startX + rng:NextNumber(-0.08, 0.08), 0.01, 0.99)
                local fallTime = rng:NextNumber(3.4, 6.8)
                local flake = I("Frame", {
                    Size = UDim2.new(0, sizePx, 0, sizePx),
                    Position = UDim2.new(startX, 0, 0, -sizePx),
                    BackgroundColor3 = Theme.Frost,
                    BackgroundTransparency = rng:NextNumber(0.15, 0.55),
                    BorderSizePixel = 0,
                    ZIndex = 4
                }, snowHolder)
                C(100, flake)
                local tw = TS:Create(flake, TweenInfo.new(fallTime, Enum.EasingStyle.Linear), {
                    Position = UDim2.new(driftX, 0, 1, sizePx + 4)
                })
                tw:Play()
                tw.Completed:Wait()
                if flake and flake.Parent then
                    flake:Destroy()
                end
            end
        end)
    end
end

local function GetUIParent()
    local ok, res = pcall(function()
        if gethui then return gethui() end
        return nil
    end)
    if ok and res then return res end
    if CG:FindFirstChildOfClass("Folder") then return CG end
    return LP:WaitForChild("PlayerGui")
end

local UIParent = GetUIParent()

for _, n in ipairs({"GAG22_Loader", "GAG22_UpdateCheck", "GAG22_Subscribe", "GAG22_Changelog", "GAG22_KeyGate", "GAG22", "GAG22_Notifications"}) do
    if UIParent:FindFirstChild(n) then UIParent[n]:Destroy() end
    if CG:FindFirstChild(n) then CG[n]:Destroy() end
end

-- =======================================================
-- WINTER NOTIFICATION SYSTEM
-- =======================================================
local NotifyGui = I("ScreenGui", {
    Name = "GAG22_Notifications",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999
}, UIParent)

local NotifyHolder = I("Frame", {
    Size = UDim2.new(0, 325, 1, -30),
    Position = UDim2.new(1, -340, 0, 15),
    BackgroundTransparency = 1
}, NotifyGui)

I("UIListLayout", {
    Padding = UDim.new(0, 8),
    VerticalAlignment = Enum.VerticalAlignment.Bottom,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    SortOrder = Enum.SortOrder.LayoutOrder
}, NotifyHolder)

local function Notify(title, msg, kind, duration)
    duration = duration or 3.0
    local accent = Theme.Accent
    local prefix = "❄ "
    if kind == "success" then
        accent = Theme.Success
        prefix = "🎄 "
    elseif kind == "warn" then
        accent = Theme.Warn
        prefix = "🔔 "
    elseif kind == "error" then
        accent = Theme.Danger
        prefix = "✖ "
    elseif kind == "vip" then
        accent = Theme.Gold
        prefix = "★ "
    end

    local card = I("Frame", {
        Size = UDim2.new(1, 0, 0, 64),
        BackgroundColor3 = Theme.BgElevated,
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, NotifyHolder)
    C(10, card)
    S(accent, 1.2, card, 0.2)
    Grad(Theme.BgElevated, Theme.BgMain, 135, card)

    I("Frame", {
        Size = UDim2.new(0, 4, 1, 0),
        BackgroundColor3 = accent,
        BorderSizePixel = 0
    }, card)

    I("TextLabel", {
        Size = UDim2.new(1, -20, 0, 20),
        Position = UDim2.new(0, 14, 0, 7),
        Text = prefix .. tostring(title),
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1
    }, card)

    I("TextLabel", {
        Size = UDim2.new(1, -20, 0, 28),
        Position = UDim2.new(0, 14, 0, 27),
        Text = tostring(msg),
        TextColor3 = Theme.TextMuted,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        BackgroundTransparency = 1
    }, card)

    local bar = I("Frame", {
        Size = UDim2.new(1, 0, 0, 2),
        Position = UDim2.new(0, 0, 1, -2),
        BackgroundColor3 = accent,
        BorderSizePixel = 0
    }, card)

    task.spawn(function()
        TS:Create(bar, TweenInfo.new(duration, Enum.EasingStyle.Linear), {Size = UDim2.new(0, 0, 0, 2)}):Play()
        task.wait(duration)
        if card and card.Parent then
            local fade = TS:Create(card, TweenInfo.new(0.22, Enum.EasingStyle.Quad), {Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1})
            fade:Play()
            fade.Completed:Wait()
            if card and card.Parent then card:Destroy() end
        end
    end)
end

-- =======================================================
-- CONFIG STATE (NO KEY SYSTEM)
-- =======================================================
local CONFIG_FILE = "GAG22_MM2_Config_v10_1_Winter.json"
local DefaultState = {
    lastSeenChangelogVersion = nil,
    toggleKey = "RightShift"
}

local function LoadConfig()
    local state = {}
    for k, v in pairs(DefaultState) do
        state[k] = v
    end
    if typeof(isfile) == "function" and typeof(readfile) == "function" then
        local ok, exists = pcall(isfile, CONFIG_FILE)
        if ok and exists then
            local rok, raw = pcall(readfile, CONFIG_FILE)
            if rok and type(raw) == "string" and #raw > 0 then
                local dok, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
                if dok and type(decoded) == "table" then
                    for k, v in pairs(decoded) do
                        if k ~= "savedKey" and k ~= "generatedDemoKey" and k ~= "issuedKeysLog" then
                            state[k] = v
                        end
                    end
                end
            end
        end
    end
    return state
end

local function SaveConfig(state)
    if typeof(writefile) == "function" then
        pcall(function()
            writefile(CONFIG_FILE, HttpService:JSONEncode(state))
        end)
    end
end

local AppState = LoadConfig()

local function IsNewVersionDetected()
    if not AppState.lastSeenChangelogVersion or AppState.lastSeenChangelogVersion ~= CURRENT_VERSION then
        return true
    end
    return false
end

-- =======================================================
-- 1. MAIN WINTER HUB
-- =======================================================
local function LaunchGAG22Hub()
    if UIParent:FindFirstChild("GAG22") then UIParent.GAG22:Destroy() end

    local Flags = {
        -- Combat
        KillAura = false,
        KillAuraRange = 18,
        KillAuraTP = true,
        SheriffAura = false,
        SheriffRange = 110,
        SheriffAutoEquip = true,
        AutoRoleAssist = false,
        -- Player
        WalkSpeedEnabled = false,
        WalkSpeedValue = 16,
        JumpPowerEnabled = false,
        JumpPowerValue = 50,
        Noclip = false,
        InfJump = false,
        -- Farm (НЕ ТРОНУТО)
        AutoFarm = false,
        AutoResume = true,
        FarmSpeed = 480,
        StealthMode = true,
        StealthPace = 72,
        AvoidMurdererRadius = 30,
        AntiStuck = true,
        CoinsCollected = 0,
        -- Visuals
        ESP = false,
        ESPTracers = false,
        GunESP = true,
        Fullbright = false,
        -- Utility
        AntiAFK = true,
        AFKBlocks = 0,
        AutoTPGunOnDrop = false
    }

    local Connections = {}
    local Running = true
    local CurrentTween = nil
    local Minimized = false
    local GunHighlights = {}
    local TracerLines = {}
    local DefaultLighting = {
        Brightness = Lighting.Brightness,
        ClockTime = Lighting.ClockTime,
        GlobalShadows = Lighting.GlobalShadows,
        Ambient = Lighting.Ambient
    }

    local function UnloadScript()
        Running = false
        if CurrentTween then
            pcall(function() CurrentTween:Cancel() end)
            CurrentTween = nil
        end
        for _, conn in pairs(Connections) do
            if typeof(conn) == "RBXScriptConnection" then
                pcall(function() conn:Disconnect() end)
            end
        end
        for _, p in pairs(Plrs:GetPlayers()) do
            if p.Character and p.Character:FindFirstChild("RoleHighlight") then
                p.Character.RoleHighlight:Destroy()
            end
        end
        for _, h in pairs(GunHighlights) do
            if h and h.Parent then pcall(function() h:Destroy() end) end
        end
        for _, d in pairs(TracerLines) do
            if d then pcall(function() d:Remove() end) end
        end
        pcall(function()
            Lighting.Brightness = DefaultLighting.Brightness
            Lighting.ClockTime = DefaultLighting.ClockTime
            Lighting.GlobalShadows = DefaultLighting.GlobalShadows
            Lighting.Ambient = DefaultLighting.Ambient
        end)
        if UIParent:FindFirstChild("GAG22") then UIParent.GAG22:Destroy() end
        if NotifyGui and NotifyGui.Parent then NotifyGui:Destroy() end
    end

    local function IsAlive(p)
        p = p or LP
        local c = p.Character
        local hum = c and c:FindFirstChildOfClass("Humanoid")
        local hrp = c and c:FindFirstChild("HumanoidRootPart")
        return c and hum and hum.Health > 0 and hrp ~= nil
    end

    local function GetPlayerRole(p)
        if not p or not p.Character then return "Innocent" end
        local c, b = p.Character, p:FindFirstChild("Backpack")
        if c:FindFirstChild("Knife") or (b and b:FindFirstChild("Knife")) then
            return "Murderer"
        elseif c:FindFirstChild("Gun") or (b and b:FindFirstChild("Gun")) then
            return "Sheriff"
        end
        return "Innocent"
    end

    local function GetMurderer()
        for _, p in pairs(Plrs:GetPlayers()) do
            if p ~= LP and IsAlive(p) and GetPlayerRole(p) == "Murderer" then
                return p.Character, p
            end
        end
        return nil, nil
    end

    local function GetCoinContainer()
        local cc = WS:FindFirstChild("CoinContainer")
        if cc then return cc end
        for _, c in pairs(WS:GetChildren()) do
            local found = c:FindFirstChild("CoinContainer")
            if found then return found end
        end
        return nil
    end

    local function FindDroppedGun()
        local g = WS:FindFirstChild("GunDrop", true)
        if g and g:IsA("BasePart") then return g end
        if g then
            return g:FindFirstChildWhichIsA("BasePart", true)
        end
        return nil
    end

    -- Быстрый и надёжный телепорт (без лишних задержек)
    local function FastTeleportCFrame(targetCF)
        if not IsAlive() then return false end
        local char = LP.Character
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hrp then return false end
        if CurrentTween then
            pcall(function() CurrentTween:Cancel() end)
            CurrentTween = nil
        end
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        hrp.Velocity = Vector3.zero
        if hum and hum.Sit then
            hum.Sit = false
        end
        hrp.CFrame = targetCF
        pcall(function()
            char:PivotTo(targetCF)
        end)
        return true
    end

    -- Main Window
    local ScreenGui = I("ScreenGui", {
        Name = "GAG22",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, UIParent)

    local FullSize = UDim2.new(0, 840, 0, 500)
    local MiniSize = UDim2.new(0, 300, 0, 48)

    local MainFrame = I("Frame", {
        Size = FullSize,
        Position = UDim2.new(0.5, -420, 0.5, -250),
        BackgroundColor3 = Theme.BgMain,
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, ScreenGui)
    C(14, MainFrame)
    S(Theme.BorderGlow, 1.4, MainFrame, 0.25)
    Grad(Theme.BgElevated, Theme.BgMain, 145, MainFrame)
    AttachSnowfall(MainFrame, 24)

    -- TopBar
    local TopBar = I("Frame", {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = Theme.BgElevated,
        BorderSizePixel = 0,
        ZIndex = 5
    }, MainFrame)

    AddGarland(TopBar, 42)

    I("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,
        ZIndex = 5
    }, TopBar)

    local Dragging, DragStart, StartPos = false, nil, nil
    TopBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            Dragging = true
            DragStart = i.Position
            StartPos = MainFrame.Position
        end
    end)
    TopBar.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            Dragging = false
        end
    end)
    Connections.DragInput = UIS.InputChanged:Connect(function(i)
        if Dragging and i.UserInputType == Enum.UserInputType.MouseMovement and DragStart and StartPos then
            local d = i.Position - DragStart
            MainFrame.Position = UDim2.new(
                StartPos.X.Scale,
                StartPos.X.Offset + d.X,
                StartPos.Y.Scale,
                StartPos.Y.Offset + d.Y
            )
        end
    end)

    local BrandMark = I("Frame", {
        Size = UDim2.new(0, 28, 0, 28),
        Position = UDim2.new(0, 12, 0.5, -14),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 6
    }, TopBar)
    C(7, BrandMark)
    Grad(Theme.Accent, Color3.fromRGB(255, 95, 130), 45, BrandMark)
    I("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        Text = "❄",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBlack,
        TextSize = 15,
        BackgroundTransparency = 1,
        ZIndex = 7
    }, BrandMark)

    I("TextLabel", {
        Size = UDim2.new(0, 120, 1, 0),
        Position = UDim2.new(0, 46, 0, 0),
        Text = "GAG22 WINTER",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        ZIndex = 6
    }, TopBar)

    local VerBadge = I("TextLabel", {
        Size = UDim2.new(0, 86, 0, 20),
        Position = UDim2.new(0, 152, 0.5, -10),
        Text = "WINTER v10.1",
        TextColor3 = Theme.Frost,
        BackgroundColor3 = Color3.fromRGB(18, 44, 68),
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        ZIndex = 6
    }, TopBar)
    C(6, VerBadge)
    S(Theme.Accent, 0.8, VerBadge, 0.35)

    local TierBadge = I("TextLabel", {
        Size = UDim2.new(0, 84, 0, 20),
        Position = UDim2.new(0, 244, 0.5, -10),
        Text = "🎄 NO KEY",
        TextColor3 = Theme.Success,
        BackgroundColor3 = Color3.fromRGB(15, 42, 36),
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        ZIndex = 6
    }, TopBar)
    C(6, TierBadge)
    S(Theme.Success, 0.8, TierBadge, 0.35)

    local ControlBox = I("Frame", {
        Size = UDim2.new(0, 118, 0, 30),
        Position = UDim2.new(1, -130, 0.5, -15),
        BackgroundColor3 = Theme.BgInput,
        BorderSizePixel = 0,
        ZIndex = 6
    }, TopBar)
    C(8, ControlBox)
    S(Theme.Border, 1, ControlBox)

    local MinBtn = I("TextButton", {
        Size = UDim2.new(0.42, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        Text = "—",
        TextColor3 = Theme.TextMuted,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        BackgroundTransparency = 1,
        ZIndex = 7
    }, ControlBox)

    local CloseBtn = I("TextButton", {
        Size = UDim2.new(0.58, 0, 1, 0),
        Position = UDim2.new(0.42, 0, 0, 0),
        Text = "✕ Выход",
        TextColor3 = Theme.Danger,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        BackgroundTransparency = 1,
        ZIndex = 7
    }, ControlBox)
    CloseBtn.MouseButton1Click:Connect(UnloadScript)

    local TabsHolder = I("Frame", {
        Size = UDim2.new(1, -468, 1, 0),
        Position = UDim2.new(0, 336, 0, 0),
        BackgroundTransparency = 1,
        ZIndex = 6
    }, TopBar)
    I("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 5),
        VerticalAlignment = Enum.VerticalAlignment.Center
    }, TabsHolder)

    -- Search Bar
    local SearchBoxHolder = I("Frame", {
        Size = UDim2.new(1, -30, 0, 34),
        Position = UDim2.new(0, 15, 0, 56),
        BackgroundColor3 = Theme.BgInput,
        BorderSizePixel = 0,
        ZIndex = 5
    }, MainFrame)
    C(9, SearchBoxHolder)
    S(Theme.Border, 1, SearchBoxHolder)

    local SearchInput = I("TextBox", {
        Size = UDim2.new(1, -90, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        PlaceholderText = "Поиск функций и карточек (Aura, Farm, ESP, Speed, TP)...",
        PlaceholderColor3 = Color3.fromRGB(118, 146, 174),
        Text = "",
        TextColor3 = Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        ClearTextOnFocus = false,
        ZIndex = 6
    }, SearchBoxHolder)

    local ClearSearchBtn = I("TextButton", {
        Size = UDim2.new(0, 68, 0, 24),
        Position = UDim2.new(1, -74, 0.5, -12),
        Text = "Сброс",
        TextColor3 = Theme.TextMuted,
        BackgroundColor3 = Theme.BgCard,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        ZIndex = 6
    }, SearchBoxHolder)
    C(6, ClearSearchBtn)
    S(Theme.Border, 1, ClearSearchBtn)

    -- Pages Container
    local PagesFolder = I("Frame", {
        Name = "Pages",
        Size = UDim2.new(1, -30, 1, -134),
        Position = UDim2.new(0, 15, 0, 98),
        BackgroundTransparency = 1,
        ZIndex = 5
    }, MainFrame)

    -- BottomBar
    local BottomBar = I("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        Position = UDim2.new(0, 0, 1, -30),
        BackgroundColor3 = Color3.fromRGB(7, 14, 24),
        BorderSizePixel = 0,
        ZIndex = 5
    }, MainFrame)

    I("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,
        ZIndex = 6
    }, BottomBar)

    local StatusLeft = I("TextLabel", {
        Size = UDim2.new(0.58, -12, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        Text = "ROLE: ... | COINS: 0 | WINTER NO-KEY",
        TextColor3 = Theme.Accent,
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        ZIndex = 6
    }, BottomBar)

    local StatusRight = I("TextLabel", {
        Size = UDim2.new(0.42, -12, 1, 0),
        Position = UDim2.new(0.58, 0, 0, 0),
        Text = "KEY: " .. tostring(AppState.toggleKey) .. " · " .. CURRENT_VERSION,
        TextColor3 = Theme.TextMuted,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right,
        BackgroundTransparency = 1,
        ZIndex = 6
    }, BottomBar)

    local function SetMinimized(state)
        Minimized = state
        SearchBoxHolder.Visible = not Minimized
        PagesFolder.Visible = not Minimized
        BottomBar.Visible = not Minimized
        TabsHolder.Visible = not Minimized
        VerBadge.Visible = not Minimized
        TierBadge.Visible = not Minimized
        MinBtn.Text = Minimized and "+" or "—"
        local targetSize = Minimized and MiniSize or FullSize
        TS:Create(MainFrame, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = targetSize}):Play()
    end
    MinBtn.MouseButton1Click:Connect(function() SetMinimized(not Minimized) end)

    Connections.HotKey = UIS.InputBegan:Connect(function(input, gp)
        if gp then return end
        local keyName = tostring(AppState.toggleKey or "RightShift")
        local targetEnum = Enum.KeyCode[keyName] or Enum.KeyCode.RightShift
        if input.KeyCode == targetEnum then
            MainFrame.Visible = not MainFrame.Visible
        end
    end)

    local Tabs, Pages, AllCards = {}, {}, {}

    local function UpdateCanvasSize(page)
        local layout = page:FindFirstChildOfClass("UIGridLayout")
        if layout then
            page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 14)
        end
    end

    local function SelectTab(idx)
        SearchInput.Text = ""
        for i, t in ipairs(Tabs) do
            local active = (i == idx)
            t.Btn.TextColor3 = active and Theme.Text or Theme.TextMuted
            t.Btn.BackgroundColor3 = active and Theme.BgCard or Theme.BgInput
            t.Stroke.Color = active and Theme.Accent or Theme.Border
            t.Line.Visible = active
            Pages[i].Visible = active
            if active and Pages[i]:IsA("ScrollingFrame") and Pages[i]:FindFirstChildOfClass("UIGridLayout") then
                UpdateCanvasSize(Pages[i])
            end
        end
    end

    local function CreateTab(name, isFestive)
        local Btn = I("TextButton", {
            Size = UDim2.new(0, 86, 0, 30),
            Text = isFestive and ("❄ " .. name) or name,
            TextColor3 = isFestive and Theme.Frost or Theme.TextMuted,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            BackgroundColor3 = Theme.BgInput,
            BorderSizePixel = 0,
            ZIndex = 7
        }, TabsHolder)
        C(7, Btn)
        local st = S(isFestive and Theme.Accent or Theme.Border, 1, Btn, isFestive and 0.35 or 0.2)
        local Line = I("Frame", {
            Size = UDim2.new(0.65, 0, 0, 2),
            Position = UDim2.new(0.175, 0, 1, -2),
            BackgroundColor3 = isFestive and Theme.Frost or Theme.Accent,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 8
        }, Btn)
        local Page = I("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = Theme.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            Visible = false,
            ZIndex = 6
        }, PagesFolder)
        local Grid = I("UIGridLayout", {
            CellSize = UDim2.new(0, 260, 0, 162),
            CellPadding = UDim2.new(0, 10, 0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder
        }, Page)
        Grid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() UpdateCanvasSize(Page) end)
        local idx = #Tabs + 1
        Btn.MouseButton1Click:Connect(function() SelectTab(idx) end)
        table.insert(Tabs, {Btn = Btn, Line = Line, Stroke = st, Name = name, IsFestive = isFestive})
        table.insert(Pages, Page)
        if idx == 1 then SelectTab(1) end
        return Page
    end

    local function CreateCard(page, title, badgeText, badgeColor)
        local Card = I("Frame", {
            BackgroundColor3 = Theme.BgCard,
            BorderSizePixel = 0,
            ZIndex = 7
        }, page)
        C(10, Card)
        local cardStroke = S(Theme.Border, 1, Card)
        Grad(Theme.BgCard, Theme.BgElevated, 145, Card)

        Card.MouseEnter:Connect(function()
            TS:Create(cardStroke, TweenInfo.new(0.15), {Color = badgeColor or Theme.Accent}):Play()
        end)
        Card.MouseLeave:Connect(function()
            TS:Create(cardStroke, TweenInfo.new(0.15), {Color = Theme.Border}):Play()
        end)

        I("TextLabel", {
            Size = UDim2.new(1, -84, 0, 22),
            Position = UDim2.new(0, 11, 0, 7),
            Text = title,
            TextColor3 = Theme.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            BackgroundTransparency = 1,
            ZIndex = 8
        }, Card)

        if badgeText then
            local b = I("TextLabel", {
                Size = UDim2.new(0, 58, 0, 17),
                Position = UDim2.new(1, -69, 0, 9),
                Text = badgeText,
                TextColor3 = badgeColor or Theme.Accent,
                BackgroundColor3 = Theme.BgInput,
                Font = Enum.Font.GothamBold,
                TextSize = 9,
                ZIndex = 8
            }, Card)
            C(5, b)
            S(badgeColor or Theme.Accent, 0.8, b, 0.35)
        end

        I("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, Card)
        I("UIPadding", {PaddingTop = UDim.new(0, 32), PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11), PaddingBottom = UDim.new(0, 9)}, Card)
        local kw = {string.lower(title)}
        table.insert(AllCards, {Frame = Card, Page = page, Keywords = kw})
        return Card, kw
    end

    local function AddToggle(card, kw, text, default, cb, festiveAccent)
        table.insert(kw, string.lower(tostring(text)))
        local TF = I("Frame", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, ZIndex = 8}, card)
        local lbl = I("TextLabel", {
            Size = UDim2.new(0.75, 0, 1, 0),
            Text = text,
            TextColor3 = festiveAccent and Theme.Frost or Theme.TextMuted,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            BackgroundTransparency = 1,
            ZIndex = 8
        }, TF)
        local SB = I("TextButton", {
            Size = UDim2.new(0, 40, 0, 19),
            Position = UDim2.new(1, -40, 0.5, -9.5),
            BackgroundColor3 = default and Theme.Accent or Color3.fromRGB(30, 50, 74),
            Text = "",
            AutoButtonColor = false,
            ZIndex = 8
        }, TF)
        C(100, SB)
        local Knob = I("Frame", {
            Size = UDim2.new(0, 15, 0, 15),
            Position = default and UDim2.new(1, -17, 0.5, -7.5) or UDim2.new(0, 2, 0.5, -7.5),
            BackgroundColor3 = Theme.Text,
            ZIndex = 9
        }, SB)
        C(100, Knob)

        local st = default
        local function SetState(val, silent)
            st = not not val
            TS:Create(SB, TweenInfo.new(0.14), {
                BackgroundColor3 = st and (festiveAccent and Theme.Success or Theme.Accent) or Color3.fromRGB(30, 50, 74)
            }):Play()
            TS:Create(Knob, TweenInfo.new(0.14, Enum.EasingStyle.Quad), {
                Position = st and UDim2.new(1, -17, 0.5, -7.5) or UDim2.new(0, 2, 0.5, -7.5)
            }):Play()
            if not silent and cb then pcall(cb, st) end
        end
        SB.MouseButton1Click:Connect(function() SetState(not st, false) end)
        return SetState, lbl
    end

    local function AddSlider(card, kw, text, min, max, default, cb)
        table.insert(kw, string.lower(tostring(text)))
        local SF = I("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, ZIndex = 8}, card)
        local Lbl = I("TextLabel", {
            Size = UDim2.new(1, 0, 0, 14),
            Text = text .. ": " .. tostring(default),
            TextColor3 = Theme.TextMuted,
            Font = Enum.Font.GothamMedium,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            BackgroundTransparency = 1,
            ZIndex = 8
        }, SF)
        local Trk = I("TextButton", {
            Size = UDim2.new(1, 0, 0, 7),
            Position = UDim2.new(0, 0, 0, 19),
            BackgroundColor3 = Theme.BgInput,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 8
        }, SF)
        C(100, Trk)
        S(Theme.Border, 0.8, Trk, 0.3)
        local Fill = I("Frame", {
            Size = UDim2.new(math.clamp((default - min) / math.max(1, (max - min)), 0, 1), 0, 1, 0),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            ZIndex = 9
        }, Trk)
        C(100, Fill)
        local drag = false
        local function Upd(i)
            local p = math.clamp((i.Position.X - Trk.AbsolutePosition.X) / math.max(1, Trk.AbsoluteSize.X), 0, 1)
            local v = math.floor(min + (max - min) * p + 0.5)
            Fill.Size = UDim2.new(p, 0, 1, 0)
            Lbl.Text = text .. ": " .. tostring(v)
            if cb then pcall(cb, v) end
        end
        Trk.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true Upd(i) end end)
        table.insert(Connections, UIS.InputChanged:Connect(function(i) if drag and i.UserInputType == Enum.UserInputType.MouseMovement then Upd(i) end end))
        table.insert(Connections, UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end end))
    end

    local function AddButton(card, kw, text, cb, accentColor)
        table.insert(kw, string.lower(tostring(text)))
        local Btn = I("TextButton", {
            Size = UDim2.new(1, 0, 0, 25),
            Text = text,
            TextColor3 = Theme.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            BackgroundColor3 = Color3.fromRGB(24, 44, 68),
            BorderSizePixel = 0,
            ZIndex = 8
        }, card)
        C(6, Btn)
        local st = S(accentColor or Theme.Border, 1, Btn, 0.25)
        Btn.MouseEnter:Connect(function()
            TS:Create(Btn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(32, 58, 88)}):Play()
            TS:Create(st, TweenInfo.new(0.1), {Color = accentColor or Theme.Accent, Transparency = 0}):Play()
        end)
        Btn.MouseLeave:Connect(function()
            TS:Create(Btn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(24, 44, 68)}):Play()
            TS:Create(st, TweenInfo.new(0.1), {Color = accentColor or Theme.Border, Transparency = 0.25}):Play()
        end)
        Btn.MouseButton1Click:Connect(function() pcall(cb) end)
        return Btn
    end

    -- Search Filter
    local function ApplySearchFilter()
        local q = string.lower(string.gsub(SearchInput.Text or "", "^%s*(.-)%s*$", "%1"))
        if q == "" then
            for idx, page in ipairs(Pages) do
                local isActiveTab = (Tabs[idx].Line.Visible)
                page.Visible = isActiveTab
                if page:IsA("ScrollingFrame") and page:FindFirstChildOfClass("UIGridLayout") then
                    UpdateCanvasSize(page)
                end
            end
            for _, entry in ipairs(AllCards) do
                entry.Frame.Visible = true
            end
            return
        end

        for _, page in ipairs(Pages) do
            page.Visible = true
        end
        for _, entry in ipairs(AllCards) do
            local matched = false
            for _, kw in ipairs(entry.Keywords) do
                if string.find(kw, q, 1, true) then
                    matched = true
                    break
                end
            end
            entry.Frame.Visible = matched
        end
        for _, page in ipairs(Pages) do
            if page:IsA("ScrollingFrame") and page:FindFirstChildOfClass("UIGridLayout") then
                UpdateCanvasSize(page)
            end
        end
    end

    SearchInput:GetPropertyChangedSignal("Text"):Connect(ApplySearchFilter)
    ClearSearchBtn.MouseButton1Click:Connect(function()
        SearchInput.Text = ""
        ApplySearchFilter()
    end)

    -- Tabs (без вкладки ключей — всё разблокировано)
    local CombatPage = CreateTab("Combat", false)
    local PlayerPage = CreateTab("Player", false)
    local FarmPage = CreateTab("Farm", true)
    local VisualsPage = CreateTab("Visuals", false)
    local UtilityPage = CreateTab("Utility", false)

    -- COMBAT TAB
    local KC, KW_KC = CreateCard(CombatPage, "Knife Kill Aura", "OPEN", Theme.Success)
    local SetKA = AddToggle(KC, KW_KC, "Murderer / Target Aura", false, function(v)
        Flags.KillAura = v
        Notify("Kill Aura", v and "Включена" or "Выключена", v and "success" or "warn", 1.8)
    end)
    AddToggle(KC, KW_KC, "Auto TP to Target", true, function(v) Flags.KillAuraTP = v end)
    AddSlider(KC, KW_KC, "Aura Range", 5, 35, 18, function(v) Flags.KillAuraRange = v end)

    local SC, KW_SC = CreateCard(CombatPage, "Sheriff Auto Shoot", "OPEN", Theme.Success)
    local SetSA = AddToggle(SC, KW_SC, "Auto Shoot Murderer", false, function(v)
        Flags.SheriffAura = v
        Notify("Sheriff Aura", v and "Включена" or "Выключена", v and "success" or "warn", 1.8)
    end)
    AddToggle(SC, KW_SC, "Auto Equip Gun", true, function(v) Flags.SheriffAutoEquip = v end)
    AddSlider(SC, KW_SC, "Shoot Distance", 20, 200, 110, function(v) Flags.SheriffRange = v end)

    local AC, KW_AC = CreateCard(CombatPage, "Smart Role Assist", "FAST TP", Theme.Accent)
    AddToggle(AC, KW_AC, "Auto Mode by Role", false, function(v)
        Flags.AutoRoleAssist = v
        Notify("Role Assist", v and "Авто-режим по роли активен" or "Ручной режим", "success", 2)
    end, true)
    AddButton(AC, KW_AC, "⚡ Fast TP Behind Murderer", function()
        local mChar = GetMurderer()
        if mChar and mChar:FindFirstChild("HumanoidRootPart") and IsAlive() then
            FastTeleportCFrame(mChar.HumanoidRootPart.CFrame * CFrame.new(0, 0, 2.6))
            Notify("Fast TP", "Мгновенный ТП за Murderer", "success", 1.4)
        else
            Notify("Fast TP", "Murderer не найден", "warn", 1.6)
        end
    end, Theme.Accent)

    -- PLAYER TAB
    local SpC, KW_SpC = CreateCard(PlayerPage, "WalkSpeed", "OPEN", Theme.Success)
    AddToggle(SpC, KW_SpC, "Enable Speed", false, function(v) Flags.WalkSpeedEnabled = v end)
    AddSlider(SpC, KW_SpC, "WalkSpeed", 16, 140, 16, function(v) Flags.WalkSpeedValue = v end)

    local JpC, KW_JpC = CreateCard(PlayerPage, "JumpPower", "OPEN", Theme.Success)
    AddToggle(JpC, KW_JpC, "Enable Jump", false, function(v) Flags.JumpPowerEnabled = v end)
    AddSlider(JpC, KW_JpC, "JumpPower", 50, 220, 50, function(v) Flags.JumpPowerValue = v end)

    local PhC, KW_PhC = CreateCard(PlayerPage, "Movement & Physics", "OPEN", Theme.Success)
    AddToggle(PhC, KW_PhC, "Noclip", false, function(v) Flags.Noclip = v end)
    AddToggle(PhC, KW_PhC, "Infinite Jump", false, function(v) Flags.InfJump = v end)
    AddButton(PhC, KW_PhC, "Reset Character", function()
        if LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") then
            LP.Character:FindFirstChildOfClass("Humanoid").Health = 0
        end
    end, Theme.Danger)

    -- =======================================================
    -- FARM TAB (НЕ ТРОНУТО — СОХРАНЕНО КАК ЕСТЬ)
    -- =======================================================
    local FC, KW_FC = CreateCard(FarmPage, "Stealth Auto Farm", "FARM", Theme.Gold)
    local SetFarm = AddToggle(FC, KW_FC, "Auto Collect Coins", false, function(v)
        Flags.AutoFarm = v
        if not v and CurrentTween then
            pcall(function() CurrentTween:Cancel() end)
            CurrentTween = nil
        end
        Notify("Auto Farm", v and ("Сбор монет запущен (" .. (Flags.StealthMode and "Stealth" or "Turbo") .. ")") or "Сбор монет остановлен", v and "vip" or "warn", 2)
    end, true)
    AddToggle(FC, KW_FC, "Auto Resume Next Round", true, function(v) Flags.AutoResume = v end, true)
    AddSlider(FC, KW_FC, "Farm Speed", 120, 850, 480, function(v) Flags.FarmSpeed = v end)

    local countedCoins = setmetatable({}, {__mode = "k"})
    local FSafeC, KW_FSafeC = CreateCard(FarmPage, "Anti-Detection & Safety", "FARM", Theme.Gold)
    AddToggle(FSafeC, KW_FSafeC, "Stealth Anti-Detect", true, function(v)
        Flags.StealthMode = v
        Notify("Stealth", v and "Скрытный темп активен" or "Турбо-режим активен", "info", 2)
    end, true)
    AddSlider(FSafeC, KW_FSafeC, "Danger Radius", 15, 65, 30, function(v) Flags.AvoidMurdererRadius = v end)
    AddToggle(FSafeC, KW_FSafeC, "Smart Anti-Stuck", true, function(v) Flags.AntiStuck = v end, true)
    AddButton(FSafeC, KW_FSafeC, "Reset Coin Counter", function()
        Flags.CoinsCollected = 0
        table.clear(countedCoins)
        Notify("Auto Farm", "Счётчик монет обнулён", "info", 2)
    end, Theme.Gold)

    -- VISUALS TAB
    local EC, KW_EC = CreateCard(VisualsPage, "Role & Item ESP", "WINTER", Theme.Accent)
    AddToggle(EC, KW_EC, "Role Highlight ESP", false, function(v) Flags.ESP = v end)
    AddToggle(EC, KW_EC, "GunDrop ESP", true, function(v) Flags.GunESP = v end)
    AddToggle(EC, KW_EC, "Murderer Tracer", false, function(v) Flags.ESPTracers = v end, true)

    local WC, KW_WC = CreateCard(VisualsPage, "World Visuals", "WINTER", Theme.Accent)
    AddToggle(WC, KW_WC, "Fullbright", false, function(v)
        Flags.Fullbright = v
        if v then
            Lighting.Brightness = 2.5
            Lighting.ClockTime = 14
            Lighting.GlobalShadows = false
            Lighting.Ambient = Color3.fromRGB(190, 195, 205)
        else
            Lighting.Brightness = DefaultLighting.Brightness
            Lighting.ClockTime = DefaultLighting.ClockTime
            Lighting.GlobalShadows = DefaultLighting.GlobalShadows
            Lighting.Ambient = DefaultLighting.Ambient
        end
    end)

    -- UTILITY TAB
    local TC, KW_TC = CreateCard(UtilityPage, "Fast Teleports", "FAST", Theme.Success)
    AddButton(TC, KW_TC, "⚡ Fast TP to Dropped Gun", function()
        local g = FindDroppedGun()
        if g and IsAlive() then
            FastTeleportCFrame(g.CFrame + Vector3.new(0, 2.2, 0))
            Notify("Fast TP", "Мгновенный ТП к GunDrop", "success", 1.4)
        else
            Notify("Fast TP", "GunDrop на карте не найден", "warn", 1.6)
        end
    end, Theme.Accent)
    AddToggle(TC, KW_TC, "Auto TP on Gun Drop", false, function(v)
        Flags.AutoTPGunOnDrop = v
        Notify("Gun Drop", v and "Мгновенный авто-ТП включён" or "Выключен", "success", 1.8)
    end, true)

    local SrvC, KW_SrvC = CreateCard(UtilityPage, "Session & Changelog", "OPEN", Theme.Success)
    AddToggle(SrvC, KW_SrvC, "Anti-AFK Protection", true, function(v) Flags.AntiAFK = v end)
    AddButton(SrvC, KW_SrvC, "Rejoin Server", function()
        Notify("Server", "Переподключение к серверу...", "info", 2)
        TeleportService:Teleport(game.PlaceId, LP)
    end, Theme.Accent)
    AddButton(SrvC, KW_SrvC, "Open Changelog (" .. CURRENT_VERSION .. ")", function()
        if ShowChangelogModal then
            ShowChangelogModal(nil, true)
        end
    end, Theme.Accent2)

    -- Character Setup
    local function SetupChar(char)
        if not char then return end
        local hum = char:WaitForChild("Humanoid", 6)
        if hum then
            hum.Died:Connect(function()
                if CurrentTween then
                    pcall(function() CurrentTween:Cancel() end)
                    CurrentTween = nil
                end
                if not Flags.AutoResume then
                    SetFarm(false, false)
                end
            end)
        end
    end

    if LP.Character then SetupChar(LP.Character) end
    Connections.CharAdded = LP.CharacterAdded:Connect(function(c) SetupChar(c) end)

    -- Role & Auto-Resume Loop
    local lastRole = ""
    local farmResumedThisRound = false
    local gunDropNotified = false

    Connections.RoleCheck = RS.Heartbeat:Connect(function()
        if not Running then return end

        local role = GetPlayerRole(LP)
        local gun = FindDroppedGun()

        if gun and not gunDropNotified then
            gunDropNotified = true
            if Flags.AutoTPGunOnDrop and IsAlive() then
                FastTeleportCFrame(gun.CFrame + Vector3.new(0, 2.2, 0))
                Notify("Fast TP", "Gun выпал — мгновенный телепорт!", "success", 1.6)
            else
                Notify("Gun Drop", "На карте появился GunDrop!", "warn", 2.2)
            end
        elseif not gun then
            gunDropNotified = false
        end

        StatusLeft.Text = string.format(
            "ROLE: %s | COINS: %d | WINTER NO-KEY",
            string.upper(role),
            Flags.CoinsCollected
        )

        if not IsAlive() then
            farmResumedThisRound = false
            return
        end

        if role ~= lastRole then
            lastRole = role
            farmResumedThisRound = false
            if Flags.AutoRoleAssist then
                if role == "Murderer" then
                    SetFarm(false, false)
                    SetKA(true, false)
                    SetSA(false, false)
                    Notify("Role Assist", "Вы Murderer: Kill Aura включена", "vip", 2.2)
                elseif role == "Sheriff" then
                    SetFarm(false, false)
                    SetKA(false, false)
                    SetSA(true, false)
                    Notify("Role Assist", "Вы Sheriff: Auto Shoot включён", "vip", 2.2)
                elseif role == "Innocent" then
                    SetKA(false, false)
                    SetSA(false, false)
                end
            end
        end

        if role == "Innocent" and Flags.AutoResume and not farmResumedThisRound then
            local container = GetCoinContainer()
            if container and #container:GetChildren() > 0 then
                farmResumedThisRound = true
                SetFarm(true, false)
            end
        end
    end)

    -- Kill Aura (ускорен ТП к цели)
    local lastKA = 0
    Connections.KillAura = RS.RenderStepped:Connect(function()
        if not Running or not Flags.KillAura or not IsAlive() then return end
        pcall(function()
            local char = LP.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local bp = LP:FindFirstChild("Backpack")
            local knife = char:FindFirstChild("Knife") or (bp and bp:FindFirstChild("Knife"))
            if knife and hrp and hum then
                if knife.Parent == bp then
                    hum:EquipTool(knife)
                end
                local mChar = GetMurderer()
                if Flags.KillAuraTP and mChar and mChar:FindFirstChild("HumanoidRootPart") then
                    if (hrp.Position - mChar.HumanoidRootPart.Position).Magnitude > Flags.KillAuraRange then
                        FastTeleportCFrame(mChar.HumanoidRootPart.CFrame * CFrame.new(0, 0, 1.8))
                    end
                end
                if tick() - lastKA >= 0.03 then
                    lastKA = tick()
                    local h = knife:FindFirstChild("Handle")
                    if h then
                        for _, t in pairs(Plrs:GetPlayers()) do
                            if t ~= LP and t.Character and t.Character:FindFirstChild("HumanoidRootPart") then
                                local tHum = t.Character:FindFirstChildOfClass("Humanoid")
                                if tHum and tHum.Health > 0 then
                                    if (hrp.Position - t.Character.HumanoidRootPart.Position).Magnitude <= Flags.KillAuraRange then
                                        knife:Activate()
                                        if typeof(firetouchinterest) == "function" then
                                            firetouchinterest(t.Character.HumanoidRootPart, h, 0)
                                            firetouchinterest(t.Character.HumanoidRootPart, h, 1)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end)
    end)

    -- Sheriff Auto Shoot
    local lastShot = 0
    Connections.SheriffAura = RS.RenderStepped:Connect(function()
        if not Running or not Flags.SheriffAura or not IsAlive() then return end
        if tick() - lastShot < 0.12 then return end
        pcall(function()
            local char = LP.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local bp = LP:FindFirstChild("Backpack")
            local gun = char:FindFirstChild("Gun") or (bp and bp:FindFirstChild("Gun"))
            if gun and hrp and hum then
                if Flags.SheriffAutoEquip and gun.Parent == bp then
                    hum:EquipTool(gun)
                end
                local mChar = GetMurderer()
                local mHrp = mChar and mChar:FindFirstChild("HumanoidRootPart")
                if mHrp and (hrp.Position - mHrp.Position).Magnitude <= Flags.SheriffRange then
                    lastShot = tick()
                    local rem = gun:FindFirstChild("Shoot") or gun:FindFirstChild("KnifeServer") or ReplicatedStorage:FindFirstChild("Shoot", true)
                    if rem and rem:IsA("RemoteEvent") then
                        rem:FireServer(mHrp.CFrame)
                    else
                        gun:Activate()
                    end
                end
            end
        end)
    end)

    -- =======================================================
    -- STEALTH AUTO FARM (НЕ ТРОНУТО — СОХРАНЕНО КАК ЕСТЬ)
    -- =======================================================
    local trackedContainer = nil
    local childRemovedConn = nil

    local function BindCoinContainer(container)
        if trackedContainer == container then return end
        trackedContainer = container
        if childRemovedConn then
            pcall(function() childRemovedConn:Disconnect() end)
            childRemovedConn = nil
        end
        if container then
            childRemovedConn = container.DescendantRemoving:Connect(function(desc)
                if not Running or not Flags.AutoFarm then return end
                local char = LP.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local part = desc:IsA("BasePart") and desc or desc:FindFirstChildWhichIsA("BasePart")
                local targetObj = desc:IsA("BasePart") and desc or desc
                if part and hrp and not countedCoins[targetObj] then
                    if (hrp.Position - part.Position).Magnitude <= 14 then
                        countedCoins[targetObj] = true
                        Flags.CoinsCollected = Flags.CoinsCollected + 1
                    end
                end
            end)
            table.insert(Connections, childRemovedConn)
        end
    end

    task.spawn(function()
        local lastPos = nil
        local stuckTimer = 0
        local burstCount = 0
        local lastTouchTick = 0
        local rng = Random.new()

        while Running do
            if Flags.AutoFarm and IsAlive() then
                pcall(function()
                    local char = LP.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if not hrp then task.wait(0.02) return end

                    local container = GetCoinContainer()
                    BindCoinContainer(container)

                    if Flags.AntiStuck then
                        if lastPos and (hrp.Position - lastPos).Magnitude < 1.5 then
                            stuckTimer = stuckTimer + 0.05
                            if stuckTimer >= 1.5 then
                                stuckTimer = 0
                                hrp.CFrame = hrp.CFrame + Vector3.new(rng:NextNumber(-4, 4), 5.5, rng:NextNumber(-4, 4))
                            end
                        else
                            stuckTimer = 0
                        end
                        lastPos = hrp.Position
                    end

                    local mChar = GetMurderer()
                    local mHrp = mChar and mChar:FindFirstChild("HumanoidRootPart")
                    local dangerRadius = Flags.AvoidMurdererRadius or 30

                    if mHrp and (hrp.Position - mHrp.Position).Magnitude < dangerRadius then
                        if CurrentTween then pcall(function() CurrentTween:Cancel() end) CurrentTween = nil end
                        local safePos = nil
                        if container then
                            local maxD = 0
                            for _, c in pairs(container:GetChildren()) do
                                local p = c:IsA("BasePart") and c or c:FindFirstChildOfClass("BasePart")
                                if p and p.Parent and p:IsDescendantOf(container) then
                                    local dM = (p.Position - mHrp.Position).Magnitude
                                    if dM > maxD then maxD, safePos = dM, p.Position end
                                end
                            end
                        end
                        if not safePos then
                            local dir = (hrp.Position - mHrp.Position).Unit
                            if dir.Magnitude == 0 then dir = Vector3.new(1, 0, 0) end
                            safePos = hrp.Position + dir * (dangerRadius + 26)
                        end
                        local jitter = Flags.StealthMode and Vector3.new(rng:NextNumber(-2.5, 2.5), 3.2, rng:NextNumber(-2.5, 2.5)) or Vector3.new(0, 3.5, 0)
                        hrp.CFrame = CFrame.new(safePos + jitter)
                        task.wait(Flags.StealthMode and rng:NextNumber(0.15, 0.25) or 0.12)
                        return
                    end

                    if container then
                        local closest, closestModel, minDist = nil, nil, math.huge
                        for _, c in pairs(container:GetChildren()) do
                            local p = c:IsA("BasePart") and c or c:FindFirstChildOfClass("BasePart")
                            if p and p.Parent and p:IsDescendantOf(container) then
                                if not mHrp or (p.Position - mHrp.Position).Magnitude > (dangerRadius - 2) then
                                    local d = (hrp.Position - p.Position).Magnitude
                                    if d < minDist then minDist, closest, closestModel = d, p, c end
                                end
                            end
                        end

                        if closest and closest.Parent and IsAlive() and Flags.AutoFarm then
                            for _, part in pairs(char:GetChildren()) do
                                if part:IsA("BasePart") then part.CanCollide = false end
                            end

                            local baseSpeed = Flags.FarmSpeed or 480
                            local effectiveSpeed = baseSpeed
                            local easeStyle = Enum.EasingStyle.Linear
                            local offset = Vector3.zero

                            if Flags.StealthMode then
                                effectiveSpeed = math.clamp(baseSpeed * rng:NextNumber(0.86, 1.06), 120, 850)
                                easeStyle = Enum.EasingStyle.Quad
                                offset = Vector3.new(rng:NextNumber(-1.0, 1.0), rng:NextNumber(-0.3, 0.8), rng:NextNumber(-1.0, 1.0))
                            end

                            local dur = math.clamp(minDist / math.max(80, effectiveSpeed), 0.008, 0.22)
                            CurrentTween = TS:Create(hrp, TweenInfo.new(dur, easeStyle, Enum.EasingDirection.Out), {CFrame = CFrame.new(closest.Position + offset)})
                            CurrentTween:Play()

                            local touchSent = false
                            while CurrentTween and CurrentTween.PlaybackState == Enum.PlaybackState.Playing and Flags.AutoFarm and IsAlive() do
                                RS.Stepped:Wait()
                                hrp.Velocity = Vector3.new(0, 0, 0)
                                if not closest or not closest.Parent or not closest:IsDescendantOf(container) then
                                    if not countedCoins[closestModel or closest] then
                                        countedCoins[closestModel or closest] = true
                                        Flags.CoinsCollected = Flags.CoinsCollected + 1
                                    end
                                    if CurrentTween then CurrentTween:Cancel() CurrentTween = nil end
                                    break
                                end
                                if mHrp and (hrp.Position - mHrp.Position).Magnitude < (dangerRadius - 3) then
                                    if CurrentTween then CurrentTween:Cancel() CurrentTween = nil end
                                    break
                                end
                                if (hrp.Position - closest.Position).Magnitude <= 7.5 then
                                    local now = tick()
                                    local minTouchGap = Flags.StealthMode and 0.035 or 0.01
                                    if now - lastTouchTick >= minTouchGap then
                                        lastTouchTick = now
                                        if typeof(firetouchinterest) == "function" then
                                            firetouchinterest(hrp, closest, 0)
                                            firetouchinterest(hrp, closest, 1)
                                        end
                                        touchSent = true
                                    end
                                    task.wait(0.03)
                                    if not closest or not closest.Parent or not closest:IsDescendantOf(container) then
                                        if not countedCoins[closestModel or closest] then
                                            countedCoins[closestModel or closest] = true
                                            Flags.CoinsCollected = Flags.CoinsCollected + 1
                                        end
                                    elseif touchSent and not countedCoins[closestModel or closest] then
                                        countedCoins[closestModel or closest] = true
                                        Flags.CoinsCollected = Flags.CoinsCollected + 1
                                    end
                                    if CurrentTween then CurrentTween:Cancel() CurrentTween = nil end
                                    break
                                end
                            end

                            if CurrentTween then pcall(function() CurrentTween:Cancel() end) CurrentTween = nil end

                            if countedCoins[closestModel or closest] then
                                burstCount = burstCount + 1
                                if Flags.StealthMode and burstCount >= rng:NextInteger(8, 14) then
                                    burstCount = 0
                                    task.wait(rng:NextNumber(0.04, 0.10))
                                end
                            end
                        else
                            task.wait(0.02)
                        end
                    else
                        task.wait(0.05)
                    end
                end)
            else
                burstCount = 0
                task.wait(0.05)
            end
            RS.Stepped:Wait()
        end
    end)

    -- Anti-AFK
    Connections.Idled = LP.Idled:Connect(function()
        if Running and Flags.AntiAFK then
            pcall(function()
                Flags.AFKBlocks = Flags.AFKBlocks + 1
                VU:Button2Down(Vector2.new(0, 0), WS.CurrentCamera.CFrame)
                task.wait(1)
                VU:Button2Up(Vector2.new(0, 0), WS.CurrentCamera.CFrame)
            end)
        end
    end)

    -- Visuals ESP + GunDrop + Tracer
    local hasDrawing = (typeof(Drawing) == "table" and typeof(Drawing.new) == "function")
    local tracer = nil
    if hasDrawing then
        pcall(function()
            tracer = Drawing.new("Line")
            tracer.Thickness = 1.6
            tracer.Transparency = 0.85
            tracer.Visible = false
            table.insert(TracerLines, tracer)
        end)
    end

    Connections.ESP = RS.RenderStepped:Connect(function()
        if not Running then return end
        pcall(function()
            for _, p in pairs(Plrs:GetPlayers()) do
                if p ~= LP and p.Character then
                    local h = p.Character:FindFirstChild("RoleHighlight")
                    if Flags.ESP then
                        if not h then
                            h = I("Highlight", {Name = "RoleHighlight"}, p.Character)
                        end
                        local r = GetPlayerRole(p)
                        if r == "Murderer" then
                            h.FillColor = Color3.fromRGB(255, 45, 55)
                        elseif r == "Sheriff" then
                            h.FillColor = Color3.fromRGB(45, 130, 255)
                        else
                            h.FillColor = Color3.fromRGB(45, 255, 130)
                        end
                        h.FillTransparency = 0.42
                        h.Enabled = true
                    elseif h then
                        h.Enabled = false
                    end
                end
            end

            local gunPart = FindDroppedGun()
            for part, hl in pairs(GunHighlights) do
                if not gunPart or part ~= gunPart or not Flags.GunESP then
                    if hl and hl.Parent then hl:Destroy() end
                    GunHighlights[part] = nil
                end
            end
            if Flags.GunESP and gunPart and gunPart.Parent and not GunHighlights[gunPart] then
                GunHighlights[gunPart] = I("Highlight", {
                    Name = "GunDropESP",
                    FillColor = Color3.fromRGB(255, 210, 40),
                    OutlineColor = Color3.fromRGB(255, 240, 120),
                    FillTransparency = 0.35
                }, gunPart.Parent)
            end

            if tracer then
                local mChar = GetMurderer()
                local mHrp = mChar and mChar:FindFirstChild("HumanoidRootPart")
                local cam = WS.CurrentCamera
                if Flags.ESPTracers and Flags.ESP and mHrp and cam then
                    local pos, onScreen = cam:WorldToViewportPoint(mHrp.Position)
                    if onScreen then
                        tracer.From = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
                        tracer.To = Vector2.new(pos.X, pos.Y)
                        tracer.Color = Color3.fromRGB(255, 45, 55)
                        tracer.Visible = true
                    else
                        tracer.Visible = false
                    end
                else
                    tracer.Visible = false
                end
            end
        end)
    end)

    -- Physics
    Connections.Physics = RS.Stepped:Connect(function()
        if not Running or not IsAlive() then return end
        pcall(function()
            local c = LP.Character
            if c then
                local hum = c:FindFirstChildOfClass("Humanoid")
                if hum then
                    if Flags.WalkSpeedEnabled then
                        hum.WalkSpeed = Flags.WalkSpeedValue
                    end
                    if Flags.JumpPowerEnabled then
                        hum.JumpPower = Flags.JumpPowerValue
                    end
                end
                if Flags.Noclip then
                    for _, part in pairs(c:GetChildren()) do
                        if part:IsA("BasePart") then
                            part.CanCollide = false
                        end
                    end
                end
            end
        end)
    end)

    Connections.InfJump = UIS.JumpRequest:Connect(function()
        pcall(function()
            if Running and Flags.InfJump and IsAlive() then
                LP.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end)

    Notify("GAG22 Winter", "Запущена версия " .. CURRENT_VERSION .. " (Без ключей)", "success", 2.5)
end

-- =======================================================
-- 2. NEW VERSION CHANGELOG MODAL
-- =======================================================
function ShowChangelogModal(onContinue, forceShow)
    if not forceShow and not IsNewVersionDetected() then
        if onContinue then onContinue() end
        return
    end

    if UIParent:FindFirstChild("GAG22_Changelog") then
        UIParent.GAG22_Changelog:Destroy()
    end

    local logData = CHANGELOG_DATA
    if REMOTE_CHANGELOG_URL ~= "" and typeof(game.HttpGet) == "function" then
        pcall(function()
            local raw = game:HttpGet(REMOTE_CHANGELOG_URL)
            if raw and #raw > 0 then
                local ok, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
                if ok and type(decoded) == "table" and type(decoded.items) == "table" then
                    logData = decoded
                end
            end
        end)
    end

    local ClGui = I("ScreenGui", {
        Name = "GAG22_Changelog",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 500
    }, UIParent)

    local Backdrop = I("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.5,
        BorderSizePixel = 0
    }, ClGui)

    local Card = I("Frame", {
        Size = UDim2.new(0, 560, 0, 395),
        Position = UDim2.new(0.5, -280, 0.5, -197),
        BackgroundColor3 = Theme.BgElevated,
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, Backdrop)
    C(14, Card)
    S(Theme.BorderGlow, 1.5, Card, 0.25)
    Grad(Theme.BgElevated, Theme.BgMain, 145, Card)
    AttachSnowfall(Card, 18)

    local Badge = I("TextLabel", {
        Size = UDim2.new(0, 134, 0, 24),
        Position = UDim2.new(0, 20, 0, 18),
        Text = "❄ WINTER " .. tostring(logData.version or CURRENT_VERSION),
        TextColor3 = Theme.BgMain,
        BackgroundColor3 = Theme.Success,
        Font = Enum.Font.GothamBlack,
        TextSize = 10,
        ZIndex = 6
    }, Card)
    C(6, Badge)

    I("TextLabel", {
        Size = UDim2.new(1, -172, 0, 28),
        Position = UDim2.new(0, 162, 0, 16),
        Text = "Что нового перед запуском",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        ZIndex = 6
    }, Card)

    I("TextLabel", {
        Size = UDim2.new(1, -40, 0, 18),
        Position = UDim2.new(0, 20, 0, 46),
        Text = "Обновление с " .. tostring(logData.previous or PREVIOUS_VERSION) .. " до " .. tostring(logData.version or CURRENT_VERSION),
        TextColor3 = Theme.TextMuted,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        ZIndex = 6
    }, Card)

    local ListScroll = I("ScrollingFrame", {
        Size = UDim2.new(1, -40, 0, 235),
        Position = UDim2.new(0, 20, 0, 72),
        BackgroundColor3 = Theme.BgInput,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ZIndex = 6
    }, Card)
    C(10, ListScroll)
    S(Theme.Border, 1, ListScroll)

    local Layout = I("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, ListScroll)

    I("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10)
    }, ListScroll)

    local tagColors = {
        NEW = Theme.Success,
        WINTER = Theme.Accent,
        KEY = Theme.Success,
        TP = Theme.Frost,
        FARM = Theme.Gold,
        COMBAT = Theme.Danger
    }

    for _, entry in ipairs(logData.items or {}) do
        local row = I("Frame", {
            Size = UDim2.new(1, 0, 0, 42),
            BackgroundColor3 = Theme.BgCard,
            BorderSizePixel = 0,
            ZIndex = 7
        }, ListScroll)
        C(8, row)
        S(Theme.Border, 0.8, row, 0.35)

        local tCol = tagColors[tostring(entry.tag or "NEW")] or Theme.Accent
        local tagLbl = I("TextLabel", {
            Size = UDim2.new(0, 72, 0, 22),
            Position = UDim2.new(0, 8, 0.5, -11),
            Text = tostring(entry.tag or "NEW"),
            TextColor3 = tCol,
            BackgroundColor3 = Theme.BgInput,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            ZIndex = 8
        }, row)
        C(6, tagLbl)

        I("TextLabel", {
            Size = UDim2.new(1, -92, 1, -6),
            Position = UDim2.new(0, 88, 0, 3),
            Text = tostring(entry.text or ""),
            TextColor3 = Theme.Text,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            BackgroundTransparency = 1,
            ZIndex = 8
        }, row)
    end

    Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        ListScroll.CanvasSize = UDim2.new(0, 0, 0, Layout.AbsoluteContentSize.Y + 20)
    end)
    ListScroll.CanvasSize = UDim2.new(0, 0, 0, Layout.AbsoluteContentSize.Y + 20)

    local ConfirmBtn = I("TextButton", {
        Size = UDim2.new(1, -40, 0, 42),
        Position = UDim2.new(0, 20, 0, 326),
        BackgroundColor3 = Theme.Accent,
        Text = "🎄 ЗАПУСТИТЬ GAG22 WINTER HUB",
        TextColor3 = Theme.BgMain,
        Font = Enum.Font.GothamBlack,
        TextSize = 12,
        BorderSizePixel = 0,
        ZIndex = 6
    }, Card)
    C(9, ConfirmBtn)
    Grad(Theme.Accent, Theme.Success, 0, ConfirmBtn)

    ConfirmBtn.MouseButton1Click:Connect(function()
        AppState.lastSeenChangelogVersion = tostring(logData.version or CURRENT_VERSION)
        SaveConfig(AppState)
        ClGui:Destroy()
        if onContinue then onContinue() end
    end)
end

-- =======================================================
-- 3. SUBSCRIBE MODAL
-- =======================================================
local function ShowSubscribeModal(onFinished)
    local SubGui = I("ScreenGui", {
        Name = "GAG22_Subscribe",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, UIParent)

    local Modal = I("Frame", {
        Size = UDim2.new(0, 460, 0, 255),
        Position = UDim2.new(0.5, -230, 0.5, -127),
        BackgroundColor3 = Theme.BgElevated,
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, SubGui)
    C(14, Modal)
    S(Theme.BorderGlow, 1.5, Modal, 0.25)
    Grad(Theme.BgElevated, Theme.BgMain, 145, Modal)
    AddGarland(Modal, 2)
    AttachSnowfall(Modal, 14)

    I("TextLabel", {
        Size = UDim2.new(1, -40, 0, 30),
        Position = UDim2.new(0, 20, 0, 22),
        Text = "🎄 С НОВЫМ ГОДОМ! ПОДПИШИСЬ НА КАНАЛ",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        BackgroundTransparency = 1,
        ZIndex = 6
    }, Modal)

    I("TextLabel", {
        Size = UDim2.new(1, -40, 0, 40),
        Position = UDim2.new(0, 20, 0, 56),
        Text = "Подпишись на Telegram, чтобы получать свежие зимние апдейты:\nt.me/GAG2212",
        TextColor3 = Theme.TextMuted,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextWrapped = true,
        BackgroundTransparency = 1,
        ZIndex = 6
    }, Modal)

    local CopyBtn = I("TextButton", {
        Size = UDim2.new(1, -40, 0, 42),
        Position = UDim2.new(0, 20, 0, 108),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Text = "СКОПИРОВАТЬ ССЫЛКУ",
        TextColor3 = Theme.BgMain,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        ZIndex = 6
    }, Modal)
    C(9, CopyBtn)

    CopyBtn.MouseButton1Click:Connect(function()
        pcall(function() setclip(WINTER_CONFIG.TelegramUrl) end)
        CopyBtn.Text = "✓ СКОПИРОВАНО В БУФЕР!"
        CopyBtn.BackgroundColor3 = Theme.Success
        task.wait(1.5)
        if CopyBtn and CopyBtn.Parent then
            CopyBtn.Text = "СКОПИРОВАТЬ ССЫЛКУ"
            CopyBtn.BackgroundColor3 = Theme.Accent
        end
    end)

    local TimerLabel = I("TextLabel", {
        Size = UDim2.new(1, -40, 0, 30),
        Position = UDim2.new(0, 20, 0, 188),
        Text = "Запуск скрипта через: 4 сек...",
        TextColor3 = Theme.Frost,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        BackgroundTransparency = 1,
        ZIndex = 6
    }, Modal)

    task.spawn(function()
        for i = 4, 1, -1 do
            if not SubGui or not SubGui.Parent then return end
            TimerLabel.Text = "Запуск скрипта через: " .. tostring(i) .. " сек..."
            task.wait(1)
        end
        if SubGui and SubGui.Parent then SubGui:Destroy() end
        if onFinished then onFinished() end
    end)
end

-- =======================================================
-- 4. WINTER LOADER GUI (NO KEY)
-- =======================================================
local function ShowLoaderGui()
    local LoaderGui = I("ScreenGui", {
        Name = "GAG22_Loader",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, UIParent)

    local BaseFrame = I("Frame", {
        Name = "BaseFrame",
        Size = UDim2.new(0, 960, 0, 410),
        Position = UDim2.new(0.5, -480, 0.5, -205),
        BackgroundTransparency = 1
    }, LoaderGui)

    local Dragging, DragStart, StartPos = false, nil, nil
    BaseFrame.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            Dragging = true
            DragStart = i.Position
            StartPos = BaseFrame.Position
        end
    end)
    BaseFrame.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            Dragging = false
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if Dragging and i.UserInputType == Enum.UserInputType.MouseMovement and DragStart and StartPos then
            local d = i.Position - DragStart
            BaseFrame.Position = UDim2.new(
                StartPos.X.Scale,
                StartPos.X.Offset + d.X,
                StartPos.Y.Scale,
                StartPos.Y.Offset + d.Y
            )
        end
    end)

    local LeftPanel = I("Frame", {
        Size = UDim2.new(0, 305, 1, 0),
        BackgroundColor3 = Theme.BgElevated,
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, BaseFrame)
    C(14, LeftPanel)
    S(Theme.Border, 1.2, LeftPanel)
    Grad(Theme.BgElevated, Theme.BgMain, 145, LeftPanel)
    AddGarland(LeftPanel, 2)
    AttachSnowfall(LeftPanel, 12)

    I("TextLabel", {
        Size = UDim2.new(1, -30, 0, 20),
        Position = UDim2.new(0, 16, 0, 20),
        Text = "❄ WINTER COMPATIBILITY",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        ZIndex = 6
    }, LeftPanel)

    I("TextLabel", {
        Size = UDim2.new(1, -30, 0, 15),
        Position = UDim2.new(0, 16, 0, 42),
        Text = "NO KEY · FAST TELEPORT · WINTER UI",
        TextColor3 = Theme.TextMuted,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        ZIndex = 6
    }, LeftPanel)

    local XenoBox = I("Frame", {
        Size = UDim2.new(1, -32, 0, 44),
        Position = UDim2.new(0, 16, 0, 68),
        BackgroundColor3 = Color3.fromRGB(12, 34, 42),
        BorderSizePixel = 0,
        ZIndex = 6
    }, LeftPanel)
    C(9, XenoBox)
    S(Theme.Success, 1.1, XenoBox)

    I("TextLabel", {
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        Text = "🎄  Executor Ready | NO KEY MODE",
        TextColor3 = Theme.Success,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        ZIndex = 7
    }, XenoBox)

    local items = {
        {name = "Key System", status = "completely removed"},
        {name = "Teleports", status = "instant / fast"},
        {name = "Farm Menu", status = "preserved intact"},
        {name = "Winter Theme", status = "snowfall active"}
    }
    for i, item in ipairs(items) do
        local Box = I("Frame", {
            Size = UDim2.new(1, -32, 0, 40),
            Position = UDim2.new(0, 16, 0, 136 + (i - 1) * 46),
            BackgroundColor3 = Theme.BgCard,
            BorderSizePixel = 0,
            ZIndex = 6
        }, LeftPanel)
        C(8, Box)
        S(Theme.Border, 0.8, Box, 0.35)
        I("TextLabel", {Size = UDim2.new(0, 16, 1, 0), Position = UDim2.new(0, 10, 0, 0), Text = "❄", TextColor3 = Theme.Accent, TextSize = 11, BackgroundTransparency = 1, ZIndex = 7}, Box)
        I("TextLabel", {Size = UDim2.new(0.48, 0, 1, 0), Position = UDim2.new(0, 26, 0, 0), Text = item.name, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, ZIndex = 7}, Box)
        I("TextLabel", {Size = UDim2.new(0.5, -10, 1, 0), Position = UDim2.new(0.5, 0, 0, 0), Text = item.status, TextColor3 = Theme.Success, Font = Enum.Font.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1, ZIndex = 7}, Box)
    end

    local RightPanel = I("Frame", {
        Size = UDim2.new(0, 640, 1, 0),
        Position = UDim2.new(0, 320, 0, 0),
        BackgroundColor3 = Theme.BgElevated,
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, BaseFrame)
    C(14, RightPanel)
    S(Theme.Border, 1.2, RightPanel)
    Grad(Theme.BgElevated, Theme.BgMain, 145, RightPanel)
    AddGarland(RightPanel, 2)
    AttachSnowfall(RightPanel, 18)

    local LogoIcon = I("Frame", {
        Size = UDim2.new(0, 44, 0, 44),
        Position = UDim2.new(0, 24, 0, 20),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 6
    }, RightPanel)
    C(10, LogoIcon)
    Grad(Theme.Accent, Color3.fromRGB(255, 85, 120), 45, LogoIcon)

    I("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        Text = "❄",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBlack,
        TextSize = 22,
        BackgroundTransparency = 1,
        ZIndex = 7
    }, LogoIcon)

    I("TextLabel", {
        Size = UDim2.new(0, 420, 0, 44),
        Position = UDim2.new(0, 80, 0, 20),
        Text = "GAG22 WINTER LOADER  " .. CURRENT_VERSION,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        ZIndex = 6
    }, RightPanel)

    local ProfileCard = I("Frame", {
        Size = UDim2.new(1, -48, 0, 96),
        Position = UDim2.new(0, 24, 0, 82),
        BackgroundColor3 = Theme.BgCard,
        BorderSizePixel = 0,
        ZIndex = 6
    }, RightPanel)
    C(11, ProfileCard)
    S(Theme.Border, 1, ProfileCard)

    I("TextLabel", {
        Size = UDim2.new(0.5, 0, 0, 28),
        Position = UDim2.new(0, 18, 0, 18),
        Text = LP.Name,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        ZIndex = 7
    }, ProfileCard)

    I("TextLabel", {
        Size = UDim2.new(0.52, 0, 0, 22),
        Position = UDim2.new(0, 18, 0, 48),
        Text = "Режим: Полный доступ без ключей",
        TextColor3 = Theme.Success,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        ZIndex = 7
    }, ProfileCard)

    I("TextLabel", {
        Size = UDim2.new(0.46, -18, 0, 52),
        Position = UDim2.new(0.54, 0, 0, 22),
        Text = "❄ GAG22: Murder Mystery 2\nУскоренные ТП + Новогодний UI",
        TextColor3 = Theme.TextMuted,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        ZIndex = 7
    }, ProfileCard)

    local LaunchCard = I("TextButton", {
        Size = UDim2.new(1, -48, 0, 168),
        Position = UDim2.new(0, 24, 0, 206),
        BackgroundColor3 = Color3.fromRGB(16, 42, 68),
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 6
    }, RightPanel)
    C(12, LaunchCard)
    S(Theme.BorderGlow, 1.3, LaunchCard, 0.2)
    Grad(Color3.fromRGB(18, 52, 82), Color3.fromRGB(36, 26, 56), 25, LaunchCard)

    I("TextLabel", {
        Size = UDim2.new(1, -40, 0, 36),
        Position = UDim2.new(0, 22, 0, 38),
        Text = "🎄  Запустить GAG22 Winter Hub (MM2)",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBlack,
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        ZIndex = 7
    }, LaunchCard)

    I("TextLabel", {
        Size = UDim2.new(1, -40, 0, 26),
        Position = UDim2.new(0, 22, 0, 82),
        Text = "Без ключей · Быстрые телепорты · Фарм-меню не тронуто",
        TextColor3 = Theme.Frost,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        ZIndex = 7
    }, LaunchCard)

    LaunchCard.MouseButton1Click:Connect(function()
        LoaderGui:Destroy()
        ShowSubscribeModal(function()
            ShowChangelogModal(LaunchGAG22Hub, false)
        end)
    end)
end

-- =======================================================
-- 5. UPDATE CHECK GUI
-- =======================================================
local function ShowUpdateCheckGui()
    local UpdateGui = I("ScreenGui", {
        Name = "GAG22_UpdateCheck",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, UIParent)

    local Frame = I("Frame", {
        Size = UDim2.new(0, 420, 0, 200),
        Position = UDim2.new(0.5, -210, 0.5, -100),
        BackgroundColor3 = Theme.BgElevated,
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, UpdateGui)
    C(14, Frame)
    S(Theme.BorderGlow, 1.5, Frame, 0.25)
    Grad(Theme.BgElevated, Theme.BgMain, 145, Frame)
    AddGarland(Frame, 2)
    AttachSnowfall(Frame, 12)

    I("TextLabel", {
        Size = UDim2.new(1, 0, 0, 35),
        Position = UDim2.new(0, 0, 0, 20),
        Text = "❄ GAG22 WINTER | " .. CURRENT_VERSION,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        BackgroundTransparency = 1,
        ZIndex = 6
    }, Frame)

    local Status = I("TextLabel", {
        Size = UDim2.new(1, -40, 0, 25),
        Position = UDim2.new(0, 20, 0, 62),
        Text = "Подготовка зимнего интерфейса без ключей...",
        TextColor3 = Theme.TextMuted,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        BackgroundTransparency = 1,
        ZIndex = 6
    }, Frame)

    local BarBg = I("Frame", {
        Size = UDim2.new(1, -40, 0, 9),
        Position = UDim2.new(0, 20, 0, 110),
        BackgroundColor3 = Theme.BgInput,
        BorderSizePixel = 0,
        ZIndex = 6
    }, Frame)
    C(100, BarBg)
    S(Theme.Border, 0.8, BarBg, 0.3)

    local BarFill = I("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 7
    }, BarBg)
    C(100, BarFill)
    Grad(Theme.Accent, Theme.Success, 0, BarFill)

    task.spawn(function()
        TS:Create(BarFill, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0.55, 0, 1, 0)}):Play()
        task.wait(0.65)
        Status.Text = "Синхронизация " .. CURRENT_VERSION .. "..."
        TS:Create(BarFill, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 1, 0)}):Play()
        task.wait(0.5)
        Status.Text = "🎄 Готово к запуску (" .. CURRENT_VERSION .. ")!"
        Status.TextColor3 = Theme.Success
        task.wait(0.4)
        if UpdateGui and UpdateGui.Parent then UpdateGui:Destroy() end
        ShowLoaderGui()
    end)
end

ShowUpdateCheckGui()
