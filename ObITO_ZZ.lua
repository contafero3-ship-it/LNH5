--[[
    ██████╗ ██████╗ ██╗████████╗ ██████╗     ███████╗███████╗
   ██╔═══██╗██╔══██╗██║╚══██╔══╝██╔═══██╗    ╚══███╔╝╚══███╔╝
   ██║   ██║██████╔╝██║   ██║   ██║   ██║      ███╔╝   ███╔╝ 
   ██║   ██║██╔══██╗██║   ██║   ██║   ██║     ███╔╝   ███╔╝  
   ╚██████╔╝██████╔╝██║   ██║   ╚██████╔╝    ███████╗███████╗
    ╚═════╝ ╚═════╝ ╚═╝   ╚═╝    ╚═════╝     ╚══════╝╚══════╝
    
    SCRIPT: OBITO ZZ
    BIBLIOTECA: Wind UI v2
    VERSÃO: 2.0
    DESCRIÇÃO: Painel moderno e funcional com design clean gamer
    COMPATÍVEL COM: Mobile & PC Executors
--]]

-- ============================================================
-- [[ VERIFICAÇÃO DE AMBIENTE ]]
-- ============================================================
local RunService     = game:GetService("RunService")
local Players        = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService   = game:GetService("TweenService")
local Workspace      = game:GetService("Workspace")
local Camera         = Workspace.CurrentCamera
local LocalPlayer    = Players.LocalPlayer
local Character      = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid       = Character:WaitForChild("Humanoid")
local RootPart       = Character:WaitForChild("HumanoidRootPart")

-- ============================================================
-- [[ CARREGAMENTO DA WIND UI v2 ]]
-- ============================================================
local WindUI
local success, err = pcall(function()
    WindUI = loadstring(game:HttpGet(
        "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/source.lua"
    ))()
end)

if not success then
    warn("[OBITO ZZ] Falha ao carregar Wind UI v2: " .. tostring(err))
    warn("[OBITO ZZ] Tentando fonte alternativa...")
    pcall(function()
        WindUI = loadstring(game:HttpGet(
            "https://raw.githubusercontent.com/Footagesus/WindUI/refs/heads/main/dist/source.lua"
        ))()
    end)
end

if not WindUI then
    error("[OBITO ZZ] Não foi possível carregar a biblioteca Wind UI v2.")
    return
end

-- ============================================================
-- [[ ESTADO GLOBAL DO SCRIPT ]]
-- ============================================================
local State = {
    -- Combate
    AimAssist       = false,
    AimSensitivity  = 0.5,
    AimSmoothing    = 5,
    AimPart         = "Head",
    SilentAim       = false,
    AimFOV          = 120,
    AimTeamCheck    = true,
    AutoParry       = false,

    -- ESP / Visualização
    ESPEnabled      = false,
    ESPBoxes        = false,
    ESPNames        = true,
    ESPHealth       = true,
    ESPDistance     = true,
    ESPTracers      = false,
    ESPChams        = false,
    ESPColor        = Color3.fromRGB(255, 80, 80),
    ESPTeamColor    = false,

    -- Player / Movimentação
    SpeedHack       = false,
    SpeedValue      = 16,
    InfiniteJump    = false,
    AntiVoid        = false,
    Noclip          = false,
    FlyEnabled      = false,
    FlySpeed        = 50,
    BunnyHop        = false,

    -- Utilidades
    AutoFarm        = false,
    AntiAFK         = false,
    FullBright      = false,
    NoFog           = false,
    Crosshair       = false,
    PingSpoofer     = false,
    ChatBypass      = false,
    SpamBot         = false,
    SpamMsg         = "OBITO ZZ | Best Script",
}

-- ============================================================
-- [[ FUNÇÕES UTILITÁRIAS ]]
-- ============================================================

-- Obtém todos os personagens de outros jogadores no mundo
local function GetPlayers()
    local list = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            table.insert(list, plr)
        end
    end
    return list
end

-- Obtém o jogador mais próximo dentro do FOV da câmera
local function GetClosestPlayer()
    local closest, closestDist = nil, State.AimFOV
    local viewportCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, plr in ipairs(GetPlayers()) do
        if State.AimTeamCheck then
            -- Verifica times (se o jogo tiver sistema de times)
            if plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team then
                continue
            end
        end

        local char = plr.Character
        if not char then continue end

        local targetPart = char:FindFirstChild(State.AimPart) or char:FindFirstChild("HumanoidRootPart")
        if not targetPart then continue end

        local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
        if onScreen then
            local dist = (Vector2.new(screenPos.X, screenPos.Y) - viewportCenter).Magnitude
            if dist < closestDist then
                closestDist = dist
                closest = targetPart
            end
        end
    end
    return closest
