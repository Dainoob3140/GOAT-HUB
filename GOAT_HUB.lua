
--[[
    GOAT HUB - Blox Fruits Edition
    Version: 1.0.0
    Platform: Roblox Studio / PC / Mobile
    Type: Legitimate client-side utility UI
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Prevent duplicate GUI
local old = PlayerGui:FindFirstChild("GOAT_HUB")
if old then old:Destroy() end

local Config = {
    Accent = Color3.fromRGB(75, 210, 145),
    Background = Color3.fromRGB(17, 19, 22),
    Panel = Color3.fromRGB(25, 28, 32),
    Text = Color3.fromRGB(240, 243, 245),
    Muted = Color3.fromRGB(145, 153, 160),
    Scale = 1,
}

local gui = Instance.new("ScreenGui")
gui.Name = "GOAT_HUB"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 20
gui.Parent = PlayerGui

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function corner(obj, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius or 9)
    }, obj)
end

local function stroke(obj, color)
    create("UIStroke", {
        Color = color or Color3.fromRGB(48, 53, 58),
        Thickness = 1,
        Transparency = 0.2
    }, obj)
end

local function label(parent, text, size, color)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or Config.Text,
        TextSize = size or 13,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true
    }, parent)
end

local function button(parent, text, callback)
    local b = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Config.Panel,
        Text = text,
        TextColor3 = Config.Text,
        TextSize = 13,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = true
    }, parent)

    corner(b, 8)
    stroke(b)

    b.Activated:Connect(callback)
    return b
end

-- Main window
local main = create("Frame", {
    Size = UDim2.fromOffset(570, 390),
    Position = UDim2.new(0.5, -285, 0.5, -195),
    BackgroundColor3 = Config.Background,
    BorderSizePixel = 0,
    Active = true
}, gui)

corner(main, 13)
stroke(main)

local scale = create("UIScale", {
    Scale = Config.Scale
}, main)

-- Responsive sizing
local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local viewport = camera.ViewportSize
    local available = math.min(
        viewport.X / 590,
        viewport.Y / 420,
        1
    )

    scale.Scale = math.clamp(
        available * Config.Scale,
        0.55,
        1
    )
end

updateScale()

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(updateScale)

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal(
        "ViewportSize"
    ):Connect(updateScale)
end

-- Header
local header = create("Frame", {
    Size = UDim2.new(1, 0, 0, 53),
    BackgroundColor3 = Config.Panel,
    BorderSizePixel = 0
}, main)

corner(header, 13)

local title = label(header, "GOAT HUB", 19, Config.Accent)
title.Position = UDim2.fromOffset(17, 7)
title.Size = UDim2.fromOffset(160, 23)
title.Font = Enum.Font.GothamBold

local subtitle = label(header, "BLOX FRUITS  /  v1.0", 9, Config.Muted)
subtitle.Position = UDim2.fromOffset(19, 30)
subtitle.Size = UDim2.fromOffset(200, 14)

local close = create("TextButton", {
    Size = UDim2.fromOffset(32, 32),
    Position = UDim2.new(1, -43, 0, 10),
    BackgroundColor3 = Color3.fromRGB(43, 47, 52),
    Text = "×",
    TextColor3 = Config.Text,
    TextSize = 21,
    Font = Enum.Font.GothamBold
}, header)
corner(close, 8)

-- Drag window
local dragging = false
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Sidebar
local sidebar = create("Frame", {
    Position = UDim2.fromOffset(10, 63),
    Size = UDim2.new(0, 135, 1, -73),
    BackgroundTransparency = 1
}, main)

local sideLayout = create("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
}, sidebar)

-- Content
local content = create("Frame", {
    Position = UDim2.fromOffset(155, 63),
    Size = UDim2.new(1, -165, 1, -73),
    BackgroundTransparency = 1
}, main)

local pages = {}
local currentPage

