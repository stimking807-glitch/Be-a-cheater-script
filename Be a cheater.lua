-- [F] Informant Style Hub + Key System
-- Executor: Flow / Krnl / Fluxus / Delta / Wave

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- KONFIGURACIJA KEY SISTEMA
local ADMIN_KEY = "FREDDY_ADMIN_2026"
local VALID_KEYS = {
    ["FREDDY_ADMIN_2026"] = { admin = true, name = "Freddy" },
    ["USER_KEY_001"] = { admin = false, name = "User1" },
}

local Config = {
    ESP = true,
    ESP_Color = Color3.fromRGB(255, 60, 60),
    ESP_Box = true,
    ESP_Name = true,
    ESP_Health = true,
    ESP_Distance = true,
    ESP_Rainbow = false,
    Aimbot = true,
    Aimbot_Key = Enum.KeyCode.E,
    Aimbot_FOV = 180,
    Aimbot_Smoothness = 0.18,
    Aimbot_HeadOnly = true,
    Aimbot_WallCheck = false,
    Rage = false,
    Rage_Key = Enum.KeyCode.R,
    Rage_Smoothness = 1,
    AutoFire = true,
    AutoFire_Delay = 0.06,
    AutoReload = true,
    AutoReload_Delay = 0.1,
}

local ESP_Cache = {}
local RageActive = false
local KeyVerified = false
local IsAdmin = false
local CurrentUser = ""

-- Helpers
local function getChar(plr) return plr.Character end
local function getRoot(plr)
    local c = getChar(plr); if not c then return nil end
    return c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso")
end
local function getHead(plr)
    local c = getChar(plr); if not c then return nil end
    return c:FindFirstChild("Head")
end
local function getHum(plr)
    local c = getChar(plr); if not c then return nil end
    return c:FindFirstChildOfClass("Humanoid")
end
local function isAlive(plr)
    local h = getHum(plr); return h and h.Health > 0
end

-- KEY SYSTEM UI
local function showKeyUI()
    local screen = Instance.new("ScreenGui")
    screen.Name = "[F] Key System"
    screen.ResetOnSpawn = false
    screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    if gethui then screen.Parent = gethui()
    elseif CoreGui then screen.Parent = CoreGui
    else screen.Parent = LocalPlayer:WaitForChild("PlayerGui") end

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 380, 0, 220)
    frame.Position = UDim2.new(0.5, -190, 0.5, -110)
    frame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    frame.BorderSizePixel = 0
    frame.Parent = screen
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = frame
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 40, 40)
    stroke.Thickness = 1
    stroke.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 36)
    title.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    title.BorderSizePixel = 0
    title.Text = "KEY SYSTEM"
    title.TextColor3 = Color3.fromRGB(255, 60, 60)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.Parent = frame

    local input = Instance.new("TextBox")
    input.Size = UDim2.new(1, -24, 0, 36)
    input.Position = UDim2.new(0, 12, 0, 54)
    input.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    input.TextColor3 = Color3.fromRGB(255, 255, 255)
    input.PlaceholderText = "Enter Key..."
    input.PlaceholderColor3 = Color3.fromRGB(80, 80, 80)
    input.Font = Enum.Font.Gotham
    input.TextSize = 13
    input.ClearTextOnFocus = false
    input.Parent = frame
    local inputCorner = Instance.new("UICorner")
    inputCorner.CornerRadius = UDim.new(0, 3)
    inputCorner.Parent = input

    local verifyBtn = Instance.new("TextButton")
    verifyBtn.Size = UDim2.new(1, -24, 0, 36)
    verifyBtn.Position = UDim2.new(0, 12, 0, 100)
    verifyBtn.BackgroundColor3 = Color3.fromRGB(40, 0, 0)
    verifyBtn.Text = "VERIFY"
    verifyBtn.TextColor3 = Color3.fromRGB(255, 60, 60)
    verifyBtn.Font = Enum.Font.GothamBold
    verifyBtn.TextSize = 13
    verifyBtn.Parent = frame
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 3)
    btnCorner.Parent = verifyBtn

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -24, 0, 20)
    status.Position = UDim2.new(0, 12, 0, 144)
    status.BackgroundTransparency = 1
    status.Text = ""
    status.TextColor3 = Color3.fromRGB(255, 255, 255)
    status.Font = Enum.Font.Gotham
    status.TextSize = 12
    status.Parent = frame

    local note = Instance.new("TextLabel")
    note.Size = UDim2.new(1, -24, 0, 30)
    note.Position = UDim2.new(0, 12, 0, 170)
    note.BackgroundTransparency = 1
    note.Text = "Key required. Admin key grants full access."
    note.TextColor3 = Color3.fromRGB(100, 100, 100)
    note.Font = Enum.Font.Gotham
    note.TextSize = 11
    note.Parent = frame

    verifyBtn.MouseButton1Click:Connect(function()
        local key = input.Text
        if VALID_KEYS[key] then
            KeyVerified = true
            IsAdmin = VALID_KEYS[key].admin
            CurrentUser = VALID_KEYS[key].name
            status.Text = "OK - " .. CurrentUser .. (IsAdmin and " (ADMIN)" or "")
            status.TextColor3 = Color3.fromRGB(0, 255, 100)
            verifyBtn.BackgroundColor3 = Color3.fromRGB(0, 60, 0)
            verifyBtn.TextColor3 = Color3.fromRGB(0, 255, 100)
            task.wait(0.6)
            screen:Destroy()
            makeUI()
        else
            status.Text = "INVALID KEY"
            status.TextColor3 = Color3.fromRGB(255, 60, 60)
        end
    end)

    -- Animation
    frame.Size = UDim2.new(0, 0, 0, 0)
    TweenService:Create(frame, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 380, 0, 220),
    }):Play()
