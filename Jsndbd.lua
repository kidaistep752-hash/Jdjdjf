-- ====================================================================
--  PART 1: MASTER SERVICES, CLEANER & CORE STATE CONFIG
-- ====================================================================
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer

if CoreGui:FindFirstChild("PurpleNeonSense") then
    CoreGui.PurpleNeonSense:Destroy()
end

local FILE_NAME = "NeonSense_Ultimate_v5.json"

local Config = {
    Fly = false, FlySpeed = 50,
    Speedhack = false, SpeedValue = 16,
    Noclip = false,
    ESP = false, ESPColorHex = "0000FF", -- Изначально синий
    SelectedPlayer = "",
    Target = false
}

local function saveSettings()
    if writefile then
        local success, encoded = pcall(function() return HttpService:JSONEncode(Config) end)
        if success then writefile(FILE_NAME, encoded) end
    end
end

local function loadSettings()
    if readfile and isfile and isfile(FILE_NAME) then
        local success, decoded = pcall(function() return HttpService:JSONDecode(readfile(FILE_NAME)) end)
        if success then 
            for k, v in pairs(decoded) do 
                if k ~= "Target" and k ~= "Fly" and k ~= "Speedhack" then 
                    Config[k] = v 
                end
            end
        end
    end
end
loadSettings()

local SavedPositionBeforeTP = nil

local function makeDraggable(gui)
    local dragging, dragInput, dragStart, startPos
    gui.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = gui.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    gui.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            gui.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end
-- ====================================================================
--  PART 2: BLACK & PURPLE NEON INTERFACE STRUCTURE
-- ====================================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PurpleNeonSense"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

local OpenButton = Instance.new("TextButton")
OpenButton.Size = UDim2.new(0, 50, 0, 50)
OpenButton.Position = UDim2.new(0, 10, 0, 140)
OpenButton.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
OpenButton.Text = "⚙️"
OpenButton.TextSize = 24
OpenButton.TextColor3 = Color3.fromRGB(186, 85, 211)
OpenButton.Parent = ScreenGui
makeDraggable(OpenButton)

local BCorn = Instance.new("UICorner")
BCorn.CornerRadius = UDim.new(1, 0)
BCorn.Parent = OpenButton

local BStroke = Instance.new("UIStroke")
BStroke.Color = Color3.fromRGB(186, 85, 211)
BStroke.Thickness = 2
BStroke.Parent = OpenButton

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 460, 0, 320)
MainFrame.Position = UDim2.new(0.5, -230, 0.5, -160)
MainFrame.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
MainFrame.BorderSizePixel = 1
MainFrame.BorderColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.Visible = false
MainFrame.Parent = ScreenGui
makeDraggable(MainFrame)

local NeonLine = Instance.new("Frame")
NeonLine.Size = UDim2.new(1, 0, 0, 2)
NeonLine.Position = UDim2.new(0, 0, 0, 0)
NeonLine.BackgroundColor3 = Color3.fromRGB(186, 85, 211)
NeonLine.BorderSizePixel = 0
NeonLine.Parent = MainFrame

local TopNavBar = Instance.new("Frame")
TopNavBar.Size = UDim2.new(1, 0, 0, 45)
TopNavBar.Position = UDim2.new(0, 0, 0, 3)
TopNavBar.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
TopNavBar.BorderSizePixel = 0
TopNavBar.Parent = MainFrame

local TopLayout = Instance.new("UIListLayout")
TopLayout.FillDirection = Enum.FillDirection.Horizontal
TopLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
TopLayout.VerticalAlignment = Enum.VerticalAlignment.Center
TopLayout.Padding = UDim.new(0, 40)
TopLayout.Parent = TopNavBar

local PageContainer = Instance.new("Frame")
PageContainer.Size = UDim2.new(1, -16, 1, -60)
PageContainer.Position = UDim2.new(0, 8, 0, 52)
PageContainer.BackgroundTransparency = 1
PageContainer.Parent = MainFrame

