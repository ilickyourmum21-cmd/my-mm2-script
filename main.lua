-- ╔══════════════════════════════════════════════════════╗
-- ║         VANT SCRIPT HUB  —  MM2 Edition             ║
-- ║         Murder Mystery 2 | PlaceId: 142823291        ║
-- ╚══════════════════════════════════════════════════════╝

local Players       = game:GetService("Players")
local RunService    = game:GetService("RunService")
local TweenService  = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace     = game:GetService("Workspace")

local lp            = Players.LocalPlayer
local camera        = Workspace.CurrentCamera

-- ── State ─────────────────────────────────────────────────────────────────
local State = {
    espEnabled       = true,
    killAll          = false,
    killAura         = false,
    killAuraRadius   = 15,
    aimbot           = false,
    autoFarmCoins    = false,
    noclip           = false,
    speedEnabled     = false,
    speedValue       = 16,
    jumpEnabled      = false,
    jumpValue        = 50,
    infiniteJump     = false,
    fullbright       = false,
    xray             = false,
    tracers          = false,
}

local TargetPlayerName = nil
local connections = {}
local espObjects  = {}
local tracers     = {}
local origTrans   = {}

local function addConn(c) table.insert(connections, c) end

local function cleanup()
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    connections = {}
    for _, obj in pairs(espObjects) do pcall(function() obj:Destroy() end) end
    espObjects = {}
    for _, t in pairs(tracers) do pcall(function() t:Remove() end) end
    tracers = {}
    for obj, t in pairs(origTrans) do pcall(function() obj.Transparency = t end) end
end

-- ═══════════════════════════════════════════════════════════════════════════
--  GUI CONSTRUCTION
-- ═══════════════════════════════════════════════════════════════════════════

local old = lp.PlayerGui:FindFirstChild("VantHub_MM2")
if old then old:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name            = "VantHub_MM2"
ScreenGui.ResetOnSpawn    = false
ScreenGui.ZIndexBehavior  = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder    = 999
ScreenGui.Parent          = lp.PlayerGui

-- ── Palette ───────────────────────────────────────────────────────────────
local C = {
    bg0        = Color3.fromRGB(12, 12, 12),
    bg1        = Color3.fromRGB(18, 18, 18),
    bg2        = Color3.fromRGB(24, 24, 24),
    bg3        = Color3.fromRGB(34, 34, 34),
    accent     = Color3.fromRGB(180, 180, 180),
    accentDim  = Color3.fromRGB(80, 80, 80),
    accentGlow = Color3.fromRGB(255, 255, 255),
    red        = Color3.fromRGB(220, 50, 50),  
    green      = Color3.fromRGB(50, 220, 50),  
    blue       = Color3.fromRGB(50, 140, 255), 
    gold       = Color3.fromRGB(200, 160, 60), 
    text       = Color3.fromRGB(230, 230, 230),
    textDim    = Color3.fromRGB(140, 140, 140),
    border     = Color3.fromRGB(45,  45,  45), 
    white      = Color3.fromRGB(255, 255, 255),
}

local function tween(obj, props, t)
    TweenService:Create(obj, TweenInfo.new(t or 0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props):Play()
end

local function stroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or C.border
    s.Thickness = thickness or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
end

local function corner(parent, radius)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, radius or 8);
    c.Parent = parent
end

local function mkFrame(parent, size, pos, color, name)
    local f = Instance.new("Frame")
    f.Name = name or "Frame"
    f.Size = size; f.Position = pos
    f.BackgroundColor3 = color or C.bg1; f.BorderSizePixel = 0
    f.Parent = parent
    return f
end

local function mkLabel(parent, text, size, pos, color, font, textSize)
    local l = Instance.new("TextLabel")
    l.Text = text
    l.Size = size; l.Position = pos
    l.BackgroundTransparency = 1
    l.TextColor3 = color or C.text
    l.Font = font or Enum.Font.GothamBlack
    l.TextSize = textSize or 13
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

-- ── Main window (LARGER SIZE) ─────────────────────────────────────────────
local Main = mkFrame(ScreenGui, UDim2.new(0, 560, 0, 400), UDim2.new(0.5, -280, 0.5, -230), C.bg0, "Main")
corner(Main, 10)
stroke(Main, C.border, 1)

-- ── Title bar ─────────────────────────────────────────────────────────────
local TitleBar = mkFrame(Main, UDim2.new(1, 0, 0, 42), UDim2.new(0,0,0,0), C.bg1, "TitleBar")
corner(TitleBar, 10)
local TitleBarFill = mkFrame(Main, UDim2.new(1, 0, 0, 10), UDim2.new(0,0,0,32), C.bg1, "TitleFill")
TitleBarFill.ZIndex = TitleBar.ZIndex - 1
stroke(TitleBarFill, C.border, 1)
local sep = mkFrame(Main, UDim2.new(1, 0, 0, 1), UDim2.new(0,0,0,42), C.border, "Sep")

-- ── VANT LOGO ─────────────────────────────────────────────────────────────
local TitleIcon = Instance.new("ImageLabel")
TitleIcon.Name = "Logo"
TitleIcon.Size = UDim2.new(0, 32, 0, 32)
TitleIcon.Position = UDim2.new(0, 10, 0.5, -15)
TitleIcon.BackgroundTransparency = 1
TitleIcon.Image = "rbxthumb://type=Asset&id=90947895050639&w=150&h=150"
TitleIcon.Visible = true
TitleIcon.Parent = TitleBar

-- Reopen Button (Now an ImageButton with the Logo)
local ReopenBtn = Instance.new("ImageButton", ScreenGui)
ReopenBtn.Size = UDim2.new(0, 44, 0, 44)
ReopenBtn.Position = UDim2.new(0.5, -22, 0, 20) -- Positioned at the top center of the screen
ReopenBtn.BackgroundTransparency = 1 -- Transparent background to blend in
ReopenBtn.Image = "rbxthumb://type=Asset&id=90947895050639&w=150&h=150"
ReopenBtn.Visible = false

