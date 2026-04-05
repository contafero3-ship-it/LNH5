--[[
    ╔══════════════════════════════════════════════════════════════╗
    ║                   FFH4X ZZ - MENU VISUAL                    ║
    ║                   Criador: OBITO ZZ                         ║
    ║                   Interface Premium Mobile                   ║
    ║                   Wind UI v2 - Roblox Lua                   ║
    ╚══════════════════════════════════════════════════════════════╝

    AVISO LEGAL:
    Este script contém APENAS interface visual / placeholders demonstrativos.
    NÃO há qualquer lógica de cheat, exploit, aimbot real, ESP real,
    wallhack, no recoil, atravessar paredes ou qualquer automação injusta.
    É um menu visual puramente decorativo / demonstrativo.
]]

-- ╔══════════════════════════════════════════════════════════════╗
-- ║                        SERVICES                              ║
-- ╚══════════════════════════════════════════════════════════════╝

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local CoreGui          = game:GetService("CoreGui")

-- ╔══════════════════════════════════════════════════════════════╗
-- ║                       VARIABLES                              ║
-- ╚══════════════════════════════════════════════════════════════╝

local LocalPlayer = Players.LocalPlayer
local Mouse       = LocalPlayer:GetMouse()

-- Configurações do painel
local CONFIG = {
    KEY          = "ZZ",
    PANEL_NAME   = "FFH4X ZZ",
    CREATOR      = "OBITO ZZ",
    VERSION      = "v2.0",
    PROFILE_USER = "ITZ_JOCAA4",
    PROFILE_ID   = "5042013756",
    YOUTUBE      = "eoNight_ofc",
    TIKTOK       = "night_pushhard",
}

-- Temas disponíveis
local THEMES = {
    Red    = { Primary = Color3.fromRGB(220, 30,  30),  Secondary = Color3.fromRGB(160, 20, 20) },
    Blue   = { Primary = Color3.fromRGB(30,  100, 220), Secondary = Color3.fromRGB(20,  70, 160) },
    Purple = { Primary = Color3.fromRGB(120, 30,  220), Secondary = Color3.fromRGB(80,  20, 160) },
    Green  = { Primary = Color3.fromRGB(30,  180, 80),  Secondary = Color3.fromRGB(20,  130, 60) },
}

-- Paleta base
local COLORS = {
    Background    = Color3.fromRGB(12,  12,  14),
    Surface       = Color3.fromRGB(20,  20,  24),
    SurfaceLight  = Color3.fromRGB(28,  28,  34),
    Border        = Color3.fromRGB(40,  40,  50),
    TextPrimary   = Color3.fromRGB(245, 245, 250),
    TextSecondary = Color3.fromRGB(160, 160, 175),
    TextMuted     = Color3.fromRGB(100, 100, 115),
    Accent        = Color3.fromRGB(220, 30,  30),
    AccentDark    = Color3.fromRGB(160, 20,  20),
    White         = Color3.fromRGB(255, 255, 255),
    Black         = Color3.fromRGB(0,   0,   0),
    Success       = Color3.fromRGB(40,  200, 80),
    Error         = Color3.fromRGB(220, 50,  50),
    Warning       = Color3.fromRGB(220, 160, 30),
}

-- Estado global
local STATE = {
    CurrentTab        = "AIM",
    ThemeColor        = "Red",
    PanelVisible      = false,
    PanelMinimized    = false,
    Authenticated     = false,
    ToggleStates      = {},
    SliderValues      = {},
    DropdownValues    = {},
    TouchCount        = 0,
    TouchResetTimer   = nil,
}

-- Referências de UI
local UI = {}

-- ╔══════════════════════════════════════════════════════════════╗
-- ║                    UTILITY FUNCTIONS                         ║
-- ╚══════════════════════════════════════════════════════════════╝

-- Tweening helper
local function Tween(instance, info, goals)
    local tw = TweenService:Create(instance, info, goals)
    tw:Play()
    return tw
end

local function QuickTween(instance, duration, goals, style, direction)
    local easing = style or Enum.EasingStyle.Quad
    local dir    = direction or Enum.EasingDirection.Out
    return Tween(instance, TweenInfo.new(duration, easing, dir), goals)
end

-- Criar instância com propriedades
local function Create(className, props, parent)
    local inst = Instance.new(className)
    for k, v in pairs(props) do
        inst[k] = v
    end
    if parent then inst.Parent = parent end
    return inst
end

-- Arredondar cantos
local function RoundCorners(instance, radius)
    local corner = Create("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, instance)
    return corner
end

-- Padding
local function AddPadding(instance, top, bottom, left, right)
    return Create("UIPadding", {
        PaddingTop    = UDim.new(0, top    or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
        PaddingLeft   = UDim.new(0, left   or 0),
        PaddingRight  = UDim.new(0, right  or 0),
    }, instance)
end

-- Layout de lista
local function AddListLayout(instance, spacing, direction, hAlign, vAlign)
    return Create("UIListLayout", {
        Padding          = UDim.new(0, spacing or 6),
        FillDirection    = direction or Enum.FillDirection.Vertical,
        HorizontalAlignment = hAlign or Enum.HorizontalAlignment.Left,
        VerticalAlignment   = vAlign or Enum.VerticalAlignment.Top,
        SortOrder        = Enum.SortOrder.LayoutOrder,
    }, instance)
end

-- Atualizar tamanho do conteúdo automaticamente
local function AutoSize(frame)
    local layout = frame:FindFirstChildOfClass("UIListLayout") or frame:FindFirstChildOfClass("UIGridLayout")
    if layout then
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            frame.Size = UDim2.new(1, 0, 0, layout.AbsoluteContentSize.Y + 20)
        end)
    end
end

-- Efeito de hover em botão
local function AddHoverEffect(button, normalColor, hoverColor, duration)
    duration = duration or 0.15
    button.MouseEnter:Connect(function()
        QuickTween(button, duration, { BackgroundColor3 = hoverColor })
    end)
    button.MouseLeave:Connect(function()
        QuickTween(button, duration, { BackgroundColor3 = normalColor })
    end)
end

-- Efeito de clique (flash)
local function AddClickEffect(button)
    button.MouseButton1Down:Connect(function()
        QuickTween(button, 0.08, { BackgroundTransparency = 0.3 })
    end)
    button.MouseButton1Up:Connect(function()
        QuickTween(button, 0.12, { BackgroundTransparency = 0 })
    end)
end

-- Obter cor atual do tema
local function GetThemeColor()
    return THEMES[STATE.ThemeColor].Primary
end

local function GetThemeSecondary()
    return THEMES[STATE.ThemeColor].Secondary
end

-- Notificação visual bonita
local function ShowNotification(parent, message, notifType, duration)
    notifType = notifType or "info"
    duration  = duration  or 3

    local notifColor = COLORS.Accent
    if notifType == "success" then notifColor = COLORS.Success
    elseif notifType == "error" then notifColor = COLORS.Error
    elseif notifType == "warning" then notifColor = COLORS.Warning end

    local notif = Create("Frame", {
        Size            = UDim2.new(0, 280, 0, 48),
        Position        = UDim2.new(0.5, -140, 0, -60),
        BackgroundColor3 = COLORS.SurfaceLight,
        BorderSizePixel = 0,
        ZIndex          = 100,
    }, parent)
    RoundCorners(notif, 10)

    -- Barra lateral colorida
    Create("Frame", {
        Size             = UDim2.new(0, 4, 1, 0),
        BackgroundColor3 = notifColor,
        BorderSizePixel  = 0,
        ZIndex           = 101,
    }, notif)
    RoundCorners(notif:FindFirstChildOfClass("Frame"), 4)

    -- Ícone / dot
    Create("Frame", {
        Size             = UDim2.new(0, 8, 0, 8),
        Position         = UDim2.new(0, 16, 0.5, -4),
        BackgroundColor3 = notifColor,
        BorderSizePixel  = 0,
        ZIndex           = 101,
    }, notif)
    RoundCorners(notif:FindFirstChildOfClass("Frame", true), 4)

    -- Texto
    Create("TextLabel", {
        Size             = UDim2.new(1, -40, 1, 0),
        Position         = UDim2.new(0, 34, 0, 0),
        BackgroundTransparency = 1,
        Text             = message,
        TextColor3       = COLORS.TextPrimary,
        TextSize         = 13,
        Font             = Enum.Font.GothamBold,
        TextXAlignment   = Enum.TextXAlignment.Left,
        ZIndex           = 101,
    }, notif)

    -- Animação entrada
    QuickTween(notif, 0.35, { Position = UDim2.new(0.5, -140, 0, 12) }, Enum.EasingStyle.Back)

    task.delay(duration, function()
        QuickTween(notif, 0.3, { Position = UDim2.new(0.5, -140, 0, -60) })
        task.delay(0.35, function()
            if notif and notif.Parent then notif:Destroy() end
        end)
    end)

    return notif
end

-- ╔══════════════════════════════════════════════════════════════╗
-- ║                   COMPONENT BUILDERS                         ║
-- ╚══════════════════════════════════════════════════════════════╝

-- Toggle visual (placeholder - sem lógica real)
local function CreateToggle(parent, label, defaultState, onChanged)
    local id = label
    STATE.ToggleStates[id] = defaultState or false

    local row = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = COLORS.SurfaceLight,
        BorderSizePixel  = 0,
    }, parent)
    RoundCorners(row, 8)
    AddPadding(row, 0, 0, 12, 12)

    -- Label
    Create("TextLabel", {
        Size             = UDim2.new(1, -60, 1, 0),
        BackgroundTransparency = 1,
        Text             = label,
        TextColor3       = COLORS.TextPrimary,
        TextSize         = 13,
        Font             = Enum.Font.GothamSemibold,
        TextXAlignment   = Enum.TextXAlignment.Left,
    }, row)

    -- Toggle track
    local track = Create("Frame", {
        Size             = UDim2.new(0, 42, 0, 22),
        Position         = UDim2.new(1, -42, 0.5, -11),
        BackgroundColor3 = STATE.ToggleStates[id] and GetThemeColor() or COLORS.Border,
        BorderSizePixel  = 0,
    }, row)
    RoundCorners(track, 11)

    -- Toggle thumb
    local thumb = Create("Frame", {
        Size             = UDim2.new(0, 16, 0, 16),
        Position         = STATE.ToggleStates[id]
            and UDim2.new(0, 23, 0.5, -8)
            or  UDim2.new(0, 3,  0.5, -8),
        BackgroundColor3 = COLORS.White,
        BorderSizePixel  = 0,
    }, track)
    RoundCorners(thumb, 8)

    -- Botão invisível sobre o track para clique
    local btn = Create("TextButton", {
        Size             = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text             = "",
        ZIndex           = 2,
    }, track)

    btn.MouseButton1Click:Connect(function()
        STATE.ToggleStates[id] = not STATE.ToggleStates[id]
        local isOn = STATE.ToggleStates[id]

        QuickTween(track, 0.2, { BackgroundColor3 = isOn and GetThemeColor() or COLORS.Border })
        QuickTween(thumb, 0.2, { Position = isOn and UDim2.new(0, 23, 0.5, -8) or UDim2.new(0, 3, 0.5, -8) })

        if onChanged then onChanged(isOn) end
    end)

    -- Armazenar referência para atualizar tema
    if not UI.Toggles then UI.Toggles = {} end
    table.insert(UI.Toggles, { track = track, id = id })

    return row