OpenButton.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)
-- ====================================================================
--  PART 3: BUILDERS FOR TOGGLES & SLIDERS WITH WRAPPED TEXT
-- ====================================================================
local pages = {}
local icons = {Player = "🎯", Visual = "🔮", Game = "🎮", Other = "📂", Settings = "⚙️"}

local function createTab(name)
    local IconBtn = Instance.new("TextButton")
    IconBtn.Size = UDim2.new(0, 40, 0, 40)
    IconBtn.BackgroundTransparency = 1
    IconBtn.Text = icons[name] or "📁"
    IconBtn.TextSize = 22
    IconBtn.TextColor3 = Color3.fromRGB(100, 100, 100)
    IconBtn.Parent = TopNavBar

    local Page = Instance.new("ScrollingFrame")
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.BackgroundTransparency = 1
    Page.Visible = false
    Page.CanvasSize = UDim2.new(0, 0, 0, 0)
    Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Page.ScrollBarThickness = 2
    Page.Parent = PageContainer

    local PageLayout = Instance.new("UIListLayout")
    PageLayout.Padding = UDim.new(0, 8)
    PageLayout.Parent = Page

    IconBtn.MouseButton1Click:Connect(function()
        for _, p in pairs(pages) do
            p.Page.Visible = false
            p.Btn.TextColor3 = Color3.fromRGB(100, 100, 100)
        end
        Page.Visible = true
        IconBtn.TextColor3 = Color3.fromRGB(186, 85, 211)
    end)

    pages[name] = {Page = Page, Btn = IconBtn}
    return Page
end

local function createFeatureWithLeftSlider(parent, configKey, speedKey, text, min, max)
    local MainContainer = Instance.new("Frame")
    MainContainer.Size = UDim2.new(1, -6, 0, 35)
    MainContainer.BackgroundTransparency = 1
    MainContainer.Parent = parent

    local ArrowBtn = Instance.new("TextButton")
    ArrowBtn.Size = UDim2.new(0, 25, 0, 30)
    ArrowBtn.Position = UDim2.new(0, 0, 0, 2)
    ArrowBtn.BackgroundTransparency = 1
    ArrowBtn.Text = "▶"
    ArrowBtn.TextColor3 = Color3.fromRGB(186, 85, 211)
    ArrowBtn.TextSize = 14
    ArrowBtn.Parent = MainContainer

    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Size = UDim2.new(1, -30, 0, 30)
    ToggleBtn.Position = UDim2.new(0, 30, 0, 2)
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
    ToggleBtn.BorderSizePixel = 1
    ToggleBtn.BorderColor3 = Color3.fromRGB(30, 30, 30)
    ToggleBtn.Text = text .. " (" .. tostring(Config[speedKey]) .. ") [OFF]"
    ToggleBtn.TextColor3 = Color3.fromRGB(160, 160, 160)
    ToggleBtn.TextSize = 13
    ToggleBtn.TextWrapped = true
    ToggleBtn.Parent = MainContainer

    local SliderFrame = Instance.new("Frame")
    SliderFrame.Size = UDim2.new(1, -6, 0, 30)
    SliderFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
    SliderFrame.BorderSizePixel = 1
    SliderFrame.BorderColor3 = Color3.fromRGB(30, 30, 30)
    SliderFrame.Visible = false
    SliderFrame.Parent = parent

    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(1, -20, 0, 4)
    Bar.Position = UDim2.new(0, 10, 0, 13)
    Bar.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Bar.Parent = SliderFrame

    local SliderPoint = Instance.new("Frame")
    SliderPoint.Size = UDim2.new(0, 8, 0, 12)
    SliderPoint.Position = UDim2.new((Config[speedKey] - min) / (max - min), -4, 0.5, -6)
    SliderPoint.BackgroundColor3 = Color3.fromRGB(186, 85, 211)
    SliderPoint.Parent = Bar

    ArrowBtn.MouseButton1Click:Connect(function()
        SliderFrame.Visible = not SliderFrame.Visible
        ArrowBtn.Text = SliderFrame.Visible and "▼" or "▶"
    end)

    ToggleBtn.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        saveSettings()
        ToggleBtn.Text = text .. " (" .. tostring(Config[speedKey]) .. ") " .. (Config[configKey] and "[ON]" or "[OFF]")
        ToggleBtn.TextColor3 = Config[configKey] and Color3.fromRGB(186, 85, 211) or Color3.fromRGB(160, 160, 160)
    end)

    local function updateSlider(input)
        local relX = math.clamp((input.Position.X - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)
        SliderPoint.Position = UDim2.new(relX, -4, 0.5, -6)
        local val = math.floor(min + (max - min) * relX)
        Config[speedKey] = val
        ToggleBtn.Text = text .. " (" .. tostring(val) .. ") " .. (Config[configKey] and "[ON]" or "[OFF]")
        saveSettings()
    end

    Bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            updateSlider(input)
            local moveCon; moveCon = UserInputService.InputChanged:Connect(function(moveInput)
                if moveInput.UserInputType == Enum.UserInputType.MouseMovement or moveInput.UserInputType == Enum.UserInputType.Touch then
                    updateSlider(moveInput)
                end
            end)
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then moveCon:Disconnect() end
            end)
        end
    end)