-- Title container for stacking text vertically
local TitleContainer = Instance.new("Frame", TitleBar)
TitleContainer.Size = UDim2.new(0, 300, 1, 0)
TitleContainer.Position = UDim2.new(0, 48, 0, 0)
TitleContainer.BackgroundTransparency = 1

local TitleText = mkLabel(TitleContainer, "VANT SCRIPT  HUB", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 5), C.white, Enum.Font.GothamBold, 14)
local SubTitleText = mkLabel(TitleContainer, "MM2 edition", UDim2.new(1, 0, 0, 15), UDim2.new(0, 4, 0, 23), C.textDim, Enum.Font.Gotham, 11)

-- Close button
local CloseBtn = Instance.new("TextButton", TitleBar)
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -36, 0.5, -13)
CloseBtn.BackgroundColor3 = C.bg1; CloseBtn.Text = "X"; CloseBtn.TextColor3 = C.textDim
CloseBtn.Font = Enum.Font.GothamBlack; CloseBtn.TextSize = 14
corner(CloseBtn, 4)

CloseBtn.MouseEnter:Connect(function() tween(CloseBtn, {BackgroundColor3 = C.bg3, TextColor3 = C.red}, 0.1) end)
CloseBtn.MouseLeave:Connect(function() tween(CloseBtn, {BackgroundColor3 = C.bg1, TextColor3 = C.textDim}, 0.1) end)
CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy(); cleanup() end)

-- Minimize & Reopen
local MinBtn = Instance.new("TextButton", TitleBar)
MinBtn.Size = UDim2.new(0, 26, 0, 26)
MinBtn.Position = UDim2.new(1, -68, 0.5, -13)
MinBtn.BackgroundColor3 = C.bg1; MinBtn.Text = "─"; MinBtn.TextColor3 = C.textDim
MinBtn.Font = Enum.Font.GothamBold; MinBtn.TextSize = 15
corner(MinBtn, 4)

MinBtn.MouseEnter:Connect(function() tween(MinBtn, {BackgroundColor3 = C.bg3, TextColor3 = C.white}, 0.1) end)
MinBtn.MouseLeave:Connect(function() tween(MinBtn, {BackgroundColor3 = C.bg1, TextColor3 = C.textDim}, 0.1) end)
MinBtn.MouseButton1Click:Connect(function() Main.Visible = false; ReopenBtn.Visible = true end)
ReopenBtn.MouseButton1Click:Connect(function() Main.Visible = true; ReopenBtn.Visible = false end)

-- ── Drag logic (Main Window) ──────────────────────────────────────────────
local dragStart, startPos, dragging
TitleBar.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true; dragStart = inp.Position; startPos = Main.Position
    end
end)
TitleBar.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)
UserInputService.InputChanged:Connect(function(inp)
    if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = inp.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- ── Drag logic (Reopen Button) ────────────────────────────────────────────
local rDragStart, rStartPos, rDragging
ReopenBtn.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
        rDragging = true
        rDragStart = inp.Position; rStartPos = ReopenBtn.Position
    end
end)
ReopenBtn.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then rDragging = false end
end)
UserInputService.InputChanged:Connect(function(inp)
    if rDragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = inp.Position - rDragStart
        ReopenBtn.Position = UDim2.new(rStartPos.X.Scale, rStartPos.X.Offset + delta.X, rStartPos.Y.Scale, rStartPos.Y.Offset + delta.Y)
    end
end)

-- ── Tab bar ───────────────────────────────────────────────────────────────
local TabBar = mkFrame(Main, UDim2.new(0, 140, 1, -43), UDim2.new(0, 0, 0, 43), C.bg1, "TabBar")
stroke(TabBar, C.border, 1)
local TabList = Instance.new("UIListLayout", TabBar)
TabList.SortOrder = Enum.SortOrder.LayoutOrder
TabList.Padding = UDim.new(0, 4)
local TabPad = Instance.new("UIPadding", TabBar)
TabPad.PaddingTop = UDim.new(0, 10); TabPad.PaddingLeft = UDim.new(0, 8)
TabPad.PaddingRight = UDim.new(0, 8)

local ContentArea = mkFrame(Main, UDim2.new(1, -140, 1, -43), UDim2.new(0, 140, 0, 43), C.bg0, "ContentArea")

local tabs, panels, activeTab = {}, {}, nil

local TAB_DEFS = {
    { name = "Main",      icon = "rbxassetid://7733911828" }, 
    { name = "Target",    icon = "rbxassetid://7733920644" }, 
    { name = "Roles",     icon = "rbxassetid://7734053426" }, 
    { name = "Visuals",   icon = "rbxassetid://7733774602" }, 
    { name = "Player",    icon = "rbxassetid://6034287594" }, 
    { name = "Teleport",  icon = "rbxassetid://10709811445" }, 
    { name = "Settings",  icon = "rbxassetid://7734053495" }, 
}

local function selectTab(name)
    if activeTab == name then return end
    activeTab = name
    for tname, data in pairs(tabs) do
        tween(data.btn, {BackgroundColor3 = (tname == name and C.accentDim or C.bg1)}, 0.14)
        tween(data.lbl, {TextColor3 = (tname == name and C.accentGlow or C.textDim)}, 0.14)
        if data.img then
            tween(data.img, {ImageColor3 = (tname == name and C.accentGlow or C.textDim)}, 0.14)
        end
    end
    for pname, p in pairs(panels) do p.panel.Visible = (pname == name) end
end