end

-- Slider visual (placeholder)
local function CreateSlider(parent, label, min, max, default, suffix)
    min     = min     or 0
    max     = max     or 100
    default = default or 50
    suffix  = suffix  or ""

    STATE.SliderValues[label] = default

    local container = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 64),
        BackgroundColor3 = COLORS.SurfaceLight,
        BorderSizePixel  = 0,
    }, parent)
    RoundCorners(container, 8)
    AddPadding(container, 10, 10, 12, 12)

    -- Header row
    local headerRow = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
    }, container)

    Create("TextLabel", {
        Size             = UDim2.new(0.7, 0, 1, 0),
        BackgroundTransparency = 1,
        Text             = label,
        TextColor3       = COLORS.TextPrimary,
        TextSize         = 13,
        Font             = Enum.Font.GothamSemibold,
        TextXAlignment   = Enum.TextXAlignment.Left,
    }, headerRow)

    local valueLabel = Create("TextLabel", {
        Size             = UDim2.new(0.3, 0, 1, 0),
        Position         = UDim2.new(0.7, 0, 0, 0),
        BackgroundTransparency = 1,
        Text             = tostring(default) .. suffix,
        TextColor3       = GetThemeColor(),
        TextSize         = 13,
        Font             = Enum.Font.GothamBold,
        TextXAlignment   = Enum.TextXAlignment.Right,
    }, headerRow)

    -- Track do slider
    local trackBg = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 6),
        Position         = UDim2.new(0, 0, 1, -8),
        BackgroundColor3 = COLORS.Border,
        BorderSizePixel  = 0,
    }, container)
    RoundCorners(trackBg, 3)

    local fill = Create("Frame", {
        Size             = UDim2.new((default - min) / (max - min), 0, 1, 0),
        BackgroundColor3 = GetThemeColor(),
        BorderSizePixel  = 0,
    }, trackBg)
    RoundCorners(fill, 3)

    -- Thumb
    local thumbPos = (default - min) / (max - min)
    local thumb = Create("Frame", {
        Size             = UDim2.new(0, 14, 0, 14),
        Position         = UDim2.new(thumbPos, -7, 0.5, -7),
        BackgroundColor3 = COLORS.White,
        BorderSizePixel  = 0,
        ZIndex           = 3,
    }, trackBg)
    RoundCorners(thumb, 7)

    -- Interação com o slider
    local dragging = false

    local function UpdateSlider(inputX)
        local trackAbsPos  = trackBg.AbsolutePosition.X
        local trackAbsSize = trackBg.AbsoluteSize.X
        local rel = math.clamp((inputX - trackAbsPos) / trackAbsSize, 0, 1)
        local val = math.floor(min + rel * (max - min))

        STATE.SliderValues[label] = val
        valueLabel.Text = tostring(val) .. suffix
        fill.Size       = UDim2.new(rel, 0, 1, 0)
        thumb.Position  = UDim2.new(rel, -7, 0.5, -7)
        valueLabel.TextColor3 = GetThemeColor()
    end

    local sliderBtn = Create("TextButton", {
        Size             = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text             = "",
        ZIndex           = 4,
    }, trackBg)

    sliderBtn.MouseButton1Down:Connect(function(x, y)
        dragging = true
        UpdateSlider(x)
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            UpdateSlider(input.Position.X)
        end
        if dragging and input.UserInputType == Enum.UserInputType.Touch then
            UpdateSlider(input.Position.X)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or
           input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    -- Armazenar para atualizar tema
    if not UI.Sliders then UI.Sliders = {} end
    table.insert(UI.Sliders, { fill = fill, valueLabel = valueLabel, id = label })

    return container
end

-- Dropdown visual (placeholder)
local function CreateDropdown(parent, label, options, default, onChanged)
    default = default or options[1]
    STATE.DropdownValues[label] = default

    local container = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = COLORS.SurfaceLight,
        BorderSizePixel  = 0,
        ClipsDescendants = false,
    }, parent)
    RoundCorners(container, 8)

    local isOpen    = false
    local dropFrame = nil

    -- Label
    Create("TextLabel", {
        Size             = UDim2.new(0.5, 0, 1, 0),
        Position         = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text             = label,
        TextColor3       = COLORS.TextPrimary,
        TextSize         = 13,
        Font             = Enum.Font.GothamSemibold,
        TextXAlignment   = Enum.TextXAlignment.Left,
    }, container)

    -- Botão do valor selecionado
    local selectedBtn = Create("TextButton", {
        Size             = UDim2.new(0.45, 0, 0, 28),
        Position         = UDim2.new(0.53, 0, 0.5, -14),
        BackgroundColor3 = COLORS.Background,
        BorderSizePixel  = 0,
        Text             = default .. " ▾",
        TextColor3       = GetThemeColor(),
        TextSize         = 12,
        Font             = Enum.Font.GothamBold,
    }, container)
    RoundCorners(selectedBtn, 6)
    AddPadding(selectedBtn, 0, 0, 8, 8)

    selectedBtn.MouseButton1Click:Connect(function()
        isOpen = not isOpen

        if isOpen then
            -- Criar frame de dropdown
            dropFrame = Create("Frame", {
                Size             = UDim2.new(0.45, 0, 0, #options * 32 + 8),
                Position         = UDim2.new(0.53, 0, 1, 4),
                BackgroundColor3 = COLORS.Surface,
                BorderSizePixel  = 0,
                ZIndex           = 20,
            }, container)
            RoundCorners(dropFrame, 8)
            AddPadding(dropFrame, 4, 4, 4, 4)
            AddListLayout(dropFrame, 2)

            -- Sombra
            Create("UIStroke", {
                Color     = GetThemeColor(),
                Thickness = 1,
                Transparency = 0.7,
            }, dropFrame)

            for _, opt in ipairs(options) do
                local optBtn = Create("TextButton", {
                    Size             = UDim2.new(1, 0, 0, 28),
                    BackgroundColor3 = opt == STATE.DropdownValues[label]
                        and GetThemeColor() or COLORS.SurfaceLight,
                    BorderSizePixel  = 0,
                    Text             = opt,
                    TextColor3       = COLORS.TextPrimary,
                    TextSize         = 12,
                    Font             = Enum.Font.GothamSemibold,
                    ZIndex           = 21,
                }, dropFrame)
                RoundCorners(optBtn, 6)

                optBtn.MouseButton1Click:Connect(function()
                    STATE.DropdownValues[label] = opt
                    selectedBtn.Text            = opt .. " ▾"
                    selectedBtn.TextColor3      = GetThemeColor()

                    if onChanged then onChanged(opt) end
                    if dropFrame then dropFrame:Destroy(); dropFrame = nil end
                    isOpen = false
                end)

                AddHoverEffect(optBtn,
                    opt == STATE.DropdownValues[label] and GetThemeColor() or COLORS.SurfaceLight,
                    COLORS.Border)
            end

            -- Animar abertura
            dropFrame.BackgroundTransparency = 1
            QuickTween(dropFrame, 0.15, { BackgroundTransparency = 0 })
        else
            if dropFrame then
                QuickTween(dropFrame, 0.12, { BackgroundTransparency = 1 })
                task.delay(0.15, function()
                    if dropFrame and dropFrame.Parent then dropFrame:Destroy(); dropFrame = nil end
                end)
            end
        end
    end)

    return container
end

-- Seção separadora com título
local function CreateSection(parent, title)
    local section = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1,
    }, parent)

    local line = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 1),
        Position         = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = COLORS.Border,
        BorderSizePixel  = 0,
    }, section)

    -- Background branco atrás do texto
    local labelBg = Create("Frame", {
        Size             = UDim2.new(0, #title * 7.5 + 20, 1, 0),
        Position         = UDim2.new(0.5, -( (#title * 7.5 + 20) / 2 ), 0, 0),
        BackgroundColor3 = COLORS.Surface,
        BorderSizePixel  = 0,
    }, section)

    Create("TextLabel", {
        Size             = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text             = title,
        TextColor3       = GetThemeColor(),
        TextSize         = 11,
        Font             = Enum.Font.GothamBold,
        TextXAlignment   = Enum.TextXAlignment.Center,
    }, labelBg)

    return section
end

-- Botão de ação grande
local function CreateActionButton(parent, text, color, onClick)
    local btn = Create("TextButton", {
        Size             = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = color or GetThemeColor(),
        BorderSizePixel  = 0,
        Text             = text,
        TextColor3       = COLORS.White,
        TextSize         = 13,
        Font             = Enum.Font.GothamBold,
    }, parent)
    RoundCorners(btn, 8)

    local darker = Color3.new(
        math.clamp((color or GetThemeColor()).R * 0.75, 0, 1),
        math.clamp((color or GetThemeColor()).G * 0.75, 0, 1),
        math.clamp((color or GetThemeColor()).B * 0.75, 0, 1)
    )
    AddHoverEffect(btn, color or GetThemeColor(), darker)
    AddClickEffect(btn)

    if onClick then
        btn.MouseButton1Click:Connect(onClick)
    end

    return btn
end

-- Linha de informação de perfil
local function CreateInfoRow(parent, key, value)
    local row = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = COLORS.SurfaceLight,
        BorderSizePixel  = 0,
    }, parent)
    RoundCorners(row, 8)
    AddPadding(row, 0, 0, 12, 12)

    Create("TextLabel", {
        Size             = UDim2.new(0.4, 0, 1, 0),
        BackgroundTransparency = 1,
        Text             = key,
        TextColor3       = COLORS.TextMuted,
        TextSize         = 12,
        Font             = Enum.Font.Gotham,
        TextXAlignment   = Enum.TextXAlignment.Left,
    }, row)

    Create("TextLabel", {
        Size             = UDim2.new(0.6, 0, 1, 0),
        Position         = UDim2.new(0.4, 0, 0, 0),
        BackgroundTransparency = 1,
        Text             = value,
        TextColor3       = COLORS.TextPrimary,
        TextSize         = 12,
        Font             = Enum.Font.GothamBold,
        TextXAlignment   = Enum.TextXAlignment.Right,
    }, row)

    return row
end

-- Radio Button group visual
local function CreateRadioGroup(parent, label, options, default)
    local container = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = COLORS.SurfaceLight,
        BorderSizePixel  = 0,
    }, parent)
    RoundCorners(container, 8)
    AddPadding(container, 0, 0, 12, 12)

    Create("TextLabel", {
        Size             = UDim2.new(0.35, 0, 1, 0),
        BackgroundTransparency = 1,
        Text             = label,
        TextColor3       = COLORS.TextPrimary,
        TextSize         = 12,
        Font             = Enum.Font.GothamSemibold,
        TextXAlignment   = Enum.TextXAlignment.Left,
    }, container)

    local selected = default or options[1]
    local btns = {}

    local optWidth = 0.63 / #options
    for i, opt in ipairs(options) do
        local isActive = opt == selected
        local optBtn = Create("TextButton", {
            Size             = UDim2.new(0, 0, 0, 28),
            Position         = UDim2.new(0.36 + (i - 1) * optWidth, 0, 0.5, -14),
            AutomaticSize    = Enum.AutomaticSize.X,
            BackgroundColor3 = isActive and GetThemeColor() or COLORS.Background,
            BorderSizePixel  = 0,
            Text             = "  " .. opt .. "  ",
            TextColor3       = isActive and COLORS.White or COLORS.TextSecondary,
            TextSize         = 11,
            Font             = Enum.Font.GothamBold,
        }, container)
        RoundCorners(optBtn, 6)
        table.insert(btns, { btn = optBtn, opt = opt })

        optBtn.MouseButton1Click:Connect(function()
            selected = opt
            for _, b in ipairs(btns) do
                QuickTween(b.btn, 0.15, {
                    BackgroundColor3 = b.opt == selected and GetThemeColor() or COLORS.Background,
                    TextColor3       = b.opt == selected and COLORS.White or COLORS.TextSecondary,
                })
            end
        end)
    end

    return container