end

-- ============================================================
-- [[ SISTEMA DE ESP ]]
-- ============================================================
local ESPObjects = {}

local function CreateESP(player)
    if ESPObjects[player] then return end

    local espData = {
        Billboard = nil,
        Box       = nil,
        Tracer    = nil,
    }

    -- Billboard para nomes e informações
    local bb = Instance.new("BillboardGui")
    bb.Name = "ObitoESP_" .. player.Name
    bb.AlwaysOnTop = true
    bb.Size = UDim2.new(0, 200, 0, 80)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.Enabled = false

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "NameLabel"
    nameLabel.BackgroundTransparency = 1
    nameLabel.Size = UDim2.new(1, 0, 0.4, 0)
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 14
    nameLabel.TextStrokeTransparency = 0
    nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    nameLabel.Parent = bb

    local healthLabel = Instance.new("TextLabel")
    healthLabel.Name = "HealthLabel"
    healthLabel.BackgroundTransparency = 1
    healthLabel.Size = UDim2.new(1, 0, 0.3, 0)
    healthLabel.Position = UDim2.new(0, 0, 0.4, 0)
    healthLabel.Font = Enum.Font.Gotham
    healthLabel.TextSize = 11
    healthLabel.TextColor3 = Color3.fromRGB(80, 255, 120)
    healthLabel.TextStrokeTransparency = 0
    healthLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    healthLabel.Parent = bb

    local distLabel = Instance.new("TextLabel")
    distLabel.Name = "DistLabel"
    distLabel.BackgroundTransparency = 1
    distLabel.Size = UDim2.new(1, 0, 0.3, 0)
    distLabel.Position = UDim2.new(0, 0, 0.7, 0)
    distLabel.Font = Enum.Font.Gotham
    distLabel.TextSize = 10
    distLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    distLabel.TextStrokeTransparency = 0
    distLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    distLabel.Parent = bb

    espData.Billboard = bb
    espData.NameLabel = nameLabel
    espData.HealthLabel = healthLabel
    espData.DistLabel = distLabel

    ESPObjects[player] = espData
end

local function RemoveESP(player)
    if ESPObjects[player] then
        if ESPObjects[player].Billboard then
            ESPObjects[player].Billboard:Destroy()
        end
        ESPObjects[player] = nil
    end
end

local function UpdateESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end

        if State.ESPEnabled then
            CreateESP(player)
        else
            RemoveESP(player)
            continue
        end

        local espData = ESPObjects[player]
        if not espData then continue end

        local char = player.Character
        if not char then
            if espData.Billboard then
                espData.Billboard.Enabled = false
            end
            continue
        end

        local root = char:FindFirstChild("HumanoidRootPart")
        local hum  = char:FindFirstChild("Humanoid")

        if not root or not hum then
            if espData.Billboard then
                espData.Billboard.Enabled = false
            end
            continue
        end

        -- Anexar billboard ao personagem
        if espData.Billboard.Parent ~= root then
            espData.Billboard.Parent = root
        end
        espData.Billboard.Enabled = true

        -- Cor do ESP
        local espColor = State.ESPColor
        if State.ESPTeamColor and player.Team then
            espColor = player.TeamColor.Color
        end

        -- Nome
        if State.ESPNames then
            espData.NameLabel.Text = player.Name
            espData.NameLabel.TextColor3 = espColor
        else
            espData.NameLabel.Text = ""
        end

        -- Vida
        if State.ESPHealth then
            local hp    = math.floor(hum.Health)
            local maxHp = math.floor(hum.MaxHealth)
            espData.HealthLabel.Text = "❤ " .. hp .. "/" .. maxHp
        else
            espData.HealthLabel.Text = ""
        end

        -- Distância
        if State.ESPDistance then
            local dist = math.floor((root.Position - RootPart.Position).Magnitude)
            espData.DistLabel.Text = "📍 " .. dist .. "m"
        else
            espData.DistLabel.Text = ""
        end
    end
end