for _, def in ipairs(TAB_DEFS) do
    local btn = Instance.new("TextButton", TabBar)
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.BackgroundColor3 = C.bg1; btn.Text = ""
    btn.BorderSizePixel = 0; btn.LayoutOrder = #tabs + 1
    corner(btn, 6)

    local img = Instance.new("ImageLabel", btn)
    img.Size = UDim2.new(0, 16, 0, 16)
    img.Position = UDim2.new(0, 12, 0.5, -8)
    img.BackgroundTransparency = 1
    img.Image = def.icon
    img.ImageColor3 = C.textDim

    local lbl = mkLabel(btn, def.name, UDim2.new(1, -36, 1, 0), UDim2.new(0, 36, 0, 0), C.textDim, Enum.Font.GothamBold, 13)

    btn.MouseEnter:Connect(function() 
        if activeTab ~= def.name then 
            tween(btn, {BackgroundColor3 = C.bg2}, 0.1)
            tween(lbl, {TextColor3 = C.text}, 0.1)
            tween(img, {ImageColor3 = C.text}, 0.1)
        end 
    end)
    btn.MouseLeave:Connect(function() 
        if activeTab ~= def.name then 
            tween(btn, {BackgroundColor3 = C.bg1}, 0.1)
            tween(lbl, {TextColor3 = C.textDim}, 0.1)
            tween(img, {ImageColor3 = C.textDim}, 0.1)
        end 
    end)
    btn.MouseButton1Click:Connect(function() selectTab(def.name) end)
    tabs[def.name] = {btn = btn, lbl = lbl, img = img}

    local panel = mkFrame(ContentArea, UDim2.new(1, 0, 1, 0), UDim2.new(0,0,0,0), C.bg0, def.name .. "Panel")
    panel.Visible = false
    local scroll = Instance.new("ScrollingFrame", panel)
    scroll.Size = UDim2.new(1, 0, 1, 0)
    scroll.BackgroundTransparency = 1; scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = C.border; scroll.BorderSizePixel = 0
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y

    local listLayout = Instance.new("UIListLayout", scroll)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Padding = UDim.new(0, 6)
    local pad2 = Instance.new("UIPadding", scroll)
    pad2.PaddingTop = UDim.new(0, 14)
    pad2.PaddingLeft = UDim.new(0, 14)
    pad2.PaddingRight = UDim.new(0, 14)
    pad2.PaddingBottom = UDim.new(0, 14)

    panels[def.name] = {panel = panel, scroll = scroll}
end

-- ══════════════════════════════════════════════════════════════════════════
--  COMPONENT BUILDERS
-- ══════════════════════════════════════════════════════════════════════════

local function mkSectionHeader(scroll, label)
    local h = mkFrame(scroll, UDim2.new(1, 0, 0, 20), UDim2.new(0,0,0,0), Color3.fromRGB(0,0,0,0))
    h.BackgroundTransparency = 1
    mkLabel(h, label, UDim2.new(0, 200, 1, 0), UDim2.new(0, 0, 0, 0), C.textDim, Enum.Font.GothamBlack, 11)
    mkFrame(h, UDim2.new(1, 0, 0, 1), UDim2.new(0, 0, 1, 0), C.border)
    return h
end

local function mkToggle(scroll, label, stateKey, onToggle)
    local row = mkFrame(scroll, UDim2.new(1, 0, 0, 32), UDim2.new(0,0,0,0), C.bg2)
    corner(row, 6)
    stroke(row, C.border, 1)
    mkLabel(row, label, UDim2.new(0, 200, 1, 0), UDim2.new(0, 10, 0, 0), C.text, Enum.Font.GothamBold, 12)

    local pill = mkFrame(row, UDim2.new(0, 32, 0, 16), UDim2.new(1, -42, 0.5, -8), C.bg0)
    corner(pill, 8)
    stroke(pill, C.border, 1)
    local knob = mkFrame(pill, UDim2.new(0, 12, 0, 12), UDim2.new(0, 2, 0.5, -6), C.textDim)
    corner(knob, 6)

    local function refresh()
        if State[stateKey] then
            tween(pill, {BackgroundColor3 = C.accentDim}, 0.15)
            tween(knob, {Position = UDim2.new(0, 18, 0.5, -6), BackgroundColor3 = C.white}, 0.15)
        else
            tween(pill, {BackgroundColor3 = C.bg0}, 0.15)
            tween(knob, {Position = UDim2.new(0, 2, 0.5, -6), BackgroundColor3 = C.textDim}, 0.15)
        end
    end
    refresh()

    local btn = Instance.new("TextButton", row)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1; btn.Text = ""
    btn.MouseButton1Click:Connect(function() State[stateKey] = not State[stateKey]; refresh(); if onToggle then onToggle(State[stateKey]) end end)
    btn.MouseEnter:Connect(function() tween(row, {BackgroundColor3 = C.bg3}, 0.1) end)
    btn.MouseLeave:Connect(function() tween(row, {BackgroundColor3 = C.bg2}, 0.1) end)
    return row
end

local function mkButton(scroll, label, onClick)
    local row = mkFrame(scroll, UDim2.new(1, 0, 0, 32), UDim2.new(0,0,0,0), C.bg2)
    corner(row, 6)
    stroke(row, C.border, 1)
    local lbl = mkLabel(row, label, UDim2.new(1, -20, 1, 0), UDim2.new(0, 10, 0, 0), C.text, Enum.Font.GothamBold, 12)
    lbl.TextXAlignment = Enum.TextXAlignment.Center

    local btn = Instance.new("TextButton", row)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1; btn.Text = ""
    btn.MouseEnter:Connect(function() tween(row, {BackgroundColor3 = C.bg3}, 0.1) end)
    btn.MouseLeave:Connect(function() tween(row, {BackgroundColor3 = C.bg2}, 0.1) end)
    btn.MouseButton1Click:Connect(function() pcall(onClick) end)
    return row
end