end

local function createSimpleToggle(parent, configKey, text)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -6, 0, 32)
    Btn.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
    Btn.BorderSizePixel = 1
    Btn.BorderColor3 = Color3.fromRGB(30, 30, 30)
    Btn.Text = text .. " [OFF]"
    Btn.TextColor3 = Color3.fromRGB(160, 160, 160)
    Btn.TextSize = 13
    Btn.TextWrapped = true
    Btn.Parent = parent

    Btn.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        saveSettings()
        Btn.Text = text .. (Config[configKey] and " [ON]" or " [OFF]")
        Btn.TextColor3 = Config[configKey] and Color3.fromRGB(186, 85, 211) or Color3.fromRGB(160, 160, 160)
    end)
end
-- ====================================================================
--  PART 4: ENGLISH LOCALIZATION, COLOR INJECTORS & TARGET BUTTONS
-- ====================================================================
local pPlayer = createTab("Player")
local pVisual = createTab("Visual")
local pGame = createTab("Game")
local pOther = createTab("Other")
local pSettings = createTab("Settings")

pages["Player"].Page.Visible = true
pages["Player"].Btn.TextColor3 = Color3.fromRGB(186, 85, 211)

-- PLAYER TAB
createFeatureWithLeftSlider(pPlayer, "Speedhack", "SpeedValue", "Speedhack Speed", 16, 300)
createFeatureWithLeftSlider(pPlayer, "Fly", "FlySpeed", "Fly Master Switch", 10, 400)
createSimpleToggle(pPlayer, "Noclip", "Noclip through Walls")

-- КНОПКА: ТП к ближайшему
local TPClosestBtn = Instance.new("TextButton")
TPClosestBtn.Size = UDim2.new(1, -6, 0, 32)
TPClosestBtn.BackgroundColor3 = Color3.fromRGB(20, 14, 25)
TPClosestBtn.BorderSizePixel = 1
TPClosestBtn.BorderColor3 = Color3.fromRGB(186, 85, 211)
TPClosestBtn.Text = "Teleport to Closest Player"
TPClosestBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
TPClosestBtn.TextSize = 13
TPClosestBtn.Font = Enum.Font.SourceSansBold
TPClosestBtn.Parent = pPlayer

TPClosestBtn.MouseButton1Click:Connect(function()
    local myChar = LocalPlayer.Character
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myHRP then return end
    
    local closestPlayer = nil
    local minDistance = math.huge
    
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local dist = (myHRP.Position - p.Character.HumanoidRootPart.Position).Magnitude
            if dist < minDistance then
                minDistance = dist
                closestPlayer = p
            end
        end
    end
    
    if closestPlayer then
        myHRP.CFrame = closestPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 2)
    end
end)

-- VISUAL TAB (Кнопки мгновенного переключения цвета)
createSimpleToggle(pVisual, "ESP", "Enable Master ESP")