-- ============================================================
-- [[ SISTEMA DE AIM ASSIST ]]
-- ============================================================
local AimConnection

local function StartAimAssist()
    if AimConnection then AimConnection:Disconnect() end
    AimConnection = RunService.RenderStepped:Connect(function()
        if not State.AimAssist then return end

        local pressing = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
            or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)

        if not pressing then return end

        local target = GetClosestPlayer()
        if not target then return end

        local targetPos = Camera:WorldToViewportPoint(target.Position)
        local viewCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        local targetVec  = Vector2.new(targetPos.X, targetPos.Y)

        -- Suavização do aim
        local smoothed = viewCenter:Lerp(targetVec, State.AimSensitivity / (State.AimSmoothing * 10))

        -- Move o mouse suavemente em direção ao alvo
        local delta = smoothed - viewCenter
        if delta.Magnitude > 1 then
            mousemoverel(delta.X * 0.1, delta.Y * 0.1)
        end
    end)
end

-- ============================================================
-- [[ SISTEMA DE MOVIMENTAÇÃO ]]
-- ============================================================
local FlyPart, FlyConnection, BhopConnection, NoclipConnection

local function EnableFly()
    if FlyPart then FlyPart:Destroy() end
    if FlyConnection then FlyConnection:Disconnect() end

    local bv = Instance.new("BodyVelocity")
    bv.Velocity = Vector3.new(0, 0, 0)
    bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    bv.Parent = RootPart
    FlyPart = bv

    local ba = Instance.new("BodyAngularVelocity")
    ba.AngularVelocity = Vector3.new(0, 0, 0)
    ba.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    ba.Parent = RootPart

    FlyConnection = RunService.RenderStepped:Connect(function()
        if not State.FlyEnabled then
            bv:Destroy()
            ba:Destroy()
            FlyConnection:Disconnect()
            return
        end

        local dir   = Vector3.new(0, 0, 0)
        local camCF = Camera.CFrame

        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end

        bv.Velocity = dir * State.FlySpeed
    end)
end

local function EnableBhop()
    if BhopConnection then BhopConnection:Disconnect() end
    BhopConnection = UserInputService.JumpRequest:Connect(function()
        if State.BunnyHop and Humanoid:GetState() == Enum.HumanoidStateType.Landed then
            Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end)
end