end

-- ESP
local function createESP(plr)
    if plr == LocalPlayer or ESP_Cache[plr] then return end
    local box = Instance.new("BoxHandleAdornment")
    box.Name = "F_ESP_Box"
    box.Size = Vector3.new(4, 5, 4)
    box.AlwaysOnTop = true
    box.ZIndex = 5
    box.Transparency = 0.35
    box.Color3 = Config.ESP_Color
    box.Adornee = nil
    box.Parent = Workspace

    local outline = Instance.new("BoxHandleAdornment")
    outline.Name = "F_ESP_Outline"
    outline.Size = Vector3.new(4.3, 5.3, 4.3)
    outline.AlwaysOnTop = true
    outline.ZIndex = 4
    outline.Transparency = 0.8
    outline.Color3 = Color3.fromRGB(0, 0, 0)
    outline.Adornee = nil
    outline.Parent = Workspace

    local healthBar = Instance.new("BillboardGui")
    healthBar.Name = "F_ESP_Health"
    healthBar.Size = UDim2.new(0, 70, 0, 8)
    healthBar.StudsOffset = Vector3.new(0, 2.7, 0)
    healthBar.AlwaysOnTop = true
    healthBar.Parent = Workspace

    local healthBg = Instance.new("Frame")
    healthBg.Size = UDim2.new(1, 0, 1, 0)
    healthBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    healthBg.BorderSizePixel = 0
    healthBg.Parent = healthBar

    local healthFill = Instance.new("Frame")
    healthFill.Size = UDim2.new(1, 0, 1, 0)
    healthFill.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    healthFill.BorderSizePixel = 0
    healthFill.Parent = healthBg

    local name = Instance.new("BillboardGui")
    name.Name = "F_ESP_Name"
    name.Size = UDim2.new(0, 140, 0, 34)
    name.StudsOffset = Vector3.new(0, 3.6, 0)
    name.AlwaysOnTop = true
    name.Parent = Workspace

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 18)
    label.BackgroundTransparency = 1
    label.TextColor3 = Config.ESP_Color
    label.TextStrokeTransparency = 0
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.Text = plr.Name
    label.Parent = name

    local distLabel = Instance.new("TextLabel")
    distLabel.Size = UDim2.new(1, 0, 0, 14)
    distLabel.Position = UDim2.new(0, 0, 0, 18)
    distLabel.BackgroundTransparency = 1
    distLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    distLabel.TextStrokeTransparency = 0
    distLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    distLabel.Font = Enum.Font.Gotham
    distLabel.TextSize = 12
    distLabel.Text = ""
    distLabel.Parent = name

    ESP_Cache[plr] = {
        box = box, outline = outline,
        healthBar = healthBar, healthBg = healthBg, healthFill = healthFill,
        name = name, label = label, distLabel = distLabel,
    }