local function mkSlider(scroll, label, min, max, default, onSlide)
    local row = mkFrame(scroll, UDim2.new(1, 0, 0, 46), UDim2.new(0,0,0,0), C.bg2)
    corner(row, 6)
    stroke(row, C.border, 1)

    mkLabel(row, label, UDim2.new(0, 200, 0, 22), UDim2.new(0, 10, 0, 2), C.text, Enum.Font.GothamBold, 12)
    local valLbl = mkLabel(row, tostring(default), UDim2.new(0, 50, 0, 22), UDim2.new(1, -60, 0, 2), C.accent, Enum.Font.GothamBlack, 12)
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    
    local sliderBg = mkFrame(row, UDim2.new(1, -20, 0, 4), UDim2.new(0, 10, 1, -12), C.bg0)
    corner(sliderBg, 2)
    local fill = mkFrame(sliderBg, UDim2.new(0, 0, 1, 0), UDim2.new(0, 0, 0, 0), C.accentDim)
    corner(fill, 2)
    
    local function updateSlider(val)
        val = math.clamp(val, min, max)
        valLbl.Text = tostring(math.floor(val))
        fill.Size = UDim2.new((val - min) / (max - min), 0, 1, 0)
        if onSlide then onSlide(val) end
    end
    updateSlider(default)
    
    local btn = Instance.new("TextButton", sliderBg)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1; btn.Text = ""
    local dragging = false
    btn.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end end)
    btn.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local pct = math.clamp((input.Position.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
            updateSlider(min + (pct * (max - min)))
        end
    end)
    return row
end

local function mkDropdown(scroll, label, getOptions, onSelect)
    local row = mkFrame(scroll, UDim2.new(1, 0, 0, 32), UDim2.new(0,0,0,0), C.bg2)
    corner(row, 6)
    stroke(row, C.border, 1)
    mkLabel(row, label, UDim2.new(0, 150, 1, 0), UDim2.new(0, 10, 0, 0), C.text, Enum.Font.GothamBold, 12)
    
    local valBtn = Instance.new("TextButton", row)
    valBtn.Size = UDim2.new(0, 130, 0, 22)
    valBtn.Position = UDim2.new(1, -140, 0.5, -11)
    valBtn.BackgroundColor3 = C.bg1; valBtn.Text = "Select..."
    valBtn.TextColor3 = C.text
    valBtn.Font = Enum.Font.GothamBold; valBtn.TextSize = 11; corner(valBtn, 4)
    stroke(valBtn, C.border, 1)

    local listContainer = mkFrame(scroll, UDim2.new(1, 0, 0, 0), UDim2.new(0,0,0,0), C.bg1)
    listContainer.ClipsDescendants = true
    listContainer.Visible = false
    corner(listContainer, 6); stroke(listContainer, C.border, 1)
    
    local listLayout = Instance.new("UIListLayout", listContainer)
    listLayout.Padding = UDim.new(0, 2)
    local listPad = Instance.new("UIPadding", listContainer)
    listPad.PaddingTop = UDim.new(0, 4)
    listPad.PaddingBottom = UDim.new(0, 4)
    listPad.PaddingLeft = UDim.new(0, 4)
    listPad.PaddingRight = UDim.new(0, 4)

    local expanded = false
    valBtn.MouseButton1Click:Connect(function()
        expanded = not expanded
        if expanded then
            for _, c in ipairs(listContainer:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
            local options = getOptions()
            for _, opt in ipairs(options) do
                local obtn = Instance.new("TextButton", listContainer)
                obtn.Size = UDim2.new(1, 0, 0, 30); obtn.BackgroundColor3 = C.bg1
                obtn.Text = type(opt) == "table" and opt.name or opt
                obtn.TextColor3 = C.textDim; obtn.Font = Enum.Font.GothamBold; obtn.TextSize = 11
                if type(opt) == "table" and opt.image then
                    obtn.TextXAlignment = Enum.TextXAlignment.Left
                    Instance.new("UIPadding", obtn).PaddingLeft = UDim.new(0, 32)
                    local img = Instance.new("ImageLabel", obtn)
                    img.Size = UDim2.new(0, 20, 0, 20)
                    img.Position = UDim2.new(0, -28, 0.5, -10)
                    img.BackgroundTransparency = 1
                    img.Image = opt.image; corner(img, 10)
                end
                corner(obtn, 4)
                obtn.MouseButton1Click:Connect(function()
                    valBtn.Text = type(opt) == "table" and opt.name or opt
                    if onSelect then onSelect(valBtn.Text) end
                    expanded = false; tween(listContainer, {Size = UDim2.new(1, 0, 0, h)}, 0.15); task.wait(0.15); listContainer.Visible = false
                end)
                obtn.MouseEnter:Connect(function() tween(obtn, {BackgroundColor3 = C.bg2, TextColor3 = C.white}, 0.1) end)
                obtn.MouseLeave:Connect(function() tween(obtn, {BackgroundColor3 = C.bg1, TextColor3 = C.textDim}, 0.1) end)
            end
            local h = math.min(#options * 32 + 8, 160)
            listContainer.Visible = true
            tween(listContainer, {Size = UDim2.new(1, 0, 0, h)}, 0.15)
        else
            tween(listContainer, {Size = UDim2.new(1, 0, 0, 0)}, 0.15)
            task.wait(0.15); listContainer.Visible = false
        end
    end)
    return row, valBtn
end

-- ══════════════════════════════════════════════════════════════════════════
--  EXPLOIT LOGIC
-- ══════════════════════════════════════════════════════════════════════════

local function getRolePlayers()
    local murderer, sheriff
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp then
            local tools = {}
            if p.Character then for _, t in ipairs(p.Character:GetChildren()) do if t:IsA("Tool") then table.insert(tools, t) end end end
            local bp = p:FindFirstChild("Backpack")
            if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") then table.insert(tools, t) end end end
            
            for _, t in ipairs(tools) do
                local lowerName = t.Name:lower()
                if t.Name == "Gun" then
                    sheriff = p
                elseif lowerName:find("knife") or lowerName:find("blade") or lowerName:find("slasher") or lowerName:find("saw") or lowerName:find("scythe") or lowerName:find("axe") or lowerName:find("candy") or lowerName:find("luger") or lowerName:find("corrupt") or lowerName:find("laser") then
                    murderer = p
                else
                    if t.Name ~= "Radio" and t.Name ~= "Teddy" and t.Name ~= "ChocolateMilk" and t.Name ~= "Pizza" then
                        murderer = p
                    end
                end
            end
        end
    end
    return murderer, sheriff
end

local function updateESP()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp then
            local char = p.Character
            if not char then
                if espObjects[p] then
                    espObjects[p]:Destroy()
                    espObjects[p] = nil
                end
                continue
            end
            
            local color = C.green
            local tools = {}
            for _, t in ipairs(char:GetChildren()) do if t:IsA("Tool") then table.insert(tools, t) end end
            local bp = p:FindFirstChild("Backpack")
            if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") then table.insert(tools, t) end end end
            
            for _, t in ipairs(tools) do
                if t.Name == "Gun" then color = C.blue break
                elseif t.Name ~= "Radio" and t.Name ~= "Teddy" and t.Name ~= "ChocolateMilk" and t.Name ~= "Pizza" then color = C.red break end
            end
            
            local hl = espObjects[p]
            -- Make sure the highlight exists and is on the CURRENT character model
            if not hl or not hl.Parent or hl.Parent ~= char then
                if hl then hl:Destroy() end
                hl = Instance.new("Highlight")
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.FillTransparency = 0.5
                hl.OutlineTransparency = 0
                hl.Parent = char
                espObjects[p] = hl
            end
            
            hl.FillColor = color
            hl.OutlineColor = color
            hl.Enabled = State.espEnabled
        end
    end
end
addConn(RunService.Heartbeat:Connect(updateESP))
addConn(Players.PlayerRemoving:Connect(function(p) if espObjects[p] then espObjects[p]:Destroy(); espObjects[p] = nil end end))

local function updateTracers()
    if not State.tracers then
        for _, t in pairs(tracers) do t.Visible = false end
        return
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local pos, vis = camera:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)
            if vis then
                local line = tracers[p]
                if not line then
                    line = Drawing.new("Line")
                    line.Thickness = 1.5; line.Color = C.text; line.Transparency = 0.6
                    tracers[p] = line
                end
                line.From = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y)
                line.To = Vector2.new(pos.X, pos.Y)
                line.Visible = true
            else
                if tracers[p] then tracers[p].Visible = false end
            end
        else
            if tracers[p] then tracers[p].Visible = false end
        end
    end
end
addConn(RunService.RenderStepped:Connect(updateTracers))

-- Sheriff Aimbot Logic
addConn(RunService.RenderStepped:Connect(function()
    if State.aimbot then
        local char = lp.Character
        -- Only lock on if the player physically has the Gun equipped in their character
        if char and char:FindFirstChild("Gun") then
            local m, _ = getRolePlayers()
            if m and m.Character and m.Character:FindFirstChild("HumanoidRootPart") then
                local targetPos = m.Character.HumanoidRootPart.Position
                camera.CFrame = CFrame.new(camera.CFrame.Position, targetPos)
            end
        end
    end
end))

local function flingPlayer(targetPlayer)
    if not targetPlayer or not targetPlayer.Character then return end
    local lpChar = lp.Character
    if not lpChar or not lpChar:FindFirstChild("HumanoidRootPart") then return end
    local hrp = lpChar.HumanoidRootPart
    local oldPos = hrp.CFrame
    
    local bambam = Instance.new("BodyAngularVelocity", hrp)
    bambam.AngularVelocity = Vector3.new(0, 99999, 0)
    bambam.MaxTorque = Vector3.new(0, math.huge, 0)
    bambam.P = math.huge
    
    for _, v in ipairs(lpChar:GetChildren()) do
        if v:IsA("BasePart") then
            v.Massless = true
        end
    end
    
    local t = tick()
    local conn
    conn = RunService.Stepped:Connect(function()
        if targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
            hrp.CFrame = targetPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 0)
            lpChar.Humanoid.PlatformStand = true
        else
            t = 0 
        end
    end)
    
    repeat task.wait() until tick() - t > 1.5
    
    conn:Disconnect()
    bambam:Destroy()
    
    for _, v in ipairs(lpChar:GetChildren()) do
        if v:IsA("BasePart") then
            v.Massless = false
        end
    end
    
    lpChar.Humanoid.PlatformStand = false
    
    task.wait(0.1)
    hrp.Velocity = Vector3.zero
    hrp.RotVelocity = Vector3.zero
    hrp.CFrame = oldPos