end

-- ╔══════════════════════════════════════════════════════════════╗
-- ║                     THEME SYSTEM                             ║
-- ╚══════════════════════════════════════════════════════════════╝

local function ApplyTheme(themeName)
    if not THEMES[themeName] then return end
    STATE.ThemeColor = themeName
    local primary = THEMES[themeName].Primary

    -- Atualizar toggles
    if UI.Toggles then
        for _, t in ipairs(UI.Toggles) do
            if STATE.ToggleStates[t.id] then
                t.track.BackgroundColor3 = primary
            end
        end
    end

    -- Atualizar sliders
    if UI.Sliders then
        for _, s in ipairs(UI.Sliders) do
            s.fill.BackgroundColor3       = primary
            s.valueLabel.TextColor3       = primary
        end
    end

    -- Atualizar header
    if UI.Header then
        QuickTween(UI.Header, 0.3, { BackgroundColor3 = primary })
    end
    if UI.HeaderLine then
        QuickTween(UI.HeaderLine, 0.3, { BackgroundColor3 = primary })
    end

    -- Atualizar sidebar
    if UI.ActiveTabBtn then
        QuickTween(UI.ActiveTabBtn, 0.3, { BackgroundColor3 = primary })
    end

    -- Atualizar botão flutuante
    if UI.FloatingBtn then
        QuickTween(UI.FloatingBtn, 0.3, { BackgroundColor3 = primary })
    end

    -- Notificação de tema
    if UI.MainWindow then
        ShowNotification(UI.MainWindow, "Tema alterado: " .. themeName, "success", 2)
    end
end

-- ╔══════════════════════════════════════════════════════════════╗
-- ║                    LOADING SCREEN                            ║
-- ╚══════════════════════════════════════════════════════════════╝

