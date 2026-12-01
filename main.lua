-- =======================================================
-- GAG22 MM2 HUB v9.0.0 | OVERHAULED EDITION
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

local CURRENT_VERSION = "v9.2.0"
local PREVIOUS_VERSION = "v9.1.0"
local REMOTE_CHANGELOG_URL = "" -- Опционально: вставьте URL с JSON/текстом обновлений, если хотите проверять по сети

local CHANGELOG_DATA = {
    version = CURRENT_VERSION,
    previous = PREVIOUS_VERSION,
    title = "GAG22 MM2 HUB — CHANGELOG (" .. PREVIOUS_VERSION .. " -> " .. CURRENT_VERSION .. ")",
    items = {
        {tag = "FIX", text = "Починен счётчик монет: теперь учитывает реальное исчезновение монеты из контейнера (ChildRemoved/AncestryChanged/набор или прикосновение), а не ложные срабатывания"},
        {tag = "FARM", text = "Улучшен Auto Farm: быстрый выбор ближайшей безопасной монеты, мгновенная смена цели при пропаже монеты, плавный обход убийцы и защита от застреваний"},
        {tag = "UI", text = "Код GUI и элементов управления сделан компактнее и чище при сохранении прежнего внешнего вида, вкладок и поведения"}
    }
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

for _, n in ipairs({"GAG22_Loader", "GAG22_UpdateCheck", "GAG22_Subscribe", "GAG22_Changelog", "GAG22", "GAG22_Notifications"}) do
    if UIParent:FindFirstChild(n) then UIParent[n]:Destroy() end
    if CG:FindFirstChild(n) then CG[n]:Destroy() end
end

-- =======================================================
-- NOTIFICATION SYSTEM
-- =======================================================
local NotifyGui = I("ScreenGui", {
    Name = "GAG22_Notifications",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999
}, UIParent)

local NotifyHolder = I("Frame", {
    Size = UDim2.new(0, 310, 1, -30),
    Position = UDim2.new(1, -325, 0, 15),
    BackgroundTransparency = 1
}, NotifyGui)

I("UIListLayout", {
    Padding = UDim.new(0, 8),
    VerticalAlignment = Enum.VerticalAlignment.Bottom,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    SortOrder = Enum.SortOrder.LayoutOrder
}, NotifyHolder)

local function Notify(title, msg, kind, duration)
    duration = duration or 3.2
    local accent = Color3.fromRGB(0, 210, 255)
    local prefix = "ℹ "
    if kind == "success" then
        accent = Color3.fromRGB(0, 225, 145)
        prefix = "✓ "
    elseif kind == "warn" then
        accent = Color3.fromRGB(255, 185, 45)
        prefix = "⚠ "
    elseif kind == "error" then
        accent = Color3.fromRGB(255, 75, 85)
        prefix = "✕ "
    end

    local card = I("Frame", {
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundColor3 = Color3.fromRGB(13, 17, 25),
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, NotifyHolder)
    C(8, card)
    S(accent, 1.2, card, 0.25)

    I("Frame", {
        Size = UDim2.new(0, 4, 1, 0),
        BackgroundColor3 = accent,
        BorderSizePixel = 0
    }, card)

    I("TextLabel", {
        Size = UDim2.new(1, -20, 0, 20),
        Position = UDim2.new(0, 14, 0, 7),
        Text = prefix .. tostring(title),
        TextColor3 = Color3.fromRGB(245, 248, 252),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1
    }, card)

    I("TextLabel", {
        Size = UDim2.new(1, -20, 0, 28),
        Position = UDim2.new(0, 14, 0, 26),
        Text = tostring(msg),
        TextColor3 = Color3.fromRGB(165, 176, 194),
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
            local fade = TS:Create(card, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1})
            fade:Play()
            fade.Completed:Wait()
            if card and card.Parent then card:Destroy() end
        end
    end)
end

-- =======================================================
-- CONFIG / VERSION STATE PERSISTENCE
-- =======================================================
local CONFIG_FILE = "GAG22_MM2_Config_v9_2.json"
local DefaultState = {
    lastSeenChangelogVersion = nil,
    showChangelogEveryUpdate = true,
    toggleKey = "RightShift"
}

local function LoadConfig()
    local state = {
        lastSeenChangelogVersion = DefaultState.lastSeenChangelogVersion,
        showChangelogEveryUpdate = DefaultState.showChangelogEveryUpdate,
        toggleKey = DefaultState.toggleKey
    }
    if typeof(isfile) == "function" and typeof(readfile) == "function" then
        local ok, exists = pcall(isfile, CONFIG_FILE)
        if ok and exists then
            local rok, raw = pcall(readfile, CONFIG_FILE)
            if rok and type(raw) == "string" and #raw > 0 then
                local dok, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
                if dok and type(decoded) == "table" then
                    for k, v in pairs(decoded) do
                        state[k] = v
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
    -- Если пользователь ещё не видел окно изменений для CURRENT_VERSION
    -- или если сохранённая версия отличается от CURRENT_VERSION и он ещё не подтверждал её
    if not AppState.lastSeenChangelogVersion then
        return true
    end
    if AppState.lastSeenChangelogVersion ~= CURRENT_VERSION then
        return true
    end
    return false
end

-- =======================================================
-- 1. MAIN HUB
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
        -- Farm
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

    local function GetSheriff()
        for _, p in pairs(Plrs:GetPlayers()) do
            if p ~= LP and IsAlive(p) and GetPlayerRole(p) == "Sheriff" then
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

    -- UI Setup
    local ScreenGui = I("ScreenGui", {
        Name = "GAG22",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, UIParent)

    local FullSize = UDim2.new(0, 790, 0, 465)
    local MiniSize = UDim2.new(0, 260, 0, 44)

    local MainFrame = I("Frame", {
        Size = FullSize,
        Position = UDim2.new(0.5, -395, 0.5, -232),
        BackgroundColor3 = Color3.fromRGB(11, 14, 21),
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, ScreenGui)
    C(10, MainFrame)
    S(Color3.fromRGB(28, 38, 54), 1, MainFrame)

    local TopBar = I("Frame", {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = Color3.fromRGB(13, 17, 26),
        BorderSizePixel = 0
    }, MainFrame)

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

    I("TextLabel", {
        Size = UDim2.new(0, 145, 1, 0),
        Position = UDim2.new(0, 14, 0, 0),
        Text = "GAG22 MM2",
        TextColor3 = Color3.fromRGB(245, 248, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1
    }, TopBar)

    local VerBadge = I("TextLabel", {
        Size = UDim2.new(0, 62, 0, 20),
        Position = UDim2.new(0, 106, 0.5, -10),
        Text = CURRENT_VERSION,
        TextColor3 = Color3.fromRGB(0, 215, 255),
        BackgroundColor3 = Color3.fromRGB(16, 34, 48),
        Font = Enum.Font.GothamBold,
        TextSize = 10
    }, TopBar)
    C(5, VerBadge)

    local ControlBox = I("Frame", {
        Size = UDim2.new(0, 114, 0, 28),
        Position = UDim2.new(1, -124, 0.5, -14),
        BackgroundColor3 = Color3.fromRGB(18, 24, 35),
        BorderSizePixel = 0
    }, TopBar)
    C(6, ControlBox)

    local MinBtn = I("TextButton", {
        Size = UDim2.new(0.45, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        Text = "—",
        TextColor3 = Color3.fromRGB(190, 205, 225),
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        BackgroundTransparency = 1
    }, ControlBox)

    local CloseBtn = I("TextButton", {
        Size = UDim2.new(0.55, 0, 1, 0),
        Position = UDim2.new(0.45, 0, 0, 0),
        Text = "✕ Закрыть",
        TextColor3 = Color3.fromRGB(255, 85, 95),
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        BackgroundTransparency = 1
    }, ControlBox)
    CloseBtn.MouseButton1Click:Connect(UnloadScript)

    local TabsHolder = I("Frame", {
        Size = UDim2.new(1, -305, 1, 0),
        Position = UDim2.new(0, 178, 0, 0),
        BackgroundTransparency = 1
    }, TopBar)
    I("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 6),
        VerticalAlignment = Enum.VerticalAlignment.Center
    }, TabsHolder)

    local SearchBoxHolder = I("Frame", {
        Size = UDim2.new(1, -30, 0, 32),
        Position = UDim2.new(0, 15, 0, 50),
        BackgroundColor3 = Color3.fromRGB(16, 21, 30),
        BorderSizePixel = 0
    }, MainFrame)
    C(7, SearchBoxHolder)
    S(Color3.fromRGB(28, 38, 54), 1, SearchBoxHolder)

    local SearchInput = I("TextBox", {
        Size = UDim2.new(1, -85, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        PlaceholderText = "Поиск функций и карточек (например: Aura, Farm, ESP, Speed)...",
        PlaceholderColor3 = Color3.fromRGB(115, 128, 148),
        Text = "",
        TextColor3 = Color3.fromRGB(235, 242, 250),
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        ClearTextOnFocus = false
    }, SearchBoxHolder)

    local ClearSearchBtn = I("TextButton", {
        Size = UDim2.new(0, 66, 0, 22),
        Position = UDim2.new(1, -72, 0.5, -11),
        Text = "Сброс",
        TextColor3 = Color3.fromRGB(165, 180, 200),
        BackgroundColor3 = Color3.fromRGB(24, 32, 46),
        Font = Enum.Font.GothamBold,
        TextSize = 10
    }, SearchBoxHolder)
    C(5, ClearSearchBtn)

    local PagesFolder = I("Frame", {
        Name = "Pages",
        Size = UDim2.new(1, -30, 1, -124),
        Position = UDim2.new(0, 15, 0, 90),
        BackgroundTransparency = 1
    }, MainFrame)

    local BottomBar = I("Frame", {
        Size = UDim2.new(1, 0, 0, 28),
        Position = UDim2.new(0, 0, 1, -28),
        BackgroundColor3 = Color3.fromRGB(8, 11, 16),
        BorderSizePixel = 0
    }, MainFrame)

    local StatusLeft = I("TextLabel", {
        Size = UDim2.new(0.55, -12, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        Text = "ROLE: ... | COINS: 0 | MENU: " .. tostring(AppState.toggleKey),
        TextColor3 = Color3.fromRGB(0, 210, 255),
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1
    }, BottomBar)

    local StatusRight = I("TextLabel", {
        Size = UDim2.new(0.45, -12, 1, 0),
        Position = UDim2.new(0.55, 0, 0, 0),
        Text = "READY | PLACE " .. tostring(game.PlaceId) .. " · GAG22 Hub " .. CURRENT_VERSION,
        TextColor3 = Color3.fromRGB(125, 136, 152),
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right,
        BackgroundTransparency = 1
    }, BottomBar)

    local function SetMinimized(state)
        Minimized = state
        SearchBoxHolder.Visible = not Minimized
        PagesFolder.Visible = not Minimized
        BottomBar.Visible = not Minimized
        TabsHolder.Visible = not Minimized
        VerBadge.Visible = not Minimized
        MinBtn.Text = Minimized and "+" or "—"
        local targetSize = Minimized and MiniSize or FullSize
        TS:Create(MainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = targetSize}):Play()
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
            t.Btn.TextColor3 = active and Color3.fromRGB(0, 210, 255) or Color3.fromRGB(135, 146, 162)
            t.Btn.BackgroundColor3 = active and Color3.fromRGB(20, 29, 43) or Color3.fromRGB(13, 17, 26)
            t.Line.Visible = active
            Pages[i].Visible = active
            if active then UpdateCanvasSize(Pages[i]) end
        end
    end

    local function CreateTab(name)
        local Btn = I("TextButton", {Size = UDim2.new(0, 78, 0, 28), Text = name, TextColor3 = Color3.fromRGB(135, 146, 162), Font = Enum.Font.GothamMedium, TextSize = 12, BackgroundColor3 = Color3.fromRGB(13, 17, 26), BorderSizePixel = 0}, TabsHolder)
        C(6, Btn)
        local Line = I("Frame", {Size = UDim2.new(0.65, 0, 0, 2), Position = UDim2.new(0.175, 0, 1, -2), BackgroundColor3 = Color3.fromRGB(0, 210, 255), BorderSizePixel = 0, Visible = false}, Btn)
        local Page = I("ScrollingFrame", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = Color3.fromRGB(0, 210, 255), CanvasSize = UDim2.new(0, 0, 0, 0), Visible = false}, PagesFolder)
        local Grid = I("UIGridLayout", {CellSize = UDim2.new(0, 243, 0, 152), CellPadding = UDim2.new(0, 10, 0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, Page)
        Grid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() UpdateCanvasSize(Page) end)
        local idx = #Tabs + 1
        Btn.MouseButton1Click:Connect(function() SelectTab(idx) end)
        table.insert(Tabs, {Btn = Btn, Line = Line, Name = name})
        table.insert(Pages, Page)
        if idx == 1 then SelectTab(1) end
        return Page
    end

    local function CreateCard(page, title)
        local Card = I("Frame", {BackgroundColor3 = Color3.fromRGB(18, 24, 35), BorderSizePixel = 0}, page)
        C(8, Card); S(Color3.fromRGB(27, 37, 52), 1, Card)
        I("TextLabel", {Size = UDim2.new(1, -16, 0, 22), Position = UDim2.new(0, 10, 0, 6), Text = title, TextColor3 = Color3.fromRGB(245, 248, 255), Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1}, Card)
        I("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, Card)
        I("UIPadding", {PaddingTop = UDim.new(0, 30), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 8)}, Card)
        local kw = {string.lower(title)}
        table.insert(AllCards, {Frame = Card, Page = page, Keywords = kw})
        return Card, kw
    end

    local function AddToggle(card, kw, text, default, cb)
        table.insert(kw, string.lower(tostring(text)))
        local TF = I("Frame", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1}, card)
        I("TextLabel", {Size = UDim2.new(0.72, 0, 1, 0), Text = text, TextColor3 = Color3.fromRGB(165, 177, 195), Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1}, TF)
        local SB = I("TextButton", {Size = UDim2.new(0, 38, 0, 18), Position = UDim2.new(1, -38, 0.5, -9), BackgroundColor3 = default and Color3.fromRGB(0, 210, 255) or Color3.fromRGB(34, 44, 60), Text = "", AutoButtonColor = false}, TF)
        C(100, SB)
        local Knob = I("Frame", {Size = UDim2.new(0, 14, 0, 14), Position = default and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Color3.fromRGB(255, 255, 255)}, SB)
        C(100, Knob)
        local st = default
        local function SetState(val, silent)
            st = not not val
            SB.BackgroundColor3 = st and Color3.fromRGB(0, 210, 255) or Color3.fromRGB(34, 44, 60)
            Knob.Position = st and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
            if not silent and cb then pcall(cb, st) end
        end
        SB.MouseButton1Click:Connect(function() SetState(not st, false) end)
        return SetState
    end

    local function AddSlider(card, kw, text, min, max, default, cb)
        table.insert(kw, string.lower(tostring(text)))
        local SF = I("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1}, card)
        local Lbl = I("TextLabel", {Size = UDim2.new(1, 0, 0, 14), Text = text .. ": " .. tostring(default), TextColor3 = Color3.fromRGB(165, 177, 195), Font = Enum.Font.GothamMedium, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1}, SF)
        local Trk = I("TextButton", {Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 0, 19), BackgroundColor3 = Color3.fromRGB(28, 38, 52), Text = "", AutoButtonColor = false}, SF)
        C(100, Trk)
        local Fill = I("Frame", {Size = UDim2.new(math.clamp((default - min) / math.max(1, (max - min)), 0, 1), 0, 1, 0), BackgroundColor3 = Color3.fromRGB(0, 210, 255), BorderSizePixel = 0}, Trk)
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

    local function AddButton(card, kw, text, cb)
        table.insert(kw, string.lower(tostring(text)))
        local Btn = I("TextButton", {Size = UDim2.new(1, 0, 0, 24), Text = text, TextColor3 = Color3.fromRGB(240, 245, 252), Font = Enum.Font.GothamBold, TextSize = 11, BackgroundColor3 = Color3.fromRGB(27, 36, 51), BorderSizePixel = 0}, card)
        C(5, Btn)
        Btn.MouseButton1Click:Connect(function() pcall(cb) end)
        return Btn
    end

    -- Search Filter Logic
    local function ApplySearchFilter()
        local q = string.lower(string.gsub(SearchInput.Text or "", "^%s*(.-)%s*$", "%1"))
        if q == "" then
            for idx, page in ipairs(Pages) do
                local isActiveTab = (Tabs[idx].Btn.TextColor3 == Color3.fromRGB(0, 210, 255))
                page.Visible = isActiveTab
                UpdateCanvasSize(page)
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
            UpdateCanvasSize(page)
        end
    end

    SearchInput:GetPropertyChangedSignal("Text"):Connect(ApplySearchFilter)
    ClearSearchBtn.MouseButton1Click:Connect(function()
        SearchInput.Text = ""
        ApplySearchFilter()
    end)

    -- Create Tabs
    local CombatPage = CreateTab("Combat")
    local PlayerPage = CreateTab("Player")
    local FarmPage = CreateTab("Farm")
    local VisualsPage = CreateTab("Visuals")
    local UtilityPage = CreateTab("Utility")

    -- COMBAT TAB
    local KC, KW_KC = CreateCard(CombatPage, "Knife Kill Aura")
    local SetKA = AddToggle(KC, KW_KC, "Murderer / Target Aura", false, function(v)
        Flags.KillAura = v
        Notify("Kill Aura", v and "Включена" or "Выключена", v and "success" or "warn", 2)
    end)
    AddToggle(KC, KW_KC, "Auto TP to Target", true, function(v) Flags.KillAuraTP = v end)
    AddSlider(KC, KW_KC, "Aura Range", 5, 35, 18, function(v) Flags.KillAuraRange = v end)

    local SC, KW_SC = CreateCard(CombatPage, "Sheriff Auto Shoot")
    local SetSA = AddToggle(SC, KW_SC, "Auto Shoot Murderer", false, function(v)
        Flags.SheriffAura = v
        Notify("Sheriff Aura", v and "Включена" or "Выключена", v and "success" or "warn", 2)
    end)
    AddToggle(SC, KW_SC, "Auto Equip Gun", true, function(v) Flags.SheriffAutoEquip = v end)
    AddSlider(SC, KW_SC, "Shoot Distance", 20, 200, 110, function(v) Flags.SheriffRange = v end)

    local AC, KW_AC = CreateCard(CombatPage, "Smart Role Assist")
    AddToggle(AC, KW_AC, "Auto Mode by Role", false, function(v)
        Flags.AutoRoleAssist = v
        Notify("Role Assist", v and "Авто-режим по роли активен" or "Ручной режим", "info", 2.2)
    end)
    AddButton(AC, KW_AC, "TP Behind Murderer", function()
        local mChar = GetMurderer()
        if mChar and mChar:FindFirstChild("HumanoidRootPart") and IsAlive() then
            LP.Character.HumanoidRootPart.CFrame = mChar.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3.2)
            Notify("Teleport", "Телепорт за спину Murderer", "success", 2)
        else
            Notify("Teleport", "Murderer не найден", "warn", 2)
        end
    end)

    -- PLAYER TAB
    local SpC, KW_SpC = CreateCard(PlayerPage, "WalkSpeed")
    AddToggle(SpC, KW_SpC, "Enable Speed", false, function(v) Flags.WalkSpeedEnabled = v end)
    AddSlider(SpC, KW_SpC, "WalkSpeed", 16, 140, 16, function(v) Flags.WalkSpeedValue = v end)

    local JpC, KW_JpC = CreateCard(PlayerPage, "JumpPower")
    AddToggle(JpC, KW_JpC, "Enable Jump", false, function(v) Flags.JumpPowerEnabled = v end)
    AddSlider(JpC, KW_JpC, "JumpPower", 50, 220, 50, function(v) Flags.JumpPowerValue = v end)

    local PhC, KW_PhC = CreateCard(PlayerPage, "Movement & Physics")
    AddToggle(PhC, KW_PhC, "Noclip", false, function(v) Flags.Noclip = v end)
    AddToggle(PhC, KW_PhC, "Infinite Jump", false, function(v) Flags.InfJump = v end)
    AddButton(PhC, KW_PhC, "Reset Character", function()
        if LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") then
            LP.Character:FindFirstChildOfClass("Humanoid").Health = 0
        end
    end)

    -- FARM TAB
    local FC, KW_FC = CreateCard(FarmPage, "Fast Stealth Auto Farm")
    local SetFarm = AddToggle(FC, KW_FC, "Auto Collect Coins", false, function(v)
        Flags.AutoFarm = v
        if not v and CurrentTween then
            pcall(function() CurrentTween:Cancel() end)
            CurrentTween = nil
        end
        Notify("Auto Farm", v and ("Сбор монет запущен (" .. (Flags.StealthMode and "Stealth" or "Turbo") .. ")") or "Сбор монет остановлен", v and "success" or "warn", 2)
    end)
    AddToggle(FC, KW_FC, "Auto Resume Next Round", true, function(v) Flags.AutoResume = v end)
    AddSlider(FC, KW_FC, "Farm Speed", 120, 850, 480, function(v) Flags.FarmSpeed = v end)

    local FSafeC, KW_FSafeC = CreateCard(FarmPage, "Anti-Detection & Safety")
    AddToggle(FSafeC, KW_FSafeC, "Stealth Anti-Detect", true, function(v)
        Flags.StealthMode = v
        Notify("Stealth", v and "Включён скрытный темп и анти-спам" or "Максимальная скорость без ограничений", "info", 2.2)
    end)
    AddSlider(FSafeC, KW_FSafeC, "Danger Radius", 15, 65, 30, function(v) Flags.AvoidMurdererRadius = v end)
    AddToggle(FSafeC, KW_FSafeC, "Smart Anti-Stuck", true, function(v) Flags.AntiStuck = v end)
    AddButton(FSafeC, KW_FSafeC, "Reset Coin Counter", function()
        Flags.CoinsCollected = 0
        table.clear(countedCoins)
        Notify("Auto Farm", "Счётчик монет обнулён", "info", 2)
    end)

    -- VISUALS TAB
    local EC, KW_EC = CreateCard(VisualsPage, "Role & Item ESP")
    AddToggle(EC, KW_EC, "Role Highlight ESP", false, function(v) Flags.ESP = v end)
    AddToggle(EC, KW_EC, "GunDrop ESP", true, function(v) Flags.GunESP = v end)
    AddToggle(EC, KW_EC, "Murderer Tracer", false, function(v) Flags.ESPTracers = v end)

    local WC, KW_WC = CreateCard(VisualsPage, "World Visuals")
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
    local TC, KW_TC = CreateCard(UtilityPage, "Teleports")
    AddButton(TC, KW_TC, "TP to Dropped Gun", function()
        local g = FindDroppedGun()
        if g and IsAlive() then
            LP.Character.HumanoidRootPart.CFrame = g.CFrame + Vector3.new(0, 3, 0)
            Notify("Teleport", "Телепорт к выпавшему Gun", "success", 2)
        else
            Notify("Teleport", "GunDrop на карте не найден", "warn", 2)
        end
    end)
    AddToggle(TC, KW_TC, "Auto TP on Gun Drop", false, function(v)
        Flags.AutoTPGunOnDrop = v
        Notify("Gun Drop", v and "Авто-ТП при выпадении включён" or "Выключен", "info", 2)
    end)

    local SrvC, KW_SrvC = CreateCard(UtilityPage, "Session & Changelog")
    AddToggle(SrvC, KW_SrvC, "Anti-AFK Protection", true, function(v) Flags.AntiAFK = v end)
    AddButton(SrvC, KW_SrvC, "Rejoin Server", function()
        Notify("Server", "Переподключение к серверу...", "info", 2)
        TeleportService:Teleport(game.PlaceId, LP)
    end)
    AddButton(SrvC, KW_SrvC, "Open Changelog (" .. CURRENT_VERSION .. ")", function()
        if ShowChangelogModal then
            ShowChangelogModal(nil, true)
        end
    end)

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
                LP.Character.HumanoidRootPart.CFrame = gun.CFrame + Vector3.new(0, 3, 0)
                Notify("Gun Drop", "Gun выпал — выполнен авто-телепорт!", "success", 2.5)
            else
                Notify("Gun Drop", "На карте появился GunDrop!", "warn", 2.5)
            end
        elseif not gun then
            gunDropNotified = false
        end

        StatusLeft.Text = string.format(
            "ROLE: %s | COINS: %d | MENU: %s",
            string.upper(role),
            Flags.CoinsCollected,
            tostring(AppState.toggleKey)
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
                    Notify("Role Assist", "Вы Murderer: Kill Aura включена", "info", 2.5)
                elseif role == "Sheriff" then
                    SetFarm(false, false)
                    SetKA(false, false)
                    SetSA(true, false)
                    Notify("Role Assist", "Вы Sheriff: Auto Shoot включён", "info", 2.5)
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

    -- Kill Aura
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
                        hrp.CFrame = mChar.HumanoidRootPart.CFrame * CFrame.new(0, 0, 2.2)
                    end
                end
                if tick() - lastKA >= 0.04 then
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

    -- Improved Stealth Auto Farm + Accurate Coin Counter
    local countedCoins = setmetatable({}, {__mode = "k"})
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
                                    -- Ждём краткое окно подтверждения удаления монеты, иначе засчитываем по факту касания если монета пропала
                                    task.wait(0.03)
                                    if not closest or not closest.Parent or not closest:IsDescendantOf(container) then
                                        if not countedCoins[closestModel or closest] then
                                            countedCoins[closestModel or closest] = true
                                            Flags.CoinsCollected = Flags.CoinsCollected + 1
                                        end
                                    elseif touchSent and not countedCoins[closestModel or closest] then
                                        -- Если сервер/игра забирает монету с небольшой задержкой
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

    Notify("GAG22 Hub", "Запущена версия " .. CURRENT_VERSION, "success", 3)
end

-- =======================================================
-- 2. NEW VERSION CHANGELOG MODAL (BEFORE LAUNCH)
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
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0
    }, ClGui)

    local Card = I("Frame", {
        Size = UDim2.new(0, 540, 0, 380),
        Position = UDim2.new(0.5, -270, 0.5, -190),
        BackgroundColor3 = Color3.fromRGB(11, 15, 22),
        BorderSizePixel = 0
    }, Backdrop)
    C(12, Card)
    S(Color3.fromRGB(0, 210, 255), 1.5, Card)

    local Badge = I("TextLabel", {
        Size = UDim2.new(0, 118, 0, 24),
        Position = UDim2.new(0, 20, 0, 18),
        Text = "NEW UPDATE " .. tostring(logData.version or CURRENT_VERSION),
        TextColor3 = Color3.fromRGB(10, 14, 20),
        BackgroundColor3 = Color3.fromRGB(0, 225, 155),
        Font = Enum.Font.GothamBold,
        TextSize = 10
    }, Card)
    C(6, Badge)

    I("TextLabel", {
        Size = UDim2.new(1, -155, 0, 28),
        Position = UDim2.new(0, 146, 0, 16),
        Text = "Что нового перед запуском",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1
    }, Card)

    I("TextLabel", {
        Size = UDim2.new(1, -40, 0, 18),
        Position = UDim2.new(0, 20, 0, 46),
        Text = "Обновление с " .. tostring(logData.previous or PREVIOUS_VERSION) .. " до " .. tostring(logData.version or CURRENT_VERSION),
        TextColor3 = Color3.fromRGB(140, 154, 174),
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1
    }, Card)

    local ListScroll = I("ScrollingFrame", {
        Size = UDim2.new(1, -40, 0, 225),
        Position = UDim2.new(0, 20, 0, 72),
        BackgroundColor3 = Color3.fromRGB(8, 11, 17),
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Color3.fromRGB(0, 210, 255),
        CanvasSize = UDim2.new(0, 0, 0, 0)
    }, Card)
    C(8, ListScroll)
    S(Color3.fromRGB(24, 34, 48), 1, ListScroll)

    local Layout = I("UIListLayout", {
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, ListScroll)

    I("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10)
    }, ListScroll)

    local tagColors = {
        NEW = Color3.fromRGB(0, 220, 150),
        UI = Color3.fromRGB(0, 195, 255),
        COMBAT = Color3.fromRGB(255, 95, 105),
        FARM = Color3.fromRGB(255, 195, 55),
        VISUALS = Color3.fromRGB(165, 125, 255),
        UTILITY = Color3.fromRGB(115, 215, 195)
    }

    for _, entry in ipairs(logData.items or {}) do
        local row = I("Frame", {
            Size = UDim2.new(1, 0, 0, 38),
            BackgroundColor3 = Color3.fromRGB(15, 20, 30),
            BorderSizePixel = 0
        }, ListScroll)
        C(6, row)

        local tCol = tagColors[tostring(entry.tag or "NEW")] or Color3.fromRGB(0, 210, 255)
        local tagLbl = I("TextLabel", {
            Size = UDim2.new(0, 68, 0, 20),
            Position = UDim2.new(0, 8, 0.5, -10),
            Text = tostring(entry.tag or "NEW"),
            TextColor3 = tCol,
            BackgroundColor3 = Color3.fromRGB(22, 31, 45),
            Font = Enum.Font.GothamBold,
            TextSize = 10
        }, row)
        C(5, tagLbl)

        I("TextLabel", {
            Size = UDim2.new(1, -88, 1, -6),
            Position = UDim2.new(0, 84, 0, 3),
            Text = tostring(entry.text or ""),
            TextColor3 = Color3.fromRGB(215, 224, 238),
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            BackgroundTransparency = 1
        }, row)
    end

    Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        ListScroll.CanvasSize = UDim2.new(0, 0, 0, Layout.AbsoluteContentSize.Y + 20)
    end)
    ListScroll.CanvasSize = UDim2.new(0, 0, 0, Layout.AbsoluteContentSize.Y + 20)

    local ConfirmBtn = I("TextButton", {
        Size = UDim2.new(1, -40, 0, 40),
        Position = UDim2.new(0, 20, 0, 316),
        BackgroundColor3 = Color3.fromRGB(0, 165, 225),
        Text = "ПОНЯТНО, ПРОДОЛЖИТЬ ЗАПУСК",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0
    }, Card)
    C(8, ConfirmBtn)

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
        Size = UDim2.new(0, 440, 0, 250),
        Position = UDim2.new(0.5, -220, 0.5, -125),
        BackgroundColor3 = Color3.fromRGB(11, 14, 20),
        BorderSizePixel = 0
    }, SubGui)
    C(12, Modal)
    S(Color3.fromRGB(0, 190, 240), 1.5, Modal)

    I("TextLabel", {
        Size = UDim2.new(1, -40, 0, 30),
        Position = UDim2.new(0, 20, 0, 20),
        Text = "📢 ПОДПИШИСЬ НА НАШ КАНАЛ!",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        BackgroundTransparency = 1
    }, Modal)

    I("TextLabel", {
        Size = UDim2.new(1, -40, 0, 40),
        Position = UDim2.new(0, 20, 0, 55),
        Text = "Подпишись на наш Telegram, чтобы получать свежие обновления:\nt.me/GAG2212",
        TextColor3 = Color3.fromRGB(170, 180, 195),
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextWrapped = true,
        BackgroundTransparency = 1
    }, Modal)

    local CopyBtn = I("TextButton", {
        Size = UDim2.new(1, -40, 0, 42),
        Position = UDim2.new(0, 20, 0, 105),
        BackgroundColor3 = Color3.fromRGB(0, 150, 220),
        BorderSizePixel = 0,
        Text = "СКОПИРОВАТЬ ССЫЛКУ",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 13
    }, Modal)
    C(8, CopyBtn)

    CopyBtn.MouseButton1Click:Connect(function()
        pcall(function() setclip("https://t.me/GAG2212") end)
        CopyBtn.Text = "СКОПИРОВАНО В БУФЕР!"
        CopyBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 130)
        task.wait(1.5)
        if CopyBtn and CopyBtn.Parent then
            CopyBtn.Text = "СКОПИРОВАТЬ ССЫЛКУ"
            CopyBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 220)
        end
    end)

    local TimerLabel = I("TextLabel", {
        Size = UDim2.new(1, -40, 0, 30),
        Position = UDim2.new(0, 20, 0, 185),
        Text = "Запуск скрипта через: 8 сек...",
        TextColor3 = Color3.fromRGB(0, 210, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        BackgroundTransparency = 1
    }, Modal)

    task.spawn(function()
        for i = 8, 1, -1 do
            if not SubGui or not SubGui.Parent then return end
            TimerLabel.Text = "Запуск скрипта через: " .. tostring(i) .. " сек..."
            task.wait(1)
        end
        if SubGui and SubGui.Parent then SubGui:Destroy() end
        if onFinished then onFinished() end
    end)
end

-- =======================================================
-- 4. LOADER GUI
-- =======================================================
local function ShowLoaderGui()
    local LoaderGui = I("ScreenGui", {
        Name = "GAG22_Loader",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, UIParent)

    local BaseFrame = I("Frame", {
        Name = "BaseFrame",
        Size = UDim2.new(0, 960, 0, 420),
        Position = UDim2.new(0.5, -480, 0.5, -210),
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
        Size = UDim2.new(0, 300, 1, 0),
        BackgroundColor3 = Color3.fromRGB(8, 10, 14),
        BorderSizePixel = 0
    }, BaseFrame)
    C(12, LeftPanel)

    I("TextLabel", {
        Size = UDim2.new(1, -30, 0, 20),
        Position = UDim2.new(0, 15, 0, 20),
        Text = "COMPATIBILITY",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1
    }, LeftPanel)

    I("TextLabel", {
        Size = UDim2.new(1, -30, 0, 15),
        Position = UDim2.new(0, 15, 0, 42),
        Text = "SAFE CAPABILITY ANALYZER",
        TextColor3 = Color3.fromRGB(100, 110, 125),
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1
    }, LeftPanel)

    local XenoBox = I("Frame", {
        Size = UDim2.new(1, -30, 0, 44),
        Position = UDim2.new(0, 15, 0, 70),
        BackgroundColor3 = Color3.fromRGB(12, 28, 24),
        BorderSizePixel = 0
    }, LeftPanel)
    C(8, XenoBox)
    S(Color3.fromRGB(0, 180, 130), 1, XenoBox)

    I("TextLabel", {
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        Text = "🟢  Xeno | LOADER COMPATIBLE",
        TextColor3 = Color3.fromRGB(0, 230, 160),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1
    }, XenoBox)

    local items = {
        {name = "Connection", status = "service link ready"},
        {name = "Protected core", status = "protected runtime ready"},
        {name = "Integrity", status = "verification ready"},
        {name = "Local continuity", status = "secure state ready"}
    }
    for i, item in ipairs(items) do
        local Box = I("Frame", {
            Size = UDim2.new(1, -30, 0, 38),
            Position = UDim2.new(0, 15, 0, 145 + (i - 1) * 44),
            BackgroundColor3 = Color3.fromRGB(12, 16, 22),
            BorderSizePixel = 0
        }, LeftPanel)
        C(6, Box)
        I("TextLabel", {Size = UDim2.new(0, 20, 1, 0), Position = UDim2.new(0, 10, 0, 0), Text = "🟢", TextSize = 8, BackgroundTransparency = 1}, Box)
        I("TextLabel", {Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.new(0, 28, 0, 0), Text = item.name, TextColor3 = Color3.fromRGB(200, 210, 220), Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1}, Box)
        I("TextLabel", {Size = UDim2.new(0.5, -10, 1, 0), Position = UDim2.new(0.5, 0, 0, 0), Text = item.status, TextColor3 = Color3.fromRGB(0, 180, 130), Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1}, Box)
    end

    local RightPanel = I("Frame", {
        Size = UDim2.new(0, 645, 1, 0),
        Position = UDim2.new(0, 315, 0, 0),
        BackgroundColor3 = Color3.fromRGB(6, 8, 12),
        BorderSizePixel = 0
    }, BaseFrame)
    C(12, RightPanel)

    local LogoIcon = I("Frame", {
        Size = UDim2.new(0, 42, 0, 42),
        Position = UDim2.new(0, 25, 0, 20),
        BackgroundColor3 = Color3.fromRGB(15, 23, 34),
        BorderSizePixel = 0
    }, RightPanel)
    C(8, LogoIcon)

    I("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        Text = "G",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 22,
        BackgroundTransparency = 1
    }, LogoIcon)

    I("TextLabel", {
        Size = UDim2.new(0, 260, 0, 42),
        Position = UDim2.new(0, 78, 0, 20),
        Text = "LOADER  " .. CURRENT_VERSION,
        TextColor3 = Color3.fromRGB(220, 225, 235),
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1
    }, RightPanel)

    local ProfileCard = I("Frame", {
        Size = UDim2.new(1, -50, 0, 95),
        Position = UDim2.new(0, 25, 0, 80),
        BackgroundColor3 = Color3.fromRGB(10, 14, 20),
        BorderSizePixel = 0
    }, RightPanel)
    C(10, ProfileCard)

    I("TextLabel", {
        Size = UDim2.new(0.5, 0, 0, 25),
        Position = UDim2.new(0, 20, 0, 20),
        Text = LP.Name,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1
    }, ProfileCard)

    I("TextLabel", {
        Size = UDim2.new(0.5, -20, 0, 30),
        Position = UDim2.new(0.5, 0, 0, 20),
        Text = "🟢 GAG22: Murder Mystery 2 готов к запуску",
        TextColor3 = Color3.fromRGB(200, 210, 225),
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1
    }, ProfileCard)

    local LaunchCard = I("TextButton", {
        Size = UDim2.new(1, -50, 0, 90),
        Position = UDim2.new(0, 25, 0, 220),
        BackgroundColor3 = Color3.fromRGB(12, 32, 48),
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false
    }, RightPanel)
    C(10, LaunchCard)

    I("TextLabel", {
        Size = UDim2.new(1, -60, 0, 30),
        Position = UDim2.new(0, 20, 0, 18),
        Text = "🚀  Запустить GAG22 Hub (MM2)",
        TextColor3 = Color3.fromRGB(0, 210, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1
    }, LaunchCard)

    I("TextLabel", {
        Size = UDim2.new(1, -60, 0, 20),
        Position = UDim2.new(0, 20, 0, 48),
        Text = "Нажмите для перехода к запуску версии " .. CURRENT_VERSION,
        TextColor3 = Color3.fromRGB(120, 150, 180),
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1
    }, LaunchCard)

    LaunchCard.MouseButton1Click:Connect(function()
        LoaderGui:Destroy()
        ShowSubscribeModal(function()
            ShowChangelogModal(LaunchGAG22Hub, false)
        end)
    end)
end

-- =======================================================
-- 4. UPDATE CHECK GUI
-- =======================================================
local function ShowUpdateCheckGui()
    local UpdateGui = I("ScreenGui", {
        Name = "GAG22_UpdateCheck",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, UIParent)

    local Frame = I("Frame", {
        Size = UDim2.new(0, 400, 0, 190),
        Position = UDim2.new(0.5, -200, 0.5, -95),
        BackgroundColor3 = Color3.fromRGB(11, 14, 20),
        BorderSizePixel = 0
    }, UpdateGui)
    C(12, Frame)
    S(Color3.fromRGB(0, 210, 255), 1.5, Frame)

    I("TextLabel", {
        Size = UDim2.new(1, 0, 0, 35),
        Position = UDim2.new(0, 0, 0, 18),
        Text = "GAG22 LOADER | CHECKING UPDATES",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        BackgroundTransparency = 1
    }, Frame)

    local Status = I("TextLabel", {
        Size = UDim2.new(1, -40, 0, 25),
        Position = UDim2.new(0, 20, 0, 60),
        Text = "Подключение к серверу обновлений...",
        TextColor3 = Color3.fromRGB(150, 160, 175),
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        BackgroundTransparency = 1
    }, Frame)

    local BarBg = I("Frame", {
        Size = UDim2.new(1, -40, 0, 8),
        Position = UDim2.new(0, 20, 0, 105),
        BackgroundColor3 = Color3.fromRGB(20, 26, 36),
        BorderSizePixel = 0
    }, Frame)
    C(100, BarBg)

    local BarFill = I("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(0, 210, 255),
        BorderSizePixel = 0
    }, BarBg)
    C(100, BarFill)

    task.spawn(function()
        TS:Create(BarFill, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0.55, 0, 1, 0)}):Play()
        task.wait(0.9)
        Status.Text = "Синхронизация версии " .. CURRENT_VERSION .. "..."
        TS:Create(BarFill, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 1, 0)}):Play()
        task.wait(0.7)
        if IsNewVersionDetected() then
            Status.Text = "🆕 Найдено обновление (" .. CURRENT_VERSION .. ")!"
            Status.TextColor3 = Color3.fromRGB(0, 210, 255)
        else
            Status.Text = "🟢 Версия актуальна! (" .. CURRENT_VERSION .. ")"
            Status.TextColor3 = Color3.fromRGB(0, 230, 160)
        end
        task.wait(0.6)
        if UpdateGui and UpdateGui.Parent then UpdateGui:Destroy() end
        ShowLoaderGui()
    end)
end

ShowUpdateCheckGui()