local function createPage(name)
    local page = create("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Config.Accent,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false
    }, content)

    create("UIPadding", {
        PaddingRight = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 10)
    }, page)

    create("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    pages[name] = page
    return page
end

local function section(parent, text)
    local l = label(parent, text, 12, Config.Accent)
    l.Size = UDim2.new(1, 0, 0, 25)
    l.Font = Enum.Font.GothamBold
    return l
end

local function info(parent, name, value)
    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, 39),
        BackgroundColor3 = Config.Panel
    }, parent)

    corner(row, 7)

    local left = label(row, name, 12, Config.Muted)
    left.Position = UDim2.fromOffset(10, 0)
    left.Size = UDim2.new(0.48, 0, 1, 0)

    local right = label(row, value or "-", 12, Config.Text)
    right.Name = "Value"
    right.Position = UDim2.new(0.48, 0, 0, 0)
    right.Size = UDim2.new(0.48, -8, 1, 0)
    right.TextXAlignment = Enum.TextXAlignment.Right

    return right
end

local function navigate(name)
    if not pages[name] then return end

    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
    end

    currentPage = name

    for _, child in ipairs(sidebar:GetChildren()) do
        if child:IsA("TextButton") then
            child.BackgroundColor3 =
                child.Name == name
                and Color3.fromRGB(40, 63, 53)
                or Config.Panel

            child.TextColor3 =
                child.Name == name
                and Config.Accent
                or Config.Muted
        end
    end
end

local function tab(name)
    local b = create("TextButton", {
        Name = name,
        Size = UDim2.new(1, 0, 0, 37),
        BackgroundColor3 = Config.Panel,
        Text = "  " .. name,
        TextColor3 = Config.Muted,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamMedium
    }, sidebar)

    corner(b, 7)
    b.Activated:Connect(function()
        navigate(name)
    end)

    createPage(name)
end

local tabNames = {
    "Dashboard",
    "Combat",
    "Farm",
    "Travel",
    "Fruits",
    "Items",
    "Settings"
}

for _, name in ipairs(tabNames) do
    tab(name)
end

-- DASHBOARD
do
    local p = pages.Dashboard

    section(p, "PLAYER INFORMATION")

    local playerName = info(p, "Player", Player.Name)
    local level = info(p, "Level", "Not available")
    local health = info(p, "Health", "-")
    local position = info(p, "Position", "-")
    local tool = info(p, "Equipped Tool", "None")

    section(p, "SESSION")

    local status = info(p, "Character", "Loading")

    local function refresh()
        local character = Player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")

        if humanoid then
            health.Text = string.format(
                "%d / %d",
                math.floor(humanoid.Health),
                math.floor(humanoid.MaxHealth)
            )
            status.Text = humanoid.Health > 0 and "Alive" or "Dead"
        else
            health.Text = "-"
            status.Text = "Respawning"
        end

        if root then
            local pos = root.Position
            position.Text = string.format(
                "%.0f, %.0f, %.0f",
                pos.X, pos.Y, pos.Z
            )
        else
            position.Text = "-"
        end

        local equipped = character and character:FindFirstChildOfClass("Tool")
        tool.Text = equipped and equipped.Name or "None"

        local stats = Player:FindFirstChild("leaderstats")
        local lv = stats and stats:FindFirstChild("Level")
        level.Text = lv and tostring(lv.Value) or "Not available"
    end

    task.spawn(function()
        while gui.Parent do
            refresh()
            task.wait(0.5)
        end
    end)
end

-- COMBAT
do
    local p = pages.Combat

    section(p, "COMBAT INFORMATION")
    info(p, "Combat system", "Information only")
    info(p, "Equipped weapon", "See Dashboard")
    info(p, "Target", "Not selected")

    section(p, "AVAILABLE UTILITIES")

    button(p, "Refresh player information", function()
        local character = Player.Character
        if not character then return end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            print("GOAT HUB: Health =", humanoid.Health)
        end
    end)

    button(p, "View equipped weapon", function()
        local character = Player.Character
        local weapon = character and character:FindFirstChildOfClass("Tool")
        print("Equipped weapon:", weapon and weapon.Name or "None")
    end)
end

-- FARM
do
    local p = pages.Farm

    section(p, "PROGRESS TRACKER")

    info(p, "Player level", "See Dashboard")
    info(p, "Quest automation", "Not available")
    info(p, "Mob automation", "Not available")

    section(p, "SESSION TOOLS")

    button(p, "Show current position", function()
        local root = Player.Character
            and Player.Character:FindFirstChild("HumanoidRootPart")

        if root then
            print("Current position:", root.Position)
        end
    end)

    button(p, "Check character health", function()
        local hum = Player.Character
            and Player.Character:FindFirstChildOfClass("Humanoid")

        if hum then
            print("Health:", hum.Health, "/", hum.MaxHealth)
        end
    end)