local function CreateLoadingScreen(screenGui)
    local loadingFrame = Create("Frame", {
        Size             = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = COLORS.Background,
        BorderSizePixel  = 0,
        ZIndex           = 50,
    }, screenGui)

    -- Gradiente sutil
    local grad = Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0,   Color3.fromRGB(8,  8,  10)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(18, 5,  5)),
            ColorSequenceKeypoint.new(1,   Color3.fromRGB(8,  8,  10)),
        }),
        Rotation = 135,
    }, loadingFrame)

    -- Logo / nome
    local logoContainer = Create("Frame", {
        Size             = UDim2.new(0, 260, 0, 120),
        Position         = UDim2.new(0.5, -130, 0.35, -60),
        BackgroundTransparency = 1,
        ZIndex           = 51,
    }, loadingFrame)

    -- Linha decorativa superior
    local lineTop = Create("Frame", {
        Size             = UDim2.new(0, 60, 0, 2),
        Position         = UDim2.new(0.5, -30, 0, 0),
        BackgroundColor3 = GetThemeColor(),
        BorderSizePixel  = 0,
        ZIndex           = 51,
    }, logoContainer)

    -- Nome principal
    local titleLabel = Create("TextLabel", {
        Size             = UDim2.new(1, 0, 0, 60),
        Position         = UDim2.new(0, 0, 0, 12),
        BackgroundTransparency = 1,
        Text             = "FFH4X ZZ",
        TextColor3       = COLORS.White,
        TextSize         = 36,
        Font             = Enum.Font.GothamBlack,
        TextXAlignment   = Enum.TextXAlignment.Center,
        ZIndex           = 51,
    }, logoContainer)

    -- Subtítulo
    local subLabel = Create("TextLabel", {
        Size             = UDim2.new(1, 0, 0, 24),
        Position         = UDim2.new(0, 0, 0, 70),
        BackgroundTransparency = 1,
        Text             = "by OBITO ZZ",
        TextColor3       = COLORS.TextMuted,
        TextSize         = 13,
        Font             = Enum.Font.GothamBold,
        TextXAlignment   = Enum.TextXAlignment.Center,
        ZIndex           = 51,
    }, logoContainer)

    -- Loading label
    local loadLabel = Create("TextLabel", {
        Size             = UDim2.new(0, 200, 0, 24),
        Position         = UDim2.new(0.5, -100, 0.62, 0),
        BackgroundTransparency = 1,
        Text             = "Loading...",
        TextColor3       = COLORS.TextSecondary,
        TextSize         = 12,
        Font             = Enum.Font.Gotham,
        TextXAlignment   = Enum.TextXAlignment.Center,
        ZIndex           = 51,
    }, loadingFrame)

    -- Progress bar container
    local barBg = Create("Frame", {
        Size             = UDim2.new(0, 240, 0, 4),
        Position         = UDim2.new(0.5, -120, 0.68, 0),
        BackgroundColor3 = COLORS.SurfaceLight,
        BorderSizePixel  = 0,
        ZIndex           = 51,
    }, loadingFrame)
    RoundCorners(barBg, 2)

    local barFill = Create("Frame", {
        Size             = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = GetThemeColor(),
        BorderSizePixel  = 0,
        ZIndex           = 52,
    }, barBg)
    RoundCorners(barFill, 2)

    -- Percentual
    local percentLabel = Create("TextLabel", {
        Size             = UDim2.new(0, 240, 0, 20),
        Position         = UDim2.new(0.5, -120, 0.72, 0),
        BackgroundTransparency = 1,
        Text             = "0%",
        TextColor3       = GetThemeColor(),
        TextSize         = 11,
        Font             = Enum.Font.GothamBold,
        TextXAlignment   = Enum.TextXAlignment.Center,
        ZIndex           = 51,
    }, loadingFrame)

    -- Animação de entrada
    loadingFrame.BackgroundTransparency = 1
    logoContainer.Position = UDim2.new(0.5, -130, 0.35, -40)

    QuickTween(loadingFrame, 0.5, { BackgroundTransparency = 0 })
    QuickTween(logoContainer, 0.6, { Position = UDim2.new(0.5, -130, 0.35, -60) }, Enum.EasingStyle.Back)

    -- Preencher barra progressivamente
    local loadingSteps = {
        { pct = 0.15, label = "Inicializando..." },
        { pct = 0.35, label = "Carregando módulos..." },
        { pct = 0.55, label = "Preparando interface..." },
        { pct = 0.75, label = "Verificando assets..." },
        { pct = 0.90, label = "Quase lá..." },
        { pct = 1.00, label = "Pronto!" },
    }

    local stepIdx = 0
    local function NextStep()
        stepIdx = stepIdx + 1
        if stepIdx > #loadingSteps then return end
        local step = loadingSteps[stepIdx]
        QuickTween(barFill, 0.4, { Size = UDim2.new(step.pct, 0, 1, 0) })
        percentLabel.Text = math.floor(step.pct * 100) .. "%"
        loadLabel.Text    = step.label
        if stepIdx < #loadingSteps then
            task.delay(0.4, NextStep)
        end
    end

    task.delay(0.4, NextStep)

    return loadingFrame, barFill, percentLabel
end

-- ╔══════════════════════════════════════════════════════════════╗
-- ║                     LOGIN SCREEN                             ║
-- ╚══════════════════════════════════════════════════════════════╝

local function CreateLoginScreen(screenGui, onSuccess)
    local loginFrame = Create("Frame", {
        Size             = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = COLORS.Background,
        BorderSizePixel  = 0,
        ZIndex           = 40,
        Visible          = false,
    }, screenGui)

    -- Fundo com gradiente
    Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0,   Color3.fromRGB(8,  4,  4)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(15, 5,  5)),
            ColorSequenceKeypoint.new(1,   Color3.fromRGB(5,  5,  8)),
        }),
        Rotation = 120,
    }, loginFrame)

    -- Painel de login centralizado
    local panel = Create("Frame", {
        Size             = UDim2.new(0, 300, 0, 360),
        Position         = UDim2.new(0.5, -150, 0.5, -180),
        BackgroundColor3 = COLORS.Surface,
        BorderSizePixel  = 0,
        ZIndex           = 41,
    }, loginFrame)
    RoundCorners(panel, 16)

    -- Borda sutil
    Create("UIStroke", {
        Color     = GetThemeColor(),
        Thickness = 1,
        Transparency = 0.6,
    }, panel)

    -- Header do painel de login (vermelho)
    local loginHeader = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 80),
        BackgroundColor3 = GetThemeColor(),
        BorderSizePixel  = 0,
        ZIndex           = 42,
    }, panel)
    Create("UICorner", { CornerRadius = UDim.new(0, 16) }, loginHeader)

    -- Cortar cantos inferiores do header
    Create("Frame", {
        Size             = UDim2.new(1, 0, 0.5, 0),
        Position         = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = GetThemeColor(),
        BorderSizePixel  = 0,
        ZIndex           = 42,
    }, loginHeader)

    -- Título no header
    Create("TextLabel", {
        Size             = UDim2.new(1, 0, 0, 36),
        Position         = UDim2.new(0, 0, 0, 12),
        BackgroundTransparency = 1,
        Text             = "FFH4X ZZ",
        TextColor3       = COLORS.White,
        TextSize         = 26,
        Font             = Enum.Font.GothamBlack,
        TextXAlignment   = Enum.TextXAlignment.Center,
        ZIndex           = 43,
    }, loginHeader)

    Create("TextLabel", {
        Size             = UDim2.new(1, 0, 0, 20),
        Position         = UDim2.new(0, 0, 0, 50),
        BackgroundTransparency = 1,
        Text             = "Criador: OBITO ZZ",
        TextColor3       = Color3.fromRGB(255, 180, 180),
        TextSize         = 12,
        Font             = Enum.Font.GothamBold,
        TextXAlignment   = Enum.TextXAlignment.Center,
        ZIndex           = 43,
    }, loginHeader)

    -- Ícone de cadeado decorativo
    Create("TextLabel", {
        Size             = UDim2.new(0, 40, 0, 40),
        Position         = UDim2.new(0.5, -20, 1, -20),
        BackgroundColor3 = COLORS.Surface,
        BorderSizePixel  = 0,
        Text             = "🔑",
        TextSize         = 20,
        Font             = Enum.Font.Gotham,
        TextXAlignment   = Enum.TextXAlignment.Center,
        TextYAlignment   = Enum.TextYAlignment.Center,
        ZIndex           = 44,
    }, panel)
    RoundCorners(panel:FindFirstChildOfClass("TextLabel"), 20)

    -- Corpo do login
    local body = Create("Frame", {
        Size             = UDim2.new(1, 0, 1, -100),
        Position         = UDim2.new(0, 0, 0, 100),
        BackgroundTransparency = 1,
        ZIndex           = 42,
    }, panel)
    AddPadding(body, 30, 20, 20, 20)

    local bodyLayout = AddListLayout(body, 14)

    -- Label key
    Create("TextLabel", {
        Size             = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        Text             = "Digite sua Key de acesso",
        TextColor3       = COLORS.TextSecondary,
        TextSize         = 12,
        Font             = Enum.Font.GothamBold,
        TextXAlignment   = Enum.TextXAlignment.Left,
        ZIndex           = 43,
    }, body)

    -- Campo de key
    local keyBox = Create("TextBox", {
        Size             = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = COLORS.Background,
        BorderSizePixel  = 0,
        Text             = "",
        PlaceholderText  = "Key aqui...",
        PlaceholderColor3 = COLORS.TextMuted,
        TextColor3       = COLORS.White,
        TextSize         = 14,
        Font             = Enum.Font.GothamBold,
        TextXAlignment   = Enum.TextXAlignment.Center,
        ZIndex           = 43,
    }, body)
    RoundCorners(keyBox, 8)
    Create("UIStroke", {
        Color     = COLORS.Border,
        Thickness = 1,
    }, keyBox)

    -- Foco no campo
    keyBox.Focused:Connect(function()
        QuickTween(keyBox:FindFirstChildOfClass("UIStroke"), 0.2, { Color = GetThemeColor() })
    end)
    keyBox.FocusLost:Connect(function()
        QuickTween(keyBox:FindFirstChildOfClass("UIStroke"), 0.2, { Color = COLORS.Border })
    end)

    -- Mensagem de erro
    local errorLabel = Create("TextLabel", {
        Size             = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        Text             = "",
        TextColor3       = COLORS.Error,
        TextSize         = 11,
        Font             = Enum.Font.GothamBold,
        TextXAlignment   = Enum.TextXAlignment.Center,
        ZIndex           = 43,
    }, body)

    -- Botão ENTRAR
    local enterBtn = Create("TextButton", {
        Size             = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = GetThemeColor(),
        BorderSizePixel  = 0,
        Text             = "⚡  ENTRAR",
        TextColor3       = COLORS.White,
        TextSize         = 14,
        Font             = Enum.Font.GothamBlack,
        ZIndex           = 43,
    }, body)
    RoundCorners(enterBtn, 8)
    AddHoverEffect(enterBtn, GetThemeColor(), GetThemeSecondary())
    AddClickEffect(enterBtn)

    enterBtn.MouseButton1Click:Connect(function()
        local key = keyBox.Text:match("^%s*(.-)%s*$") -- trim
        if key == CONFIG.KEY then
            errorLabel.Text = ""
            -- Animação de sucesso
            QuickTween(panel, 0.4, { BackgroundColor3 = Color3.fromRGB(10, 30, 10) }, Enum.EasingStyle.Quad)
            errorLabel.Text      = "✔  Acesso autorizado!"
            errorLabel.TextColor3 = COLORS.Success

            task.delay(0.6, function()
                -- Fade out login
                QuickTween(loginFrame, 0.4, { BackgroundTransparency = 1 })
                task.delay(0.45, function()
                    loginFrame.Visible = false
                    if onSuccess then onSuccess() end
                end)
            end)
        else
            -- Animação de erro
            QuickTween(panel, 0.1, { Position = UDim2.new(0.5, -140, 0.5, -180) })
            task.delay(0.1, function() QuickTween(panel, 0.1, { Position = UDim2.new(0.5, -155, 0.5, -180) }) end)
            task.delay(0.2, function() QuickTween(panel, 0.1, { Position = UDim2.new(0.5, -145, 0.5, -180) }) end)
            task.delay(0.3, function() QuickTween(panel, 0.15, { Position = UDim2.new(0.5, -150, 0.5, -180) }) end)

            errorLabel.Text       = "✗  Key incorreta! Tente novamente."
            errorLabel.TextColor3 = COLORS.Error
            keyBox.Text           = ""
        end
    end)

    -- Footer
    Create("TextLabel", {
        Size             = UDim2.new(1, -40, 0, 24),
        Position         = UDim2.new(0, 20, 1, -30),
        BackgroundTransparency = 1,
        Text             = "FFH4X ZZ  ·  " .. CONFIG.VERSION,
        TextColor3       = COLORS.TextMuted,
        TextSize         = 10,
        Font             = Enum.Font.Gotham,
        TextXAlignment   = Enum.TextXAlignment.Center,
        ZIndex           = 42,
    }, panel)

    return loginFrame
