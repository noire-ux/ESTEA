--[[
    ================================================================================
    PRISM HUB - UI LIBRARY ENGINE (GLASS MONOCHROME EDITION)
    Module   : ui/uilib.lua
    Part of  : Survive the Apocalypse Script (PRISM HUB)
    Theme    : Black glass, thin white edge light, charcoal panels, light-gray pills
    Layout   : Horizontal window  >  Topbar  >  Sidebar Tabs  >  Horizontal Sub Tabs
    Features : Window, Tabs, Sub Tabs, Section, Label, Button, Toggle, Slider,
               Dropdown, Input, Toast Notifications, Floating Toggle,
               Draggable & Resizable (size is saved in config)
    ================================================================================
]]

local Hub = ... or _G.STA_MasterHub or {}
_G.STA_MasterHub = Hub

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

-- Language helpers (core/lang.lua). Every visible text is stored as an English key
-- and re-translated live when the language changes.
local function L(key)
    local lang = Hub.Lang
    if lang and lang.T then return lang.T(key) end
    return key
end
local function BindLang(fn)
    local lang = Hub.Lang
    if lang and lang.Register then
        lang.Register(fn)
    else
        pcall(fn)
    end
end

local UILib = {}
UILib.__index = UILib

local function TrackConn(conn)
    if conn and Hub then
        if type(Hub.AddConnection) == "function" then
            Hub.AddConnection(conn)
        elseif type(Hub.Connections) == "table" then
            table.insert(Hub.Connections, conn)
        end
    end
    return conn
end

-- ============================================================================
-- THEME  (reference 1: black glass + white edge light / reference 2: charcoal
--         panels + light-gray pills)
-- ============================================================================
UILib.Theme = {
    Primary      = Color3.fromRGB(226, 226, 230),  -- light-gray pill (active states)
    Secondary    = Color3.fromRGB(255, 255, 255),  -- pure white (edge light)
    Accent       = Color3.fromRGB(190, 190, 196),
    Background   = Color3.fromRGB(11, 11, 12),     -- window glass black
    Panel        = Color3.fromRGB(22, 22, 24),     -- sidebar / content panels
    Surface      = Color3.fromRGB(36, 36, 39),     -- rows
    SurfaceAlt   = Color3.fromRGB(48, 48, 52),     -- inputs / inactive track
    SurfaceHover = Color3.fromRGB(58, 58, 63),
    Text         = Color3.fromRGB(240, 240, 243),
    TextMuted    = Color3.fromRGB(143, 143, 151),
    TextDark     = Color3.fromRGB(16, 16, 18),     -- text on light pills
    Border       = Color3.fromRGB(255, 255, 255),
    BorderMuted  = Color3.fromRGB(255, 255, 255),
    Success      = Color3.fromRGB(74, 222, 128),
    Error        = Color3.fromRGB(248, 113, 113),
    Info         = Color3.fromRGB(125, 190, 255),
    Font         = Enum.Font.Gotham,
    FontMedium   = Enum.Font.GothamMedium,
    FontBold     = Enum.Font.GothamBold,
    FontFancy    = Enum.Font.GothamBold,
}
local T = UILib.Theme

-- Base text sizes (px at 1x). Deliberately small & compact.
local SZ = {
    Title   = 13,
    Sub     = 8.5,
    Tab     = 10.5,
    SubTab  = 10,
    Body    = 10.5,
    Detail  = 8.5,
    Section = 8.5,
    Value   = 10,
    Toast   = 10,
    ToastD  = 9,
}

UILib.GoogleIcons = {
    HubToggle   = "rbxassetid://6031280882",
    Dashboard   = "rbxassetid://6031075938",
    Combat      = "rbxassetid://6031280882",
    Abilities   = "rbxassetid://6023426926",
    Looting     = "rbxassetid://6031265976",
    BaseCraft   = "rbxassetid://6034684947",
    VisualsESP  = "rbxassetid://6031075931",
    TeleportMap = "rbxassetid://6031094678",
}

local TweenFast = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TweenSmooth = TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

local gethui_fn = rawget(_G, "gethui") or rawget(getfenv and getfenv() or {}, "gethui")

-- ============================================================================
-- SCALE HELPERS
-- ============================================================================
local ResponsiveCallbacks = {}

local function GetViewport()
    local cam = Workspace.CurrentCamera
    if cam and cam.ViewportSize.X > 0 and cam.ViewportSize.Y > 0 then
        return cam.ViewportSize
    end
    return Vector2.new(1366, 768)
end

-- Gentle global factor: 0.86 (phones) .. 1.15 (4K). Window size does NOT affect it.
local function GetScale()
    return math.clamp(GetViewport().Y / 860, 0.86, 1.15)
end

local function Px(n)
    return math.max(1, math.round(n * GetScale()))
end

local function BindResponsive(fn)
    table.insert(ResponsiveCallbacks, fn)
    pcall(fn)
end

local function FireAllResponsiveCallbacks()
    for _, fn in ipairs(ResponsiveCallbacks) do
        pcall(fn)
    end
end

local function HookCamera()
    local cam = Workspace.CurrentCamera
    if cam then
        TrackConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(FireAllResponsiveCallbacks))
    end
end
HookCamera()
TrackConn(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    HookCamera()
    FireAllResponsiveCallbacks()
end))

local function GetSafeParent()
    if gethui_fn then
        local s, r = pcall(gethui_fn)
        if s and r then return r end
    end
    local okCore = pcall(function() return CoreGui.Name end)
    if okCore then return CoreGui end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- ============================================================================
-- STYLE HELPERS
-- ============================================================================
local function ApplyCorner(instance, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = radius or UDim.new(0, 8)
    c.Parent = instance
    return c
end

local function ApplyStroke(instance, color, transparency, thickness)
    local s = Instance.new("UIStroke")
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Color = color or T.Border
    s.Transparency = transparency or 0.88
    s.Thickness = thickness or 1
    s.Parent = instance
    return s
end

local function ApplyGradient(instance, color1, color2, rotation)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, color1),
        ColorSequenceKeypoint.new(1, color2),
    })
    g.Rotation = rotation or 0
    g.Parent = instance
    return g
end

local function ApplyPadding(instance, l, t, r, b)
    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, l or 0)
    p.PaddingTop = UDim.new(0, t or 0)
    p.PaddingRight = UDim.new(0, r or 0)
    p.PaddingBottom = UDim.new(0, b or 0)
    p.Parent = instance
    return p
end

-- Sets text size from a base size and keeps it in sync with the viewport.
local function Txt(textObj, baseSize, wrap)
    textObj.TextScaled = false
    textObj.TextWrapped = (wrap == true)
    BindResponsive(function()
        textObj.TextSize = math.max(8, math.round(baseSize * GetScale()))
    end)
end

local function NewLabel(parent, text, font, color, baseSize, wrap)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.BorderSizePixel = 0
    l.Text = text or ""
    l.Font = font or T.FontMedium
    l.TextColor3 = color or T.Text
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextYAlignment = Enum.TextYAlignment.Center
    l.Parent = parent
    Txt(l, baseSize or SZ.Body, wrap)
    return l
end

-- "Title (detail)"  ->  "Title", "detail"
local function SplitName(text)
    text = tostring(text or "")
    local title, detail = text:match("^(.-)%s*%((.*)%)%s*$")
    if title and title ~= "" and detail and detail ~= "" then
        return title, detail
    end
    return text, nil
end