end

local function updateESP()
    local rainbowColor = Color3.fromHSV((tick() % 5) / 5, 1, 1)
    for plr, data in pairs(ESP_Cache) do
        local visible = Config.ESP and plr.Parent and isAlive(plr)
        if not visible then
            data.box.Adornee = nil
            data.outline.Adornee = nil
            data.healthBar.Adornee = nil
            data.name.Adornee = nil
        else
            local root = getRoot(plr)
            local head = getHead(plr)
            local hum = getHum(plr)
            local myRoot = getRoot(LocalPlayer)
            data.box.Adornee = Config.ESP_Box and root or nil
            data.outline.Adornee = Config.ESP_Box and root or nil
            data.healthBar.Adornee = Config.ESP_Health and head or nil
            data.name.Adornee = head
            local col = Config.ESP_Rainbow and rainbowColor or Config.ESP_Color
            data.box.Color3 = col
            data.label.TextColor3 = col
            data.label.Visible = Config.ESP_Name
            data.distLabel.Visible = Config.ESP_Distance
            if hum and Config.ESP_Health then
                local pct = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                data.healthFill.Size = UDim2.new(pct, 0, 1, 0)
                data.healthFill.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
            end
            if root and myRoot and Config.ESP_Distance then
                local dist = (root.Position - myRoot.Position).Magnitude
                data.distLabel.Text = string.format("[%d studs]", math.floor(dist))
            end
        end
    end
end

-- Aimbot helpers
local function hasLineOfSight(plr)
    if not Config.Aimbot_WallCheck then return true end
    local head = getHead(plr)
    local myHead = getHead(LocalPlayer)
    if not head or not myHead then return false end
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {LocalPlayer.Character, head.Parent}
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ray = Workspace:Raycast(myHead.Position, (head.Position - myHead.Position), params)
    return ray == nil
end

local function getTarget(useFOV, rageMode)
    local closest, dist = nil, useFOV and Config.Aimbot_FOV or math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and isAlive(plr) then
            local targetPart = (Config.Aimbot_HeadOnly or rageMode) and getHead(plr) or getRoot(plr)
            if targetPart and hasLineOfSight(plr) then
                local screen, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                if onScreen then
                    local d = (Vector2.new(screen.X, screen.Y) - Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)).Magnitude
                    if d < dist then
                        dist = d
                        closest = targetPart
                    end
                end
            end
        end
    end
    return closest
end

local function aimStep()
    local target
    if RageActive then
        target = getTarget(false, true)
        if target then
            local camPos = Camera.CFrame.Position
            local dir = (target.Position - camPos).Unit
            local newCF = CFrame.new(camPos, camPos + dir)
            Camera.CFrame = Camera.CFrame:Lerp(newCF, Config.Rage_Smoothness)
        end
        return
    end
    if Config.Aimbot and UserInputService:IsKeyDown(Config.Aimbot_Key) then
        target = getTarget(true, false)
        if target then
            local camPos = Camera.CFrame.Position
            local dir = (target.Position - camPos).Unit
            local newCF = CFrame.new(camPos, camPos + dir)
            Camera.CFrame = Camera.CFrame:Lerp(newCF, Config.Aimbot_Smoothness)
        end
    end
end

local function autoFire()
    if not Config.AutoFire then return end
    local active = RageActive or (Config.Aimbot and UserInputService:IsKeyDown(Config.Aimbot_Key))
    if not active then return end
    local target = RageActive and getTarget(false, true) or getTarget(true, false)
    if target then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(0, 0))
        end)
    end
end