end

-- ╔══════════════════════════════════════════════════════════════╗
-- ║                       MAIN WINDOW                            ║
-- ╚══════════════════════════════════════════════════════════════╝

local function CreateMainWindow(screenGui)
    -- Container principal do painel
    local window = Create("Frame", {
        Size             = UDim2.new(0, 380, 0, 480),
        Position         = UDim2.new(0.5, -210, 0.5, -240),
        BackgroundColor3 = COLORS.Background,
        BorderSizePixel  = 0,
        Visible          = false,
        ZIndex           = 10,
    }, screenGui)
    RoundCorners(window, 14)

    -- Sombra externa
    local shadow = Create("Frame", {
        Size             = UDim2.new(1, 20, 1, 20),
        Position         = UDim2.new(0, -10, 0, 8),
        BackgroundColor3 = COLORS.Black,
        BackgroundTransparency = 0.6,
        BorderSizePixel  = 0,
        ZIndex           = 9,
    }, screenGui)
    RoundCorners(shadow, 18)

    UI.MainWindow = window

    -- ═══ HEADER ════════════════════════════════════════════════
    local header = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 52),
        BackgroundColor3 = GetThemeColor(),
        BorderSizePixel  = 0,
        ZIndex           = 11,
    }, window)
    Create("UICorner", { CornerRadius = UDim.new(0, 14) }, header)
    -- Cortar cantos inferiores do header
    Create("Frame", {
        Size             = UDim2.new(1, 0, 0.5, 0),
        Position         = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = GetThemeColor(),
        BorderSizePixel  = 0,
        ZIndex           = 11,
    }, header)

    UI.Header = header

    -- Título do header
    Create("TextLabel", {
        Size             = UDim2.new(1, -80, 1, 0),
        Position         = UDim2.new(0, 16, 0, 0),
        BackgroundTransparency = 1,
        Text             = "⚡ NIGHT - FFH4X",
        TextColor3       = COLORS.White,
        TextSize         = 16,
        Font             = Enum.Font.GothamBlack,
        TextXAlignment   = Enum.TextXAlignment.Left,
        ZIndex           = 12,
    }, header)

    -- Versão
    Create("TextLabel", {
        Size             = UDim2.new(0, 40, 1, 0),
        Position         = UDim2.new(0.5, -20, 0, 0),
        BackgroundTransparency = 1,
        Text             = CONFIG.VERSION,
        TextColor3       = Color3.fromRGB(255, 180, 180),
        TextSize         = 10,
        Font             = Enum.Font.GothamBold,
        TextXAlignment   = Enum.TextXAlignment.Center,
        ZIndex           = 12,
    }, header)

    -- Botão minimizar
    local minimizeBtn = Create("TextButton", {
        Size             = UDim2.new(0, 30, 0, 30),
        Position         = UDim2.new(1, -72, 0.5, -15),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.85,
        BorderSizePixel  = 0,
        Text             = "—",
        TextColor3       = COLORS.White,
        TextSize         = 14,
        Font             = Enum.Font.GothamBlack,
        ZIndex           = 13,
    }, header)
    RoundCorners(minimizeBtn, 6)

    -- Botão fechar / esconder
    local closeBtn = Create("TextButton", {
        Size             = UDim2.new(0, 30, 0, 30),
        Position         = UDim2.new(1, -38, 0.5, -15),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.75,
        BorderSizePixel  = 0,
        Text             = "✕",
        TextColor3       = COLORS.White,
        TextSize         = 14,
        Font             = Enum.Font.GothamBlack,
        ZIndex           = 13,
    }, header)
    RoundCorners(closeBtn, 6)

    -- Linha divisória abaixo do header
    local headerLine = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 2),
        Position         = UDim2.new(0, 0, 0, 52),
        BackgroundColor3 = GetThemeColor(),
        BorderSizePixel  = 0,
        ZIndex           = 11,
    }, window)
    UI.HeaderLine = headerLine

    -- ═══ SIDEBAR ═══════════════════════════════════════════════
    local sidebar = Create("Frame", {
        Size             = UDim2.new(0, 64, 1, -56),
        Position         = UDim2.new(0, 0, 0, 56),
        BackgroundColor3 = COLORS.Surface,
        BorderSizePixel  = 0,
        ZIndex           = 11,
    }, window)

    -- Separador lateral
    Create("Frame", {
        Size             = UDim2.new(0, 1, 1, 0),
        Position         = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = COLORS.Border,
        BorderSizePixel  = 0,
        ZIndex           = 12,
    }, sidebar)

    local sidebarLayout = Create("UIListLayout", {
        Padding             = UDim.new(0, 6),
        FillDirection       = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment   = Enum.VerticalAlignment.Top,
        SortOrder           = Enum.SortOrder.LayoutOrder,
    }, sidebar)
    AddPadding(sidebar, 10, 10, 6, 6)

    -- Definição das abas
    local tabs = {
        { id = "AIM",     icon = "🎯", label = "AIM"  },
        { id = "VISUAL",  icon = "👁",  label = "ESP"  },
        { id = "CONFIG",  icon = "⚙",  label = "CFG"  },
        { id = "PROFILE", icon = "👤", label = "PROF" },
    }

    local tabButtons = {}
    local contentFrames = {}

    -- ═══ CONTENT AREA ══════════════════════════════════════════
    local contentArea = Create("Frame", {
        Size             = UDim2.new(1, -66, 1, -58),
        Position         = UDim2.new(0, 66, 0, 56),
        BackgroundTransparency = 1,
        ZIndex           = 11,
        ClipsDescendants = true,
    }, window)

    -- ═══ TAB BUTTONS ═══════════════════════════════════════════
    local function SwitchTab(targetId)
        for _, tf in pairs(contentFrames) do
            tf.Visible = false
        end
        contentFrames[targetId].Visible = true

        for _, tb in pairs(tabButtons) do
            local isActive = tb.id == targetId
            QuickTween(tb.frame, 0.2, {
                BackgroundColor3 = isActive and GetThemeColor() or COLORS.SurfaceLight,
            })
            tb.icon.TextColor3  = isActive and COLORS.White or COLORS.TextMuted
            tb.label.TextColor3 = isActive and COLORS.White or COLORS.TextMuted
        end

        STATE.CurrentTab = targetId

        -- Guardar botão ativo para atualização de tema
        for _, tb in pairs(tabButtons) do
            if tb.id == targetId then
                UI.ActiveTabBtn = tb.frame
            end
        end
    end

    for i, tab in ipairs(tabs) do
        local isActive = tab.id == STATE.CurrentTab

        local tabBtn = Create("TextButton", {
            Size             = UDim2.new(1, 0, 0, 52),
            BackgroundColor3 = isActive and GetThemeColor() or COLORS.SurfaceLight,
            BorderSizePixel  = 0,
            Text             = "",
            ZIndex           = 12,
        }, sidebar)
        RoundCorners(tabBtn, 10)

        local iconLabel = Create("TextLabel", {
            Size             = UDim2.new(1, 0, 0, 26),
            Position         = UDim2.new(0, 0, 0, 6),
            BackgroundTransparency = 1,
            Text             = tab.icon,
            TextColor3       = isActive and COLORS.White or COLORS.TextMuted,
            TextSize         = 20,
            Font             = Enum.Font.Gotham,
            TextXAlignment   = Enum.TextXAlignment.Center,
            ZIndex           = 13,
        }, tabBtn)

        local tabLabel = Create("TextLabel", {
            Size             = UDim2.new(1, 0, 0, 14),
            Position         = UDim2.new(0, 0, 0, 32),
            BackgroundTransparency = 1,
            Text             = tab.label,
            TextColor3       = isActive and COLORS.White or COLORS.TextMuted,
            TextSize         = 9,
            Font             = Enum.Font.GothamBold,
            TextXAlignment   = Enum.TextXAlignment.Center,
            ZIndex           = 13,
        }, tabBtn)

        tabButtons[tab.id] = { frame = tabBtn, icon = iconLabel, label = tabLabel, id = tab.id }

        if isActive then UI.ActiveTabBtn = tabBtn end

        tabBtn.MouseButton1Click:Connect(function()
            SwitchTab(tab.id)
        end)

        AddHoverEffect(tabBtn,
            isActive and GetThemeColor() or COLORS.SurfaceLight,
            isActive and GetThemeSecondary() or COLORS.Border)
    end

    -- ╔════════════════════════════════════════════════════════╗
    -- ║                    ABA AIM                              ║
    -- ╚════════════════════════════════════════════════════════╝
    local aimFrame = Create("ScrollingFrame", {
        Size             = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel  = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = GetThemeColor(),
        CanvasSize        = UDim2.new(0, 0, 0, 0),
        ZIndex            = 12,
        Visible           = STATE.CurrentTab == "AIM",
    }, contentArea)
    contentFrames["AIM"] = aimFrame

    local aimContent = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 0),
        AutomaticSize    = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex           = 12,
    }, aimFrame)
    AddListLayout(aimContent, 6)
    AddPadding(aimContent, 10, 10, 10, 10)

    -- Seção: Configurações Principais
    CreateSection(aimContent, "⚡ CONFIGURAÇÕES")

    CreateToggle(aimContent, "Ativar Funções", false)
    CreateToggle(aimContent, "Aimbot Rage", false)
    CreateToggle(aimContent, "Exibir FOV", false)
    CreateToggle(aimContent, "Aimbot Legit", false)

    CreateSection(aimContent, "📐 FOV & ALCANCE")

    CreateSlider(aimContent, "FOV", 0, 360, 90, "°")

    CreateSection(aimContent, "🎯 ALVO")

    CreateDropdown(aimContent, "Parte do Corpo", { "Cabeça", "Tronco", "Aleatório" }, "Cabeça")

    -- Row: Puxada label
    local puxadaRow = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = COLORS.SurfaceLight,
        BorderSizePixel  = 0,
    }, aimContent)
    RoundCorners(puxadaRow, 8)
    AddPadding(puxadaRow, 0, 0, 12, 12)

    Create("TextLabel", {
        Size             = UDim2.new(0.5, 0, 1, 0),
        BackgroundTransparency = 1,
        Text             = "Puxada",
        TextColor3       = COLORS.TextSecondary,
        TextSize         = 13,
        Font             = Enum.Font.GothamSemibold,
        TextXAlignment   = Enum.TextXAlignment.Left,
    }, puxadaRow)
    Create("TextLabel", {
        Size             = UDim2.new(0.5, 0, 1, 0),
        Position         = UDim2.new(0.5, 0, 0, 0),
        BackgroundTransparency = 1,
        Text             = "[ Placeholder ]",
        TextColor3       = GetThemeColor(),
        TextSize         = 12,
        Font             = Enum.Font.GothamBold,
        TextXAlignment   = Enum.TextXAlignment.Right,
    }, puxadaRow)

    CreateSection(aimContent, "🔫 TIPO DE AIMBOT")

    CreateRadioGroup(aimContent, "Tipo", { "Ao Olhar", "Ao Atirar" }, "Ao Olhar")

    CreateSection(aimContent, "🧱 WALL CHECK")

    CreateToggle(aimContent, "Visível (Wall Check)", false)

    -- Atualizar canvas size
    aimContent:GetPropertyChangedSignal("AbsoluteContentSize"):Wait()
    task.defer(function()
        aimFrame.CanvasSize = UDim2.new(0, 0, 0, aimContent.AbsoluteContentSize.Y + 20)
        aimContent:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            aimFrame.CanvasSize = UDim2.new(0, 0, 0, aimContent.AbsoluteContentSize.Y + 20)
        end)
    end)

    -- ╔════════════════════════════════════════════════════════╗
    -- ║                   ABA VISUAL / ESP                      ║
    -- ╚════════════════════════════════════════════════════════╝
    local visualFrame = Create("ScrollingFrame", {
        Size             = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel  = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = GetThemeColor(),
        CanvasSize        = UDim2.new(0, 0, 0, 0),
        ZIndex            = 12,
        Visible           = false,
    }, contentArea)
    contentFrames["VISUAL"] = visualFrame

    local visualContent = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 0),
        AutomaticSize    = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex           = 12,
    }, visualFrame)
    AddListLayout(visualContent, 6)
    AddPadding(visualContent, 10, 10, 10, 10)

    CreateSection(visualContent, "👁 ESP VISUAL")

    CreateToggle(visualContent, "ESP Linha", false)
    CreateDropdown(visualContent, "Tipo da Linha", { "Cima", "Centro", "Base" }, "Centro")
    CreateToggle(visualContent, "ESP Caixa", false)
    CreateDropdown(visualContent, "Tipo da Caixa", { "Quadrado", "Canto", "Full" }, "Quadrado")

    CreateSection(visualContent, "🦴 DETALHES")

    CreateToggle(visualContent, "ESP Esqueleto", false)
    CreateToggle(visualContent, "ESP Vida", false)
    CreateToggle(visualContent, "ESP Nome", false)

    task.defer(function()
        visualFrame.CanvasSize = UDim2.new(0, 0, 0, visualContent.AbsoluteContentSize.Y + 20)
        visualContent:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            visualFrame.CanvasSize = UDim2.new(0, 0, 0, visualContent.AbsoluteContentSize.Y + 20)
        end)
    end)

    -- ╔════════════════════════════════════════════════════════╗
    -- ║                    ABA CONFIG                            ║
    -- ╚════════════════════════════════════════════════════════╝
    local configFrame = Create("ScrollingFrame", {
        Size             = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel  = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = GetThemeColor(),
        CanvasSize        = UDim2.new(0, 0, 0, 0),
        ZIndex            = 12,
        Visible           = false,
    }, contentArea)
    contentFrames["CONFIG"] = configFrame

    local configContent = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 0),
        AutomaticSize    = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex           = 12,
    }, configFrame)
    AddListLayout(configContent, 6)
    AddPadding(configContent, 10, 10, 10, 10)

    -- Aviso
    local warnBox = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 50),
        BackgroundColor3 = Color3.fromRGB(40, 20, 10),
        BorderSizePixel  = 0,
    }, configContent)
    RoundCorners(warnBox, 8)
    Create("UIStroke", { Color = COLORS.Warning, Thickness = 1, Transparency = 0.5 }, warnBox)
    AddPadding(warnBox, 8, 8, 12, 12)

    Create("TextLabel", {
        Size             = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text             = "⚠️  Funções em desenvolvimento\nEm breve disponíveis",
        TextColor3       = COLORS.Warning,
        TextSize         = 12,
        Font             = Enum.Font.GothamBold,
        TextXAlignment   = Enum.TextXAlignment.Center,
        TextWrapped      = true,
    }, warnBox)

    CreateSection(configContent, "🚧 FUNÇÕES FUTURAS")

    CreateToggle(configContent, "Aim Silent", false)
    CreateToggle(configContent, "AimKill", false)
    CreateToggle(configContent, "Speed Hack", false)
    CreateToggle(configContent, "TP Player", false)
    CreateToggle(configContent, "Hitbox (2.1)", false)

    CreateSection(configContent, "🎨 COR DO PAINEL")

    -- Botões de tema
    local themeRow = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 52),
        BackgroundColor3 = COLORS.SurfaceLight,
        BorderSizePixel  = 0,
    }, configContent)
    RoundCorners(themeRow, 8)
    AddPadding(themeRow, 10, 10, 10, 10)

    local themeLayout = Create("UIListLayout", {
        Padding          = UDim.new(0, 8),
        FillDirection    = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment   = Enum.VerticalAlignment.Center,
    }, themeRow)

    local themeColors = {
        { name = "Red",    color = THEMES.Red.Primary,    label = "🔴" },
        { name = "Blue",   color = THEMES.Blue.Primary,   label = "🔵" },
        { name = "Purple", color = THEMES.Purple.Primary, label = "🟣" },
        { name = "Green",  color = THEMES.Green.Primary,  label = "🟢" },
    }

    for _, tc in ipairs(themeColors) do
        local themeBtn = Create("TextButton", {
            Size             = UDim2.new(0, 52, 0, 32),
            BackgroundColor3 = tc.color,
            BorderSizePixel  = 0,
            Text             = tc.label .. " " .. tc.name,
            TextColor3       = COLORS.White,
            TextSize         = 10,
            Font             = Enum.Font.GothamBold,
        }, themeRow)
        RoundCorners(themeBtn, 8)

        if tc.name == STATE.ThemeColor then
            Create("UIStroke", { Color = COLORS.White, Thickness = 2 }, themeBtn)
        end

        themeBtn.MouseButton1Click:Connect(function()
            ApplyTheme(tc.name)

            -- Atualizar borda ativa
            for _, btn in ipairs(themeRow:GetChildren()) do
                if btn:IsA("TextButton") then
                    local stroke = btn:FindFirstChildOfClass("UIStroke")
                    if stroke then stroke:Destroy() end
                end
            end
            Create("UIStroke", { Color = COLORS.White, Thickness = 2 }, themeBtn)
        end)

        local darker = Color3.new(
            math.clamp(tc.color.R * 0.8, 0, 1),
            math.clamp(tc.color.G * 0.8, 0, 1),
            math.clamp(tc.color.B * 0.8, 0, 1)
        )
        AddHoverEffect(themeBtn, tc.color, darker)
    end

    task.defer(function()
        configFrame.CanvasSize = UDim2.new(0, 0, 0, configContent.AbsoluteContentSize.Y + 20)
        configContent:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            configFrame.CanvasSize = UDim2.new(0, 0, 0, configContent.AbsoluteContentSize.Y + 20)
        end)
    end)

    -- ╔════════════════════════════════════════════════════════╗
    -- ║                   ABA PROFILE                            ║
    -- ╚════════════════════════════════════════════════════════╝
    local profileFrame = Create("ScrollingFrame", {
        Size             = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel  = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = GetThemeColor(),
        CanvasSize        = UDim2.new(0, 0, 0, 0),
        ZIndex            = 12,
        Visible           = false,
    }, contentArea)
    contentFrames["PROFILE"] = profileFrame

    local profileContent = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 0),
        AutomaticSize    = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex           = 12,
    }, profileFrame)
    AddListLayout(profileContent, 8)
    AddPadding(profileContent, 10, 10, 10, 10)

    -- Avatar placeholder
    local avatarBox = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 80),
        BackgroundColor3 = COLORS.SurfaceLight,
        BorderSizePixel  = 0,
    }, profileContent)
    RoundCorners(avatarBox, 12)

    local avatarCircle = Create("Frame", {
        Size             = UDim2.new(0, 56, 0, 56),
        Position         = UDim2.new(0, 12, 0.5, -28),
        BackgroundColor3 = GetThemeColor(),
        BorderSizePixel  = 0,
    }, avatarBox)
    RoundCorners(avatarCircle, 28)

    Create("TextLabel", {
        Size             = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text             = "IJ",
        TextColor3       = COLORS.White,
        TextSize         = 22,
        Font             = Enum.Font.GothamBlack,
        TextXAlignment   = Enum.TextXAlignment.Center,
    }, avatarCircle)

    Create("TextLabel", {
        Size             = UDim2.new(1, -84, 0, 26),
        Position         = UDim2.new(0, 80, 0, 14),
        BackgroundTransparency = 1,
        Text             = CONFIG.PROFILE_USER,
        TextColor3       = COLORS.TextPrimary,
        TextSize         = 14,
        Font             = Enum.Font.GothamBlack,
        TextXAlignment   = Enum.TextXAlignment.Left,
    }, avatarBox)

    Create("TextLabel", {
        Size             = UDim2.new(1, -84, 0, 20),
        Position         = UDim2.new(0, 80, 0, 40),
        BackgroundTransparency = 1,
        Text             = "ID: " .. CONFIG.PROFILE_ID,
        TextColor3       = COLORS.TextMuted,
        TextSize         = 11,
        Font             = Enum.Font.Gotham,
        TextXAlignment   = Enum.TextXAlignment.Left,
    }, avatarBox)

    CreateSection(profileContent, "ℹ️ INFORMAÇÕES")

    CreateInfoRow(profileContent, "Usuário", CONFIG.PROFILE_USER)
    CreateInfoRow(profileContent, "ID",      CONFIG.PROFILE_ID)
    CreateInfoRow(profileContent, "Versão",  CONFIG.VERSION)

    CreateSection(profileContent, "📱 CRIADOR")

    local creatorBox = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 80),
        BackgroundColor3 = COLORS.SurfaceLight,
        BorderSizePixel  = 0,
    }, profileContent)
    RoundCorners(creatorBox, 12)
    AddPadding(creatorBox, 12, 12, 14, 14)
    AddListLayout(creatorBox, 4)

    Create("TextLabel", {
        Size             = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        Text             = "Criador: OBITO ZZ",
        TextColor3       = COLORS.TextPrimary,
        TextSize         = 13,
        Font             = Enum.Font.GothamBold,
        TextXAlignment   = Enum.TextXAlignment.Left,
    }, creatorBox)
    Create("TextLabel", {
        Size             = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        Text             = "▶  YouTube: " .. CONFIG.YOUTUBE,
        TextColor3       = GetThemeColor(),
        TextSize         = 12,
        Font             = Enum.Font.GothamBold,
        TextXAlignment   = Enum.TextXAlignment.Left,
    }, creatorBox)
    Create("TextLabel", {
        Size             = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        Text             = "♪  TikTok: " .. CONFIG.TIKTOK,
        TextColor3       = COLORS.TextSecondary,
        TextSize         = 12,
        Font             = Enum.Font.Gotham,
        TextXAlignment   = Enum.TextXAlignment.Left,
    }, creatorBox)

    CreateSection(profileContent, "🛡 PRIVACIDADE")

    CreateToggle(profileContent, "Ocultar Gravações (StreamProof)", false)

    CreateSection(profileContent, "⚡ AÇÕES")

    -- Linha de botões
    local actionRow = Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 44),
        BackgroundTransparency = 1,
    }, profileContent)

    local btnLayout = Create("UIListLayout", {
        Padding          = UDim.new(0, 10),
        FillDirection    = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
    }, actionRow)

    local hideBtn = Create("TextButton", {
        Size             = UDim2.new(0, 130, 0, 44),
        BackgroundColor3 = COLORS.SurfaceLight,
        BorderSizePixel  = 0,
        Text             = "✕  Esconder",
        TextColor3       = COLORS.TextPrimary,
        TextSize         = 13,
        Font             = Enum.Font.GothamBold,
    }, actionRow)
    RoundCorners(hideBtn, 10)
    AddHoverEffect(hideBtn, COLORS.SurfaceLight, COLORS.Border)
    AddClickEffect(hideBtn)

    local minBtn2 = Create("TextButton", {
        Size             = UDim2.new(0, 130, 0, 44),
        BackgroundColor3 = GetThemeColor(),
        BorderSizePixel  = 0,
        Text             = "—  Minimizar",
        TextColor3       = COLORS.White,
        TextSize         = 13,
        Font             = Enum.Font.GothamBold,
    }, actionRow)
    RoundCorners(minBtn2, 10)
    AddHoverEffect(minBtn2, GetThemeColor(), GetThemeSecondary())
    AddClickEffect(minBtn2)

    task.defer(function()
        profileFrame.CanvasSize = UDim2.new(0, 0, 0, profileContent.AbsoluteContentSize.Y + 20)
        profileContent:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            profileFrame.CanvasSize = UDim2.new(0, 0, 0, profileContent.AbsoluteContentSize.Y + 20)
        end)
    end)

    -- ═══ FLOATING BUTTON ═══════════════════════════════════════
    local floatBtn = Create("TextButton", {
        Size             = UDim2.new(0, 48, 0, 48),
        Position         = UDim2.new(0, 8, 0.5, -24),
        BackgroundColor3 = GetThemeColor(),
        BorderSizePixel  = 0,
        Text             = "ZZ",
        TextColor3       = COLORS.White,
        TextSize         = 14,
        Font             = Enum.Font.GothamBlack,
        Visible          = false,
        ZIndex           = 30,
    }, screenGui)
    RoundCorners(floatBtn, 12)

    -- Sombra do floatBtn
    Create("UIStroke", {
        Color     = COLORS.White,
        Thickness = 1,
        Transparency = 0.8,
    }, floatBtn)

    UI.FloatingBtn = floatBtn

    -- ═══ PAINEL OPEN/CLOSE LOGIC ═══════════════════════════════

    local function ShowPanel()
        STATE.PanelVisible   = true
        STATE.PanelMinimized = false
        window.Visible       = true
        shadow.Visible       = true
        floatBtn.Visible     = false

        -- Animar entrada
        window.Size          = UDim2.new(0, 10, 0, 10)
        window.Position      = UDim2.new(0.5, -5, 0.5, -5)
        window.BackgroundTransparency = 1

        QuickTween(window, 0.4, {
            Size     = UDim2.new(0, 380, 0, 480),
            Position = UDim2.new(0.5, -210, 0.5, -240),
            BackgroundTransparency = 0,
        }, Enum.EasingStyle.Back)

        task.delay(0.1, function()
            ShowNotification(window, "Bem-vindo, " .. CONFIG.PROFILE_USER .. "!", "success", 3)
        end)
    end

    local function HidePanel()
        STATE.PanelVisible = false

        -- Animar saída
        QuickTween(window, 0.3, {
            Size     = UDim2.new(0, 10, 0, 10),
            Position = UDim2.new(0.5, -5, 0.5, -5),
            BackgroundTransparency = 1,
        }, Enum.EasingStyle.Quad)

        task.delay(0.35, function()
            window.Visible = false
            shadow.Visible = false
        end)

        -- Mostrar botão flutuante com animação
        floatBtn.Visible = true
        floatBtn.BackgroundTransparency = 1
        floatBtn.Size = UDim2.new(0, 10, 0, 10)
        floatBtn.Position = UDim2.new(0, 8, 0.5, -5)

        QuickTween(floatBtn, 0.35, {
            BackgroundTransparency = 0,
            Size     = UDim2.new(0, 48, 0, 48),
            Position = UDim2.new(0, 8, 0.5, -24),
        }, Enum.EasingStyle.Back)
    end

    local function MinimizePanel()
        STATE.PanelMinimized = not STATE.PanelMinimized

        if STATE.PanelMinimized then
            QuickTween(window, 0.3, { Size = UDim2.new(0, 380, 0, 52) })
        else
            QuickTween(window, 0.35, { Size = UDim2.new(0, 380, 0, 480) }, Enum.EasingStyle.Back)
        end
    end

    -- Conectar botões
    closeBtn.MouseButton1Click:Connect(HidePanel)
    minimizeBtn.MouseButton1Click:Connect(MinimizePanel)
    hideBtn.MouseButton1Click:Connect(HidePanel)
    minBtn2.MouseButton1Click:Connect(MinimizePanel)

    floatBtn.MouseButton1Click:Connect(ShowPanel)

    return window, ShowPanel, HidePanel