local ColorContainer = Instance.new("Frame")
ColorContainer.Size = UDim2.new(1, -6, 0, 32)
ColorContainer.BackgroundTransparency = 1
ColorContainer.Parent = pVisual

local ColorLayout = Instance.new("UIListLayout")
ColorLayout.FillDirection = Enum.FillDirection.Horizontal
ColorLayout.Padding = UDim.new(0, 5)
ColorLayout.Parent = ColorContainer

local function createColorBtn(colorHex, rgb, label)
    local CBtn = Instance.new("TextButton")
    CBtn.Size = UDim2.new(0.31, 0, 1, 0)
    CBtn.BackgroundColor3 = rgb
    CBtn.Text = label
    CBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
    CBtn.Font = Enum.Font.SourceSansBold
    CBtn.TextSize = 12
    CBtn.Parent = ColorContainer
    
    CBtn.MouseButton1Click:Connect(function()
        Config.ESPColorHex = colorHex
        saveSettings()
    end)
end
createColorBtn("0000FF", Color3.fromRGB(0, 100, 255), "BLUE")
createColorBtn("FFFFFF", Color3.fromRGB(255, 255, 255), "WHITE")
createColorBtn("FF0000", Color3.fromRGB(255, 0, 0), "RED")

-- GAME TAB (Target прижимание)
local GameContainer = Instance.new("Frame")
GameContainer.Size = UDim2.new(1, -6, 0, 35)
GameContainer.BackgroundTransparency = 1
GameContainer.Parent = pGame

local TargetToggle = Instance.new("TextButton")
TargetToggle.Size = UDim2.new(1, -35, 1, 0)
TargetToggle.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
TargetToggle.BorderSizePixel = 1
TargetToggle.BorderColor3 = Color3.fromRGB(30, 30, 30)
TargetToggle.Text = "Target [OFF]"
TargetToggle.TextColor3 = Color3.fromRGB(160, 160, 160)
TargetToggle.TextSize = 13
TargetToggle.TextWrapped = true
TargetToggle.Parent = GameContainer

local ArrowBtn = Instance.new("TextButton")
ArrowBtn.Size = UDim2.new(0, 30, 1, 0)
ArrowBtn.Position = UDim2.new(1, -30, 0, 0)
ArrowBtn.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
ArrowBtn.Text = "▶"
ArrowBtn.TextColor3 = Color3.fromRGB(186, 85, 211)
ArrowBtn.Parent = GameContainer

local Dropdown = Instance.new("ScrollingFrame")
Dropdown.Size = UDim2.new(1, 0, 0, 110)
Dropdown.Position = UDim2.new(0, 0, 1, 5)
Dropdown.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
Dropdown.Visible = false
Dropdown.ZIndex = 5
Dropdown.CanvasSize = UDim2.new(0, 0, 0, 0)
Dropdown.AutomaticCanvasSize = Enum.AutomaticSize.Y
Dropdown.Parent = GameContainer

local DropLayout = Instance.new("UIListLayout")
DropLayout.Parent = Dropdown

