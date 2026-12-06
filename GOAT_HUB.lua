--[[
    GOAT HUB - Blox Fruits Utility Edition
    Version: 1.1.0
    Runtime: Roblox Studio LocalScript
    Install: StarterPlayer > StarterPlayerScripts

    This is a legitimate client-side utility UI for a Roblox experience
    you own or are authorized to modify. It does not inject into Blox Fruits,
    automate gameplay, attack players, teleport around someone else's game,
    or bypass anti-cheat.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local GUI_NAME = "GOAT_HUB"
local oldGui = playerGui:FindFirstChild(GUI_NAME)
if oldGui then
    oldGui:Destroy()
end

local Theme = {
    background = Color3.fromRGB(17, 19, 22),
    panel = Color3.fromRGB(25, 28, 32),
    panelAlt = Color3.fromRGB(32, 36, 41),
    border = Color3.fromRGB(48, 54, 60),
    text = Color3.fromRGB(239, 243, 245),
    muted = Color3.fromRGB(145, 154, 162),
    accent = Color3.fromRGB(83, 211, 147),
    danger = Color3.fromRGB(235, 91, 91),
}

local state = {
    scale = 1,
    currentTab = "Dashboard",
    waypoints = {},
    selectedWaypoint = nil,
    visible = true,
    farmTracking = false,
    farmWeapon = "Melee",
    connections = {},
    destroyed = false,
}

local function track(connection)
    table.insert(state.connections, connection)
    return connection
end

local function create(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties or {}) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local function addCorner(object, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8),
    }, object)
end

local function addStroke(object, color, transparency)
    create("UIStroke", {
        Color = color or Theme.border,
        Thickness = 1,
        Transparency = transparency or 0.15,
    }, object)
end

local function makeLabel(parent, text, size, color, bold)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color or Theme.text,
        TextSize = size or 13,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
    }, parent)
end

local gui = create("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = false,
    DisplayOrder = 50,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

local root = create("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(600, 430),
    BackgroundColor3 = Theme.background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, gui)
addCorner(root, 13)
addStroke(root)

local uiScale = create("UIScale", {
    Scale = 1,
}, root)

local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local viewport = camera.ViewportSize
    local fit = math.min((viewport.X - 24) / 620, (viewport.Y - 24) / 450, 1)
    uiScale.Scale = math.clamp(fit * state.scale, 0.55, 1.25)
end

local function bindCamera()
    local camera = workspace.CurrentCamera
    if camera then
        track(camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
    end
    updateScale()
end

track(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera))
bindCamera()

-- Header
local header = create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = Theme.panel,
    BorderSizePixel = 0,
}, root)

local logo = create("Frame", {
    Position = UDim2.fromOffset(15, 12),
    Size = UDim2.fromOffset(34, 34),
    BackgroundColor3 = Theme.accent,
    BorderSizePixel = 0,
}, header)
addCorner(logo, 9)

local logoText = makeLabel(logo, "G", 20, Theme.background, true)
logoText.Size = UDim2.fromScale(1, 1)
logoText.TextXAlignment = Enum.TextXAlignment.Center

local title = makeLabel(header, "GOAT HUB", 17, Theme.text, true)
title.Position = UDim2.fromOffset(59, 8)
title.Size = UDim2.fromOffset(180, 23)

local subtitle = makeLabel(header, "BLOX FRUITS  •  UTILITY EDITION", 9, Theme.muted, false)
subtitle.Position = UDim2.fromOffset(60, 31)
subtitle.Size = UDim2.fromOffset(230, 15)

local version = makeLabel(header, "v1.1.0", 10, Theme.accent, true)
version.AnchorPoint = Vector2.new(1, 0.5)
version.Position = UDim2.new(1, -53, 0.5, 0)
version.Size = UDim2.fromOffset(48, 20)
version.TextXAlignment = Enum.TextXAlignment.Right

local closeButton = create("TextButton", {
    Name = "Close",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -12, 0.5, 0),
    Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = Theme.panelAlt,
    Text = "×",
    TextColor3 = Theme.text,
    TextSize = 21,
    Font = Enum.Font.GothamMedium,
    AutoButtonColor = true,
}, header)
addCorner(closeButton, 8)

-- Floating square launcher (Messenger-style).
local floatingButton = create("TextButton", {
    Name = "GOAT_HUB_FloatingButton",
    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -22, 1, -90),
    Size = UDim2.fromOffset(54, 54),
    BackgroundColor3 = Theme.accent,
    BorderSizePixel = 0,
    Text = "G",
    TextColor3 = Theme.background,
    TextSize = 24,
    Font = Enum.Font.GothamBold,
    Visible = false,
    ZIndex = 30,
    AutoButtonColor = true,
}, gui)
addCorner(floatingButton, 13)
addStroke(floatingButton, Color3.fromRGB(120, 240, 180), 0)

