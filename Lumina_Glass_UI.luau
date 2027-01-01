--[[
    LUMINA // Glass UI
    Standalone Roblox Luau interface.
    Place in a LocalScript (StarterPlayerScripts) or run in a client executor.
    Includes: draggable window, tabs, interactive toggles, sliders, minimize and close.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
if not player then return end

local COLORS = {
    background = Color3.fromRGB(17, 12, 29),
    panel = Color3.fromRGB(32, 22, 49),
    panel2 = Color3.fromRGB(43, 28, 64),
    pink = Color3.fromRGB(255, 91, 190),
    purple = Color3.fromRGB(159, 105, 255),
    lavender = Color3.fromRGB(205, 177, 255),
    white = Color3.fromRGB(247, 240, 255),
    muted = Color3.fromRGB(170, 151, 190),
    track = Color3.fromRGB(67, 49, 86),
    green = Color3.fromRGB(128, 238, 190),
}

local function create(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function tween(object, duration, props)
    local t = TweenService:Create(object, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local gui = create("ScreenGui", {
    Name = "LuminaGlassUI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, player:WaitForChild("PlayerGui"))

local root = create("Frame", {
    Name = "Root",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(760, 485),
    BackgroundTransparency = 1,
}, gui)

local scale = create("UIScale", {Scale = 1}, root)
local function updateScale()
    local camera = workspace.CurrentCamera
    if camera then
        local viewport = camera.ViewportSize
        scale.Scale = math.clamp(math.min(viewport.X / 900, viewport.Y / 620), 0.62, 1)
    end
end
updateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

-- Soft outer glow layers
local glow = create("Frame", {
    Name = "Glow",
    Position = UDim2.fromOffset(-12, -12),
    Size = UDim2.new(1, 24, 1, 24),
    BackgroundColor3 = COLORS.purple,
    BackgroundTransparency = 0.83,
    BorderSizePixel = 0,
    ZIndex = 0,
}, root)
create("UICorner", {CornerRadius = UDim.new(0, 30)}, glow)

local shadow = create("Frame", {
    Name = "GlassShell",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = COLORS.background,
    BackgroundTransparency = 0.12,
    BorderSizePixel = 0,
    ZIndex = 1,
}, root)
create("UICorner", {CornerRadius = UDim.new(0, 25)}, shadow)
create("UIStroke", {
    Color = Color3.fromRGB(210, 166, 255),
    Transparency = 0.62,
    Thickness = 1.4,
}, shadow)
create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(54, 31, 76)),
        ColorSequenceKeypoint.new(0.52, Color3.fromRGB(28, 20, 44)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(43, 20, 54)),
    }),
    Rotation = 28,
}, shadow)

-- Decorative ambient light orbs
local function orb(parent, position, size, color, transparency)
    local f = create("Frame", {
        Position = position, Size = UDim2.fromOffset(size, size),
        BackgroundColor3 = color, BackgroundTransparency = transparency,
        BorderSizePixel = 0, ZIndex = 2,
    }, parent)
    create("UICorner", {CornerRadius = UDim.new(1, 0)}, f)
    return f
end
orb(shadow, UDim2.new(1, -115, 0, 45), 82, COLORS.pink, 0.91)
orb(shadow, UDim2.new(0, 220, 1, -95), 105, COLORS.purple, 0.93)

-- Header / drag handle
local header = create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 76),
    BackgroundTransparency = 1,
    ZIndex = 4,
}, shadow)

local dragArea = create("Frame", {
    Name = "DragArea",
    Size = UDim2.new(1, -150, 1, 0),
    BackgroundTransparency = 1,
    Active = true,
    ZIndex = 5,
}, header)