-- Drag helper. Returns a state table; state.Moved is true when the pointer
-- travelled far enough to count as a drag (used to ignore click-after-drag).
local function MakeElementDraggable(dragHandle, targetFrame)
    local state = { Moved = false }
    local dragging = false
    local dragStart, startPos

    dragHandle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            state.Moved = false
            dragStart = inp.Position
            startPos = targetFrame.Position
        end
    end)

    TrackConn(UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local vp = GetViewport()
            local delta = inp.Position - dragStart
            if delta.Magnitude > 4 then state.Moved = true end
            if not state.Moved then return end
            targetFrame.Position = UDim2.new(
                math.clamp(startPos.X.Scale + delta.X / math.max(vp.X, 1), 0.04, 0.96),
                startPos.X.Offset,
                math.clamp(startPos.Y.Scale + delta.Y / math.max(vp.Y, 1), 0.04, 0.96),
                startPos.Y.Offset
            )
        end
    end))

    TrackConn(UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
    return state
end

-- ============================================================================
-- WINDOW
-- ============================================================================
function UILib:CreateWindow(config)
    config = config or {}
    local WindowTitle = config.Title or "PRISM HUB"
    local WindowSubtitle = config.Subtitle or ""
    local ToggleKey = config.ToggleKey or Enum.KeyCode.RightShift
    local Cfg = config.Config or Hub.Config or {}

    local safeParent = GetSafeParent()
    if safeParent then
        for _, oldName in ipairs({ "PrismHub_UI", "HiliHub_AnimeFantasy" }) do
            local oldGui = safeParent:FindFirstChild(oldName)
            if oldGui then pcall(function() oldGui:Destroy() end) end
        end
    end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "PrismHub_UI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.DisplayOrder = 1000
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = safeParent

    -- ---------------------------------------------------------------- Main
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainWindow"
    MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    MainFrame.Position = UDim2.fromScale(0.5, 0.5)
    MainFrame.BackgroundColor3 = T.Background
    MainFrame.BorderSizePixel = 0
    MainFrame.ClipsDescendants = true
    MainFrame.ZIndex = 2
    MainFrame.Parent = ScreenGui
    ApplyCorner(MainFrame, UDim.new(0, 14))
    local MainStroke = ApplyStroke(MainFrame, T.Border, 0.55, 1.2)
    ApplyGradient(MainStroke, T.Secondary, Color3.fromRGB(70, 70, 76), 125)

    -- Diagonal glass sheen (reference 1)
    local Sheen = Instance.new("Frame")
    Sheen.Name = "Sheen"
    Sheen.Size = UDim2.fromScale(1, 1)
    Sheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Sheen.BorderSizePixel = 0
    Sheen.Active = false
    Sheen.ZIndex = 15
    Sheen.Parent = MainFrame
    local SheenGrad = Instance.new("UIGradient")
    SheenGrad.Rotation = 28
    SheenGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.945),
        NumberSequenceKeypoint.new(0.5, 0.97),
        NumberSequenceKeypoint.new(0.501, 1),
        NumberSequenceKeypoint.new(1, 1),
    })
    SheenGrad.Parent = Sheen

    -- Edge light lines (top & bottom, fading at both ends)
    local function EdgeLight(yScale, yOffset)
        local line = Instance.new("Frame")
        line.AnchorPoint = Vector2.new(0.5, 0)
        line.Position = UDim2.new(0.5, 0, yScale, yOffset)
        line.Size = UDim2.new(0.62, 0, 0, 1)
        line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        line.BorderSizePixel = 0
        line.ZIndex = 20
        line.Parent = MainFrame
        local g = Instance.new("UIGradient")
        g.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0.35),
            NumberSequenceKeypoint.new(1, 1),
        })
        g.Parent = line
    end
    EdgeLight(0, 0)
    EdgeLight(1, -1)

    -- Window size: default is a compact horizontal rectangle, user resize is saved.
    local UserHasCustomResized = (tonumber(Cfg.PrismWinX) or 0) > 0 and (tonumber(Cfg.PrismWinY) or 0) > 0
    local MIN_W, MIN_H = 460, 290

    local function ApplyWindowSize()
        local vp = GetViewport()
        if UserHasCustomResized then
            local w = math.clamp(Cfg.PrismWinX * vp.X, math.min(MIN_W, vp.X * 0.94), vp.X * 0.94)
            local h = math.clamp(Cfg.PrismWinY * vp.Y, math.min(MIN_H, vp.Y * 0.9), vp.Y * 0.9)
            MainFrame.Size = UDim2.fromOffset(math.round(w), math.round(h))
            return
        end
        local w = math.min(math.clamp(vp.X * 0.42, MIN_W + 40, 760), vp.X * 0.92)
        local h = w / 1.65
        local maxH = vp.Y * 0.86
        if h > maxH then
            h = maxH
            w = math.min(w, h * 1.65)
        end
        MainFrame.Size = UDim2.fromOffset(math.round(w), math.round(h))
    end
    BindResponsive(ApplyWindowSize)

    -- ------------------------------------------------------------- Topbar
    local Topbar = Instance.new("Frame")
    Topbar.Name = "Topbar"
    Topbar.BackgroundTransparency = 1
    Topbar.BorderSizePixel = 0
    Topbar.ZIndex = 5
    Topbar.Parent = MainFrame

    local Logo = Instance.new("Frame") -- prism mark: rotated square with inner dot
    Logo.AnchorPoint = Vector2.new(0.5, 0.5)
    Logo.BackgroundTransparency = 1
    Logo.Rotation = 45
    Logo.ZIndex = 6
    Logo.Parent = Topbar
    ApplyCorner(Logo, UDim.new(0, 3))
    ApplyStroke(Logo, T.Primary, 0, 1.4)
    local LogoDot = Instance.new("Frame")
    LogoDot.AnchorPoint = Vector2.new(0.5, 0.5)
    LogoDot.Position = UDim2.fromScale(0.5, 0.5)
    LogoDot.Size = UDim2.fromOffset(4, 4)
    LogoDot.BackgroundColor3 = T.Primary
    LogoDot.BorderSizePixel = 0
    LogoDot.ZIndex = 7
    LogoDot.Parent = Logo
    ApplyCorner(LogoDot, UDim.new(1, 0))

    local TitleLbl = NewLabel(Topbar, WindowTitle, T.FontBold, T.Text, SZ.Title, false)
    TitleLbl.ZIndex = 6
    TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd

    local SubtitleLbl = NewLabel(Topbar, WindowSubtitle, T.Font, T.TextMuted, SZ.Sub, false)
    SubtitleLbl.ZIndex = 6
    SubtitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    SubtitleLbl.Visible = (WindowSubtitle ~= "")

    local MinBtn = Instance.new("TextButton")
    MinBtn.AnchorPoint = Vector2.new(1, 0.5)
    MinBtn.BackgroundColor3 = T.Surface
    MinBtn.Text = "-"
    MinBtn.Font = T.FontBold
    MinBtn.TextColor3 = T.Text
    MinBtn.AutoButtonColor = false
    MinBtn.BorderSizePixel = 0
    MinBtn.ZIndex = 7
    MinBtn.Parent = Topbar
    ApplyCorner(MinBtn, UDim.new(1, 0))
    ApplyStroke(MinBtn, T.Border, 0.82, 1)
    Txt(MinBtn, 13, false)
    MinBtn.MouseEnter:Connect(function()
        TweenService:Create(MinBtn, TweenFast, { BackgroundColor3 = T.SurfaceHover }):Play()
    end)
    MinBtn.MouseLeave:Connect(function()
        TweenService:Create(MinBtn, TweenFast, { BackgroundColor3 = T.Surface }):Play()
    end)

    local Divider = Instance.new("Frame")
    Divider.BackgroundColor3 = T.Border
    Divider.BackgroundTransparency = 0.92
    Divider.BorderSizePixel = 0
    Divider.ZIndex = 5
    Divider.Parent = MainFrame

    MakeElementDraggable(Topbar, MainFrame)

    -- ------------------------------------------------------------ Sidebar
    local Sidebar = Instance.new("Frame")
    Sidebar.Name = "Sidebar"
    Sidebar.BackgroundColor3 = T.Panel
    Sidebar.BorderSizePixel = 0
    Sidebar.ClipsDescendants = true
    Sidebar.ZIndex = 3
    Sidebar.Parent = MainFrame
    ApplyCorner(Sidebar, UDim.new(0, 11))
    ApplyStroke(Sidebar, T.Border, 0.9, 1)

    local SideScroll = Instance.new("ScrollingFrame")
    SideScroll.Name = "TabList"
    SideScroll.BackgroundTransparency = 1
    SideScroll.BorderSizePixel = 0
    SideScroll.ScrollBarThickness = 0
    SideScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    SideScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    SideScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    SideScroll.ZIndex = 4
    SideScroll.Parent = Sidebar
    ApplyPadding(SideScroll, 6, 6, 6, 4)
    local SideLayout = Instance.new("UIListLayout")
    SideLayout.SortOrder = Enum.SortOrder.LayoutOrder
    SideLayout.Padding = UDim.new(0, 3)
    SideLayout.Parent = SideScroll

    -- Footer pill (reference 2: small profile pill)
    local Footer = Instance.new("Frame")
    Footer.AnchorPoint = Vector2.new(0.5, 1)
    Footer.BackgroundColor3 = T.Surface
    Footer.BorderSizePixel = 0
    Footer.ZIndex = 5
    Footer.Parent = Sidebar
    ApplyCorner(Footer, UDim.new(1, 0))
    ApplyStroke(Footer, T.Border, 0.85, 1)
    local FootDot = Instance.new("Frame")
    FootDot.AnchorPoint = Vector2.new(0, 0.5)
    FootDot.Position = UDim2.new(0, 6, 0.5, 0)
    FootDot.Size = UDim2.fromOffset(14, 14)
    FootDot.BackgroundColor3 = T.Primary
    FootDot.BorderSizePixel = 0
    FootDot.ZIndex = 6
    FootDot.Parent = Footer
    ApplyCorner(FootDot, UDim.new(1, 0))
    local FootTop = NewLabel(Footer, "PRISM HUB", T.FontBold, T.Text, 8.5, false)
    FootTop.Position = UDim2.new(0, 26, 0, 0)
    FootTop.Size = UDim2.new(1, -30, 0.55, 0)
    FootTop.TextYAlignment = Enum.TextYAlignment.Bottom
    FootTop.ZIndex = 6
    local FootBot = NewLabel(Footer, "[" .. tostring(ToggleKey.Name) .. "] toggle", T.Font, T.TextMuted, 7.5, false)
    FootBot.Position = UDim2.new(0, 26, 0.55, 0)
    FootBot.Size = UDim2.new(1, -30, 0.45, 0)
    FootBot.TextYAlignment = Enum.TextYAlignment.Top
    FootBot.ZIndex = 6

    -- ----------------------------------------------------------- Content
    local ContentPanel = Instance.new("Frame")
    ContentPanel.Name = "Content"
    ContentPanel.BackgroundColor3 = T.Panel
    ContentPanel.BorderSizePixel = 0
    ContentPanel.ClipsDescendants = true
    ContentPanel.ZIndex = 3
    ContentPanel.Parent = MainFrame
    ApplyCorner(ContentPanel, UDim.new(0, 11))
    ApplyStroke(ContentPanel, T.Border, 0.9, 1)

    -- --------------------------------------------------------- Resize grip
    local ResizeBtn = Instance.new("TextButton")
    ResizeBtn.Name = "CornerResizeGrip"
    ResizeBtn.AnchorPoint = Vector2.new(1, 1)
    ResizeBtn.Position = UDim2.new(1, -3, 1, -3)
    ResizeBtn.Size = UDim2.fromOffset(16, 16)
    ResizeBtn.BackgroundTransparency = 1
    ResizeBtn.Text = "//"
    ResizeBtn.Font = T.FontBold
    ResizeBtn.TextColor3 = T.TextMuted
    ResizeBtn.AutoButtonColor = false
    ResizeBtn.ZIndex = 30
    ResizeBtn.Parent = MainFrame
    Txt(ResizeBtn, 8, false)

    -- --------------------------------------------------------- Layout pass
    local function Layout()
        local topH = Px(38)
        local sideW = Px(110)
        local gap = 8
        local bodyY = topH + 2
        local bodyH = UDim2.new(1, -(bodyY + gap), 0, 0)

        Topbar.Size = UDim2.new(1, 0, 0, topH)
        Topbar.Position = UDim2.fromOffset(0, 0)
        Divider.Size = UDim2.new(1, -24, 0, 1)
        Divider.Position = UDim2.fromOffset(12, topH)

        local logoSz = Px(13)
        Logo.Size = UDim2.fromOffset(logoSz, logoSz)
        Logo.Position = UDim2.new(0, 18, 0.5, 0)

        local textX = 34
        if WindowSubtitle ~= "" then
            TitleLbl.Position = UDim2.new(0, textX, 0, 0)
            TitleLbl.Size = UDim2.new(1, -(textX + 56), 0.58, 0)
            TitleLbl.TextYAlignment = Enum.TextYAlignment.Bottom
            SubtitleLbl.Position = UDim2.new(0, textX, 0.58, 0)
            SubtitleLbl.Size = UDim2.new(1, -(textX + 56), 0.34, 0)
            SubtitleLbl.TextYAlignment = Enum.TextYAlignment.Top
        else
            TitleLbl.Position = UDim2.new(0, textX, 0, 0)
            TitleLbl.Size = UDim2.new(1, -(textX + 56), 1, 0)
            TitleLbl.TextYAlignment = Enum.TextYAlignment.Center
        end

        local btn = Px(20)
        MinBtn.Size = UDim2.fromOffset(btn, btn)
        MinBtn.Position = UDim2.new(1, -14, 0.5, 0)

        Sidebar.Position = UDim2.fromOffset(gap, bodyY + 4)
        Sidebar.Size = UDim2.new(0, sideW, 1, -(bodyY + 4 + gap))

        local footH = Px(30)
        Footer.Size = UDim2.new(1, -12, 0, footH)
        Footer.Position = UDim2.new(0.5, 0, 1, -6)
        SideScroll.Size = UDim2.new(1, 0, 1, -(footH + 10))
        SideScroll.Position = UDim2.fromOffset(0, 0)

        ContentPanel.Position = UDim2.fromOffset(gap + sideW + gap, bodyY + 4)
        ContentPanel.Size = UDim2.new(1, -(gap + sideW + gap + gap), 1, -(bodyY + 4 + gap))
    end
    BindResponsive(Layout)

    -- Resize
    local resizing = false
    local resizeStartPos, startW, startH

    ResizeBtn.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            resizing = true
            resizeStartPos = inp.Position
            startW = MainFrame.AbsoluteSize.X
            startH = MainFrame.AbsoluteSize.Y
        end
    end)

    TrackConn(UserInputService.InputChanged:Connect(function(inp)
        if resizing and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local vp = GetViewport()
            local delta = inp.Position - resizeStartPos
            local w = math.clamp(startW + delta.X * 2, math.min(MIN_W, vp.X * 0.94), vp.X * 0.94)
            local h = math.clamp(startH + delta.Y * 2, math.min(MIN_H, vp.Y * 0.9), vp.Y * 0.9)
            UserHasCustomResized = true
            Cfg.PrismWinX = tonumber(string.format("%.4f", w / math.max(vp.X, 1)))
            Cfg.PrismWinY = tonumber(string.format("%.4f", h / math.max(vp.Y, 1)))
            MainFrame.Size = UDim2.fromOffset(math.round(w), math.round(h))
        end
    end))

    TrackConn(UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            if resizing then
                resizing = false
                if config.ScheduleAutoSave then config.ScheduleAutoSave() end
            end
        end
    end))

    -- --------------------------------------------------- Floating toggle
    local FloatingToggleBtn = Instance.new("TextButton")
    FloatingToggleBtn.Name = "PrismFloatingToggle"
    FloatingToggleBtn.AnchorPoint = Vector2.new(0.5, 0.5)
    FloatingToggleBtn.Position = UDim2.fromScale(0.045, 0.16)
    FloatingToggleBtn.BackgroundColor3 = T.Background
    FloatingToggleBtn.AutoButtonColor = false
    FloatingToggleBtn.Text = ""
    FloatingToggleBtn.BorderSizePixel = 0
    FloatingToggleBtn.ZIndex = 50
    FloatingToggleBtn.Parent = ScreenGui
    ApplyCorner(FloatingToggleBtn, UDim.new(1, 0))
    local FloatStroke = ApplyStroke(FloatingToggleBtn, T.Border, 0.35, 1.4)
    ApplyGradient(FloatStroke, T.Secondary, Color3.fromRGB(80, 80, 86), 125)
    BindResponsive(function()
        local s = Px(36)
        FloatingToggleBtn.Size = UDim2.fromOffset(s, s)
    end)
    local FloatMark = Instance.new("Frame")
    FloatMark.AnchorPoint = Vector2.new(0.5, 0.5)
    FloatMark.Position = UDim2.fromScale(0.5, 0.5)
    FloatMark.Size = UDim2.fromScale(0.34, 0.34)
    FloatMark.BackgroundTransparency = 1
    FloatMark.Rotation = 45
    FloatMark.ZIndex = 51
    FloatMark.Parent = FloatingToggleBtn
    ApplyCorner(FloatMark, UDim.new(0.2, 0))
    ApplyStroke(FloatMark, T.Primary, 0, 1.5)
    local FloatDot = Instance.new("Frame")
    FloatDot.AnchorPoint = Vector2.new(0.5, 0.5)
    FloatDot.Position = UDim2.fromScale(0.5, 0.5)
    FloatDot.Size = UDim2.fromOffset(4, 4)
    FloatDot.BackgroundColor3 = T.Primary
    FloatDot.BorderSizePixel = 0
    FloatDot.ZIndex = 52
    FloatDot.Parent = FloatMark
    ApplyCorner(FloatDot, UDim.new(1, 0))

    local floatDrag = MakeElementDraggable(FloatingToggleBtn, FloatingToggleBtn)

    local function SetWindowOpen(openState)
        MainFrame.Visible = openState
        TweenService:Create(FloatStroke, TweenFast, { Transparency = openState and 0.35 or 0.05 }):Play()
    end

    FloatingToggleBtn.MouseButton1Click:Connect(function()
        if floatDrag.Moved then return end
        SetWindowOpen(not MainFrame.Visible)
    end)
    MinBtn.MouseButton1Click:Connect(function()
        SetWindowOpen(false)
    end)
    TrackConn(UserInputService.InputBegan:Connect(function(inp, gpe)
        if not gpe and inp.KeyCode == ToggleKey then
            SetWindowOpen(not MainFrame.Visible)
        end
    end))

    -- --------------------------------------------------------- Toasts
    local ToastHolder = Instance.new("Frame")
    ToastHolder.Name = "ToastHolder"
    ToastHolder.AnchorPoint = Vector2.new(1, 1)
    ToastHolder.Position = UDim2.new(1, -14, 1, -14)
    ToastHolder.BackgroundTransparency = 1
    ToastHolder.ZIndex = 100
    ToastHolder.Parent = ScreenGui
    BindResponsive(function()
        ToastHolder.Size = UDim2.new(0, Px(220), 0.9, 0)
    end)
    local ToastLayout = Instance.new("UIListLayout")
    ToastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    ToastLayout.SortOrder = Enum.SortOrder.LayoutOrder
    ToastLayout.Padding = UDim.new(0, 5)
    ToastLayout.Parent = ToastHolder

    local WindowObj = { Tabs = {}, ScreenGui = ScreenGui, MainFrame = MainFrame }
    local toastCounter = 0

    function WindowObj:SetOpen(state)
        SetWindowOpen(state == true)
    end

    function WindowObj:Notify(nOpts)
        nOpts = nOpts or {}
        toastCounter = toastCounter + 1
        local accent = nOpts.Color or T.Primary

        -- keep at most 5 toasts on screen
        local live = {}
        for _, c in ipairs(ToastHolder:GetChildren()) do
            if c:IsA("Frame") then table.insert(live, c) end
        end
        if #live >= 5 then
            table.sort(live, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
            pcall(function() live[1]:Destroy() end)
        end

        local Card = Instance.new("Frame")
        Card.Size = UDim2.new(1, 0, 0, 0)
        Card.AutomaticSize = Enum.AutomaticSize.Y
        Card.BackgroundColor3 = T.Panel
        Card.BorderSizePixel = 0
        Card.LayoutOrder = toastCounter
        Card.ZIndex = 101
        Card.Parent = ToastHolder
        ApplyCorner(Card, UDim.new(0, 9))
        local cardStroke = ApplyStroke(Card, T.Border, 0.82, 1)
        ApplyPadding(Card, 12, 6, 8, 6)

        local Bar = Instance.new("Frame")
        Bar.Position = UDim2.new(0, -8, 0, 0)
        Bar.Size = UDim2.new(0, 3, 1, 0)
        Bar.BackgroundColor3 = accent
        Bar.BorderSizePixel = 0
        Bar.ZIndex = 102
        Bar.Parent = Card
        ApplyCorner(Bar, UDim.new(1, 0))

        local Col = Instance.new("Frame")
        Col.Size = UDim2.new(1, 0, 0, 0)
        Col.AutomaticSize = Enum.AutomaticSize.Y
        Col.BackgroundTransparency = 1
        Col.ZIndex = 102
        Col.Parent = Card
        local ColLayout = Instance.new("UIListLayout")
        ColLayout.SortOrder = Enum.SortOrder.LayoutOrder
        ColLayout.Padding = UDim.new(0, 1)
        ColLayout.Parent = Col

        local TTitle = NewLabel(Col, nOpts.Title or "PRISM HUB", T.FontBold, T.Text, SZ.Toast, false)
        TTitle.Size = UDim2.new(1, 0, 0, 0)
        TTitle.AutomaticSize = Enum.AutomaticSize.Y
        TTitle.LayoutOrder = 1
        TTitle.ZIndex = 103

        local TDesc = NewLabel(Col, nOpts.Content or "", T.Font, T.TextMuted, SZ.ToastD, true)
        TDesc.Size = UDim2.new(1, 0, 0, 0)
        TDesc.AutomaticSize = Enum.AutomaticSize.Y
        TDesc.TextYAlignment = Enum.TextYAlignment.Top
        TDesc.LayoutOrder = 2
        TDesc.ZIndex = 103

        task.delay(nOpts.Duration or 3, function()
            if Card and Card.Parent then
                TweenService:Create(Card, TweenFast, { BackgroundTransparency = 1 }):Play()
                TweenService:Create(cardStroke, TweenFast, { Transparency = 1 }):Play()
                TweenService:Create(Bar, TweenFast, { BackgroundTransparency = 1 }):Play()
                TweenService:Create(TTitle, TweenFast, { TextTransparency = 1 }):Play()
                TweenService:Create(TDesc, TweenFast, { TextTransparency = 1 }):Play()
                task.wait(0.2)
                pcall(function() Card:Destroy() end)
            end
        end)
    end

    -- ====================================================================
    -- TABS
    -- ====================================================================
    local function SetTabState(t, on)
        t.Active = on
        t.Root.Visible = on
        TweenService:Create(t.Btn, TweenFast, {
            BackgroundColor3 = on and T.Primary or T.Surface,
            BackgroundTransparency = on and 0 or 1,
        }):Play()
        TweenService:Create(t.Lbl, TweenFast, { TextColor3 = on and T.TextDark or T.TextMuted }):Play()
        TweenService:Create(t.Icon, TweenFast, { ImageColor3 = on and T.TextDark or T.TextMuted }):Play()
    end

    function WindowObj:CreateTab(tabName, iconId)
        local displayName = (tostring(tabName or "Tab"):gsub("^%d+%.%s*", ""))

        local TabBtn = Instance.new("TextButton")
        TabBtn.BackgroundColor3 = T.Surface
        TabBtn.BackgroundTransparency = 1
        TabBtn.Text = ""
        TabBtn.AutoButtonColor = false
        TabBtn.BorderSizePixel = 0
        TabBtn.LayoutOrder = #WindowObj.Tabs + 1
        TabBtn.ZIndex = 5
        TabBtn.Parent = SideScroll
        ApplyCorner(TabBtn, UDim.new(0, 8))

        local TabIcon = Instance.new("ImageLabel")
        TabIcon.AnchorPoint = Vector2.new(0, 0.5)
        TabIcon.Position = UDim2.new(0, 8, 0.5, 0)
        TabIcon.BackgroundTransparency = 1
        TabIcon.Image = iconId or UILib.GoogleIcons.Dashboard
        TabIcon.ImageColor3 = T.TextMuted
        TabIcon.ScaleType = Enum.ScaleType.Fit
        TabIcon.ZIndex = 6
        TabIcon.Parent = TabBtn

        local TabLbl = NewLabel(TabBtn, displayName, T.FontMedium, T.TextMuted, SZ.Tab, false)
        BindLang(function() TabLbl.Text = L(displayName) end)
        TabLbl.TextTruncate = Enum.TextTruncate.AtEnd
        TabLbl.ZIndex = 6

        BindResponsive(function()
            TabBtn.Size = UDim2.new(1, 0, 0, Px(28))
            local ic = Px(13)
            TabIcon.Size = UDim2.fromOffset(ic, ic)
            TabLbl.Position = UDim2.new(0, 8 + ic + 7, 0, 0)
            TabLbl.Size = UDim2.new(1, -(8 + ic + 11), 1, 0)
        end)

        -- Tab root: sub-tab bar + pages
        local Root = Instance.new("Frame")
        Root.Name = displayName .. "_Root"
        Root.Size = UDim2.fromScale(1, 1)
        Root.BackgroundTransparency = 1
        Root.Visible = false
        Root.ZIndex = 4
        Root.Parent = ContentPanel

        local SubBar = Instance.new("ScrollingFrame")
        SubBar.Name = "SubTabs"
        SubBar.BackgroundTransparency = 1
        SubBar.BorderSizePixel = 0
        SubBar.ScrollBarThickness = 0
        SubBar.ScrollingDirection = Enum.ScrollingDirection.X
        SubBar.CanvasSize = UDim2.new(0, 0, 0, 0)
        SubBar.AutomaticCanvasSize = Enum.AutomaticSize.X
        SubBar.ZIndex = 5
        SubBar.Parent = Root
        local SubLayout = Instance.new("UIListLayout")
        SubLayout.FillDirection = Enum.FillDirection.Horizontal
        SubLayout.SortOrder = Enum.SortOrder.LayoutOrder
        SubLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        SubLayout.Padding = UDim.new(0, 5)
        SubLayout.Parent = SubBar

        local PagesArea = Instance.new("Frame")
        PagesArea.Name = "Pages"
        PagesArea.BackgroundTransparency = 1
        PagesArea.ClipsDescendants = true
        PagesArea.ZIndex = 4
        PagesArea.Parent = Root

        local TabData = {
            Btn = TabBtn, Lbl = TabLbl, Icon = TabIcon, Root = Root,
            Subs = {}, Active = false,
        }

        local function LayoutTab()
            local barH = Px(24)
            local showBar = #TabData.Subs >= 2
            SubBar.Visible = showBar
            SubBar.Position = UDim2.fromOffset(8, 7)
            SubBar.Size = UDim2.new(1, -16, 0, barH)
            local top = showBar and (7 + barH + 6) or 7
            PagesArea.Position = UDim2.fromOffset(8, top)
            PagesArea.Size = UDim2.new(1, -16, 1, -(top + 7))
        end
        BindResponsive(LayoutTab)

        TabBtn.MouseEnter:Connect(function()
            if not TabData.Active then
                TweenService:Create(TabBtn, TweenFast, { BackgroundTransparency = 0.55 }):Play()
            end
        end)
        TabBtn.MouseLeave:Connect(function()
            if not TabData.Active then
                TweenService:Create(TabBtn, TweenFast, { BackgroundTransparency = 1 }):Play()
            end
        end)
        TabBtn.MouseButton1Click:Connect(function()
            for _, t in ipairs(WindowObj.Tabs) do
                SetTabState(t, t == TabData)
            end
        end)

        table.insert(WindowObj.Tabs, TabData)
        SetTabState(TabData, #WindowObj.Tabs == 1)

        -- ----------------------------------------------------------------
        -- Sub tabs
        -- ----------------------------------------------------------------
        local TabAPI = { Page = nil, CurrentSub = nil, Data = TabData }

        local function SetSubState(sub, on)
            sub.Page.Visible = on
            TweenService:Create(sub.Btn, TweenFast, {
                BackgroundColor3 = on and T.Primary or T.Surface,
            }):Play()
            TweenService:Create(sub.Btn, TweenFast, {
                TextColor3 = on and T.TextDark or T.TextMuted,
            }):Play()
            sub.Stroke.Transparency = on and 1 or 0.86
        end

        function TabAPI:AddSubTab(subName)
            local name = tostring(subName or "General")
            local SubBtn = Instance.new("TextButton")
            SubBtn.Size = UDim2.new(0, 0, 1, 0)
            SubBtn.AutomaticSize = Enum.AutomaticSize.X
            SubBtn.BackgroundColor3 = T.Surface
            SubBtn.BorderSizePixel = 0
            SubBtn.Text = name
            SubBtn.Font = T.FontMedium
            SubBtn.TextColor3 = T.TextMuted
            SubBtn.AutoButtonColor = false
            SubBtn.LayoutOrder = #TabData.Subs + 1
            SubBtn.ZIndex = 6
            SubBtn.Parent = SubBar
            ApplyCorner(SubBtn, UDim.new(1, 0))
            ApplyPadding(SubBtn, 11, 0, 11, 0)
            local subStroke = ApplyStroke(SubBtn, T.Border, 0.86, 1)
            BindLang(function() SubBtn.Text = L(name) end)
            Txt(SubBtn, SZ.SubTab, false)

            local Page = Instance.new("ScrollingFrame")
            Page.Name = name .. "_Page"
            Page.Size = UDim2.fromScale(1, 1)
            Page.BackgroundTransparency = 1
            Page.BorderSizePixel = 0
            Page.ScrollBarThickness = 3
            Page.ScrollBarImageColor3 = T.Primary
            Page.ScrollBarImageTransparency = 0.4
            Page.ScrollingDirection = Enum.ScrollingDirection.Y
            Page.CanvasSize = UDim2.new(0, 0, 0, 0)
            Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
            Page.Visible = false
            Page.ZIndex = 4
            Page.Parent = PagesArea
            ApplyPadding(Page, 0, 0, 6, 6)
            local PageLayout = Instance.new("UIListLayout")
            PageLayout.SortOrder = Enum.SortOrder.LayoutOrder
            PageLayout.Padding = UDim.new(0, 4)
            PageLayout.Parent = Page

            local sub = { Name = name, Btn = SubBtn, Page = Page, Stroke = subStroke, Order = 0 }
            table.insert(TabData.Subs, sub)

            SubBtn.MouseButton1Click:Connect(function()
                for _, s in ipairs(TabData.Subs) do
                    SetSubState(s, s == sub)
                end
            end)
            SubBtn.MouseEnter:Connect(function()
                if not sub.Page.Visible then
                    TweenService:Create(SubBtn, TweenFast, { BackgroundColor3 = T.SurfaceHover }):Play()
                end
            end)
            SubBtn.MouseLeave:Connect(function()
                if not sub.Page.Visible then
                    TweenService:Create(SubBtn, TweenFast, { BackgroundColor3 = T.Surface }):Play()
                end
            end)

            SetSubState(sub, #TabData.Subs == 1)
            LayoutTab()

            TabAPI.CurrentSub = sub
            TabAPI.Page = Page
            return sub
        end
        TabAPI.CreateSubTab = TabAPI.AddSubTab

        -- Elements always go to the current sub tab (a "General" one is created on demand)
        local function Target(self)
            if not self.CurrentSub then
                self:AddSubTab("General")
            end
            local sub = self.CurrentSub
            sub.Order = sub.Order + 1
            return sub.Page, sub.Order
        end

        -- Shared row factory (auto height, min height)
        local function MakeRow(page, order, minH)
            local Row = Instance.new("Frame")
            Row.BackgroundColor3 = T.Surface
            Row.BorderSizePixel = 0
            Row.Size = UDim2.new(1, 0, 0, 0)
            Row.AutomaticSize = Enum.AutomaticSize.Y
            Row.LayoutOrder = order
            Row.ZIndex = 5
            Row.Parent = page
            ApplyCorner(Row, UDim.new(0, 8))
            local stroke = ApplyStroke(Row, T.Border, 0.9, 1)
            ApplyPadding(Row, 10, 8, 10, 8)
            local limit = Instance.new("UISizeConstraint")
            limit.Parent = Row
            BindResponsive(function()
                limit.MinSize = Vector2.new(0, Px(minH or 28))
            end)
            return Row, stroke
        end

        -- Invisible click layer that also covers the row padding
        local function FullClick(row, z)
            local c = Instance.new("TextButton")
            c.Position = UDim2.fromOffset(-10, -8)
            c.Size = UDim2.new(1, 20, 1, 16)
            c.BackgroundTransparency = 1
            c.Text = ""
            c.AutoButtonColor = false
            c.ZIndex = z or 9
            c.Parent = row
            return c
        end

        local function HoverRow(target, row, stroke)
            target.MouseEnter:Connect(function()
                TweenService:Create(row, TweenFast, { BackgroundColor3 = T.SurfaceHover }):Play()
                TweenService:Create(stroke, TweenFast, { Transparency = 0.7 }):Play()
            end)
            target.MouseLeave:Connect(function()
                TweenService:Create(row, TweenFast, { BackgroundColor3 = T.Surface }):Play()
                TweenService:Create(stroke, TweenFast, { Transparency = 0.9 }):Play()
            end)
        end

        -- Title (+ optional muted detail) block, auto height
        local function TextBlock(parent, name, rightReserve)
            local Holder = Instance.new("Frame")
            Holder.BackgroundTransparency = 1
            Holder.Size = UDim2.new(1, -(rightReserve or 0), 0, 0)
            Holder.AutomaticSize = Enum.AutomaticSize.Y
            Holder.Position = UDim2.new(0, 0, 0, 0)
            Holder.ZIndex = 6
            Holder.Parent = parent
            local Lay = Instance.new("UIListLayout")
            Lay.SortOrder = Enum.SortOrder.LayoutOrder
            Lay.Padding = UDim.new(0, 1)
            Lay.Parent = Holder

            local TitleLbl = NewLabel(Holder, "", T.FontMedium, T.Text, SZ.Body, true)
            TitleLbl.Size = UDim2.new(1, 0, 0, 0)
            TitleLbl.AutomaticSize = Enum.AutomaticSize.Y
            TitleLbl.LayoutOrder = 1
            TitleLbl.ZIndex = 7

            local DetailLbl = NewLabel(Holder, "", T.Font, T.TextMuted, SZ.Detail, true)
            DetailLbl.Size = UDim2.new(1, 0, 0, 0)
            DetailLbl.AutomaticSize = Enum.AutomaticSize.Y
            DetailLbl.TextYAlignment = Enum.TextYAlignment.Top
            DetailLbl.LayoutOrder = 2
            DetailLbl.ZIndex = 7
            DetailLbl.Visible = false

            BindLang(function()
                local title, detail = SplitName(L(name))
                TitleLbl.Text = title
                DetailLbl.Text = detail or ""
                DetailLbl.Visible = detail ~= nil
            end)
            return Holder, TitleLbl, DetailLbl
        end

        -- ---------------------------------------------------------- Section
        function TabAPI:CreateSection(secTitle)
            local page, order = Target(self)
            local Sec = NewLabel(page, "", T.FontBold, T.TextMuted, SZ.Section, true)
            BindLang(function()
                Sec.Text = string.upper(L(tostring(secTitle or "SECTION")))
            end)
            Sec.Size = UDim2.new(1, 0, 0, 0)
            Sec.AutomaticSize = Enum.AutomaticSize.Y
            Sec.LayoutOrder = order
            Sec.ZIndex = 5
            ApplyPadding(Sec, 3, 5, 0, 1)
            return Sec
        end

        -- ------------------------------------------------------------ Label
        function TabAPI:CreateLabel(text, dynamic)
            local page, order = Target(self)
            local Row = MakeRow(page, order, 28)
            local Lbl = NewLabel(Row, text or "", T.Font, T.Text, SZ.Body - 0.5, true)
            if not dynamic then
                -- static label: re-translated on language change (dynamic labels set .Text themselves)
                BindLang(function() Lbl.Text = L(text or "") end)
            end
            Lbl.Size = UDim2.new(1, 0, 0, 0)
            Lbl.AutomaticSize = Enum.AutomaticSize.Y
            Lbl.RichText = true
            Lbl.TextYAlignment = Enum.TextYAlignment.Top
            Lbl.ZIndex = 6
            return Lbl
        end

        -- ----------------------------------------------------------- Button
        function TabAPI:CreateButton(opts)
            opts = opts or {}
            local page, order = Target(self)
            local Row, stroke = MakeRow(page, order, 28)

            local Holder, TitleLbl, DetailLbl = TextBlock(Row, opts.Name or "Button", 46)

            local Pill = Instance.new("TextLabel")
            Pill.AnchorPoint = Vector2.new(1, 0.5)
            Pill.Position = UDim2.new(1, 0, 0.5, 0)
            Pill.BackgroundColor3 = T.SurfaceAlt
            Pill.BorderSizePixel = 0
            Pill.Text = L("RUN")
            BindLang(function() Pill.Text = L("RUN") end)
            Pill.Font = T.FontBold
            Pill.TextColor3 = T.Text
            Pill.ZIndex = 7
            Pill.Parent = Row
            ApplyCorner(Pill, UDim.new(1, 0))
            Txt(Pill, 8, false)
            BindResponsive(function()
                Pill.Size = UDim2.fromOffset(Px(38), Px(18))
            end)

            local Click = FullClick(Row, 9)
            HoverRow(Click, Row, stroke)

            Click.MouseButton1Click:Connect(function()
                if opts.Callback then task.spawn(opts.Callback) end
                TweenService:Create(Pill, TweenFast, { BackgroundColor3 = T.Primary, TextColor3 = T.TextDark }):Play()
                task.delay(0.16, function()
                    if Pill and Pill.Parent then
                        TweenService:Create(Pill, TweenFast, { BackgroundColor3 = T.SurfaceAlt, TextColor3 = T.Text }):Play()
                    end
                end)
            end)
            return Row
        end

        -- ----------------------------------------------------------- Toggle
        local SW_W, SW_H, KNOB = 30, 16, 10
        function TabAPI:CreateToggle(opts)
            opts = opts or {}
            local page, order = Target(self)
            local state = opts.Default or false

            local Row, rowStroke = MakeRow(page, order, 28)
            TextBlock(Row, opts.Name or "Toggle", SW_W + 12)

            local Sw = Instance.new("Frame")
            Sw.AnchorPoint = Vector2.new(1, 0.5)
            Sw.Position = UDim2.new(1, 0, 0.5, 0)
            Sw.Size = UDim2.fromOffset(SW_W, SW_H)
            Sw.BackgroundColor3 = state and T.Primary or T.SurfaceAlt
            Sw.BorderSizePixel = 0
            Sw.ZIndex = 7
            Sw.Parent = Row
            ApplyCorner(Sw, UDim.new(1, 0))
            local swStroke = ApplyStroke(Sw, T.Border, state and 1 or 0.85, 1)

            local Dot = Instance.new("Frame")
            Dot.AnchorPoint = Vector2.new(0, 0.5)
            Dot.Size = UDim2.fromOffset(KNOB, KNOB)
            Dot.Position = state and UDim2.new(0, SW_W - KNOB - 3, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
            Dot.BackgroundColor3 = state and T.TextDark or T.TextMuted
            Dot.BorderSizePixel = 0
            Dot.ZIndex = 8
            Dot.Parent = Sw
            ApplyCorner(Dot, UDim.new(1, 0))

            local function Set(val, skipCallback)
                state = (val == true)
                TweenService:Create(Sw, TweenFast, { BackgroundColor3 = state and T.Primary or T.SurfaceAlt }):Play()
                TweenService:Create(swStroke, TweenFast, { Transparency = state and 1 or 0.85 }):Play()
                TweenService:Create(Dot, TweenFast, {
                    Position = state and UDim2.new(0, SW_W - KNOB - 3, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                    BackgroundColor3 = state and T.TextDark or T.TextMuted,
                }):Play()
                if not skipCallback and opts.Callback then
                    task.spawn(opts.Callback, state)
                end
            end

            local Click = FullClick(Row, 9)
            HoverRow(Click, Row, rowStroke)
            Click.MouseButton1Click:Connect(function()
                Set(not state, false)
            end)
            return { Set = Set, Get = function() return state end }
        end

        -- ----------------------------------------------------------- Slider
        function TabAPI:CreateSlider(opts)
            opts = opts or {}
            local page, order = Target(self)
            local min, max = opts.Min or 0, opts.Max or 100
            local step = opts.Step or 1
            local val = opts.Default or min

            local Row, rowStroke = MakeRow(page, order, 40)
            local RowLayout = Instance.new("UIListLayout")
            RowLayout.SortOrder = Enum.SortOrder.LayoutOrder
            RowLayout.Padding = UDim.new(0, 4)
            RowLayout.Parent = Row

            local Header = Instance.new("Frame")
            Header.BackgroundTransparency = 1
            Header.Size = UDim2.new(1, 0, 0, 0)
            Header.AutomaticSize = Enum.AutomaticSize.Y
            Header.LayoutOrder = 1
            Header.ZIndex = 6
            Header.Parent = Row
            local hMin = Instance.new("UISizeConstraint")
            hMin.Parent = Header
            BindResponsive(function() hMin.MinSize = Vector2.new(0, Px(20)) end)

            TextBlock(Header, opts.Name or "Slider", 64)

            local ValInput = Instance.new("TextBox")
            ValInput.AnchorPoint = Vector2.new(1, 0.5)
            ValInput.Position = UDim2.new(1, 0, 0.5, 0)
            ValInput.BackgroundColor3 = T.SurfaceAlt
            ValInput.BorderSizePixel = 0
            ValInput.Font = T.FontBold
            ValInput.TextColor3 = T.Text
            ValInput.Text = tostring(val)
            ValInput.ClearTextOnFocus = false
            ValInput.ClipsDescendants = true
            ValInput.ZIndex = 8
            ValInput.Parent = Header
            ApplyCorner(ValInput, UDim.new(0, 6))
            local valStroke = ApplyStroke(ValInput, T.Border, 0.86, 1)
            Txt(ValInput, SZ.Value, false)
            BindResponsive(function()
                ValInput.Size = UDim2.fromOffset(Px(54), Px(20))
            end)

            local Hit = Instance.new("Frame")
            Hit.BackgroundTransparency = 1
            Hit.Size = UDim2.new(1, 0, 0, 14)
            Hit.LayoutOrder = 2
            Hit.Active = true
            Hit.ZIndex = 6
            Hit.Parent = Row

            local Track = Instance.new("Frame")
            Track.AnchorPoint = Vector2.new(0, 0.5)
            Track.Position = UDim2.new(0, 0, 0.5, 0)
            Track.Size = UDim2.new(1, 0, 0, 5)
            Track.BackgroundColor3 = T.SurfaceAlt
            Track.BorderSizePixel = 0
            Track.ZIndex = 7
            Track.Parent = Hit
            ApplyCorner(Track, UDim.new(1, 0))

            local initRatio = math.clamp((val - min) / math.max(max - min, 0.001), 0, 1)
            local Fill = Instance.new("Frame")
            Fill.Size = UDim2.fromScale(initRatio, 1)
            Fill.BackgroundColor3 = T.Primary
            Fill.BorderSizePixel = 0
            Fill.ZIndex = 8
            Fill.Parent = Track
            ApplyCorner(Fill, UDim.new(1, 0))

            local Knob = Instance.new("Frame")
            Knob.AnchorPoint = Vector2.new(0.5, 0.5)
            Knob.Position = UDim2.fromScale(1, 0.5)
            Knob.Size = UDim2.fromOffset(11, 11)
            Knob.BackgroundColor3 = T.Secondary
            Knob.BorderSizePixel = 0
            Knob.ZIndex = 9
            Knob.Parent = Fill
            ApplyCorner(Knob, UDim.new(1, 0))

            local function SetValue(newVal, skipCallback)
                local snapped = math.floor((newVal - min) / step + 0.5) * step + min
                local clamped = math.clamp(snapped, min, max)
                if step >= 1 then
                    val = math.round(clamped)
                else
                    val = tonumber(string.format("%.2f", clamped))
                end
                local cleanRatio = math.clamp((val - min) / math.max(max - min, 0.001), 0, 1)
                ValInput.Text = tostring(val)
                TweenService:Create(Fill, TweenFast, { Size = UDim2.fromScale(cleanRatio, 1) }):Play()
                if not skipCallback and opts.Callback then
                    task.spawn(opts.Callback, val)
                end
            end

            ValInput.Focused:Connect(function()
                TweenService:Create(valStroke, TweenFast, { Transparency = 0.2 }):Play()
            end)
            ValInput.FocusLost:Connect(function()
                TweenService:Create(valStroke, TweenFast, { Transparency = 0.86 }):Play()
                local typedNum = tonumber(ValInput.Text)
                if typedNum then
                    SetValue(typedNum, false)
                else
                    ValInput.Text = tostring(val)
                end
            end)

            local function UpdateSlide(input)
                local ratio = math.clamp((input.Position.X - Track.AbsolutePosition.X) / math.max(Track.AbsoluteSize.X, 1), 0, 1)
                SetValue(min + (max - min) * ratio, false)
            end

            local moveConn, endConn
            local function StopSlide()
                if moveConn then moveConn:Disconnect() moveConn = nil end
                if endConn then endConn:Disconnect() endConn = nil end
            end
            Hit.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    UpdateSlide(inp)
                    StopSlide()
                    moveConn = UserInputService.InputChanged:Connect(function(i)
                        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
                            UpdateSlide(i)
                        end
                    end)
                    endConn = UserInputService.InputEnded:Connect(function(i)
                        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                            StopSlide()
                        end
                    end)
                end
            end)
            HoverRow(Hit, Row, rowStroke)

            return { Set = SetValue, Get = function() return val end }
        end

        -- --------------------------------------------------------- Dropdown
        function TabAPI:CreateDropdown(opts)
            opts = opts or {}
            local page, order = Target(self)
            local options = opts.Options or { "Default" }
            local current = opts.Default or options[1]

            local Row, rowStroke = MakeRow(page, order, 28)
            TextBlock(Row, opts.Name or "Dropdown", 130)

            local CycleBtn = Instance.new("TextButton")
            CycleBtn.AnchorPoint = Vector2.new(1, 0.5)
            CycleBtn.Position = UDim2.new(1, 0, 0.5, 0)
            CycleBtn.BackgroundColor3 = T.SurfaceAlt
            CycleBtn.BorderSizePixel = 0
            CycleBtn.Font = T.FontBold
            CycleBtn.TextColor3 = T.Text
            CycleBtn.Text = L(tostring(current))
            CycleBtn.AutoButtonColor = false
            CycleBtn.ClipsDescendants = true
            CycleBtn.TextTruncate = Enum.TextTruncate.AtEnd
            CycleBtn.ZIndex = 8
            CycleBtn.Parent = Row
            ApplyCorner(CycleBtn, UDim.new(1, 0))
            ApplyPadding(CycleBtn, 8, 0, 8, 0)
            local cycStroke = ApplyStroke(CycleBtn, T.Border, 0.86, 1)
            Txt(CycleBtn, SZ.Value, false)
            BindResponsive(function()
                CycleBtn.Size = UDim2.fromOffset(Px(118), Px(22))
            end)

            local function SetOption(newOpt, skipCallback)
                current = newOpt
                CycleBtn.Text = L(tostring(current))
                if not skipCallback and opts.Callback then
                    task.spawn(opts.Callback, current)
                end
            end
            BindLang(function() CycleBtn.Text = L(tostring(current)) end)
            local function Cycle(dir)
                local idx = table.find(options, current) or 1
                local nextIdx = ((idx - 1 + dir) % #options) + 1
                SetOption(options[nextIdx], false)
            end

            CycleBtn.MouseButton1Click:Connect(function() Cycle(1) end)
            CycleBtn.MouseButton2Click:Connect(function() Cycle(-1) end)
            CycleBtn.MouseEnter:Connect(function()
                TweenService:Create(cycStroke, TweenFast, { Transparency = 0.5 }):Play()
            end)
            CycleBtn.MouseLeave:Connect(function()
                TweenService:Create(cycStroke, TweenFast, { Transparency = 0.86 }):Play()
            end)

            local RowClick = FullClick(Row, 6)
            RowClick.MouseButton1Click:Connect(function() Cycle(1) end)
            HoverRow(RowClick, Row, rowStroke)

            return { Set = SetOption, Get = function() return current end }
        end

        -- ------------------------------------------------------------ Input
        function TabAPI:CreateInput(opts)
            opts = opts or {}
            local page, order = Target(self)
            local Row, rowStroke = MakeRow(page, order, 28)
            TextBlock(Row, opts.Name or "Input", 130)

            local Box = Instance.new("TextBox")
            Box.AnchorPoint = Vector2.new(1, 0.5)
            Box.Position = UDim2.new(1, 0, 0.5, 0)
            Box.BackgroundColor3 = T.SurfaceAlt
            Box.BorderSizePixel = 0
            Box.Text = opts.Default or ""
            Box.PlaceholderText = L(opts.Placeholder or "Enter text...")
            BindLang(function() Box.PlaceholderText = L(opts.Placeholder or "Enter text...") end)
            Box.PlaceholderColor3 = T.TextMuted
            Box.Font = T.Font
            Box.TextColor3 = T.Text
            Box.ClipsDescendants = true
            Box.ClearTextOnFocus = false
            Box.ZIndex = 8
            Box.Parent = Row
            ApplyCorner(Box, UDim.new(1, 0))
            ApplyPadding(Box, 8, 0, 8, 0)
            local boxStroke = ApplyStroke(Box, T.Border, 0.86, 1)
            Txt(Box, SZ.Value, false)
            BindResponsive(function()
                Box.Size = UDim2.fromOffset(Px(118), Px(22))
            end)

            Box.Focused:Connect(function()
                TweenService:Create(boxStroke, TweenFast, { Transparency = 0.2 }):Play()
            end)
            Box.FocusLost:Connect(function()
                TweenService:Create(boxStroke, TweenFast, { Transparency = 0.86 }):Play()
                if opts.Callback then task.spawn(opts.Callback, Box.Text) end
            end)
            HoverRow(Box, Row, rowStroke)
            return Box
        end

        -- ------------------------------------------------- Choice grid
        -- Grid of pill buttons (2 columns). choices = { {Value=, Label=}, ... }
        function TabAPI:CreateChoiceGrid(opts)
            opts = opts or {}
            local page, order = Target(self)
            local choices = opts.Choices or {}
            local current = opts.Default
            local Row = MakeRow(page, order, 28)

            local Grid = Instance.new("Frame")
            Grid.BackgroundTransparency = 1
            Grid.Size = UDim2.new(1, 0, 0, 0)
            Grid.AutomaticSize = Enum.AutomaticSize.Y
            Grid.ZIndex = 6
            Grid.Parent = Row
            local GL = Instance.new("UIGridLayout")
            GL.SortOrder = Enum.SortOrder.LayoutOrder
            GL.CellPadding = UDim2.fromOffset(6, 6)
            GL.Parent = Grid
            BindResponsive(function()
                GL.CellSize = UDim2.new(0.5, -3, 0, Px(28))
            end)

            local buttons = {}
            local function Refresh()
                for value, b in pairs(buttons) do
                    local on = (value == current)
                    b.BackgroundColor3 = on and T.Primary or T.SurfaceAlt
                    b.TextColor3 = on and T.TextDark or T.Text
                end
            end

            for i, ch in ipairs(choices) do
                local B = Instance.new("TextButton")
                B.LayoutOrder = i
                B.Text = ch.Label
                B.Font = T.FontBold
                B.TextColor3 = T.Text
                B.BackgroundColor3 = T.SurfaceAlt
                B.BorderSizePixel = 0
                B.AutoButtonColor = false
                B.TextTruncate = Enum.TextTruncate.AtEnd
                B.ZIndex = 8
                B.Parent = Grid
                ApplyCorner(B, UDim.new(1, 0))
                ApplyPadding(B, 8, 0, 8, 0)
                ApplyStroke(B, T.Border, 0.86, 1)
                Txt(B, SZ.Value, false)
                buttons[ch.Value] = B
                B.MouseButton1Click:Connect(function()
                    if current == ch.Value then return end
                    current = ch.Value
                    Refresh()
                    if opts.Callback then task.spawn(opts.Callback, current) end
                end)
            end
            Refresh()

            return {
                Set = function(value, skipCallback)
                    current = value
                    Refresh()
                    if not skipCallback and opts.Callback then task.spawn(opts.Callback, current) end
                end,
                Get = function() return current end,
            }
        end

        -- Language switcher: English / Indonesia / Thailand / Vietnam / Russia / China
        function TabAPI:AddLanguageSwitcher(callback)
            local lang = Hub.Lang
            if not lang then return nil end
            local choices = {}
            for _, code in ipairs(lang.Order) do
                table.insert(choices, { Value = code, Label = lang.Names[code] or code })
            end
            local cfg = (config and config.Config) or Hub.Config or {}
            local ctrl = self:CreateChoiceGrid({
                Choices = choices,
                Default = lang.Code,
                Callback = function(code)
                    lang.Set(code)
                    cfg.Language = code
                    if callback then pcall(callback, code) end
                end,
            })
            -- keep the highlighted button in sync if the language changes elsewhere
            lang.OnChange(function(code) ctrl.Set(code, true) end)
            return ctrl
        end

        -- ------------------------------------------- Compatibility wrappers
        function TabAPI:AddSection(secTitle)
            return self:CreateSection(secTitle)
        end

        function TabAPI:AddLabel(text, dynamic)
            return self:CreateLabel(text, dynamic)
        end

        function TabAPI:AddButton(name, callback)
            return self:CreateButton({ Name = name, Callback = callback })
        end

        local function Persist(callbackAfter)
            return function(v)
                if config and config.ScheduleAutoSave then
                    config.ScheduleAutoSave()
                elseif Hub.ScheduleAutoSave then
                    Hub.ScheduleAutoSave()
                end
                if callbackAfter then pcall(callbackAfter, v) end
            end
        end

        local function RegisterRefresher(fn)
            local refreshers = (config and config.UIControlRefreshers) or Hub.UIControlRefreshers
            if refreshers then table.insert(refreshers, fn) end
        end

        function TabAPI:AddToggle(name, configKey, callback)
            local cfg = (config and config.Config) or Hub.Config or {}
            local after = Persist(callback)
            local ctrl = self:CreateToggle({
                Name = name,
                Default = cfg[configKey] == true,
                Callback = function(state)
                    cfg[configKey] = state
                    after(state)
                end,
            })
            RegisterRefresher(function() ctrl.Set(cfg[configKey] == true, true) end)
            return ctrl
        end

        function TabAPI:AddSlider(name, configKey, minVal, maxVal, step, callback)
            local cfg = (config and config.Config) or Hub.Config or {}
            local after = Persist(callback)
            local ctrl = self:CreateSlider({
                Name = name,
                Min = minVal,
                Max = maxVal,
                Step = step or 1,
                Default = cfg[configKey] or minVal,
                Callback = function(val)
                    cfg[configKey] = val
                    after(val)
                end,
            })
            RegisterRefresher(function()
                if cfg[configKey] ~= nil then ctrl.Set(cfg[configKey], true) end
            end)
            return ctrl
        end

        function TabAPI:AddDropdown(name, configKey, options, callback)
            local cfg = (config and config.Config) or Hub.Config or {}
            local after = Persist(callback)
            local ctrl = self:CreateDropdown({
                Name = name,
                Options = options,
                Default = cfg[configKey] or options[1],
                Callback = function(val)
                    cfg[configKey] = val
                    after(val)
                end,
            })
            RegisterRefresher(function()
                if cfg[configKey] ~= nil then ctrl.Set(cfg[configKey], true) end
            end)
            return ctrl
        end

        function TabAPI:AddInput(name, configKey, placeholder, callback)
            local cfg = (config and config.Config) or Hub.Config or {}
            local after = Persist(callback)
            local box = self:CreateInput({
                Name = name,
                Placeholder = placeholder or "Enter text...",
                Default = tostring(cfg[configKey] or ""),
                Callback = function(text)
                    cfg[configKey] = text
                    after(text)
                end,
            })
            RegisterRefresher(function()
                if cfg[configKey] ~= nil then box.Text = tostring(cfg[configKey]) end
            end)
            return box
        end

        return TabAPI
    end

    SetWindowOpen(true)
    return WindowObj
end

Hub.UILib = UILib
return UILib