end

-- ══════════════════════════════════════════════════════════════════════════
--  POPULATE TABS
-- ══════════════════════════════════════════════════════════════════════════

-- ── Main Tab ──────────────────────────────────────────────────────────────
do
    local sc = panels["Main"].scroll
    
    -- 1. Automation Section
    mkSectionHeader(sc, "Automation").Parent = sc
    
    local autoFarmLoop = nil
    mkToggle(sc, "Auto Farm Coins", "autoFarmCoins", function(on)
        if on then
            autoFarmLoop = task.spawn(function()
                while State.autoFarmCoins do
                    if lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") then
                        local hrp = lp.Character.HumanoidRootPart
                        local coins = {}
                        for _, v in ipairs(Workspace:GetDescendants()) do
                            if v.Name == "Coin_Server" and v:IsA("BasePart") and v.Transparency < 1 then
                                table.insert(coins, v)
                            end
                        end
                        if #coins > 0 then
                            for _, coin in ipairs(coins) do
                                if not State.autoFarmCoins then break end
                                if coin and coin.Parent then
                                    hrp.CFrame = coin.CFrame
                                    task.wait(0.15) 
                                end
                            end
                        end
                    end
                    task.wait(0.5)
                end
            end)
        end
    end).Parent = sc
    
    mkButton(sc, "Auto Grab Gun", function()
        local gunDrop = Workspace:FindFirstChild("GunDrop", true)
        if gunDrop and gunDrop:IsA("BasePart") and lp.Character then 
            lp.Character:PivotTo(gunDrop.CFrame) 
        end
    end).Parent = sc

    -- 2. Combat Features Section
    mkSectionHeader(sc, "Combat Features").Parent = sc
    
    local killAllLoop = nil
    mkToggle(sc, "Kill All (Equips Knife & Clicks)", "killAll", function(on)
        if on then
            killAllLoop = task.spawn(function()
                while State.killAll do
                    local bp = lp:FindFirstChild("Backpack"); local char = lp.Character
                    local knife = (bp and bp:FindFirstChild("Knife")) or (char and char:FindFirstChild("Knife"))
                    if knife then
                        if knife.Parent == bp then knife.Parent = char end
                        for _, p in ipairs(Players:GetPlayers()) do
                            if not State.killAll then break end
                            if p ~= lp and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                                local eHum = p.Character:FindFirstChild("Humanoid")
                                if eHum and eHum.Health > 0 then
                                    char.HumanoidRootPart.CFrame = p.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 1.5)
                                    knife:Activate()
                                    task.wait(0.1)
                                end
                            end
                        end
                    end
                    task.wait(0.2)
                end
            end)
        end
    end).Parent = sc

    local killAuraLoop = nil
    local auraSliderBlocker = nil

    mkToggle(sc, "Kill Aura", "killAura", function(on)
        if auraSliderBlocker then
            auraSliderBlocker.Visible = not on
        end

        if on then
            killAuraLoop = task.spawn(function()
                while State.killAura do
                    local bp = lp:FindFirstChild("Backpack"); local char = lp.Character
                    local knife = (bp and bp:FindFirstChild("Knife")) or (char and char:FindFirstChild("Knife"))
                    if knife and char and char:FindFirstChild("HumanoidRootPart") then
                        if knife.Parent == bp then knife.Parent = char end
                        local hrp = char.HumanoidRootPart
                        for _, p in ipairs(Players:GetPlayers()) do
                            if not State.killAura then break end
                            if p ~= lp and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                                local eHum = p.Character:FindFirstChild("Humanoid")
                                local eHrp = p.Character.HumanoidRootPart
                                if eHum and eHum.Health > 0 then
                                    local dist = (hrp.Position - eHrp.Position).Magnitude
                                    if dist <= State.killAuraRadius then
                                        local oldPos = hrp.CFrame
                                        hrp.CFrame = eHrp.CFrame * CFrame.new(0, 0, 1.5)
                                        knife:Activate()
                                        task.wait(0.05)
                                        hrp.CFrame = oldPos
                                    end
                                end
                            end
                        end
                    end
                    task.wait(0.1)
                end
            end)
        end
    end).Parent = sc

    -- Create Slider Instance
    local auraSlider = mkSlider(sc, "Kill Aura Distance", 5, 100, 15, function(v) State.killAuraRadius = v end)
    auraSlider.Parent = sc
    
    -- Add Grey-Out Blocker for Slider
    auraSliderBlocker = Instance.new("TextButton", auraSlider)
    auraSliderBlocker.Size = UDim2.new(1, 0, 1, 0)
    auraSliderBlocker.BackgroundColor3 = C.bg0 
    auraSliderBlocker.BackgroundTransparency = 0.5 
    auraSliderBlocker.Text = ""
    auraSliderBlocker.ZIndex = 10
    auraSliderBlocker.Visible = not State.killAura 

    mkToggle(sc, "Sheriff Aimbot (Equip Gun)", "aimbot", nil).Parent = sc

    -- 3. Targeted Actions Section
    mkSectionHeader(sc, "Targeted Actions").Parent = sc
    
    mkButton(sc, "Kill Nearest Player", function()
        local bp = lp:FindFirstChild("Backpack")
        local char = lp.Character
        local knife = (bp and bp:FindFirstChild("Knife")) or (char and char:FindFirstChild("Knife"))
        if not knife or not char or not char:FindFirstChild("HumanoidRootPart") then return end
        
        local hrp = char.HumanoidRootPart
        local nearest, minDist = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= lp and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local eHum = p.Character:FindFirstChild("Humanoid")
                if eHum and eHum.Health > 0 then
                    local dist = (hrp.Position - p.Character.HumanoidRootPart.Position).Magnitude
                    if dist < minDist then minDist = dist; nearest = p end
                end
            end
        end
        
        if nearest then
            if knife.Parent == bp then knife.Parent = char end
            local oldPos = hrp.CFrame
            hrp.CFrame = nearest.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 1.5)
            task.wait(0.05)
            knife:Activate()
            task.wait(0.1)
            hrp.CFrame = oldPos
        end
    end).Parent = sc

    mkButton(sc, "Fling Murderer", function() local m, _ = getRolePlayers(); if m then flingPlayer(m) end end).Parent = sc
    mkButton(sc, "Fling Sheriff", function() local _, s = getRolePlayers(); if s then flingPlayer(s) end end).Parent = sc