local logo = create("Frame", {
    Position = UDim2.fromOffset(22, 18),
    Size = UDim2.fromOffset(39, 39),
    BackgroundColor3 = COLORS.pink,
    BackgroundTransparency = 0.12,
    BorderSizePixel = 0,
    ZIndex = 6,
}, header)
create("UICorner", {CornerRadius = UDim.new(0, 13)}, logo)
create("UIGradient", {
    Color = ColorSequence.new(COLORS.pink, COLORS.purple),
    Rotation = 45,
}, logo)
create("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    Text = "✦",
    TextColor3 = COLORS.white,
    TextSize = 23,
    Font = Enum.Font.GothamBold,
    ZIndex = 7,
}, logo)

create("TextLabel", {
    Position = UDim2.fromOffset(72, 17),
    Size = UDim2.fromOffset(250, 24),
    BackgroundTransparency = 1,
    Text = "L U M I N A",
    TextColor3 = COLORS.white,
    TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamBold,
    ZIndex = 6,
}, header)
create("TextLabel", {
    Position = UDim2.fromOffset(73, 41),
    Size = UDim2.fromOffset(280, 18),
    BackgroundTransparency = 1,
    Text = "GLASS INTERFACE  •  CLIENT PANEL",
    TextColor3 = COLORS.muted,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamMedium,
    ZIndex = 6,
}, header)

local closeButton = create("TextButton", {
    Name = "Close",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -18, 0, 20),
    Size = UDim2.fromOffset(34, 34),
    BackgroundColor3 = Color3.fromRGB(255, 100, 160),
    BackgroundTransparency = 0.82,
    Text = "×",
    TextColor3 = COLORS.white,
    TextSize = 23,
    Font = Enum.Font.Gotham,
    AutoButtonColor = false,
    ZIndex = 7,
}, header)
create("UICorner", {CornerRadius = UDim.new(1, 0)}, closeButton)

local minimizeButton = create("TextButton", {
    Name = "Minimize",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -60, 0, 20),
    Size = UDim2.fromOffset(34, 34),
    BackgroundColor3 = COLORS.purple,
    BackgroundTransparency = 0.82,
    Text = "—",
    TextColor3 = COLORS.white,
    TextSize = 17,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    ZIndex = 7,
}, header)
create("UICorner", {CornerRadius = UDim.new(1, 0)}, minimizeButton)

-- Sidebar
local sidebar = create("Frame", {
    Position = UDim2.fromOffset(17, 88),
    Size = UDim2.new(0, 176, 1, -108),
    BackgroundColor3 = COLORS.panel,
    BackgroundTransparency = 0.28,
    BorderSizePixel = 0,
    ZIndex = 3,
}, shadow)
create("UICorner", {CornerRadius = UDim.new(0, 18)}, sidebar)
create("UIStroke", {Color = COLORS.lavender, Transparency = 0.88, Thickness = 1}, sidebar)

create("TextLabel", {
    Position = UDim2.fromOffset(17, 17),
    Size = UDim2.new(1, -34, 0, 18),
    BackgroundTransparency = 1,
    Text = "WORKSPACE",
    TextColor3 = COLORS.muted,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamBold,
    ZIndex = 4,
}, sidebar)

local content = create("Frame", {
    Name = "Content",
    Position = UDim2.new(0, 210, 0, 91),
    Size = UDim2.new(1, -230, 1, -111),
    BackgroundTransparency = 1,
    ZIndex = 3,
}, shadow)

local pages = {}
local navButtons = {}
local currentPage = "Overview"

local function makePage(name)
    local page = create("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = COLORS.purple,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        ZIndex = 4,
    }, content)
    create("UIPadding", {
        PaddingRight = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 12),
    }, page)
    create("UIListLayout", {
        Padding = UDim.new(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)
    pages[name] = page
    return page
end

local function heading(parent, title, subtitle)
    local wrap = create("Frame", {
        Size = UDim2.new(1, -4, 0, 58),
        BackgroundTransparency = 1,
        ZIndex = 5,
    }, parent)
    create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = COLORS.white,
        TextSize = 22,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamBold,
        ZIndex = 6,
    }, wrap)
    create("TextLabel", {
        Position = UDim2.fromOffset(1, 31),
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = subtitle,
        TextColor3 = COLORS.muted,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.Gotham,
        ZIndex = 6,
    }, wrap)