end

-- TRAVEL
local waypoints = {}

local function getPosition()
    local root = Player.Character
        and Player.Character:FindFirstChild("HumanoidRootPart")

    return root and root.Position
end

local function clearWaypointList(page)
    for _, child in ipairs(page:GetChildren()) do
        if child:GetAttribute("WaypointEntry") then
            child:Destroy()
        end
    end
end

local function renderWaypoints(page)
    clearWaypointList(page)

    for index, waypoint in ipairs(waypoints) do
        local b = button(page, waypoint.Name .. "  |  " .. waypoint.Position, function()
            print("Waypoint:", waypoint.Name, waypoint.Position)
        end)

        b:SetAttribute("WaypointEntry", true)
    end
end

do
    local p = pages.Travel

    section(p, "WAYPOINT MANAGER")

    button(p, "Save current position", function()
        local pos = getPosition()
        if not pos then return end

        table.insert(waypoints, {
            Name = "Waypoint " .. (#waypoints + 1),
            Position = string.format(
                "%.1f, %.1f, %.1f",
                pos.X, pos.Y, pos.Z
            )
        })

        renderWaypoints(p)
    end)

    button(p, "Clear saved waypoints", function()
        table.clear(waypoints)
        renderWaypoints(p)
    end)

    section(p, "SAVED LOCATIONS")
    info(p, "Storage", "Current session only")
end

-- FRUITS
local fruitItems = {}

local function scanFruits()
    table.clear(fruitItems)

    local function scan(container)
        if not container then return end

        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") then
                local name = string.lower(item.Name)

                if name:find("fruit") then
                    table.insert(fruitItems, item.Name)
                end
            end
        end
    end

    scan(Player.Backpack)
    scan(Player.Character)
end

do
    local p = pages.Fruits

    section(p, "FRUIT INVENTORY")

    local fruitCount = info(p, "Detected fruits", "0")

    local fruitList = label(p, "No fruits detected.", 12, Config.Muted)
    fruitList.Size = UDim2.new(1, 0, 0, 60)
    fruitList.TextYAlignment = Enum.TextYAlignment.Top

    button(p, "Scan fruit inventory", function()
        scanFruits()

        fruitCount.Text = tostring(#fruitItems)

        if #fruitItems > 0 then
            fruitList.Text = table.concat(fruitItems, "\n")
        else
            fruitList.Text = "No fruit tools detected."
        end
    end)

    info(p, "Scan type", "Backpack / Character")
end

-- ITEMS
do
    local p = pages.Items

    section(p, "ITEM INVENTORY")

    local count = info(p, "Total tools", "0")
    local itemList = label(p, "Press scan to view items.", 12, Config.Muted)

    itemList.Size = UDim2.new(1, 0, 0, 120)
    itemList.TextYAlignment = Enum.TextYAlignment.Top

    button(p, "Scan all tools", function()
        local items = {}

        local function scan(container)
            if not container then return end

            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") then
                    table.insert(items, item.Name)
                end
            end
        end

        scan(Player.Backpack)
        scan(Player.Character)

        count.Text = tostring(#items)
        itemList.Text = #items > 0
            and table.concat(items, "\n")
            or "No tools found."
    end)
end

-- SETTINGS
do
    local p = pages.Settings

    section(p, "INTERFACE SETTINGS")

    button(p, "Increase UI size", function()
        Config.Scale = math.clamp(Config.Scale + 0.1, 0.7, 1.3)
        updateScale()
    end)

    button(p, "Decrease UI size", function()
        Config.Scale = math.clamp(Config.Scale - 0.1, 0.7, 1.3)
        updateScale()
    end)

    button(p, "Reset UI size", function()
        Config.Scale = 1
        updateScale()
    end)

    button(p, "Hide GUI", function()
        main.Visible = false
    end)

    button(p, "Show GUI", function()
        main.Visible = true
    end)

    section(p, "KEYBIND")
    info(p, "Toggle GUI", "RightShift")
end

-- Close / reopen
close.Activated:Connect(function()
    main.Visible = false
end)

UIS.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.RightShift then
        main.Visible = not main.Visible
    end
end)

-- Start
navigate("Dashboard")

print("[GOAT HUB] Loaded successfully - v1.0.0")
