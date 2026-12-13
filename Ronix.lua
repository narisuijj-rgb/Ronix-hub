--[[
    RONIX HUB V4 - REDZ PINK EDITION
    Dev GPT x Dev Lucas
    JUMP FIX - VALOR ORIGINAL AUTOMÁTICO
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local PG = LP:WaitForChild("PlayerGui")

local old = PG:FindFirstChild("RONIX_V4")
if old then old:Destroy() end

local C = {
    Pink = Color3.fromRGB(255, 65, 170),
    Dark = Color3.fromRGB(19, 15, 25),
    Panel = Color3.fromRGB(31, 24, 39),
    White = Color3.fromRGB(255, 255, 255),
    Gray = Color3.fromRGB(160, 150, 170),
    Enemy = Color3.fromRGB(255, 65, 65),
    Ally = Color3.fromRGB(65, 180, 255),
    Neutral = Color3.fromRGB(255, 220, 80)
}

local Config = {
    Aimlock = false,
    AimPart = "Head",
    FOV = 150,
    Smoothness = 0.18,
    Prediction = 0,
    TeamCheck = false,
    WallCheck = true,

    ESP = false,
    Names = true,
    Distance = true,
    ShowTeam = true,
    TeamColors = true,

    Speed = 16,
    Jump = 0,
    FlySpeed = 50,
    Fly = false,
    NoClip = false,
    InfiniteJump = false,
    Fullbright = false,

    Invisibility = false,

    HealthRegen = false,
    RegenRate = 5
}

local OriginalLighting = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    GlobalShadows = Lighting.GlobalShadows,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient
}

local Connections = {}
local ESPObjects = {}
local ESPConnections = {}
local CharacterConnections = {}
local FlyConnection
local FlyVelocity
local FlyGyro
local Unloaded = false
local CurrentTarget

local OriginalTransparency = {}

local function ApplyInvisibility(character)
    if not character then return end

    for _, obj in ipairs(character:GetDescendants()) do
        if obj:IsA("BasePart") then
            if OriginalTransparency[obj] == nil then
                OriginalTransparency[obj] = obj.LocalTransparencyModifier
            end
            obj.LocalTransparencyModifier = 1

        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            if OriginalTransparency[obj] == nil then
                OriginalTransparency[obj] = obj.Transparency
            end
            obj.Transparency = 1
        end
    end
end

local function SetInvisibility(enabled)
    Config.Invisibility = enabled

    if enabled then
        ApplyInvisibility(LP.Character)
    else
        for obj, transparency in pairs(OriginalTransparency) do
            if obj and obj.Parent then
                if obj:IsA("BasePart") then
                    obj.LocalTransparencyModifier = transparency
                elseif obj:IsA("Decal") or obj:IsA("Texture") then
                    obj.Transparency = transparency
                end
            end
        end

        table.clear(OriginalTransparency)
    end
end

local function GetTeamColor(player)
    if not player.Team then
        return C.Neutral
    end

    if player == LP then
        return C.Ally
    end

    if LP.Team and player.Team == LP.Team then
        return C.Ally
    end

    return C.Enemy
end

local function GetTeamName(player)
    if player.Neutral or not player.Team then
        return "Neutro"
    end

    return player.Team.Name
end

local function IsTeammate(player)
    if player == LP then return true end

    if LP.Team and player.Team then
        return LP.Team == player.Team
    end

    if LP.Neutral or player.Neutral then
        return false
    end

    return false
end

-- GUI

local GUI = Instance.new("ScreenGui")
GUI.Name = "RONIX_V4"
GUI.ResetOnSpawn = false
GUI.Parent = PG

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(390, 390)
Main.Position = UDim2.new(0.5, -195, 0.5, -195)
Main.BackgroundColor3 = C.Dark
Main.BorderSizePixel = 0
Main.Parent = GUI

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local Stroke = Instance.new("UIStroke")
Stroke.Color = C.Pink
Stroke.Thickness = 2
Stroke.Parent = Main

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 45)
Header.BackgroundColor3 = C.Panel
Header.BorderSizePixel = 0
Header.Parent = Main

Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -90, 1, 0)
Title.Position = UDim2.fromOffset(12, 0)
Title.BackgroundTransparency = 1
Title.Text = "RONIX HUB V4"
Title.TextColor3 = C.Pink
Title.Font = Enum.Font.GothamBold
Title.TextSize = 17
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(35, 30)
Close.Position = UDim2.new(1, -42, 0, 7)
Close.BackgroundColor3 = C.Pink
Close.Text = "×"
Close.TextColor3 = C.White
Close.TextSize = 22
Close.Font = Enum.Font.GothamBold
Close.Parent = Header

Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 7)