end

local function card(parent, height)
    local f = create("Frame", {
        Size = UDim2.new(1, -4, 0, height),
        BackgroundColor3 = COLORS.panel2,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        ZIndex = 5,
    }, parent)
    create("UICorner", {CornerRadius = UDim.new(0, 15)}, f)
    create("UIStroke", {Color = COLORS.lavender, Transparency = 0.91, Thickness = 1}, f)
    return f
end

local function addToggle(parent, title, detail, defaultValue, callback)
    local row = card(parent, 66)
    create("TextLabel", {
        Position = UDim2.fromOffset(15, 10),
        Size = UDim2.new(1, -90, 0, 21),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = COLORS.white,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamSemibold,
        ZIndex = 6,
    }, row)
    create("TextLabel", {
        Position = UDim2.fromOffset(15, 33),
        Size = UDim2.new(1, -90, 0, 17),
        BackgroundTransparency = 1,
        Text = detail,
        TextColor3 = COLORS.muted,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.Gotham,
        ZIndex = 6,
    }, row)

    local track = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -15, 0.5, 0),
        Size = UDim2.fromOffset(43, 24),
        BackgroundColor3 = defaultValue and COLORS.pink or COLORS.track,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 7,
    }, row)
    create("UICorner", {CornerRadius = UDim.new(1, 0)}, track)
    local knob = create("Frame", {
        Position = defaultValue and UDim2.new(1, -21, 0.5, -8) or UDim2.fromOffset(5, 4),
        Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = COLORS.white,
        BorderSizePixel = 0,
        ZIndex = 8,
    }, track)
    create("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

    local state = defaultValue
    local function set(value)
        state = value
        tween(track, 0.18, {BackgroundColor3 = state and COLORS.pink or COLORS.track})
        tween(knob, 0.18, {Position = state and UDim2.new(1, -21, 0.5, -8) or UDim2.fromOffset(5, 4)})
        if callback then callback(state) end
    end
    track.Activated:Connect(function() set(not state) end)
    return function() return state end, set
end

local function addSlider(parent, title, minValue, maxValue, initial, suffix, callback)
    local row = card(parent, 82)
    create("TextLabel", {
        Position = UDim2.fromOffset(15, 10),
        Size = UDim2.new(1, -100, 0, 20),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = COLORS.white,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamSemibold,
        ZIndex = 6,
    }, row)
    local valueLabel = create("TextLabel", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -15, 0, 10),
        Size = UDim2.fromOffset(70, 20),
        BackgroundTransparency = 1,
        TextColor3 = COLORS.pink,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right,
        Font = Enum.Font.GothamBold,
        ZIndex = 6,
    }, row)
    local rail = create("Frame", {
        Position = UDim2.new(0, 15, 0, 49),
        Size = UDim2.new(1, -30, 0, 6),
        BackgroundColor3 = COLORS.track,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, row)
    create("UICorner", {CornerRadius = UDim.new(1, 0)}, rail)
    local fill = create("Frame", {
        Size = UDim2.new((initial - minValue) / (maxValue - minValue), 0, 1, 0),
        BackgroundColor3 = COLORS.pink,
        BorderSizePixel = 0,
        ZIndex = 7,
    }, rail)
    create("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
    local dot = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new((initial - minValue) / (maxValue - minValue), 0, 0.5, 0),
        Size = UDim2.fromOffset(15, 15),
        BackgroundColor3 = COLORS.white,
        BorderSizePixel = 0,
        ZIndex = 8,
    }, rail)
    create("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)

    local value = initial
    local dragging = false
    local function setFromX(x)
        local alpha = math.clamp((x - rail.AbsolutePosition.X) / rail.AbsoluteSize.X, 0, 1)
        value = math.floor(minValue + (maxValue - minValue) * alpha + 0.5)
        local a = (value - minValue) / (maxValue - minValue)
        fill.Size = UDim2.new(a, 0, 1, 0)
        dot.Position = UDim2.new(a, 0, 0.5, 0)
        valueLabel.Text = tostring(value) .. (suffix or "")
        if callback then callback(value) end
    end
    valueLabel.Text = tostring(value) .. (suffix or "")
    rail.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local overview = makePage("Overview")
heading(overview, "Welcome back.", "Your interface, softly illuminated.")
local welcome = card(overview, 112)
create("TextLabel", {
    Position = UDim2.fromOffset(18, 17),
    Size = UDim2.new(1, -36, 0, 26),
    BackgroundTransparency = 1,
    Text = "A calmer kind of control.",
    TextColor3 = COLORS.white,
    TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamBold,
    ZIndex = 6,
}, welcome)
create("TextLabel", {
    Position = UDim2.fromOffset(18, 49),
    Size = UDim2.new(1, -36, 0, 42),
    BackgroundTransparency = 1,
    Text = "Explore the panels, adjust the look, and make the space feel like yours. Everything here is interactive.",
    TextColor3 = COLORS.muted,
    TextSize = 10,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    Font = Enum.Font.Gotham,
    ZIndex = 6,
}, welcome)
local status = card(overview, 75)
create("TextLabel", {
    Position = UDim2.fromOffset(16, 12),
    Size = UDim2.new(1, -32, 0, 18),
    BackgroundTransparency = 1,
    Text = "INTERFACE STATUS",
    TextColor3 = COLORS.muted,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamBold,
    ZIndex = 6,
}, status)
create("TextLabel", {
    Position = UDim2.fromOffset(16, 34),
    Size = UDim2.new(1, -32, 0, 23),
    BackgroundTransparency = 1,
    Text = "●  All systems looking good",
    TextColor3 = COLORS.green,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamSemibold,
    ZIndex = 6,
}, status)

local visuals = makePage("Visuals")
heading(visuals, "Visual atmosphere", "Tune the ambient presentation.")
addToggle(visuals, "Ambient glow", "Soft decorative light around the panel", true, function(on)
    glow.Visible = on
end)
addToggle(visuals, "Floating light orbs", "Show the subtle background accents", true, function(on)
    for _, child in ipairs(shadow:GetChildren()) do
        if child:IsA("Frame") and child.Name == "Frame" then
            child.Visible = on
        end
    end
end)
addToggle(visuals, "Glass border", "Show the fine lavender outline", true, function(on)
    local stroke = shadow:FindFirstChildOfClass("UIStroke")
    if stroke then stroke.Enabled = on end
end)

local settings = makePage("Settings")
heading(settings, "Personalisation", "Adjust the interface to your preference.")
addSlider(settings, "Window scale", 70, 110, 100, "%", function(v)
    scale.Scale = (v / 100) * math.clamp(math.min(workspace.CurrentCamera.ViewportSize.X / 900, workspace.CurrentCamera.ViewportSize.Y / 620), 0.62, 1)
end)
addSlider(settings, "Glass opacity", 5, 35, 12, "%", function(v)
    shadow.BackgroundTransparency = v / 100
end)
addToggle(settings, "Soft motion", "Use eased transitions for controls", true)

local about = makePage("About")
heading(about, "About Lumina", "A minimal glass-inspired interface.")
local aboutCard = card(about, 118)
create("TextLabel", {
    Position = UDim2.fromOffset(18, 17),
    Size = UDim2.new(1, -36, 0, 25),
    BackgroundTransparency = 1,
    Text = "LUMINA  /  GLASS UI",
    TextColor3 = COLORS.white,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamBold,
    ZIndex = 6,
}, aboutCard)
create("TextLabel", {
    Position = UDim2.fromOffset(18, 48),
    Size = UDim2.new(1, -36, 0, 50),
    BackgroundTransparency = 1,
    Text = "Built with rounded surfaces, layered gradients, soft highlights and responsive controls. This is a UI template; connect the controls to your own game systems.",
    TextColor3 = COLORS.muted,
    TextSize = 10,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    Font = Enum.Font.Gotham,
    ZIndex = 6,
}, aboutCard)

local navItems = {
    {name = "Overview", glyph = "⌂"},
    {name = "Visuals", glyph = "✧"},
    {name = "Settings", glyph = "⚙"},
    {name = "About", glyph = "ⓘ"},
}

local function showPage(name)
    currentPage = name
    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
    end
    for pageName, button in pairs(navButtons) do
        local active = pageName == name
        tween(button, 0.18, {
            BackgroundColor3 = active and Color3.fromRGB(103, 58, 137) or COLORS.panel,
            BackgroundTransparency = active and 0.18 or 0.75,
        })
        local accent = button:FindFirstChild("Accent")
        if accent then accent.Visible = active end
    end
end

for index, item in ipairs(navItems) do
    local button = create("TextButton", {
        Name = item.name .. "Button",
        Position = UDim2.fromOffset(10, 48 + (index - 1) * 48),
        Size = UDim2.new(1, -20, 0, 39),
        BackgroundColor3 = COLORS.panel,
        BackgroundTransparency = 0.75,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 5,
    }, sidebar)
    create("UICorner", {CornerRadius = UDim.new(0, 11)}, button)
    local accent = create("Frame", {
        Name = "Accent",
        Position = UDim2.fromOffset(0, 9),
        Size = UDim2.fromOffset(3, 21),
        BackgroundColor3 = COLORS.pink,
        BorderSizePixel = 0,
        Visible = item.name == "Overview",
        ZIndex = 7,
    }, button)
    create("UICorner", {CornerRadius = UDim.new(1, 0)}, accent)
    create("TextLabel", {
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.fromOffset(24, 39),
        BackgroundTransparency = 1,
        Text = item.glyph,
        TextColor3 = COLORS.lavender,
        TextSize = 17,
        Font = Enum.Font.Gotham,
        ZIndex = 6,
    }, button)
    create("TextLabel", {
        Position = UDim2.fromOffset(43, 0),
        Size = UDim2.new(1, -50, 1, 0),
        BackgroundTransparency = 1,
        Text = item.name,
        TextColor3 = COLORS.white,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamSemibold,
        ZIndex = 6,
    }, button)
    navButtons[item.name] = button
    button.Activated:Connect(function() showPage(item.name) end)
end

create("TextLabel", {
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 16, 1, -13),
    Size = UDim2.new(1, -32, 0, 17),
    BackgroundTransparency = 1,
    Text = "LUMINA  •  v1.0",
    TextColor3 = COLORS.muted,
    TextSize = 8,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamMedium,
    ZIndex = 5,
}, sidebar)