local function autoReload()
    if not Config.AutoReload then return end
    local char = LocalPlayer.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return end
    local reloadEvent = tool:FindFirstChild("Reload") or tool:FindFirstChild("ReloadEvent")
    if reloadEvent and reloadEvent:IsA("RemoteEvent") then
        reloadEvent:FireServer()
    end
end

-- RAGE KEY
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or not KeyVerified then return end
    if input.KeyCode == Config.Rage_Key then
        RageActive = not RageActive
    end
end)

-- MAIN UI (Informant style)
local function makeUI()
    local screen = Instance.new("ScreenGui")
    screen.Name = "[F] Informant Hub"
    screen.ResetOnSpawn = false
    screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    if gethui then screen.Parent = gethui()
    elseif CoreGui then screen.Parent = CoreGui
    else screen.Parent = LocalPlayer:WaitForChild("PlayerGui") end

    local main = Instance.new("Frame")
    main.Name = "Main"
    main.Size = UDim2.new(0, 520, 0, 560)
    main.Position = UDim2.new(0.5, -260, 0.5, -280)
    main.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
    main.BorderSizePixel = 1
    main.BorderColor3 = Color3.fromRGB(255, 40, 40)
    main.Parent = screen

    local top = Instance.new("Frame")
    top.Size = UDim2.new(1, 0, 0, 26)
    top.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
    top.BorderSizePixel = 0
    top.Parent = main

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -50, 1, 0)
    title.Position = UDim2.new(0, 10, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "Informant.wtf"
    title.TextColor3 = Color3.fromRGB(255, 60, 60)
    title.Font = Enum.Font.Gotham
    title.TextSize = 12
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = top

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 22, 0, 22)
    closeBtn.Position = UDim2.new(1, -26, 0, 2)
    closeBtn.BackgroundColor3 = Color3.fromRGB(40, 0, 0)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(255, 60, 60)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 12
    closeBtn.AutoButtonColor = false
    closeBtn.Parent = top

    -- TABS
    local tabBar = Instance.new("Frame")
    tabBar.Size = UDim2.new(1, 0, 0, 30)
    tabBar.Position = UDim2.new(0, 0, 0, 26)
    tabBar.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
    tabBar.BorderSizePixel = 0
    tabBar.Parent = main

    local tabMain = Instance.new("TextButton")
    tabMain.Size = UDim2.new(0, 60, 0, 24)
    tabMain.Position = UDim2.new(0, 8, 0, 3)
    tabMain.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    tabMain.Text = "Tab1"
    tabMain.TextColor3 = Color3.fromRGB(255, 255, 255)
    tabMain.Font = Enum.Font.Gotham
    tabMain.TextSize = 12
    tabMain.Parent = tabBar

    local tabSettings = Instance.new("TextButton")
    tabSettings.Size = UDim2.new(0, 70, 0, 24)
    tabSettings.Position = UDim2.new(0, 72, 0, 3)
    tabSettings.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    tabSettings.Text = "Settings"
    tabSettings.TextColor3 = Color3.fromRGB(255, 255, 255)
    tabSettings.Font = Enum.Font.Gotham
    tabSettings.TextSize = 12
    tabSettings.Parent = tabBar

    -- CONTENT
    local content = Instance.new("ScrollingFrame")
    content.Size = UDim2.new(1, -20, 1, -100)
    content.Position = UDim2.new(0, 10, 0, 60)
    content.BackgroundTransparency = 1
    content.BorderSizePixel = 0
    content.ScrollBarThickness = 3
    content.ScrollBarImageColor3 = Color3.fromRGB(255, 40, 40)
    content.CanvasSize = UDim2.new(0, 0, 0, 0)
    content.AutomaticCanvasSize = Enum.AutomaticSize.Y
    content.Parent = main

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 4)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = content

    local function makeSection(name)
        local s = Instance.new("Frame")
        s.Size = UDim2.new(1, 0, 0, 20)
        s.BackgroundTransparency = 1
        s.Parent = content
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 1, 0)
        l.BackgroundTransparency = 1
        l.Text = "— " .. name
        l.TextColor3 = Color3.fromRGB(255, 60, 60)
        l.Font = Enum.Font.GothamBold
        l.TextSize = 12
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = s
    end

    local function makeToggle(text, getter, setter)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 24)
        row.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
        row.BorderSizePixel = 0
        row.Parent = content

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -60, 1, 0)
        lbl.Position = UDim2.new(0, 8, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = text
        lbl.TextColor3 = Color3.fromRGB(230, 230, 230)
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 44, 0, 18)
        btn.Position = UDim2.new(1, -52, 0.5, -9)
        btn.BackgroundColor3 = getter() and Color3.fromRGB(60, 0, 0) or Color3.fromRGB(25, 25, 25)
        btn.Text = getter() and "ON" or "OFF"
        btn.TextColor3 = getter() and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(150, 150, 150)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 10
        btn.AutoButtonColor = false
        btn.Parent = row

        btn.MouseButton1Click:Connect(function()
            local v = not getter()
            setter(v)
            btn.Text = v and "ON" or "OFF"
            btn.BackgroundColor3 = v and Color3.fromRGB(60, 0, 0) or Color3.fromRGB(25, 25, 25)
            btn.TextColor3 = v and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(150, 150, 150)
            TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = btn.BackgroundColor3}):Play()
        end)
    end

    makeSection("ESP")
    makeToggle("ESP", function() return Config.ESP end, function(v) Config.ESP = v end)
    makeToggle("ESP Box", function() return Config.ESP_Box end, function(v) Config.ESP_Box = v end)
    makeToggle("ESP Name", function() return Config.ESP_Name end, function(v) Config.ESP_Name = v end)
    makeToggle("ESP Health", function() return Config.ESP_Health end, function(v) Config.ESP_Health = v end)
    makeToggle("ESP Distance", function() return Config.ESP_Distance end, function(v) Config.ESP_Distance = v end)
    makeToggle("ESP Rainbow", function() return Config.ESP_Rainbow end, function(v) Config.ESP_Rainbow = v end)

    makeSection("AIMBOT")
    makeToggle("Aimbot (Hold E)", function() return Config.Aimbot end, function(v) Config.Aimbot = v end)
    makeToggle("Head Only", function() return Config.Aimbot_HeadOnly end, function(v) Config.Aimbot_HeadOnly = v end)
    makeToggle("WallCheck (Off = kroz zid)", function() return Config.Aimbot_WallCheck end, function(v) Config.Aimbot_WallCheck = v end)

    makeSection("RAGE")
    makeToggle("RAGE (Toggle R)", function() return RageActive end, function(v) RageActive = v end)
    makeToggle("Auto Fire", function() return Config.AutoFire end, function(v) Config.AutoFire = v end)
    makeToggle("Auto Reload", function() return Config.AutoReload end, function(v) Config.AutoReload = v end)

    -- Dragging
    local dragging, dragStart, startPos
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
        end
    end)
    top.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    closeBtn.MouseButton1Click:Connect(function() screen:Destroy() end)

    main.Size = UDim2.new(0, 0, 0, 0)
    TweenService:Create(main, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 520, 0, 560),
    }):Play()
end

-- INIT
showKeyUI()

-- Da se ESP ne pravi dok nije unet kljuc
local function onKeyVerified(callback)
    task.spawn(function()
        while not KeyVerified do task.wait(0.1) end
        callback()
    end)
end

onKeyVerified(function()
    for _, plr in ipairs(Players:GetPlayers()) do createESP(plr) end
    Players.PlayerAdded:Connect(createESP)
    Players.PlayerRemoving:Connect(function(plr)
        local d = ESP_Cache[plr]
        if d then
            d.box:Destroy(); d.outline:Destroy(); d.healthBar:Destroy(); d.name:Destroy()
            ESP_Cache[plr] = nil
        end
    end)
    RunService.RenderStepped:Connect(function()
        updateESP()
        aimStep()
    end)
    task.spawn(function()
        while task.wait(Config.AutoFire_Delay) do
            autoFire()
        end
    end)
    task.spawn(function()
        while task.wait(Config.AutoReload_Delay) do
            autoReload()
        end
    end)
    print("[F] Informant Hub loaded. User: " .. CurrentUser .. (IsAdmin and " (ADMIN)" or ""))
end)