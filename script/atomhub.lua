--[[
    atom hub v1.0.0
    Универсальный хаб скриптов для Roblox (Luau)
    Автор: Alpha / atom hub
    Контакт: mriginalbaconroblox@gmail.com

    ПРЕДУПРЕЖДЕНИЕ:
    Скрипт предоставляется «как есть», на ваш страх и риск.
    Мы не помогаем обходить античит-системы и не гарантируем
    работоспособность сторонних скриптов из каталога.
]]

-- ============================
-- СЕРВИСЫ
-- ============================
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")

-- ============================
-- СОСТОЯНИЯ
-- ============================
local States = {
    Speed = false,
    Jump = false,
    Fly = false,
    Noclip = false,
    ESP = false,
    Fullbright = false,
    AntiAFK = false,
    FPSBoost = false,
}

local Config = {
    SpeedValue = 100,
    JumpValue = 200,
    FlySpeed = 50,
}

-- ============================
-- ВСПОМОГАТЕЛЬНОЕ
-- ============================
local function notify(text)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "atom hub",
            Text = text,
            Duration = 2,
        })
    end)
end

local function safeCall(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then
        warn("[atom hub] " .. tostring(err))
    end
    return ok
end

-- ============================
-- GUI
-- ============================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AtomHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local guiParent
if gethui then
    guiParent = gethui()
elseif CoreGui then
    guiParent = CoreGui
else
    guiParent = LocalPlayer:WaitForChild("PlayerGui")
end
ScreenGui.Parent = guiParent

local MainFrame = Instance.new("Frame")
MainFrame.Name = "Main"
MainFrame.Size = UDim2.new(0, 520, 0, 420)
MainFrame.Position = UDim2.new(0.5, -260, 0.5, -210)
MainFrame.BackgroundColor3 = Color3.fromRGB(14, 16, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

-- Заголовок
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 38)
TitleBar.BackgroundColor3 = Color3.fromRGB(20, 23, 29)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame
local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = TitleBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -50, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "ATOM HUB  v1.0.0"
TitleLabel.TextColor3 = Color3.fromRGB(0, 229, 160)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 16
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -36, 0, 4)
CloseBtn.BackgroundColor3 = Color3.fromRGB(40, 30, 30)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.Parent = TitleBar
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui.Enabled = false
end)

-- Контейнер вкладок
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -20, 0, 32)
TabBar.Position = UDim2.new(0, 10, 0, 46)
TabBar.BackgroundTransparency = 1
TabBar.Parent = MainFrame

local TabList = Instance.new("UIListLayout")
TabList.FillDirection = Enum.FillDirection.Horizontal
TabList.Padding = UDim.new(0, 4)
TabList.Parent = TabBar

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -20, 1, -86)
Content.Position = UDim2.new(0, 10, 0, 84)
Content.BackgroundTransparency = 1
Content.Parent = MainFrame

-- ============================
-- ВКЛАДКИ
-- ============================
local Tabs = {}
local CurrentTab = nil

local function createTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 80, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(180, 185, 200)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.Parent = TabBar
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 5)
    c.Parent = btn

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundTransparency = 1
    frame.Visible = false
    frame.Parent = Content

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.Parent = frame

    Tabs[name] = { Button = btn, Frame = frame }

    btn.MouseButton1Click:Connect(function()
        for _, tab in pairs(Tabs) do
            tab.Frame.Visible = false
            tab.Button.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
            tab.Button.TextColor3 = Color3.fromRGB(180, 185, 200)
        end
        frame.Visible = true
        btn.BackgroundColor3 = Color3.fromRGB(0, 229, 160)
        btn.TextColor3 = Color3.fromRGB(5, 19, 14)
        CurrentTab = name
    end)

    return frame
end

-- ============================
-- ФУНКЦИИ
-- ============================

-- Speed
local function applySpeed()
    if not Humanoid or not Humanoid.Parent then return end
    if States.Speed then
        Humanoid.WalkSpeed = Config.SpeedValue
    else
        Humanoid.WalkSpeed = 16
    end
end

-- Jump
local function applyJump()
    if not Humanoid or not Humanoid.Parent then return end
    if States.Jump then
        Humanoid.UseJumpPower = true
        Humanoid.JumpPower = Config.JumpValue
    else
        Humanoid.JumpPower = 50
    end
end

-- Fly
local flyBV, flyBG
local function toggleFly()
    if States.Fly then
        if not RootPart then return end
        flyBV = Instance.new("BodyVelocity")
        flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        flyBV.Velocity = Vector3.zero
        flyBV.Parent = RootPart

        flyBG = Instance.new("BodyGyro")
        flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        flyBG.P = 1e4
        flyBG.Parent = RootPart

        local conn
        conn = RunService.Heartbeat:Connect(function()
            if not States.Fly or not RootPart then
                if conn then conn:Disconnect() end
                return
            end
            local cam = Workspace.CurrentCamera
            local move = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0, 1, 0) end
            if move.Magnitude > 0 then
                move = move.Unit * Config.FlySpeed
            end
            flyBV.Velocity = move
            flyBG.CFrame = cam.CFrame
        end)
    else
        if flyBV then flyBV:Destroy() flyBV = nil end
        if flyBG then flyBG:Destroy() flyBG = nil end
    end