local function hideMainWindow()
    root.Visible = false
    floatingButton.Visible = true
    state.visible = false
end

floatingButton.Activated:Connect(function()
    root.Visible = true
    floatingButton.Visible = false
    state.visible = true
end)

-- Main layout
local sidebar = create("Frame", {
    Name = "Sidebar",
    Position = UDim2.fromOffset(11, 69),
    Size = UDim2.new(0, 142, 1, -80),
    BackgroundTransparency = 1,
}, root)

create("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, sidebar)

local content = create("Frame", {
    Name = "Content",
    Position = UDim2.fromOffset(164, 69),
    Size = UDim2.new(1, -175, 1, -80),
    BackgroundTransparency = 1,
}, root)

local pages = {}
local tabButtons = {}

local function createPage(name)
    local page = create("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.accent,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, content)

    create("UIPadding", {
        PaddingRight = UDim.new(0, 7),
        PaddingBottom = UDim.new(0, 8),
    }, page)

    create("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)

    pages[name] = page
    return page
end

local function section(parent, text)
    local label = makeLabel(parent, text, 11, Theme.accent, true)
    label.Size = UDim2.new(1, 0, 0, 22)
    return label
end

local function infoRow(parent, titleText, initialValue)
    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Theme.panel,
        BorderSizePixel = 0,
    }, parent)
    addCorner(row, 7)

    local left = makeLabel(row, titleText, 11, Theme.muted, false)
    left.Position = UDim2.fromOffset(10, 0)
    left.Size = UDim2.new(0.48, -8, 1, 0)

    local value = makeLabel(row, tostring(initialValue or "—"), 11, Theme.text, true)
    value.Name = "Value"
    value.Position = UDim2.new(0.48, 0, 0, 0)
    value.Size = UDim2.new(0.52, -10, 1, 0)
    value.TextXAlignment = Enum.TextXAlignment.Right

    return value
end

local function actionButton(parent, text, callback, color)
    local button = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 37),
        BackgroundColor3 = color or Theme.panel,
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = Theme.text,
        TextSize = 11,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = true,
    }, parent)
    addCorner(button, 7)
    addStroke(button)

    button.Activated:Connect(function()
        local ok, err = pcall(callback)
        if not ok then
            warn("[GOAT HUB] Button error:", err)
        end
    end)
    return button
end

local function setPage(name)
    if not pages[name] then return end
    state.currentTab = name

    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
    end

    for tabName, button in pairs(tabButtons) do
        local selected = tabName == name
        button.BackgroundColor3 = selected and Color3.fromRGB(37, 59, 49) or Theme.panel
        button.TextColor3 = selected and Theme.accent or Theme.muted
    end
end

local tabNames = {
    "Dashboard",
    "Combat",
    "Farm",
    "Travel",
    "Fruits",
    "Items",
    "Settings",
}

for index, name in ipairs(tabNames) do
    createPage(name)

    local tabButton = create("TextButton", {
        Name = name,
        LayoutOrder = index,
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = Theme.panel,
        BorderSizePixel = 0,
        Text = "   " .. name,
        TextColor3 = Theme.muted,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = true,
    }, sidebar)
    addCorner(tabButton, 7)
    tabButton.Activated:Connect(function()
        setPage(name)
    end)
    tabButtons[name] = tabButton
end

-- Notification
local toast = create("TextLabel", {
    Name = "Toast",
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -12),
    Size = UDim2.fromOffset(280, 34),
    BackgroundColor3 = Theme.panelAlt,
    TextColor3 = Theme.text,
    TextSize = 11,
    Font = Enum.Font.GothamMedium,
    Text = "",
    TextTransparency = 1,
    BackgroundTransparency = 1,
    Visible = false,
    ZIndex = 20,
}, root)
addCorner(toast, 8)
addStroke(toast)

local toastToken = 0
local function notify(message)
    toastToken += 1
    local token = toastToken
    toast.Text = tostring(message)
    toast.Visible = true

    TweenService:Create(toast, TweenInfo.new(0.16), {
        TextTransparency = 0,
        BackgroundTransparency = 0,
    }):Play()

    task.delay(2.1, function()
        if token ~= toastToken or not toast.Parent then return end
        local tween = TweenService:Create(toast, TweenInfo.new(0.2), {
            TextTransparency = 1,
            BackgroundTransparency = 1,
        })
        tween:Play()
        tween.Completed:Wait()
        if token == toastToken and toast.Parent then
            toast.Visible = false
        end
    end)