end

-- ── Target Tab ────────────────────────────────────────────────────────────
do
    local sc = panels["Target"].scroll
    mkSectionHeader(sc, "Target Player").Parent = sc

    local function getPlayerOptions()
        local options = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= lp then table.insert(options, {name = p.Name, image = "rbxthumb://type=AvatarHeadShot&id=" .. p.UserId .. "&w=48&h=48"}) end
        end
        return options
    end
    mkDropdown(sc, "Select Player", getPlayerOptions, function(sel) TargetPlayerName = sel end)
    
    mkSectionHeader(sc, "Player Actions").Parent = sc
    mkButton(sc, "Teleport To", function()
        if TargetPlayerName then
            local p = Players:FindFirstChild(TargetPlayerName)
            if p and p.Character then
                local pivot = p.Character:GetPivot()
                lp.Character:PivotTo(CFrame.new(pivot.Position + (pivot.LookVector * 3), pivot.Position))
                local hrp = lp.Character:FindFirstChild("HumanoidRootPart")
                if hrp then hrp.Velocity = Vector3.zero end
            end
        end
    end).Parent = sc
    
    mkButton(sc, "Fling Target", function()
        if TargetPlayerName then local p = Players:FindFirstChild(TargetPlayerName); if p then flingPlayer(p) end end
    end).Parent = sc

    mkButton(sc, "Spectate Target", function()
        if TargetPlayerName then
            local p = Players:FindFirstChild(TargetPlayerName)
            if p and p.Character then camera.CameraSubject = p.Character:FindFirstChild("Humanoid") end
        end
    end).Parent = sc

    mkButton(sc, "Unspectate", function()
        if lp.Character and lp.Character:FindFirstChild("Humanoid") then camera.CameraSubject = lp.Character.Humanoid end
    end).Parent = sc