end

-- ╔══════════════════════════════════════════════════════════════╗
-- ║                  TOUCH OPEN SYSTEM (4 dedos)                ║
-- ╚══════════════════════════════════════════════════════════════╝

local function SetupTouchOpen(screenGui, toggleCallback)
    -- Detectar toque com 4+ dedos simultâneos
    local touchCount = 0
    local touchCooldown = false

    UserInputService.TouchStarted:Connect(function(touch, processed)
        touchCount = touchCount + 1

        if touchCount >= 4 and not touchCooldown then
            touchCooldown = true
            toggleCallback()
            task.delay(1.5, function()
                touchCooldown = false
            end)
        end
    end)

    UserInputService.TouchEnded:Connect(function(touch, processed)
        touchCount = math.max(0, touchCount - 1)
    end)

    -- Também funciona com keyboard (PC testing) - tecla Home
    UserInputService.InputBegan:Connect(function(input, processed)
        if not processed and input.KeyCode == Enum.KeyCode.Home then
            toggleCallback()
        end
    end)
end

-- ╔══════════════════════════════════════════════════════════════╗
-- ║                       MAIN INIT                              ║
-- ╚══════════════════════════════════════════════════════════════╝

local function Init()
    -- Remover GUI anterior se existir
    local existing = CoreGui:FindFirstChild("FFH4X_ZZ")
    if existing then existing:Destroy() end

    -- Criar ScreenGui principal
    local screenGui = Create("ScreenGui", {
        Name              = "FFH4X_ZZ",
        ResetOnSpawn      = false,
        IgnoreGuiInset    = true,
        DisplayOrder      = 999,
        ZIndexBehavior    = Enum.ZIndexBehavior.Sibling,
    }, CoreGui)

    -- 1) Loading Screen
    local loadingFrame, barFill, percentLabel = CreateLoadingScreen(screenGui)

    -- 2) Login Screen (escondida inicialmente)
    local loginFrame

    -- 3) Main Window (criado mas invisível)
    local mainWindow, ShowPanel, HidePanel = CreateMainWindow(screenGui)

    -- Mostrar login depois do loading
    task.delay(2.8, function()
        -- Fade out loading
        QuickTween(loadingFrame, 0.5, { BackgroundTransparency = 1 })
        task.delay(0.55, function()
            loadingFrame:Destroy()

            -- Mostrar login
            loginFrame = CreateLoginScreen(screenGui, function()
                -- Callback de sucesso no login
                STATE.Authenticated = true
                ShowPanel()
            end)
            loginFrame.Visible = true
            loginFrame.BackgroundTransparency = 1
            QuickTween(loginFrame, 0.5, { BackgroundTransparency = 0 })
        end)
    end)

    -- Touch/Keyboard open toggle
    SetupTouchOpen(screenGui, function()
        if not STATE.Authenticated then return end

        if STATE.PanelVisible then
            HidePanel()
        else
            ShowPanel()
        end
    end)

    print("[FFH4X ZZ] Script carregado com sucesso! Criador: OBITO ZZ")
    print("[FFH4X ZZ] Use 4 dedos na tela ou pressione HOME para abrir/fechar o painel.")
    print("[FFH4X ZZ] Key correta: " .. CONFIG.KEY)
end

-- ══════════════════════════════════════════════════════════════
-- Executar!
-- ══════════════════════════════════════════════════════════════
Init()