-- Arrastar janela

do
    local dragging = false
    local dragStart, startPosition

    Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = Main.Position
        end
    end)

    table.insert(Connections, UIS.InputChanged:Connect(function(input)
        if not dragging then return end

        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end))

    table.insert(Connections, UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 105, 1, -55)
Sidebar.Position = UDim2.fromOffset(5, 50)
Sidebar.BackgroundColor3 = C.Panel
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main

Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 9)

local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -120, 1, -55)
Content.Position = UDim2.fromOffset(115, 50)
Content.BackgroundColor3 = C.Panel
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 3
Content.ScrollBarImageColor3 = C.Pink
Content.CanvasSize = UDim2.new()
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.Parent = Main

Instance.new("UICorner", Content).CornerRadius = UDim.new(0, 9)

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.Padding = UDim.new(0, 7)
ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
ContentLayout.Parent = Content

local ContentPadding = Instance.new("UIPadding")
ContentPadding.PaddingTop = UDim.new(0, 9)
ContentPadding.PaddingLeft = UDim.new(0, 8)
ContentPadding.PaddingRight = UDim.new(0, 8)
ContentPadding.Parent = Content

local function Clear()
    for _, v in ipairs(Content:GetChildren()) do
        if v:IsA("GuiObject") then
            v:Destroy()
        end
    end
end

local function Label(text)
    local obj = Instance.new("TextLabel")
    obj.Size = UDim2.new(1, 0, 0, 25)
    obj.BackgroundTransparency = 1
    obj.Text = text
    obj.TextColor3 = C.Pink
    obj.Font = Enum.Font.GothamBold
    obj.TextSize = 13
    obj.TextXAlignment = Enum.TextXAlignment.Left
    obj.Parent = Content
    return obj
end

local function Button(text, callback)
    local obj = Instance.new("TextButton")
    obj.Size = UDim2.new(1, 0, 0, 34)
    obj.BackgroundColor3 = C.Dark
    obj.Text = text
    obj.TextColor3 = C.White
    obj.Font = Enum.Font.Gotham
    obj.TextSize = 12
    obj.Parent = Content

    Instance.new("UICorner", obj).CornerRadius = UDim.new(0, 7)

    local line = Instance.new("UIStroke")
    line.Color = C.Pink
    line.Transparency = 0.55
    line.Parent = obj

    obj.MouseButton1Click:Connect(callback)
    return obj
end

local function Toggle(text, key, callback)
    local obj

    local function Update()
        if obj then
            obj.Text = text .. (Config[key] and "  [ON]" or "  [OFF]")
            obj.TextColor3 = Config[key] and C.Pink or C.White
        end
    end

    obj = Button("", function()
        Config[key] = not Config[key]

        if callback then
            callback(Config[key])
        end

        Update()
    end)

    Update()
    return obj
end