end

-- ── Roles Tab ─────────────────────────────────────────────────────────────
do
    local sc = panels["Roles"].scroll
    mkSectionHeader(sc, "Current Roles").Parent = sc
    
    local mLabelRow = mkFrame(sc, UDim2.new(1, 0, 0, 32), UDim2.new(0,0,0,0), C.bg2)
    corner(mLabelRow, 6); stroke(mLabelRow, C.border, 1)
    local mLabel = mkLabel(mLabelRow, "Murderer: Unknown", UDim2.new(1, -20, 1, 0), UDim2.new(0, 10, 0, 0), C.red)
    
    local sLabelRow = mkFrame(sc, UDim2.new(1, 0, 0, 32), UDim2.new(0,0,0,0), C.bg2)
    corner(sLabelRow, 6)
    stroke(sLabelRow, C.border, 1)
    local sLabel = mkLabel(sLabelRow, "Sheriff: Unknown", UDim2.new(1, -20, 1, 0), UDim2.new(0, 10, 0, 0), C.blue)

    addConn(RunService.Heartbeat:Connect(function()
        local m, s = getRolePlayers()
        mLabel.Text = "Murderer: " .. (m and m.Name or "Unknown")
        sLabel.Text = "Sheriff: " .. (s and s.Name or "Unknown")
    end))
end

-- ── Visuals Tab (MASSIVELY UPGRADED) ──────────────────────────────────────
do
    local sc = panels["Visuals"].scroll
    mkSectionHeader(sc, "ESP Settings").Parent = sc
    mkToggle(sc, "Player ESP (Highlights)", "espEnabled", nil).Parent = sc
    mkToggle(sc, "Player Tracers", "tracers", function() updateTracers() end).Parent = sc
    
    mkSectionHeader(sc, "Environment").Parent = sc
    mkToggle(sc, "Fullbright", "fullbright", function(on)
        local lighting = game:GetService("Lighting")
        if on then
            lighting.Ambient = Color3.new(1,1,1); lighting.Brightness = 2; lighting.GlobalShadows = false
        else
            lighting.Ambient = Color3.new(0.5,0.5,0.5)
            lighting.Brightness = 1; lighting.GlobalShadows = true
        end
    end).Parent = sc

    mkToggle(sc, "X-Ray (See through map)", "xray", function(on)
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") and not v.Parent:FindFirstChild("Humanoid") then
                if on then
                    if origTrans[v] == nil then origTrans[v] = v.Transparency end
                    v.Transparency = 0.8
                else
                    if origTrans[v] ~= nil then v.Transparency = origTrans[v] end
                end
            end
        end
    end).Parent = sc
end