end

-- Dashboard
local dashboard = pages.Dashboard
section(dashboard, "PLAYER OVERVIEW")
local statName = infoRow(dashboard, "Player", player.Name)
local statLevel = infoRow(dashboard, "Level", "Not found")
local statHealth = infoRow(dashboard, "Health", "—")
local statPosition = infoRow(dashboard, "Position", "—")
local statTool = infoRow(dashboard, "Equipped tool", "None")
local statState = infoRow(dashboard, "Character", "Loading")

section(dashboard, "SESSION")
local sessionStarted = os.clock()
local statSession = infoRow(dashboard, "Session time", "00:00")

local function findLevel()
    local leaderstats = player:FindFirstChild("leaderstats")
    if leaderstats then
        local level = leaderstats:FindFirstChild("Level")
        if level and (level:IsA("IntValue") or level:IsA("NumberValue") or level:IsA("StringValue")) then
            return tostring(level.Value)
        end
    end

    local data = player:FindFirstChild("Data")
    if data then
        local level = data:FindFirstChild("Level")
        if level and (level:IsA("IntValue") or level:IsA("NumberValue") or level:IsA("StringValue")) then
            return tostring(level.Value)
        end
    end

    return "Not found"
end

local function getCharacterData()
    local character = player.Character
    if not character then
        return nil, nil, nil
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    local equipped = character:FindFirstChildOfClass("Tool")
    return humanoid, rootPart, equipped
end

local function formatDuration(seconds)
    seconds = math.max(0, math.floor(seconds))
    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    local secs = seconds % 60
    if hours > 0 then
        return string.format("%02d:%02d:%02d", hours, minutes, secs)
    end
    return string.format("%02d:%02d", minutes, secs)
end

local function refreshDashboard()
    statLevel.Text = findLevel()

    local humanoid, rootPart, equipped = getCharacterData()
    if humanoid then
        statHealth.Text = string.format("%d / %d", math.floor(humanoid.Health), math.floor(humanoid.MaxHealth))
        statState.Text = humanoid.Health > 0 and "Alive" or "Down"
    else
        statHealth.Text = "—"
        statState.Text = "Respawning"
    end

    if rootPart then
        local p = rootPart.Position
        statPosition.Text = string.format("%.0f, %.0f, %.0f", p.X, p.Y, p.Z)
    else
        statPosition.Text = "—"
    end

    statTool.Text = equipped and equipped.Name or "None"
    statSession.Text = formatDuration(os.clock() - sessionStarted)
end

-- Combat: real read-only status and local tool listing, no attack automation.
local combat = pages.Combat
section(combat, "COMBAT STATUS")
infoRow(combat, "Mode", "Read-only")
infoRow(combat, "Target automation", "Disabled")
local combatTool = infoRow(combat, "Equipped tool", "None")
local combatHealth = infoRow(combat, "Health", "—")
section(combat, "TOOLS")
actionButton(combat, "Refresh combat status", function()
    local humanoid, _, equipped = getCharacterData()
    combatTool.Text = equipped and equipped.Name or "None"
    combatHealth.Text = humanoid and string.format("%d / %d", math.floor(humanoid.Health), math.floor(humanoid.MaxHealth)) or "—"
    notify("Combat information refreshed")
end)

-- FARMING
-- Local tracker only: no character movement, quest remotes, or automated attacks.
local farm = pages.Farm
section(farm, "FARMING SETUP")

local selectedWeapon = infoRow(farm, "Selected weapon", state.farmWeapon)
local trackingStatus = infoRow(farm, "Progress tracker", "OFF")
local farmLevel = infoRow(farm, "Player level", findLevel())
local farmHealth = infoRow(farm, "Health", "—")