local function Slider(text, key, min, max, step)
    local title = Label(text .. ": " .. tostring(Config[key]))

    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 38)
    holder.BackgroundColor3 = C.Dark
    holder.Parent = Content

    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 7)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -16, 0, 6)
    bar.Position = UDim2.fromOffset(8, 16)
    bar.BackgroundColor3 = C.Gray
    bar.Parent = holder

    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = C.Pink
    fill.Size = UDim2.new(
        math.clamp((Config[key] - min) / (max - min), 0, 1), 0, 1, 0
    )
    fill.Parent = bar

    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local dragging = false

    local function SetValue(x)
        local percent = math.clamp(
            (x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1
        )

        local value = min + (max - min) * percent
        value = min + math.floor((value - min) / step + 0.5) * step
        value = math.clamp(value, min, max)

        Config[key] = value
        fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
        title.Text = text .. ": " .. string.format("%.2f", value)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            SetValue(input.Position.X)
        end
    end)

    table.insert(Connections, UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            SetValue(input.Position.X)
        end
    end))

    table.insert(Connections, UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

-- FOV

local FOVCircle = Instance.new("Frame")
FOVCircle.Name = "FOVCircle"
FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircle.Position = UDim2.fromScale(0.5, 0.5)
FOVCircle.Size = UDim2.fromOffset(Config.FOV * 2, Config.FOV * 2)
FOVCircle.BackgroundTransparency = 1
FOVCircle.Parent = GUI

local FOVCorner = Instance.new("UICorner")
FOVCorner.CornerRadius = UDim.new(1, 0)
FOVCorner.Parent = FOVCircle

local FOVStroke = Instance.new("UIStroke")
FOVStroke.Color = C.Pink
FOVStroke.Thickness = 1.5
FOVStroke.Parent = FOVCircle

-- TEAM ESP

local function RemoveESP(player)
    local data = ESPObjects[player]
    if not data then return end

    if data.Highlight then data.Highlight:Destroy() end
    if data.Billboard then data.Billboard:Destroy() end

    ESPObjects[player] = nil
end

local function CreateESP(player)
    if player == LP or not Config.ESP then return end

    RemoveESP(player)

    local character = player.Character
    if not character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local head = character:FindFirstChild("Head")

    if not humanoid or humanoid.Health <= 0 or not head then
        return
    end

    local teamColor = Config.TeamColors and GetTeamColor(player) or C.Pink

    local highlight = Instance.new("Highlight")
    highlight.Name = "RONIX_ESP"
    highlight.Adornee = character
    highlight.FillColor = teamColor
    highlight.OutlineColor = C.White
    highlight.FillTransparency = 0.75
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = character

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "RONIX_ESP_LABEL"
    billboard.Size = UDim2.fromOffset(200, 45)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Adornee = head
    billboard.Enabled = Config.Names or Config.Distance or Config.ShowTeam
    billboard.Parent = PG

    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.TextColor3 = teamColor
    text.TextStrokeTransparency = 0
    text.Font = Enum.Font.GothamBold
    text.TextSize = 13
    text.TextWrapped = true
    text.Parent = billboard

    ESPObjects[player] = {
        Character = character,
        Highlight = highlight,
        Billboard = billboard,
        Text = text
    }
end

local function RefreshESP(player)
    RemoveESP(player)

    if Config.ESP and player.Character then
        CreateESP(player)
    end
end

local function UpdateESPText(player, data)
    if not Config.ESP then return end

    local character = player.Character
    if not character or character ~= data.Character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")

    if not humanoid or humanoid.Health <= 0 then
        RemoveESP(player)
        return
    end

    local teamColor = Config.TeamColors and GetTeamColor(player) or C.Pink
    data.Highlight.FillColor = teamColor
    data.Text.TextColor3 = teamColor

    local lines = {}

    if Config.Names then
        table.insert(lines, player.DisplayName)
    end

    if Config.ShowTeam then
        table.insert(lines, "[" .. GetTeamName(player) .. "]")
    end

    if Config.Distance then
        local myCharacter = LP.Character
        local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")

        if root and myRoot then
            local meters = math.floor(
                (root.Position - myRoot.Position).Magnitude
            )
            table.insert(lines, meters .. "m")
        end
    end

    data.Text.Text = table.concat(lines, "\n")
    data.Billboard.Enabled = #lines > 0
end

local function SetupPlayer(player)
    if player == LP then return end

    if ESPConnections[player] then
        ESPConnections[player]:Disconnect()
    end

    ESPConnections[player] = player.CharacterAdded:Connect(function(character)
        RemoveESP(player)

        if not Config.ESP then return end

        local humanoid = character:WaitForChild("Humanoid", 10)
        local head = character:WaitForChild("Head", 10)

        if humanoid and head and Config.ESP
        and player.Character == character then
            CreateESP(player)
        end
    end)

    if Config.ESP and player.Character then
        CreateESP(player)
    end
end

local function SetESP(enabled)
    Config.ESP = enabled

    if enabled then
        for _, player in ipairs(Players:GetPlayers()) do
            SetupPlayer(player)
        end
    else
        for player in pairs(ESPObjects) do
            RemoveESP(player)
        end
    end
end

for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LP then
        player:GetPropertyChangedSignal("Team"):Connect(function()
            if Config.ESP then
                RefreshESP(player)
            end
        end)

        player:GetPropertyChangedSignal("Neutral"):Connect(function()
            if Config.ESP then
                RefreshESP(player)
            end
        end)
    end
end

table.insert(Connections, Players.PlayerAdded:Connect(function(player)
    SetupPlayer(player)

    player:GetPropertyChangedSignal("Team"):Connect(function()
        if Config.ESP then RefreshESP(player) end
    end)
end))

table.insert(Connections, Players.PlayerRemoving:Connect(function(player)
    RemoveESP(player)

    if ESPConnections[player] then
        ESPConnections[player]:Disconnect()
        ESPConnections[player] = nil
    end
end))

for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LP then
        SetupPlayer(player)
    end
end

-- Mira assistida

local function GetTarget()
    local bestPlayer = nil
    local bestDistance = Config.FOV
    local screenCenter = Camera.ViewportSize / 2

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP and player.Character then
            local character = player.Character
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            local part = character:FindFirstChild(Config.AimPart)

            if humanoid and humanoid.Health > 0 and part then
                local allowed = true

                if Config.TeamCheck and IsTeammate(player) then
                    allowed = false
                end

                if allowed then
                    local screenPos, onScreen =
                        Camera:WorldToViewportPoint(part.Position)

                    if onScreen and screenPos.Z > 0 then
                        local distance = (
                            Vector2.new(screenPos.X, screenPos.Y) - screenCenter
                        ).Magnitude

                        if distance < bestDistance then
                            if Config.WallCheck then
                                local params = RaycastParams.new()
                                params.FilterType = Enum.RaycastFilterType.Exclude
                                params.FilterDescendantsInstances = {
                                    LP.Character,
                                    Camera
                                }

                                local origin = Camera.CFrame.Position
                                local direction = part.Position - origin
                                local result = workspace:Raycast(
                                    origin, direction, params
                                )

                                if result and not result.Instance:IsDescendantOf(character) then
                                    allowed = false
                                end
                            end

                            if allowed then
                                bestDistance = distance
                                bestPlayer = player
                            end
                        end
                    end
                end
            end
        end
    end

    return bestPlayer
end

-- MOVIMENTO

local function GetHumanoid()
    local character = LP.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

-- CAPTURA DO PULO ORIGINAL

local JumpUsesPower = false
local OriginalJumpValue = 7.2

local function CaptureOriginalJump(humanoid)
    if not humanoid then return end

    JumpUsesPower = humanoid.UseJumpPower

    if JumpUsesPower then
        OriginalJumpValue = humanoid.JumpPower
    else
        OriginalJumpValue = humanoid.JumpHeight
    end

    OriginalJumpValue = math.max(OriginalJumpValue, 0.1)
    Config.Jump = OriginalJumpValue
end

local initialHumanoid = GetHumanoid()

if initialHumanoid then
    CaptureOriginalJump(initialHumanoid)
end

local function StopFly()
    if FlyConnection then
        FlyConnection:Disconnect()
        FlyConnection = nil
    end

    if FlyVelocity then
        FlyVelocity:Destroy()
        FlyVelocity = nil
    end

    if FlyGyro then
        FlyGyro:Destroy()
        FlyGyro = nil
    end
end

local function StartFly()
    StopFly()

    local character = LP.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    FlyVelocity = Instance.new("BodyVelocity")
    FlyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    FlyVelocity.Velocity = Vector3.zero
    FlyVelocity.Parent = root

    FlyGyro = Instance.new("BodyGyro")
    FlyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    FlyGyro.P = 10000
    FlyGyro.CFrame = Camera.CFrame
    FlyGyro.Parent = root

    FlyConnection = RunService.RenderStepped:Connect(function()
        if not Config.Fly or not root.Parent then
            StopFly()
            return
        end

        local move = Vector3.zero
        local forward = Camera.CFrame.LookVector
        local right = Camera.CFrame.RightVector

        if UIS:IsKeyDown(Enum.KeyCode.W) then move += forward end
        if UIS:IsKeyDown(Enum.KeyCode.S) then move -= forward end
        if UIS:IsKeyDown(Enum.KeyCode.D) then move += right end
        if UIS:IsKeyDown(Enum.KeyCode.A) then move -= right end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end

        FlyVelocity.Velocity =
            (move.Magnitude > 0 and move.Unit or Vector3.zero) * Config.FlySpeed

        FlyGyro.CFrame = Camera.CFrame
    end)
end

-- ABAS

local function TabButton(name, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 35)
    btn.BackgroundColor3 = C.Dark
    btn.Text = name
    btn.TextColor3 = C.White
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = Sidebar

    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
    btn.MouseButton1Click:Connect(callback)
end

local SideLayout = Instance.new("UIListLayout")
SideLayout.Padding = UDim.new(0, 7)
SideLayout.Parent = Sidebar

local SidePadding = Instance.new("UIPadding")
SidePadding.PaddingTop = UDim.new(0, 8)
SidePadding.PaddingLeft = UDim.new(0, 5)
SidePadding.PaddingRight = UDim.new(0, 5)
SidePadding.Parent = Sidebar

local function CombatTab()
    Clear()

    Label("COMBATE")

    Toggle("Aim Assist", "Aimlock")
    Toggle("Team Check", "TeamCheck")
    Toggle("Wall Check", "WallCheck")

    Button("Parte: Head", function()
        Config.AimPart = "Head"
    end)

    Button("Parte: Torso", function()
        Config.AimPart = "UpperTorso"
    end)

    Button("Parte: HumanoidRootPart", function()
        Config.AimPart = "HumanoidRootPart"
    end)

    Slider("FOV", "FOV", 50, 400, 10)
    Slider("Smoothness", "Smoothness", 0.05, 1, 0.05)
    Slider("Prediction", "Prediction", 0, 0.3, 0.01)

    Button("Mostrar / ocultar FOV", function()
        FOVCircle.Visible = not FOVCircle.Visible
    end)
end

local function ESPTab()
    Clear()

    Label("PLAYER ESP")

    Toggle("ESP jogadores", "ESP", SetESP)
    Toggle("Nomes", "Names")
    Toggle("Distância", "Distance")
    Toggle("Identificar equipe", "ShowTeam")
    Toggle("Cores por equipe", "TeamColors")
end

local function MovementTab()
    Clear()

    Label("MOVIMENTO")

    Slider("Speed", "Speed", 16, 100, 1)

    -- SLIDER DE PULO: COMEÇA NO VALOR ORIGINAL CAPTURADO
    local jumpMin = OriginalJumpValue
    local jumpMax = math.max(jumpMin * 3, jumpMin + 1)
    local jumpStep = jumpMin < 10 and 0.1 or 1

    Slider("Jump", "Jump", jumpMin, jumpMax, jumpStep)

    Slider("Fly Speed", "FlySpeed", 10, 150, 5)

    Toggle("Infinite Jump", "InfiniteJump")
    Toggle("NoClip", "NoClip")

    Label("REGENERAÇÃO DE VIDA")

    Toggle("Regeneração de Vida", "HealthRegen")
    Slider("Vida por segundo", "RegenRate", 1, 50, 1)

    Button("Fly ON / OFF", function()
        Config.Fly = not Config.Fly

        if Config.Fly then
            StartFly()
        else
            StopFly()
        end
    end)
end

local function VisualTab()
    Clear()

    Label("VISUAL")

    Toggle("Fullbright", "Fullbright")
    Toggle("Invisibilidade", "Invisibility", SetInvisibility)

    Button("Restaurar aparência", function()
        SetInvisibility(false)
    end)
end

local function SettingsTab()
    Clear()

    Label("CONFIGURAÇÕES")

    Button("Resetar personagem", function()
        local humanoid = GetHumanoid()
        if humanoid then humanoid.Health = 0 end
    end)

    Button("Fechar interface", function()
        Main.Visible = false
    end)

    Button("Descarregar HUB", function()
        Unloaded = true
        Config.Fly = false
        Config.HealthRegen = false
        SetESP(false)
        SetInvisibility(false)
        StopFly()

        for _, connection in ipairs(Connections) do
            connection:Disconnect()
        end

        for _, connection in pairs(ESPConnections) do
            connection:Disconnect()
        end

        for _, connection in ipairs(CharacterConnections) do
            connection:Disconnect()
        end

        Lighting.Brightness = OriginalLighting.Brightness
        Lighting.ClockTime = OriginalLighting.ClockTime
        Lighting.GlobalShadows = OriginalLighting.GlobalShadows
        Lighting.Ambient = OriginalLighting.Ambient
        Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient

        GUI:Destroy()
    end)
end

-- ARMAS

local WeaponBusy = false

local function FindWeaponPart(weaponName)
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local name = string.lower(obj.Name)

            if weaponName == "MP5" and string.find(name, "mp5", 1, true) then
                local detector = obj:FindFirstChildOfClass("ClickDetector")
                if detector then
                    return obj, detector
                end
            end

            if weaponName == "Remington 870"
            and (string.find(name, "remington", 1, true)
            or string.find(name, "870", 1, true)) then
                local detector = obj:FindFirstChildOfClass("ClickDetector")
                if detector then
                    return obj, detector
                end
            end
        end
    end

    return nil, nil
end

local function GetWeapon(weaponName)
    if WeaponBusy then return end
    WeaponBusy = true

    local character = LP.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if not root then
        warn("[RONIX] Personagem não encontrado.")
        WeaponBusy = false
        return
    end

    local part, detector = FindWeaponPart(weaponName)

    if not part or not detector then
        warn("[RONIX] Não encontrei a peça ou ClickDetector de " .. weaponName)
        WeaponBusy = false
        return
    end

    if typeof(fireclickdetector) ~= "function" then
        warn("[RONIX] Seu executor não oferece fireclickdetector.")
        WeaponBusy = false
        return
    end

    local originalPosition = root.CFrame

    local success, err = pcall(function()
        root.CFrame = part.CFrame * CFrame.new(0, 0, -3)
        task.wait(0.2)

        fireclickdetector(detector)

        task.wait(0.2)

        if root.Parent then
            root.CFrame = originalPosition
        end
    end)

    if not success then
        warn("[RONIX] Erro ao pegar " .. weaponName .. ": " .. tostring(err))

        if root.Parent then
            root.CFrame = originalPosition
        end
    end

    WeaponBusy = false
end

local function WeaponsTab()
    Clear()

    Label("ARSENAL")
    Label("TELEPORTE + PEGAR ARMA")

    Button("PEGAR MP5", function()
        GetWeapon("MP5")
    end)

    Button("PEGAR REMINGTON 870", function()
        GetWeapon("Remington 870")
    end)

    Label("STATUS")

    Button("Verificar MP5", function()
        local part = FindWeaponPart("MP5")

        if part then
            warn("[RONIX] MP5 encontrada: " .. part:GetFullName())
        else
            warn("[RONIX] MP5 não encontrada.")
        end
    end)

    Button("Verificar Remington", function()
        local part = FindWeaponPart("Remington 870")

        if part then
            warn("[RONIX] Remington encontrada: " .. part:GetFullName())
        else
            warn("[RONIX] Remington não encontrada.")
        end
    end)
end

-- BOTÕES DAS ABAS

TabButton("Combate", CombatTab)
TabButton("ESP", ESPTab)
TabButton("Movimento", MovementTab)
TabButton("Visual", VisualTab)
TabButton("Armas", WeaponsTab)
TabButton("Config", SettingsTab)

Close.MouseButton1Click:Connect(function()
    Main.Visible = false
end)

-- BOTÃO FLUTUANTE

local Floating = Instance.new("TextButton")
Floating.Size = UDim2.fromOffset(48, 48)
Floating.Position = UDim2.new(0, 15, 0.5, 0)
Floating.BackgroundColor3 = C.Pink
Floating.Text = "R"
Floating.TextColor3 = C.White
Floating.Font = Enum.Font.GothamBlack
Floating.TextSize = 23
Floating.Parent = GUI

Instance.new("UICorner", Floating).CornerRadius = UDim.new(1, 0)

Floating.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
end)