showPage("Overview")

-- Reliable mouse and touch dragging from the header.
local dragging = false
local dragStart
local startPosition
dragArea.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = root.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        root.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

local minimized = false
local fullSize = root.Size
minimizeButton.Activated:Connect(function()
    minimized = not minimized
    sidebar.Visible = not minimized
    content.Visible = not minimized
    tween(root, 0.22, {
        Size = minimized and UDim2.fromOffset(330, 76) or fullSize,
    })
    minimizeButton.Text = minimized and "□" or "—"
end)

closeButton.Activated:Connect(function()
    tween(shadow, 0.16, {BackgroundTransparency = 1})
    tween(glow, 0.16, {BackgroundTransparency = 1})
    task.wait(0.18)
    gui:Destroy()
end)

closeButton.MouseEnter:Connect(function()
    tween(closeButton, 0.15, {BackgroundTransparency = 0.55})
end)
closeButton.MouseLeave:Connect(function()
    tween(closeButton, 0.15, {BackgroundTransparency = 0.82})
end)
minimizeButton.MouseEnter:Connect(function()
    tween(minimizeButton, 0.15, {BackgroundTransparency = 0.55})
end)
minimizeButton.MouseLeave:Connect(function()
    tween(minimizeButton, 0.15, {BackgroundTransparency = 0.82})
end)

print("[LUMINA] Glass UI loaded successfully.")