local dropdownMenu = create("Frame", {
    Name = "WeaponDropdown",
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundColor3 = Theme.panel,
    BorderSizePixel = 0,
    Visible = false,
}, farm)
addCorner(dropdownMenu, 8)
create("UIPadding", {
    PaddingTop = UDim.new(0, 5),
    PaddingBottom = UDim.new(0, 5),
    PaddingLeft = UDim.new(0, 5),
    PaddingRight = UDim.new(0, 5),
}, dropdownMenu)
create("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, dropdownMenu)

local dropdownButton = actionButton(farm, "Weapon: MELEE     ▼", function()
    dropdownMenu.Visible = not dropdownMenu.Visible
end)

for _, weaponName in ipairs({"Melee", "Fruit", "Gun", "Sword"}) do
    actionButton(dropdownMenu, weaponName, function()
        state.farmWeapon = weaponName
        selectedWeapon.Text = weaponName
        dropdownButton.Text = "Weapon: " .. string.upper(weaponName) .. "     ▼"
        dropdownMenu.Visible = false
        notify("Weapon preference: " .. weaponName)
    end)
end

section(farm, "FARMING TRACKER")
local farmToggle
farmToggle = actionButton(farm, "START TRACKER  •  OFF", function()
    state.farmTracking = not state.farmTracking

    if state.farmTracking then
        trackingStatus.Text = "ON"
        farmToggle.Text = "STOP TRACKER  •  ON"
        farmToggle.BackgroundColor3 = Color3.fromRGB(37, 76, 55)
        notify("Farm progress tracker enabled")
    else
        trackingStatus.Text = "OFF"
        farmToggle.Text = "START TRACKER  •  OFF"
        farmToggle.BackgroundColor3 = Theme.panel
        notify("Farm progress tracker stopped")
    end
end)

local farmNote = makeLabel(
    farm,
    "This tracker updates your level and health while you play. It does not fly to NPCs, accept quests, or attack enemies.",
    10,
    Theme.muted,
    false
)
farmNote.Size = UDim2.new(1, 0, 0, 48)
farmNote.TextYAlignment = Enum.TextYAlignment.Top

actionButton(farm, "Refresh progress", function()
    farmLevel.Text = findLevel()
    local humanoid = getCharacterData()
    if humanoid then
        farmHealth.Text = string.format(
            "%d / %d",
            math.floor(humanoid.Health),
            math.floor(humanoid.MaxHealth)
        )
    else
        farmHealth.Text = "—"
    end
    notify("Farm progress refreshed")
end)

-- Travel: save/copy waypoint coordinates only; no teleport.
local travel = pages.Travel
section(travel, "WAYPOINT BOOKMARKS")
local waypointCount = infoRow(travel, "Saved locations", "0")
local waypointHint = makeLabel(travel, "Save your current coordinates as a local bookmark. Bookmarks are kept for this session only.", 10, Theme.muted, false)
waypointHint.Size = UDim2.new(1, 0, 0, 40)
waypointHint.TextYAlignment = Enum.TextYAlignment.Top

local waypointList = create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
}, travel)
create("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, waypointList)

local function redrawWaypoints()
    for _, child in ipairs(waypointList:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end

    waypointCount.Text = tostring(#state.waypoints)

    for index, waypoint in ipairs(state.waypoints) do
        local row = create("Frame", {
            Size = UDim2.new(1, 0, 0, 35),
            BackgroundColor3 = Theme.panel,
            BorderSizePixel = 0,
            LayoutOrder = index,
        }, waypointList)
        addCorner(row, 7)

        local text = makeLabel(row, waypoint.name .. "  •  " .. waypoint.coords, 10, Theme.text, false)
        text.Position = UDim2.fromOffset(9, 0)
        text.Size = UDim2.new(1, -18, 1, 0)
        text.TextTruncate = Enum.TextTruncate.AtEnd
    end
end

actionButton(travel, "＋  Save current position", function()
    local _, rootPart = getCharacterData()
    if not rootPart then
        notify("Character is not ready")
        return
    end

    local p = rootPart.Position
    local coords = string.format("%.2f, %.2f, %.2f", p.X, p.Y, p.Z)
    table.insert(state.waypoints, {
        name = "Waypoint " .. tostring(#state.waypoints + 1),
        coords = coords,
        position = p,
    })
    redrawWaypoints()
    notify("Waypoint saved")
end)

actionButton(travel, "Copy latest coordinates", function()
    local latest = state.waypoints[#state.waypoints]
    if not latest then
        notify("No saved waypoint")
        return
    end
    -- Roblox LocalScripts do not have clipboard access.
    notify("Latest: " .. latest.coords)
    print("[GOAT HUB] Latest waypoint:", latest.coords)
end)

actionButton(travel, "Clear all bookmarks", function()
    table.clear(state.waypoints)
    redrawWaypoints()
    notify("Waypoints cleared")
end)

-- Fruits: inventory scan by Tool name; does not claim to identify stored fruit data.
local fruits = pages.Fruits
section(fruits, "FRUIT TOOL SCANNER")
local fruitCount = infoRow(fruits, "Detected fruit-like tools", "0")
local fruitOutput = makeLabel(fruits, "Press Scan to inspect your Backpack and equipped character tools.", 10, Theme.muted, false)
fruitOutput.Size = UDim2.new(1, 0, 0, 100)
fruitOutput.TextYAlignment = Enum.TextYAlignment.Top

local function scanTools()
    local found = {}
    local seen = {}

    local function scan(container)
        if not container then return end
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") then
                local lower = string.lower(item.Name)
                if lower:find("fruit", 1, true) or lower:find("blox", 1, true) then
                    if not seen[item] then
                        seen[item] = true
                        table.insert(found, item.Name)
                    end
                end
            end
        end
    end

    scan(player:FindFirstChildOfClass("Backpack"))
    scan(player.Character)
    table.sort(found)
    return found
end

actionButton(fruits, "Scan fruit-like tools", function()
    local found = scanTools()
    fruitCount.Text = tostring(#found)
    fruitOutput.Text = #found > 0 and table.concat(found, "\n") or "No fruit-like Tool instances found."
    notify("Fruit scan complete")
end)

-- Items
local items = pages.Items
section(items, "BACKPACK INSPECTOR")
local itemCount = infoRow(items, "Tools found", "0")
local itemOutput = makeLabel(items, "Scan your Backpack and equipped character tools.", 10, Theme.muted, false)
itemOutput.Size = UDim2.new(1, 0, 0, 150)
itemOutput.TextYAlignment = Enum.TextYAlignment.Top

actionButton(items, "Scan all tools", function()
    local names = {}
    local seen = {}

    local function scan(container)
        if not container then return end
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") and not seen[item] then
                seen[item] = true
                table.insert(names, item.Name)
            end
        end
    end

    scan(player:FindFirstChildOfClass("Backpack"))
    scan(player.Character)
    table.sort(names)

    itemCount.Text = tostring(#names)
    itemOutput.Text = #names > 0 and table.concat(names, "\n") or "No tools found."
    notify("Inventory scan complete")
end)

-- Settings
local settings = pages.Settings
section(settings, "INTERFACE")
local scaleValue = infoRow(settings, "UI scale", "100%")

local function updateScaleLabel()
    scaleValue.Text = tostring(math.floor(state.scale * 100 + 0.5)) .. "%"
    updateScale()
end

actionButton(settings, "Increase UI size", function()
    state.scale = math.clamp(state.scale + 0.05, 0.7, 1.25)
    updateScaleLabel()
end)

actionButton(settings, "Decrease UI size", function()
    state.scale = math.clamp(state.scale - 0.05, 0.7, 1.25)
    updateScaleLabel()
end)

actionButton(settings, "Reset UI size", function()
    state.scale = 1
    updateScaleLabel()
end)

actionButton(settings, "Hide window to floating button", function()
    hideMainWindow()
end)

section(settings, "KEYBOARD")
infoRow(settings, "Toggle window", "RightShift")
infoRow(settings, "Mobile", "Use on-screen controls")

-- Drag support: mouse and touch.
local dragging = false
local dragInput
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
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

header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

track(UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        root.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end))

closeButton.Activated:Connect(hideMainWindow)

track(UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        if root.Visible then
            hideMainWindow()
        else
            root.Visible = true
            floatingButton.Visible = false
            state.visible = true
        end
    end
end))

-- Live dashboard refresh, throttled to avoid unnecessary work.
local refreshAccumulator = 0
track(RunService.Heartbeat:Connect(function(deltaTime)
    if state.destroyed then return end
    refreshAccumulator += deltaTime
    if refreshAccumulator >= 0.5 then
        refreshAccumulator = 0
        if root.Parent and root.Visible then
            refreshDashboard()
        end

        if state.farmTracking then
            farmLevel.Text = findLevel()
            local humanoid = getCharacterData()
            if humanoid then
                farmHealth.Text = string.format(
                    "%d / %d",
                    math.floor(humanoid.Health),
                    math.floor(humanoid.MaxHealth)
                )
            else
                farmHealth.Text = "—"
            end
        end
    end
end))

track(player.CharacterAdded:Connect(function()
    task.wait(0.25)
    if root.Parent then
        refreshDashboard()
    end
end))

-- Cleanup if this ScreenGui is removed.
track(gui.Destroying:Connect(function()
    state.destroyed = true
    for _, connection in ipairs(state.connections) do
        if connection.Connected then
            connection:Disconnect()
        end
    end
end))

setPage("Dashboard")
refreshDashboard()
notify("GOAT HUB loaded")

print("[GOAT HUB] v1.1.0 loaded. RightShift or floating button toggles the window.")