-- INFINITE JUMP

table.insert(Connections, UIS.JumpRequest:Connect(function()
    if Config.InfiniteJump then
        local humanoid = GetHumanoid()
        if humanoid then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end))

-- APLICAR MOVIMENTO

local function ApplyMovement()
    local humanoid = GetHumanoid()
    if not humanoid then return end

    humanoid.WalkSpeed = Config.Speed

    -- Respeita o modo de pulo original do personagem
    if JumpUsesPower then
        humanoid.JumpPower = Config.Jump
    else
        humanoid.JumpHeight = Config.Jump
    end
end

table.insert(CharacterConnections, LP.CharacterAdded:Connect(function(character)
    table.clear(OriginalTransparency)

    task.wait(0.5)

    local humanoid = character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        CaptureOriginalJump(humanoid)
    end

    ApplyMovement()

    if Config.Invisibility then
        ApplyInvisibility(character)
    end

    if Config.Fly then
        StartFly()
    end
end))

-- ATUALIZAÇÃO PRINCIPAL + REGENERAÇÃO

local noclipOriginal = {}

table.insert(Connections, RunService.Heartbeat:Connect(function(delta)
    if Unloaded then return end

    ApplyMovement()

    if Config.HealthRegen then
        local humanoid = GetHumanoid()

        if humanoid and humanoid.Health > 0 then
            humanoid.Health = math.min(
                humanoid.MaxHealth,
                humanoid.Health + Config.RegenRate * delta
            )
        end
    end

    local character = LP.Character

    if character then
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                if Config.NoClip then
                    if noclipOriginal[part] == nil then
                        noclipOriginal[part] = part.CanCollide
                    end
                    part.CanCollide = false
                elseif noclipOriginal[part] ~= nil then
                    part.CanCollide = noclipOriginal[part]
                    noclipOriginal[part] = nil
                end
            end
        end

        if Config.Invisibility then
            ApplyInvisibility(character)
        end
    end

    if Config.Fullbright then
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
    else
        Lighting.Brightness = OriginalLighting.Brightness
        Lighting.ClockTime = OriginalLighting.ClockTime
        Lighting.GlobalShadows = OriginalLighting.GlobalShadows
        Lighting.Ambient = OriginalLighting.Ambient
        Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
    end

    FOVCircle.Size = UDim2.fromOffset(Config.FOV * 2, Config.FOV * 2)

    if Config.ESP then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LP then
                local data = ESPObjects[player]

                if not data or data.Character ~= player.Character then
                    RefreshESP(player)
                    data = ESPObjects[player]
                end

                if data then
                    UpdateESPText(player, data)
                end
            end
        end
    end
end))

-- AIM ASSIST: CÂMERA, SEM DISPARO AUTOMÁTICO

table.insert(Connections, RunService.RenderStepped:Connect(function()
    if Unloaded or not Config.Aimlock then
        CurrentTarget = nil
        return
    end

    CurrentTarget = GetTarget()

    if not CurrentTarget or not CurrentTarget.Character then return end

    local part = CurrentTarget.Character:FindFirstChild(Config.AimPart)
    if not part then return end

    local aimPosition = part.Position

    if Config.Prediction > 0 then
        local root = CurrentTarget.Character:FindFirstChild("HumanoidRootPart")
        if root then
            aimPosition += root.AssemblyLinearVelocity * Config.Prediction
        end
    end

    local goal = CFrame.lookAt(Camera.CFrame.Position, aimPosition)
    Camera.CFrame = Camera.CFrame:Lerp(
        goal,
        math.clamp(Config.Smoothness, 0.01, 1)
    )
end))

CombatTab()

print("RONIX HUB V4 - REDZ PINK EDITION carregado!")9
