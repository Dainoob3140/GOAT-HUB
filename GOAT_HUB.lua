
--[[
    GOAT HUB v1.2
    Blox Fruits Companion
    Read-only companion UI
    No farming automation / no gameplay modification
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("GOAT_HUB")
if old then old:Destroy() end

local C = {
    bg = Color3.fromRGB(14, 13, 21),
    panel = Color3.fromRGB(24, 21, 34),
    card = Color3.fromRGB(34, 29, 47),
    purple = Color3.fromRGB(155, 95, 255),
    white = Color3.fromRGB(245, 240, 255),
    muted = Color3.fromRGB(165, 155, 180),
    green = Color3.fromRGB(90, 220, 155),
    red = Color3.fromRGB(240, 100, 115)
}

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local Gui = create("ScreenGui", {
    Name = "GOAT_HUB",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

local Main = create("Frame", {
    Size = UDim2.fromOffset(470, 330),
    Position = UDim2.new(0.5, -235, 0.5, -165),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, Gui)

create("UICorner", {CornerRadius = UDim.new(0, 12)}, Main)
create("UIStroke", {Color = C.purple, Thickness = 1.5}, Main)

local Scale = create("UIScale", {Scale = 1}, Main)

local function resize()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local v = camera.ViewportSize
    Scale.Scale = math.min(1, (v.X - 20) / 470, (v.Y - 30) / 330)
end

resize()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
end

-- Header
local Header = create("Frame", {
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = Color3.fromRGB(31, 23, 47),
    BorderSizePixel = 0
}, Main)

local Hamburger = create("TextButton", {
    Size = UDim2.fromOffset(40, 38),
    Position = UDim2.fromOffset(5, 5),
    BackgroundColor3 = C.card,
    Text = "☰",
    TextColor3 = C.white,
    TextSize = 21,
    Font = Enum.Font.GothamBold
}, Header)
create("UICorner", {CornerRadius = UDim.new(0, 8)}, Hamburger)

create("TextLabel", {
    Position = UDim2.fromOffset(53, 0),
    Size = UDim2.new(1, -105, 1, 0),
    BackgroundTransparency = 1,
    Text = "GOAT HUB",
    TextColor3 = C.white,
    TextSize = 20,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Close = create("TextButton", {
    Size = UDim2.fromOffset(35, 35),
    Position = UDim2.new(1, -40, 0, 6),
    BackgroundColor3 = Color3.fromRGB(75, 38, 55),
    Text = "×",
    TextColor3 = C.white,
    TextSize = 23,
    Font = Enum.Font.GothamBold
}, Header)
create("UICorner", {CornerRadius = UDim.new(0, 8)}, Close)

-- Content
local Content = create("Frame", {
    Position = UDim2.fromOffset(9, 57),
    Size = UDim2.new(1, -18, 1, -66),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0
}, Main)
create("UICorner", {CornerRadius = UDim.new(0, 9)}, Content)

local Sidebar = create("Frame", {
    Position = UDim2.fromOffset(5, 53),
    Size = UDim2.fromOffset(145, 270),
    BackgroundColor3 = Color3.fromRGB(29, 24, 41),
    Visible = false,
    ZIndex = 10
}, Main)
create("UICorner", {CornerRadius = UDim.new(0, 9)}, Sidebar)

local Page = create("Frame", {
    Position = UDim2.fromOffset(10, 10),
    Size = UDim2.new(1, -20, 1, -20),
    BackgroundTransparency = 1
}, Content)

local function label(parent, text, pos, size, color, fontSize)
    return create("TextLabel", {
        Position = pos,
        Size = size,
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or C.white,
        TextSize = fontSize or 13,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true
    }, parent)
end

local function button(parent, text, pos, size, callback)
    local b = create("TextButton", {
        Position = pos,
        Size = size,
        BackgroundColor3 = C.card,
        Text = text,
        TextColor3 = C.white,
        TextSize = 12,
        Font = Enum.Font.GothamBold
    }, parent)
    create("UICorner", {CornerRadius = UDim.new(0, 7)}, b)
    b.MouseButton1Click:Connect(callback)
    return b
end

local function textbox(parent, placeholder, pos, size)
    local t = create("TextBox", {
        Position = pos,
        Size = size,
        BackgroundColor3 = C.card,
        Text = "",
        PlaceholderText = placeholder,
        PlaceholderColor3 = C.muted,
        TextColor3 = C.white,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        ClearTextOnFocus = false
    }, parent)
    create("UICorner", {CornerRadius = UDim.new(0, 7)}, t)
    return t
end

local currentPage = "Home"
local connections = {}
local cooldownRunning = false
local cooldownEnd = 0

local function clearPage()
    for _, child in ipairs(Page:GetChildren()) do
        child:Destroy()
    end
end

local function title(text, subtitle)
    label(Page, text, UDim2.fromOffset(5, 0),
        UDim2.new(1, -10, 0, 29), C.purple, 19)
    label(Page, subtitle or "", UDim2.fromOffset(5, 31),
        UDim2.new(1, -10, 0, 22), C.muted, 10)
end

-- Find replicated level data, if available.
local function getLevel()
    local data = Player:FindFirstChild("Data")
    if data then
        local level = data:FindFirstChild("Level")
        if level and (level:IsA("IntValue") or level:IsA("NumberValue")) then
            return level.Value
        end
    end

    local stats = Player:FindFirstChild("leaderstats")
    if stats then
        local level = stats:FindFirstChild("Level")
        if level and (level:IsA("IntValue") or level:IsA("NumberValue")) then
            return level.Value
        end
    end

    return nil
end

local function showHome()
    currentPage = "Home"
    clearPage()
    title("GOAT HUB", "BLOX FRUITS COMPANION")

    local levelText = label(Page, "PLAYER LEVEL: Loading...",
        UDim2.fromOffset(8, 75), UDim2.new(1, -16, 0, 35), C.white, 17)

    local status = label(Page, "Tracker: Waiting for replicated level data",
        UDim2.fromOffset(8, 117), UDim2.new(1, -16, 0, 35), C.muted, 11)

    local target = textbox(Page, "Target level", UDim2.fromOffset(8, 165),
        UDim2.fromOffset(170, 35))

    local saved = label(Page, "Target: not set",
        UDim2.fromOffset(8, 207), UDim2.new(1, -16, 0, 25), C.muted, 11)

    button(Page, "SAVE TARGET", UDim2.fromOffset(190, 165),
        UDim2.fromOffset(115, 35), function()
            local n = tonumber(target.Text)
            if n and n > 0 then
                saved.Text = "Target level: " .. math.floor(n)
            else
                saved.Text = "Enter a valid level"
            end
        end)

    local conn
    conn = RunService.Heartbeat:Connect(function()
        if currentPage ~= "Home" then
            conn:Disconnect()
            return
        end
        local lv = getLevel()
        levelText.Text = "PLAYER LEVEL: " .. (lv and tostring(lv) or "Unavailable")
        status.Text = lv and "Level tracker connected" or
            "Level data not exposed to this UI"
    end)
    table.insert(connections, conn)
end

local function showFarming()
    currentPage = "Farming"
    clearPage()
    title("FARMING GUIDE", "Level planning only - no automated gameplay")

    local startBox = textbox(Page, "Start level", UDim2.fromOffset(8, 75),
        UDim2.fromOffset(135, 36))
    startBox.Text = "1"

    local targetBox = textbox(Page, "Target level", UDim2.fromOffset(155, 75),
        UDim2.fromOffset(135, 36))
    targetBox.Text = "Max"

    local result = label(Page, "Enter your target level to create a plan.",
        UDim2.fromOffset(8, 125), UDim2.new(1, -16, 0, 55), C.muted, 12)

    button(Page, "CREATE PLAN", UDim2.fromOffset(8, 195),
        UDim2.fromOffset(140, 38), function()
            local a = tonumber(startBox.Text)
            local b = tonumber(targetBox.Text)
            if a and b and a > 0 and b >= a then
                result.Text = "Plan created: Level " .. a .. " → " .. b ..
                    "\nUse Quest Guide to record your next quest."
                result.TextColor3 = C.green
            elseif a and targetBox.Text:lower() == "max" then
                result.Text = "Plan: Level " .. a .. " → Max\nTarget level is tracked manually."
                result.TextColor3 = C.green
            else
                result.Text = "Please enter valid levels."
                result.TextColor3 = C.red
            end
        end)
end

local function showQuest()
    currentPage = "Quest"
    clearPage()
    title("QUEST GUIDE", "Your personal quest notes")

    local quest = textbox(Page, "Quest / NPC name", UDim2.fromOffset(8, 75),
        UDim2.new(1, -16, 0, 36))
    local note = textbox(Page, "Island / location / notes", UDim2.fromOffset(8, 120),
        UDim2.new(1, -16, 0, 36))

    local output = label(Page, "No quest saved.",
        UDim2.fromOffset(8, 170), UDim2.new(1, -16, 0, 70), C.muted, 12)

    button(Page, "SAVE QUEST NOTE", UDim2.fromOffset(8, 250),
        UDim2.fromOffset(150, 32), function()
            if quest.Text ~= "" then
                output.Text = "Quest: " .. quest.Text ..
                    "\nNotes: " .. note.Text
                output.TextColor3 = C.green
            end
        end)
end

local fruitInfo = {
    ["rocket"] = "Rocket - Common",
    ["spin"] = "Spin - Common",
    ["blade"] = "Blade - Common",
    ["spring"] = "Spring - Common",
    ["bomb"] = "Bomb - Common",
    ["smoke"] = "Smoke - Common",
    ["flame"] = "Flame - Uncommon",
    ["ice"] = "Ice - Uncommon",
    ["light"] = "Light - Rare",
    ["magma"] = "Magma - Rare",
    ["buddha"] = "Buddha - Legendary",
    ["portal"] = "Portal - Legendary",
    ["kitsune"] = "Kitsune - Mythical",
    ["dragon"] = "Dragon - Mythical"
}

local function showFruit()
    currentPage = "Fruit"
    clearPage()
    title("FRUIT DATABASE", "Search built-in fruit notes")

    local search = textbox(Page, "Enter fruit name",
        UDim2.fromOffset(8, 75), UDim2.new(1, -16, 0, 36))

    local output = label(Page, "Search for a fruit.",
        UDim2.fromOffset(8, 130), UDim2.new(1, -16, 0, 65), C.muted, 13)

    button(Page, "SEARCH", UDim2.fromOffset(8, 185),
        UDim2.fromOffset(110, 35), function()
            local name = search.Text:lower():gsub("%s+", "")
            output.Text = fruitInfo[name] or
                "No built-in entry. Check the fruit's current in-game information."
        end)
end

local function showMastery()
    currentPage = "Mastery"
    clearPage()
    title("MASTERY PLANNER", "Manual progress tracker")

    local name = textbox(Page, "Fruit / weapon name",
        UDim2.fromOffset(8, 75), UDim2.fromOffset(180, 36))
    local current = textbox(Page, "Current mastery",
        UDim2.fromOffset(8, 122), UDim2.fromOffset(130, 36))
    local goal = textbox(Page, "Target mastery",
        UDim2.fromOffset(150, 122), UDim2.fromOffset(130, 36))

    local output = label(Page, "No mastery plan yet.",
        UDim2.fromOffset(8, 175), UDim2.new(1, -16, 0, 50), C.muted, 12)

    button(Page, "CALCULATE", UDim2.fromOffset(8, 230),
        UDim2.fromOffset(120, 35), function()
            local a, b = tonumber(current.Text), tonumber(goal.Text)
            if a and b and b >= a then
                output.Text = (name.Text ~= "" and name.Text or "Item") ..
                    ": " .. a .. " / " .. b ..
                    "\nRemaining: " .. (b - a)
                output.TextColor3 = C.green
            else
                output.Text = "Enter valid mastery values."
                output.TextColor3 = C.red
            end
        end)
end

local function showCooldown()
    currentPage = "Cooldown"
    clearPage()
    title("COOLDOWN TIMER", "Personal timer - not connected to game skills")

    local seconds = textbox(Page, "Seconds",
        UDim2.fromOffset(8, 75), UDim2.fromOffset(130, 36))

    local output = label(Page, "Timer ready.",
        UDim2.fromOffset(8, 130), UDim2.new(1, -16, 0, 40), C.muted, 17)

    button(Page, "START TIMER", UDim2.fromOffset(8, 185),
        UDim2.fromOffset(130, 36), function()
            local n = tonumber(seconds.Text)
            if not n or n <= 0 or n > 86400 then
                output.Text = "Enter 1-86400 seconds."
                return
            end

            cooldownEnd = os.clock() + n
            cooldownRunning = true
            output.Text = "Timer: " .. math.ceil(n)

            task.spawn(function()
                while cooldownRunning and os.clock() < cooldownEnd do
                    output.Text = "Remaining: " ..
                        math.ceil(cooldownEnd - os.clock()) .. "s"
                    task.wait(0.2)
                end
                if cooldownRunning then
                    output.Text = "Timer finished!"
                    output.TextColor3 = C.green
                end
            end)
        end)

    button(Page, "STOP TIMER", UDim2.fromOffset(150, 185),
        UDim2.fromOffset(130, 36), function()
            cooldownRunning = false
            output.Text = "Timer stopped."
            output.TextColor3 = C.muted
        end)
end

local function showBuild()
    currentPage = "Build"
    clearPage()
    title("BUILD PLANNER", "Write down your own build")

    local fruit = textbox(Page, "Fruit",
        UDim2.fromOffset(8, 70), UDim2.new(1, -16, 0, 34))
    local race = textbox(Page, "Race",
        UDim2.fromOffset(8, 112), UDim2.new(1, -16, 0, 34))
    local weapon = textbox(Page, "Weapon",
        UDim2.fromOffset(8, 154), UDim2.new(1, -16, 0, 34))
    local stats = textbox(Page, "Stat distribution",
        UDim2.fromOffset(8, 196), UDim2.new(1, -16, 0, 34))

    local output = label(Page, "Build not saved.",
        UDim2.fromOffset(8, 238), UDim2.new(1, -16, 0, 42), C.muted, 11)

    button(Page, "SAVE BUILD", UDim2.fromOffset(8, 282),
        UDim2.fromOffset(120, 30), function()
            output.Text = "Fruit: " .. fruit.Text ..
                " | Race: " .. race.Text ..
                " | Weapon: " .. weapon.Text ..
                " | Stats: " .. stats.Text
            output.TextColor3 = C.green
        end)
end

local pages = {
    {"Home", showHome},
    {"Farming", showFarming},
    {"Quest Guide", showQuest},
    {"Fruit Database", showFruit},
    {"Mastery Planner", showMastery},
    {"Cooldown Timer", showCooldown},
    {"Build Planner", showBuild}
}

local function navigate(name, fn)
    Sidebar.Visible = false
    fn()
end

label(Sidebar, "NAVIGATION", UDim2.fromOffset(10, 8),
    UDim2.new(1, -20, 0, 25), C.purple, 12)

for i, entry in ipairs(pages) do
    local y = 38 + (i - 1) * 32
    button(Sidebar, entry[1], UDim2.fromOffset(7, y),
        UDim2.new(1, -14, 0, 28), function()
            navigate(entry[1], entry[2])
        end)
end

Hamburger.MouseButton1Click:Connect(function()
    Sidebar.Visible = not Sidebar.Visible
end)

Close.MouseButton1Click:Connect(function()
    cooldownRunning = false
    Gui:Destroy()
end)

-- Drag support
local dragging = false
local dragStart, startPos
local dragInput

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

Header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

showHome()
print("[GOAT HUB] Companion loaded")