-- ── Player Tab ────────────────────────────────────────────────────────────
do
    local sc = panels["Player"].scroll
    mkSectionHeader(sc, "Modifications").Parent = sc
    mkToggle(sc, "Enable WalkSpeed", "speedEnabled", nil).Parent = sc
    mkSlider(sc, "Speed Value", 16, 150, 16, function(v) State.speedValue = v end).Parent = sc
    mkToggle(sc, "Enable JumpPower", "jumpEnabled", nil).Parent = sc
    mkSlider(sc, "Jump Value", 50, 300, 50, function(v) State.jumpValue = v end).Parent = sc
    mkToggle(sc, "Infinite Jump", "infiniteJump", nil).Parent = sc
    mkToggle(sc, "Noclip", "noclip", nil).Parent = sc

    addConn(RunService.RenderStepped:Connect(function(dt)
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid"); local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hum and hrp then
            if State.jumpEnabled then 
                if hum.UseJumpPower then hum.JumpPower = State.jumpValue else hum.JumpHeight = State.jumpValue end
            end
            if State.speedEnabled then
                hum.WalkSpeed = 16 
                if hum.MoveDirection.Magnitude > 0 then
                    local boost = State.speedValue - 16
                    if boost > 0 then hrp.CFrame = hrp.CFrame + (hum.MoveDirection * boost * dt) end
                end
            end
        end
    end))

    addConn(UserInputService.JumpRequest:Connect(function()
        if State.infiniteJump and lp.Character then
            local hum = lp.Character:FindFirstChildWhichIsA("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end))

    addConn(RunService.Stepped:Connect(function()
        if State.noclip and lp.Character then
            for _, child in pairs(lp.Character:GetDescendants()) do
                if child:IsA("BasePart") and child.CanCollide then child.CanCollide = false end
            end
        end
    end))
end

-- ── Teleport Tab (UPGRADED) ───────────────────────────────────────────────
do
    local sc = panels["Teleport"].scroll
    mkSectionHeader(sc, "Map Locations").Parent = sc
    mkButton(sc, "Teleport to Lobby", function()
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v.Name == "SpawnLocation" and v.Parent.Name == "Spawns" then
                if lp.Character then lp.Character:PivotTo(v.CFrame + Vector3.new(0, 5, 0)) break end
            end
        end
    end).Parent = sc
    mkButton(sc, "Teleport to Map", function()
        if lp.Character then lp.Character:PivotTo(CFrame.new(13, 305, 9097)) end
    end).Parent = sc
    
    mkSectionHeader(sc, "Entity Locations").Parent = sc
    mkButton(sc, "Teleport to Murderer", function()
        local m, _ = getRolePlayers()
        if m and m.Character then lp.Character:PivotTo(m.Character:GetPivot() * CFrame.new(0,0,3)) end
    end).Parent = sc
    mkButton(sc, "Teleport to Sheriff", function()
        local _, s = getRolePlayers()
        if s and s.Character then lp.Character:PivotTo(s.Character:GetPivot() * CFrame.new(0,0,3)) end
    end).Parent = sc
    mkButton(sc, "Teleport to Gun Drop", function()
        local gun = Workspace:FindFirstChild("GunDrop", true)
        if gun and gun:IsA("BasePart") and lp.Character then lp.Character:PivotTo(gun.CFrame) end
    end).Parent = sc
end

-- ── Settings Tab (UPGRADED) ───────────────────────────────────────────────
do
    local sc = panels["Settings"].scroll
    mkSectionHeader(sc, "Hub & Utility Settings").Parent = sc
    
    mkButton(sc, "Anti-AFK", function()
        local VIS = game:GetService("VirtualInputManager")
        pcall(function() VIS:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game) end); task.wait(0.05)
        pcall(function() VIS:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game) end)
    end).Parent = sc
    
    mkButton(sc, "Rejoin Server", function()
        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
    end).Parent = sc
    
    mkButton(sc, "Server Hop (Different Server)", function()
        local HttpService = game:GetService("HttpService")
        local servers = HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100")).data
        for _, server in ipairs(servers) do
            if server.playing < server.maxPlayers and server.id ~= game.JobId then
                game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, server.id, lp)
                break
            end
        end
    end).Parent = sc

    mkButton(sc, "Unload Hub", function()
        ScreenGui:Destroy()
        cleanup()
    end).Parent = sc
    -- ── Social Buttons Row (Discord & Website) ──────────────────────────────
    local socialRow = mkFrame(sc, UDim2.new(1, 0, 0, 32), UDim2.new(0, 0, 0, 0), Color3.fromRGB(0,0,0,0), "SocialRow")
    socialRow.BackgroundTransparency = 1

    -- 1. Discord Button (Left Side)
    local discordColor = Color3.fromRGB(88, 101, 242) -- Discord Blue/Blurple
    local discordHover = Color3.fromRGB(105, 116, 245)
    
    local dBtnFrame = mkFrame(socialRow, UDim2.new(0.5, -3, 1, 0), UDim2.new(0, 0, 0, 0), discordColor)
    corner(dBtnFrame, 6)
    stroke(dBtnFrame, C.border, 1)

   local dIcon = Instance.new("ImageLabel", dBtnFrame)
    dIcon.Size = UDim2.new(0, 18, 0, 18)
    dIcon.Position = UDim2.new(0, 10, 0.5, -9)
    dIcon.BackgroundTransparency = 1
    
    -- The ultra-reliable white Discord icon
  dIcon.Image = "rbxassetid://16584754901"
    
    -- Force it to be bright white so it stands out against the blue
    dIcon.ImageColor3 = Color3.fromRGB(255, 255, 255) 
    
    -- Ensure it renders on top of the button background
    dIcon.ZIndex = 2

    local dLbl = mkLabel(dBtnFrame, "Discord", UDim2.new(1, -30, 1, 0), UDim2.new(0, 30, 0, 0), C.white, Enum.Font.GothamBold, 12)
    dLbl.TextXAlignment = Enum.TextXAlignment.Center

    local dBtn = Instance.new("TextButton", dBtnFrame)
    dBtn.Size = UDim2.new(1, 0, 1, 0)
    dBtn.BackgroundTransparency = 1
    dBtn.Text = ""

    dBtn.MouseEnter:Connect(function() tween(dBtnFrame, {BackgroundColor3 = discordHover}, 0.1) end)
    dBtn.MouseLeave:Connect(function() tween(dBtnFrame, {BackgroundColor3 = discordColor}, 0.1) end)
    dBtn.MouseButton1Click:Connect(function()
        pcall(function()
            if setclipboard then setclipboard("https://discord.gg/wFKRPQxAnF") end
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "VANT SCRIPT HUB",
                Text = "discord link copied to clipboard",
                Icon = "rbxthumb://type=Asset&id=90947895050639&w=150&h=150",
                Duration = 4
            })
        end)
    end)

    -- 2. Website Button (Right Side)
    local wBtnFrame = mkFrame(socialRow, UDim2.new(0.5, -3, 1, 0), UDim2.new(0.5, 3, 0, 0), C.bg2)
    corner(wBtnFrame, 6)
    stroke(wBtnFrame, C.border, 1)

    local wIcon = Instance.new("ImageLabel", wBtnFrame)
    wIcon.Size = UDim2.new(0, 16, 0, 16)
    wIcon.Position = UDim2.new(0, 10, 0.5, -8)
    wIcon.BackgroundTransparency = 1
    wIcon.Image = "rbxassetid://7733911828" -- Reusing the icon from your Main tab
    wIcon.ImageColor3 = C.text

    local wLbl = mkLabel(wBtnFrame, "Website", UDim2.new(1, -30, 1, 0), UDim2.new(0, 30, 0, 0), C.text, Enum.Font.GothamBold, 12)
    wLbl.TextXAlignment = Enum.TextXAlignment.Center

    local wBtn = Instance.new("TextButton", wBtnFrame)
    wBtn.Size = UDim2.new(1, 0, 1, 0)
    wBtn.BackgroundTransparency = 1
    wBtn.Text = ""

    wBtn.MouseEnter:Connect(function() tween(wBtnFrame, {BackgroundColor3 = C.bg3}, 0.1) end)
    wBtn.MouseLeave:Connect(function() tween(wBtnFrame, {BackgroundColor3 = C.bg2}, 0.1) end)
    wBtn.MouseButton1Click:Connect(function()
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "VANT SCRIPT HUB",
                Text = "Website coming soon!",
                Icon = "rbxthumb://type=Asset&id=90947895050639&w=150&h=150",
                Duration = 4
            })
        end)
    end)
end

-- ── Init ──────────────────────────────────────────────────────────────────
Main.Size = UDim2.new(0, 560, 0, 0)
Main.BackgroundTransparency = 1
tween(Main, {Size = UDim2.new(0, 560, 0, 400), BackgroundTransparency = 0}, 0.3)

task.wait(0.05)
selectTab("Main")

print("[VANT SCRIPT HUB] Successfully Loaded v7 - Aimbot + Stable ESP")