end

-- Noclip
local noclipConn
local function toggleNoclip()
    if States.Noclip then
        noclipConn = RunService.Stepped:Connect(function()
            if not Character then return end
            for _, part in ipairs(Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end)
    else
        if noclipConn then noclipConn:Disconnect() noclipConn = nil end
        if Character then
            for _, part in ipairs(Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end
end

-- ESP
local espHighlights = {}
local function toggleESP()
    if States.ESP then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hl = Instance.new("Highlight")
                hl.Adornee = plr.Character
                hl.FillColor = Color3.fromRGB(0, 229, 160)
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.FillTransparency = 0.5
                hl.Parent = plr.Character
                espHighlights[plr] = hl
            end
        end
    else
        for _, hl in pairs(espHighlights) do
            if hl and hl.Parent then hl:Destroy() end
        end
        espHighlights = {}
    end
end

-- Fullbright
local function toggleFullbright()
    if States.Fullbright then
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        Lighting.Brightness = 2
        Lighting.ClockTime = 12
        Lighting.FogEnd = 100000
    else
        Lighting.Ambient = Color3.fromRGB(70, 70, 70)
        Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
        Lighting.Brightness = 1
        Lighting.FogEnd = 100000
    end
end

-- Anti-AFK
local antiAfkConn
local function toggleAntiAFK()
    if States.AntiAFK then
        antiAfkConn = LocalPlayer.Idled:Connect(function()
            local vu = game:GetService("VirtualUser")
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
    else
        if antiAfkConn then antiAfkConn:Disconnect() antiAfkConn = nil end
    end
end

-- FPS Boost (отключение пост-эффектов)
local function toggleFPSBoost()
    if States.FPSBoost then
        for _, obj in ipairs(Lighting:GetChildren()) do
            if obj:IsA("PostEffect") then
                obj.Enabled = false
            end
        end
    else
        for _, obj in ipairs(Lighting:GetChildren()) do
            if obj:IsA("PostEffect") then
                obj.Enabled = true
            end
        end
    end
end

-- Teleport to mouse
local function teleportToMouse()
    local mouse = LocalPlayer:GetMouse()
    local target = mouse.Hit
    if target and RootPart then
        RootPart.CFrame = CFrame.new(target.Position + Vector3.new(0, 3, 0))
    end
end

-- Rejoin
local function rejoin()
    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end

-- ============================
-- ВКЛАДКА: MAIN
-- ============================
local mainTab = createTab("Main")

local function addButton(parent, text, callback, toggleState)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 34)
    btn.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(220, 225, 235)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 5)
    c.Parent = btn

    local function update()
        if toggleState then
            local on = States[toggleState]
            btn.BackgroundColor3 = on and Color3.fromRGB(0, 229, 160) or Color3.fromRGB(24, 27, 34)
            btn.TextColor3 = on and Color3.fromRGB(5, 19, 14) or Color3.fromRGB(220, 225, 235)
        end
    end

    btn.MouseButton1Click:Connect(function()
        if toggleState then
            States[toggleState] = not States[toggleState]
            update()
            callback(States[toggleState])
        else
            callback()
        end
    end)

    update()
    return btn
end

addButton(mainTab, "Speed  [" .. Config.SpeedValue .. "]", function() applySpeed() end, "Speed")
addButton(mainTab, "Jump  [" .. Config.JumpValue .. "]", function() applyJump() end, "Jump")
addButton(mainTab, "Fly", function() toggleFly() end, "Fly")
addButton(mainTab, "Noclip", function() toggleNoclip() end, "Noclip")
addButton(mainTab, "ESP", function() toggleESP() end, "ESP")
addButton(mainTab, "Fullbright", function() toggleFullbright() end, "Fullbright")
addButton(mainTab, "Anti-AFK", function() toggleAntiAFK() end, "AntiAFK")
addButton(mainTab, "FPS Boost", function() toggleFPSBoost() end, "FPSBoost")

addButton(mainTab, "Teleport to mouse", function() teleportToMouse() end)
addButton(mainTab, "Rejoin", function() rejoin() end)

-- ============================
-- ВКЛАДКА: SCRIPTS (каталог)
-- ============================
local scriptsTab = createTab("Scripts")

local sources = {
    { name = "Roblox Hub 2026", url = "https://github.com/rapidssheriffchant/roblox-hub-script-92448f" },
    { name = "Abysall Hub", url = "https://github.com/atestuno/AbysallUpdated" },
    { name = "Instanitly Hub", url = "https://github.com/instanitly/Roblox" },
    { name = "AveonEvan", url = "https://github.com/Xenomorph9/AveonEvan" },
    { name = "Aether Hub", url = "https://github.com/nguyenthetri2k1/aether-hub" },
    { name = "Hub-All", url = "https://github.com/MUC260/hub-all" },
    { name = "Lunarium", url = "https://github.com/mixutin/lunarium-roblox-luas" },
    { name = "Vesper Hub", url = "https://github.com/Siidodirnfb/Vesper-Hub" },
    { name = "BobloScript Hub", url = "https://github.com/bobloscript/bobloscript-Hub" },
    { name = "Lithium Hub", url = "https://github.com/Rip-error/Lithium-RblxHub" },
}

local infoLabel = Instance.new("TextLabel")
infoLabel.Size = UDim2.new(1, 0, 0, 20)
infoLabel.BackgroundTransparency = 1
infoLabel.Text = "Открытые хабы GitHub (нажми, чтобы скопировать ссылку):"
infoLabel.TextColor3 = Color3.fromRGB(160, 165, 180)
infoLabel.Font = Enum.Font.Gotham
infoLabel.TextSize = 12
infoLabel.TextXAlignment = Enum.TextXAlignment.Left
infoLabel.Parent = scriptsTab

for _, src in ipairs(sources) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 28)
    btn.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
    btn.Text = "  " .. src.name .. "  —  " .. src.url
    btn.TextColor3 = Color3.fromRGB(200, 205, 220)
    btn.Font = Enum.Font.Code
    btn.TextSize = 11
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = scriptsTab
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 4)
    c.Parent = btn
    btn.MouseButton1Click:Connect(function()
        if setclipboard then
            setclipboard(src.url)
            notify("Ссылка скопирована: " .. src.name)
        else
            notify(src.url)
        end
    end)