local function refreshDropdown()
    for _, child in pairs(Dropdown:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local PBtn = Instance.new("TextButton")
            PBtn.Size = UDim2.new(1, 0, 0, 25)
            PBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
            PBtn.Text = p.Name
            PBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
            PBtn.TextSize = 12
            PBtn.ZIndex = 6
            PBtn.Parent = Dropdown
            PBtn.MouseButton1Click:Connect(function()
                Config.SelectedPlayer = p.Name
                TargetToggle.Text = "Target: " .. p.Name
                Dropdown.Visible = false
                ArrowBtn.Text = "▶"
                saveSettings()
            end)
        end
    end
end

ArrowBtn.MouseButton1Click:Connect(function()
    Dropdown.Visible = not Dropdown.Visible
    ArrowBtn.Text = Dropdown.Visible and "▼" or "▶"
    if Dropdown.Visible then refreshDropdown() end
end)

TargetToggle.MouseButton1Click:Connect(function()
    if Config.SelectedPlayer == "" then return end
    Config.Target = not Config.Target
    
    local myChar = LocalPlayer.Character
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
    
    if Config.Target then
        TargetToggle.Text = "Stuck to: " .. Config.SelectedPlayer
        TargetToggle.TextColor3 = Color3.fromRGB(186, 85, 211)
        if myHRP then SavedPositionBeforeTP = myHRP.CFrame end
    else
        TargetToggle.Text = "Target [OFF]"
        TargetToggle.TextColor3 = Color3.fromRGB(160, 160, 160)
        if SavedPositionBeforeTP and myHRP then
            myHRP.CFrame = SavedPositionBeforeTP
            SavedPositionBeforeTP = nil
        end
    end
end)

local RejoinBtn = Instance.new("TextButton")
RejoinBtn.Size = UDim2.new(1, -6, 0, 35)
RejoinBtn.BackgroundColor3 = Color3.fromRGB(20, 10, 20)
RejoinBtn.BorderSizePixel = 1
RejoinBtn.BorderColor3 = Color3.fromRGB(186, 85, 211)
RejoinBtn.Text = "Server Rejoin"
RejoinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
RejoinBtn.Font = Enum.Font.SourceSansBold
RejoinBtn.Parent = pOther

RejoinBtn.MouseButton1Click:Connect(function()
    saveSettings()
    if #Players:GetPlayers() <= 1 then
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    else
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end
end)
-- ====================================================================
--  PART 5: ANTI-PATCH VELOCITY FLY & HARDCORE BOX ADORNMENT ESP
-- ====================================================================
local flyVelocityForce = nil
local flyBodyForce = nil

RunService.RenderStepped:Connect(function()
    local Char = LocalPlayer.Character
    if not Char then return end
    local Hum = Char:FindFirstChildOfClass("Humanoid")
    local HRP = Char:FindFirstChild("HumanoidRootPart")
    if not Hum or not HRP then return end

    -- Speedhack
    if Config.Speedhack and not Config.Fly then Hum.WalkSpeed = Config.SpeedValue else Hum.WalkSpeed = 16 end

    -- Noclip
    if Config.Noclip or Config.Fly or Config.Target then
        for _, part in pairs(Char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end

    -- TARGET ENGINE (Жесткое удержание у спины)
    if Config.Target and Config.SelectedPlayer ~= "" then
        local victim = Players:FindFirstChild(Config.SelectedPlayer)
        if victim and victim.Character and victim.Character:FindFirstChild("HumanoidRootPart") then
            HRP.CFrame = victim.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0.5, 2.2)
            HRP.Velocity = Vector3.new(0, 0, 0)
        else
            Config.Target = false
            if SavedPositionBeforeTP then HRP.CFrame = SavedPositionBeforeTP SavedPositionBeforeTP = nil end
        end
    end

    -- НЕУЯЗВИМЫЙ ПОЛЁТ ЧЕРЕЗ СИЛУ ВЕКТОРОВ И ПРОТИВОВЕС ВЕСУ ТЕЛА (ВЫКЛЮЧАЕТ АНИМАЦИИ)
    local AnimScript = Char:FindFirstChild("Animate")
    if Config.Fly and not Config.Target then
        if AnimScript then AnimScript.Value = false end
        Hum:ChangeState(Enum.HumanoidStateType.Physics)
        
        -- 1. Создаем компенсатор гравитации (BodyForce), чтобы персонаж «застыл» и не падал
        if not flyBodyForce or flyBodyForce.Parent ~= HRP then
            if flyBodyForce then flyBodyForce:Destroy() end
            flyBodyForce = Instance.new("BodyForce")
            flyBodyForce.Name = "AntiGravity"
            -- Находим общий вес всех деталей персонажа для идеального зависания
            local totalMass = 0
            for _, part in pairs(Char:GetChildren()) do
                if part:IsA("BasePart") then totalMass = totalMass + part:GetMass() end
            end
            flyBodyForce.Force = Vector3.new(0, totalMass * workspace.Gravity, 0)
            flyBodyForce.Parent = HRP
        end

        -- 2. Создаем управляемый вектор движения (BodyVelocity) по взгляду камеры
        if not flyVelocityForce or flyVelocityForce.Parent ~= HRP then
            if flyVelocityForce then flyVelocityForce:Destroy() end
            flyVelocityForce = Instance.new("BodyVelocity")
            flyVelocityForce.Name = "FlyVelocity"
            flyVelocityForce.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            flyVelocityForce.Parent = HRP
        end

        local camCFrame = workspace.CurrentCamera.CFrame
        local moveDir = Hum.MoveDirection
        
        if moveDir.Magnitude > 0 then
            local look = camCFrame.LookVector
            local right = camCFrame.RightVector
            local calculatedDir = (look * (moveDir.Z * -1)) + (right * moveDir.X)
            if calculatedDir.Magnitude > 0 then calculatedDir = calculatedDir.Unit end
            
            flyVelocityForce.Velocity = calculatedDir * Config.FlySpeed
        else
            flyVelocityForce.Velocity = Vector3.new(0, 0, 0)
        end
    else
        if AnimScript and AnimScript.Value == false then AnimScript.Value = true end
        if flyBodyForce then flyBodyForce:Destroy() flyBodyForce = nil end
        if flyVelocityForce then flyVelocityForce:Destroy() flyVelocityForce = nil end
    end

    -- НЕУЯЗВИМЫЙ BOX ESP (РАБОТАЕТ ПРИ ЛЮБОЙ ГРАФИКЕ НА ЛЮБОМ ТЕЛЕФОНЕ)
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local targetHRP = p.Character.HumanoidRootPart
            
            -- Декодируем выбранный HEX-цвет из меню
            local success, r, g, b = pcall(function()
                return tonumber(Config.ESPColorHex:sub(1,2), 16), tonumber(Config.ESPColorHex:sub(3,4), 16), tonumber(Config.ESPColorHex:sub(5,6), 16)
            end)
            local currentRGB = (success and r and g and b) and Color3.fromRGB(r, g, b) or Color3.fromRGB(0, 0, 255)

            -- 1. Отрисовка 3D Квадрата (BoxHandleAdornment) в CoreGui поверх текстур мира
            local box = CoreGui:FindFirstChild("NeonBox_" .. p.Name)
            if Config.ESP then
                if not box then
                    box = Instance.new("BoxHandleAdornment")
                    box.Name = "NeonBox_" .. p.Name
                    box.AlwaysOnTop = true -- Видно сквозь стены
                    box.ZIndex = 5
                    box.Transparency = 0.6
                    box.Size = Vector3.new(4, 5.5, 4) -- Размер коробки вокруг игрока
                    box.Parent = CoreGui
                end
                box.Adornee = targetHRP -- Привязка к телу игрока
                box.Color3 = currentRGB
            else
                if box then box:Destroy() end
            end

            -- 2. Отрисовка Текстового Ника над головой через BillboardGui
            local head = p.Character:FindFirstChild("Head")
            if head then
                local bGui = head:FindFirstChild("NeonSense_NameESP")
                if Config.ESP then
                    if not bGui then
                        bGui = Instance.new("BillboardGui")
                        bGui.Name = "NeonSense_NameESP"
                        bGui.Size = UDim2.new(0, 120, 0, 22)
                        bGui.AlwaysOnTop = true
                        bGui.StudsOffset = Vector3.new(0, 3.5, 0)
                        bGui.Parent = head

                        local label = Instance.new("TextLabel")
                        label.Size = UDim2.new(1, 0, 1, 0)
                        label.BackgroundTransparency = 1
                        label.Font = Enum.Font.SourceSansBold
                        label.TextSize = 14
                        label.Parent = bGui
                    end
                    bGui.TextLabel.Text = p.Name
                    bGui.TextLabel.TextColor3 = currentRGB
                else
                    if bGui then bGui:Destroy() end
                end
            end
        else
            -- Автоматическая очистка коробки, если игрок вышел с сервера
            local oldBox = CoreGui:FindFirstChild("NeonBox_" .. p.Name)
            if oldBox then oldBox:Destroy() end
        end
    end
end)