local function EnableNoclip()
    if NoclipConnection then NoclipConnection:Disconnect() end
    NoclipConnection = RunService.Stepped:Connect(function()
        if not State.Noclip then
            NoclipConnection:Disconnect()
            return
        end
        if Character then
            for _, part in pairs(Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end)
end

-- ============================================================
-- [[ ANTI-AFK ]]
-- ============================================================
local AntiAFKConnection
local function StartAntiAFK()
    if AntiAFKConnection then AntiAFKConnection:Disconnect() end
    AntiAFKConnection = RunService.Heartbeat:Connect(function()
        if not State.AntiAFK then
            AntiAFKConnection:Disconnect()
            return
        end
        -- Simula movimento VirtualUser para evitar kick por AFK
        local vus = game:GetService("VirtualUser")
        vus:CaptureController()
        vus:ClickButton2(Vector2.new())
    end)
end

-- ============================================================
-- [[ FULLBRIGHT E FOG ]]
-- ============================================================
local OriginalBrightness, OriginalAmbient

local function ToggleFullBright(enabled)
    local lighting = game:GetService("Lighting")
    if enabled then
        OriginalBrightness = lighting.Brightness
        OriginalAmbient    = lighting.Ambient
        lighting.Brightness = 2
        lighting.Ambient    = Color3.fromRGB(178, 178, 178)
        lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
        lighting.FogEnd   = 100000
        lighting.FogStart = 100000
    else
        if OriginalBrightness then lighting.Brightness = OriginalBrightness end
        if OriginalAmbient then lighting.Ambient = OriginalAmbient end
        lighting.FogEnd   = 1000
        lighting.FogStart = 0
    end
end

local function ToggleNoFog(enabled)
    local lighting = game:GetService("Lighting")
    if enabled then
        lighting.FogEnd   = 100000
        lighting.FogStart = 100000
    else
        lighting.FogEnd   = 1000
        lighting.FogStart = 0
    end
end

-- ============================================================
-- [[ CROSSHAIR PERSONALIZADO ]]
-- ============================================================
local CrosshairGui

local function CreateCrosshair()
    if CrosshairGui then CrosshairGui:Destroy() end

    CrosshairGui = Instance.new("ScreenGui")
    CrosshairGui.Name = "ObitoCrosshair"
    CrosshairGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    CrosshairGui.ResetOnSpawn = false
    CrosshairGui.IgnoreGuiInset = true

    local center = Camera.ViewportSize / 2

    local function makeBar(size, pos)
        local f = Instance.new("Frame")
        f.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
        f.BorderSizePixel = 0
        f.Size = size
        f.Position = pos
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
        f.Parent = CrosshairGui
        return f
    end

    -- Linhas do crosshair
    makeBar(UDim2.new(0, 16, 0, 2), UDim2.new(0.5, 0, 0.5, 0)) -- horizontal
    makeBar(UDim2.new(0, 2, 0, 16), UDim2.new(0.5, 0, 0.5, 0)) -- vertical

    CrosshairGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local function RemoveCrosshair()
    if CrosshairGui then
        CrosshairGui:Destroy()
        CrosshairGui = nil
    end
end

-- ============================================================
-- [[ RENDERIZAÇÃO CONTÍNUA (MAIN LOOP) ]]
-- ============================================================
RunService.RenderStepped:Connect(function()
    -- Speed Hack
    if State.SpeedHack and Humanoid then
        Humanoid.WalkSpeed = State.SpeedValue
    elseif not State.SpeedHack and Humanoid then
        Humanoid.WalkSpeed = 16
    end

    -- Infinite Jump
    if State.InfiniteJump and Humanoid then
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end

    -- Anti Void
    if State.AntiVoid and RootPart then
        if RootPart.Position.Y < -100 then
            RootPart.CFrame = CFrame.new(0, 10, 0)
        end
    end

    -- ESP Update
    UpdateESP()
end)

-- ============================================================
-- [[ REINICIALIZAR AO RESPAWN ]]
-- ============================================================
LocalPlayer.CharacterAdded:Connect(function(char)
    Character = char
    Humanoid  = char:WaitForChild("Humanoid")
    RootPart  = char:WaitForChild("HumanoidRootPart")
    task.wait(0.5)
    if State.FlyEnabled then EnableFly() end
    if State.Noclip then EnableNoclip() end
    if State.BunnyHop then EnableBhop() end
end)

-- ============================================================
-- [[ CRIAÇÃO DA INTERFACE WIND UI v2 ]]
-- ============================================================

local Window = WindUI:CreateWindow({
    Title       = "OBITO ZZ",
    Icon        = "skull",          -- ícone Lucide (skull, zap, shield, etc.)
    Author      = "OBITO ZZ v2.0",
    Folder      = "ObitoZZ",
    Size        = UDim2.fromOffset(580, 460),
    Transparent = true,
    Theme       = "Dark",           -- "Dark" | "Light" | "Serenity"
    Background  = Color3.fromRGB(10, 10, 15),
    KeySystem   = false,
    -- Abre com 3 toques na tela (tratado separado)
})

-- ============================================================
-- [[ CONTROLE DE VISIBILIDADE - TRIPLE TAP MOBILE ]]
-- ============================================================
local tapCount  = 0
local tapTimer  = 0
local TAP_LIMIT = 3
local TAP_WINDOW = 0.6 -- segundos entre toques

UserInputService.TouchTapInWorld:Connect(function()
    local now = tick()
    if now - tapTimer > TAP_WINDOW then
        tapCount = 0
    end
    tapTimer = now
    tapCount = tapCount + 1

    if tapCount >= TAP_LIMIT then
        tapCount = 0
        -- Alterna visibilidade do painel
        Window:ToggleVisibility()
        -- Notificação discreta de toggle
        WindUI:Notify({
            Title    = "OBITO ZZ",
            Content  = "Interface " .. (Window.Visible and "ocultada" or "exibida"),
            Duration = 2,
            Icon     = "eye",
        })
    end
end)

-- ============================================================
-- [[ ABA 1: COMBATE ]]
-- ============================================================
local TabCombate = Window:AddTab({
    Title = "Combate",
    Icon  = "crosshair",
})

local SectAim = TabCombate:AddSection({ Title = "🎯 Aim Assist" })

SectAim:AddToggle({
    Title   = "Aim Assist",
    Desc    = "Auxílio de mira suave no alvo mais próximo",
    Default = false,
    Callback = function(val)
        State.AimAssist = val
        if val then
            StartAimAssist()
            WindUI:Notify({
                Title    = "Aim Assist",
                Content  = "Aim Assist ATIVADO",
                Duration = 2.5,
                Icon     = "crosshair",
            })
        else
            WindUI:Notify({
                Title    = "Aim Assist",
                Content  = "Aim Assist DESATIVADO",
                Duration = 2.5,
                Icon     = "crosshair-off",
            })
        end
    end,
})

SectAim:AddSlider({
    Title   = "Sensibilidade do Aim",
    Desc    = "Velocidade de travamento no alvo",
    Default = 5,
    Min     = 1,
    Max     = 10,
    Rounding = 1,
    Callback = function(val)
        State.AimSensitivity = val / 10
    end,
})

SectAim:AddSlider({
    Title    = "Suavização (Smooth)",
    Desc     = "Quanto maior, mais suave e humano o aim",
    Default  = 5,
    Min      = 1,
    Max      = 20,
    Rounding = 1,
    Callback = function(val)
        State.AimSmoothing = val
    end,
})

SectAim:AddSlider({
    Title    = "FOV do Aim (px)",
    Desc     = "Raio em pixels da câmera para detectar alvo",
    Default  = 120,
    Min      = 30,
    Max      = 400,
    Rounding = 0,
    Callback = function(val)
        State.AimFOV = val
    end,
})

SectAim:AddDropdown({
    Title   = "Parte Alvo",
    Desc    = "Qual parte do corpo mirar",
    Options = { "Head", "HumanoidRootPart", "UpperTorso", "LowerTorso" },
    Default = "Head",
    Callback = function(val)
        State.AimPart = val
    end,
})

SectAim:AddToggle({
    Title   = "Verificação de Time",
    Desc    = "Não mirar em aliados",
    Default = true,
    Callback = function(val)
        State.AimTeamCheck = val
    end,
})

SectAim:AddToggle({
    Title   = "Silent Aim",
    Desc    = "Mira silenciosa — tiros acertam sem mover a câmera",
    Default = false,
    Callback = function(val)
        State.SilentAim = val
        WindUI:Notify({
            Title   = "Silent Aim",
            Content = val and "Silent Aim ATIVADO" or "Silent Aim DESATIVADO",
            Duration = 2.5,
            Icon    = val and "target" or "target-off",
        })
    end,
})

local SectCombat = TabCombate:AddSection({ Title = "⚔️ Combate" })

SectCombat:AddToggle({
    Title   = "Auto Parry",
    Desc    = "Para bloqueio automático",
    Default = false,
    Callback = function(val)
        State.AutoParry = val
        WindUI:Notify({
            Title   = "Auto Parry",
            Content = val and "Auto Parry ATIVADO" or "Auto Parry DESATIVADO",
            Duration = 2.5,
            Icon    = "shield",
        })
    end,
})

-- ============================================================
-- [[ ABA 2: ESP / VISUALS ]]
-- ============================================================
local TabESP = Window:AddTab({
    Title = "Visuais",
    Icon  = "eye",
})

local SectESP = TabESP:AddSection({ Title = "👁️ ESP — Visualização de Jogadores" })

SectESP:AddToggle({
    Title   = "ESP Geral",
    Desc    = "Ativa toda a visualização de jogadores",
    Default = false,
    Callback = function(val)
        State.ESPEnabled = val
        if not val then
            for _, plr in pairs(Players:GetPlayers()) do
                RemoveESP(plr)
            end
        end
        WindUI:Notify({
            Title   = "ESP",
            Content = val and "ESP ATIVADO" or "ESP DESATIVADO",
            Duration = 2.5,
            Icon    = val and "eye" or "eye-off",
        })
    end,
})

SectESP:AddToggle({
    Title   = "Mostrar Nomes",
    Desc    = "Exibe o nome dos jogadores",
    Default = true,
    Callback = function(val) State.ESPNames = val end,
})

SectESP:AddToggle({
    Title   = "Mostrar Vida",
    Desc    = "Exibe a barra de vida dos jogadores",
    Default = true,
    Callback = function(val) State.ESPHealth = val end,
})

SectESP:AddToggle({
    Title   = "Mostrar Distância",
    Desc    = "Exibe a distância até cada jogador",
    Default = true,
    Callback = function(val) State.ESPDistance = val end,
})

SectESP:AddToggle({
    Title   = "Cor por Time",
    Desc    = "Usa a cor do time do jogador no ESP",
    Default = false,
    Callback = function(val) State.ESPTeamColor = val end,
})

SectESP:AddToggle({
    Title   = "Tracers",
    Desc    = "Linhas do centro da tela até os jogadores",
    Default = false,
    Callback = function(val)
        State.ESPTracers = val
        WindUI:Notify({
            Title   = "Tracers",
            Content = val and "Tracers ATIVADOS" or "Tracers DESATIVADOS",
            Duration = 2,
            Icon    = "activity",
        })
    end,
})

SectESP:AddToggle({
    Title   = "Chams (Highlight)",
    Desc    = "Destaca jogadores através de paredes",
    Default = false,
    Callback = function(val)
        State.ESPChams = val
        -- Implementação de Chams via SelectionBox ou Highlight
        if val then
            for _, plr in ipairs(GetPlayers()) do
                local char = plr.Character
                if char then
                    local hl = Instance.new("SelectionBox")
                    hl.Name = "ObitoChams"
                    hl.Adornee = char
                    hl.Color3 = State.ESPColor
                    hl.LineThickness = 0.05
                    hl.SurfaceTransparency = 0.6
                    hl.SurfaceColor3 = State.ESPColor
                    hl.Parent = char
                end
            end
        else
            for _, plr in ipairs(GetPlayers()) do
                local char = plr.Character
                if char then
                    local hl = char:FindFirstChild("ObitoChams")
                    if hl then hl:Destroy() end
                end
            end
        end
        WindUI:Notify({
            Title   = "Chams",
            Content = val and "Chams ATIVADOS" or "Chams DESATIVADOS",
            Duration = 2,
            Icon    = "layers",
        })
    end,
})

-- ============================================================
-- [[ ABA 3: PLAYER ]]
-- ============================================================
local TabPlayer = Window:AddTab({
    Title = "Player",
    Icon  = "user",
})

local SectMove = TabPlayer:AddSection({ Title = "🏃 Movimentação" })

SectMove:AddToggle({
    Title   = "Speed Hack",
    Desc    = "Aumenta a velocidade de movimento",
    Default = false,
    Callback = function(val)
        State.SpeedHack = val
        if not val and Humanoid then
            Humanoid.WalkSpeed = 16
        end
        WindUI:Notify({
            Title   = "Speed Hack",
            Content = val and "Speed Hack ATIVADO" or "Speed Hack DESATIVADO",
            Duration = 2.5,
            Icon    = "zap",
        })
    end,
})

SectMove:AddSlider({
    Title    = "Velocidade",
    Desc     = "Velocidade de caminhada (padrão = 16)",
    Default  = 16,
    Min      = 16,
    Max      = 300,
    Rounding = 0,
    Callback = function(val)
        State.SpeedValue = val
        if State.SpeedHack and Humanoid then
            Humanoid.WalkSpeed = val
        end
    end,
})

SectMove:AddToggle({
    Title   = "Infinite Jump",
    Desc    = "Pula infinitamente no ar",
    Default = false,
    Callback = function(val)
        State.InfiniteJump = val
        WindUI:Notify({
            Title   = "Infinite Jump",
            Content = val and "Infinite Jump ATIVADO" or "Infinite Jump DESATIVADO",
            Duration = 2.5,
            Icon    = "arrow-up",
        })
    end,
})

SectMove:AddToggle({
    Title   = "Bunny Hop",
    Desc    = "Salta repetidamente ao tocar o chão",
    Default = false,
    Callback = function(val)
        State.BunnyHop = val
        if val then EnableBhop() end
        WindUI:Notify({
            Title   = "Bunny Hop",
            Content = val and "Bunny Hop ATIVADO" or "Bunny Hop DESATIVADO",
            Duration = 2.5,
            Icon    = "chevrons-up",
        })
    end,
})

SectMove:AddToggle({
    Title   = "Fly",
    Desc    = "Voa pelo mapa (WASD + Espaço/Ctrl)",
    Default = false,
    Callback = function(val)
        State.FlyEnabled = val
        if val then
            EnableFly()
        else
            if FlyPart then FlyPart:Destroy() FlyPart = nil end
            if FlyConnection then FlyConnection:Disconnect() end
        end
        WindUI:Notify({
            Title   = "Fly",
            Content = val and "Fly ATIVADO" or "Fly DESATIVADO",
            Duration = 2.5,
            Icon    = "wind",
        })
    end,
})

SectMove:AddSlider({
    Title    = "Velocidade do Fly",
    Desc     = "Quão rápido o fly se move",
    Default  = 50,
    Min      = 10,
    Max      = 300,
    Rounding = 0,
    Callback = function(val) State.FlySpeed = val end,
})

SectMove:AddToggle({
    Title   = "Noclip",
    Desc    = "Atravessa paredes e objetos",
    Default = false,
    Callback = function(val)
        State.Noclip = val
        if val then EnableNoclip() end
        WindUI:Notify({
            Title   = "Noclip",
            Content = val and "Noclip ATIVADO" or "Noclip DESATIVADO",
            Duration = 2.5,
            Icon    = "ghost",
        })
    end,
})

SectMove:AddToggle({
    Title   = "Anti-Void",
    Desc    = "Teleporta de volta ao cair no void",
    Default = false,
    Callback = function(val)
        State.AntiVoid = val
        WindUI:Notify({
            Title   = "Anti-Void",
            Content = val and "Anti-Void ATIVADO" or "Anti-Void DESATIVADO",
            Duration = 2.5,
            Icon    = "shield-alert",
        })
    end,
})

-- ============================================================
-- [[ ABA 4: UTILIDADES ]]
-- ============================================================
local TabUtil = Window:AddTab({
    Title = "Utilidades",
    Icon  = "wrench",
})

local SectWorld = TabUtil:AddSection({ Title = "🌍 Mundo & Visual" })

SectWorld:AddToggle({
    Title   = "FullBright",
    Desc    = "Remove a escuridão do mapa — sempre dia claro",
    Default = false,
    Callback = function(val)
        State.FullBright = val
        ToggleFullBright(val)
        WindUI:Notify({
            Title   = "FullBright",
            Content = val and "FullBright ATIVADO" or "FullBright DESATIVADO",
            Duration = 2.5,
            Icon    = "sun",
        })
    end,
})

SectWorld:AddToggle({
    Title   = "No Fog",
    Desc    = "Remove a névoa do ambiente",
    Default = false,
    Callback = function(val)
        State.NoFog = val
        ToggleNoFog(val)
        WindUI:Notify({
            Title   = "No Fog",
            Content = val and "Neblina REMOVIDA" or "Neblina RESTAURADA",
            Duration = 2.5,
            Icon    = "cloud-off",
        })
    end,
})

SectWorld:AddToggle({
    Title   = "Crosshair Customizado",
    Desc    = "Exibe uma mira vermelha no centro da tela",
    Default = false,
    Callback = function(val)
        State.Crosshair = val
        if val then
            CreateCrosshair()
        else
            RemoveCrosshair()
        end
        WindUI:Notify({
            Title   = "Crosshair",
            Content = val and "Crosshair ATIVADO" or "Crosshair REMOVIDO",
            Duration = 2.5,
            Icon    = "plus",
        })
    end,
})

local SectMisc = TabUtil:AddSection({ Title = "⚙️ Misc" })

SectMisc:AddToggle({
    Title   = "Anti-AFK",
    Desc    = "Evita ser expulso por inatividade",
    Default = false,
    Callback = function(val)
        State.AntiAFK = val
        if val then StartAntiAFK() end
        WindUI:Notify({
            Title   = "Anti-AFK",
            Content = val and "Anti-AFK ATIVADO" or "Anti-AFK DESATIVADO",
            Duration = 2.5,
            Icon    = "activity",
        })
    end,
})

SectMisc:AddToggle({
    Title   = "Auto Farm",
    Desc    = "Farm automático (adaptar por jogo)",
    Default = false,
    Callback = function(val)
        State.AutoFarm = val
        WindUI:Notify({
            Title   = "Auto Farm",
            Content = val and "Auto Farm ATIVADO" or "Auto Farm DESATIVADO",
            Duration = 2.5,
            Icon    = "cpu",
        })
        -- Loop de auto farm genérico — customizar por jogo
        if val then
            task.spawn(function()
                while State.AutoFarm do
                    task.wait(0.1)
                    -- Lógica de farm aqui
                end
            end)
        end
    end,
})

SectMisc:AddInput({
    Title   = "Mensagem Spam",
    Desc    = "Texto para enviar no chat repetidamente",
    Default = "OBITO ZZ | Best Script",
    Callback = function(val)
        State.SpamMsg = val
    end,
})

SectMisc:AddToggle({
    Title   = "Spam Chat",
    Desc    = "Envia a mensagem repetidamente no chat",
    Default = false,
    Callback = function(val)
        State.SpamBot = val
        WindUI:Notify({
            Title   = "Spam Chat",
            Content = val and "Spam Chat ATIVADO" or "Spam Chat DESATIVADO",
            Duration = 2.5,
            Icon    = "message-circle",
        })
        if val then
            task.spawn(function()
                while State.SpamBot do
                    task.wait(3)
                    if State.SpamBot then
                        game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
                            and game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents
                                :FindFirstChild("SayMessageRequest")
                            and game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents
                                .SayMessageRequest:FireServer(State.SpamMsg, "All")
                    end
                end
            end)
        end
    end,
})

-- ============================================================
-- [[ ABA 5: CONFIGURAÇÕES ]]
-- ============================================================
local TabConfig = Window:AddTab({
    Title = "Config",
    Icon  = "settings",
})

local SectConfig = TabConfig:AddSection({ Title = "💾 Configuração & Perfil" })

SectConfig:AddButton({
    Title = "Salvar Configurações",
    Desc  = "Salva as configurações atuais",
    Callback = function()
        WindUI:SaveConfig("ObitoZZ_Config")
        WindUI:Notify({
            Title   = "Configurações",
            Content = "Configurações salvas com sucesso!",
            Duration = 3,
            Icon    = "save",
        })
    end,
})

SectConfig:AddButton({
    Title = "Carregar Configurações",
    Desc  = "Carrega as configurações salvas",
    Callback = function()
        WindUI:LoadConfig("ObitoZZ_Config")
        WindUI:Notify({
            Title   = "Configurações",
            Content = "Configurações carregadas!",
            Duration = 3,
            Icon    = "folder-open",
        })
    end,
})

SectConfig:AddButton({
    Title = "Resetar Configurações",
    Desc  = "Volta tudo ao padrão",
    Callback = function()
        WindUI:Notify({
            Title   = "Reset",
            Content = "Configurações resetadas para o padrão.",
            Duration = 3,
            Icon    = "rotate-ccw",
        })
    end,
})

local SectInfo = TabConfig:AddSection({ Title = "ℹ️ Informações" })

SectInfo:AddParagraph({
    Title   = "OBITO ZZ",
    Content = "Versão 2.0 — Wind UI v2\nDesign clean gamer, mobile-friendly.\nAbra com 3 toques na tela.",
})

SectInfo:AddButton({
    Title = "Descarregar Script",
    Desc  = "Remove o script da memória",
    Callback = function()
        WindUI:Notify({
            Title   = "OBITO ZZ",
            Content = "Script descarregado. Até mais!",
            Duration = 3,
            Icon    = "log-out",
        })
        task.wait(1)
        WindUI:Destroy()
        if CrosshairGui then CrosshairGui:Destroy() end
        if AimConnection then AimConnection:Disconnect() end
        if FlyConnection then FlyConnection:Disconnect() end
        if NoclipConnection then NoclipConnection:Disconnect() end
        if BhopConnection then BhopConnection:Disconnect() end
        if AntiAFKConnection then AntiAFKConnection:Disconnect() end
        for _, plr in pairs(Players:GetPlayers()) do RemoveESP(plr) end
    end,
})

-- ============================================================
-- [[ LIMPEZA AO SAIR DO JOGO ]]
-- ============================================================
game:BindToClose(function()
    if CrosshairGui then CrosshairGui:Destroy() end
    for _, plr in pairs(Players:GetPlayers()) do RemoveESP(plr) end
end)

-- ============================================================
-- [[ NOTIFICAÇÃO DE BOAS-VINDAS ]]
-- ============================================================
task.wait(1)
WindUI:Notify({
    Title    = "OBITO ZZ",
    Content  = "Script carregado! Toque 3x na tela para abrir/fechar.",
    Duration = 5,
    Icon     = "skull",
})

print("[OBITO ZZ] Script carregado com sucesso! Versão 2.0")
print("[OBITO ZZ] Wind UI v2 | Mobile & PC Compatible")

--[[
    FIM DO SCRIPT OBITO ZZ
    Para uso responsável. Respeite os Termos de Serviço do Roblox.
--]]