end

-- Поле для raw URL
local urlBox = Instance.new("TextBox")
urlBox.Size = UDim2.new(1, 0, 0, 32)
urlBox.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
urlBox.Text = ""
urlBox.PlaceholderText = "Вставь raw-ссылку на скрипт (https://raw.githubusercontent.com/...)"
urlBox.TextColor3 = Color3.fromRGB(220, 225, 235)
urlBox.PlaceholderColor3 = Color3.fromRGB(90, 95, 110)
urlBox.Font = Enum.Font.Code
urlBox.TextSize = 11
urlBox.Parent = scriptsTab
local urlCorner = Instance.new("UICorner")
urlCorner.CornerRadius = UDim.new(0, 5)
urlCorner.Parent = urlBox

local execBtn = Instance.new("TextButton")
execBtn.Size = UDim2.new(1, 0, 0, 32)
execBtn.BackgroundColor3 = Color3.fromRGB(0, 229, 160)
execBtn.Text = "EXECUTE RAW SCRIPT"
execBtn.TextColor3 = Color3.fromRGB(5, 19, 14)
execBtn.Font = Enum.Font.GothamBold
execBtn.TextSize = 13
execBtn.Parent = scriptsTab
local execCorner = Instance.new("UICorner")
execCorner.CornerRadius = UDim.new(0, 5)
execCorner.Parent = execBtn

execBtn.MouseButton1Click:Connect(function()
    local url = urlBox.Text
    if url == "" then
        notify("Вставь raw-ссылку")
        return
    end
    local ok, err = pcall(function()
        loadstring(game:HttpGet(url))()
    end)
    if ok then
        notify("Скрипт запущен")
    else
        notify("Ошибка: " .. tostring(err))
    end
end)

-- ============================
-- ВКЛАДКА: INFO
-- ============================
local infoTab = createTab("Info")

local infoText = Instance.new("TextLabel")
infoText.Size = UDim2.new(1, 0, 1, 0)
infoText.BackgroundTransparency = 1
infoText.Text = [[
atom hub v1.0.0

Универсальный хаб скриптов для Roblox.
Функции: Speed, Jump, Fly, Noclip, ESP,
Fullbright, Anti-AFK, FPS Boost,
Teleport, Rejoin.

Каталог источников — открытые
репозитории GitHub.

ПРЕДУПРЕЖДЕНИЕ:
Скрипт предоставляется «как есть».
Использование — на ваш страх и риск.
Мы не помогаем обходить античит
и не гарантируем работу сторонних
скриптов из каталога.
]]
infoText.TextColor3 = Color3.fromRGB(180, 185, 200)
infoText.Font = Enum.Font.Code
infoText.TextSize = 12
infoText.TextWrapped = true
infoText.TextXAlignment = Enum.TextXAlignment.Left
infoText.TextYAlignment = Enum.TextYAlignment.Top
infoText.Parent = infoTab

-- ============================
-- СТАРТ
-- ============================
Tabs["Main"].Button:FireEvent -- не используется, просто выбираем первую вкладку вручную
Tabs["Main"].Frame.Visible = true
Tabs["Main"].Button.BackgroundColor3 = Color3.fromRGB(0, 229, 160)
Tabs["Main"].Button.TextColor3 = Color3.fromRGB(5, 19, 14)

notify("atom hub загружен")
