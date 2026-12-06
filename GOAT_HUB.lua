-- GOAT HUB | MAINTENANCE SCREEN
-- UI notification only

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local parent = (gethui and gethui()) or CoreGui

-- Remove old UI
pcall(function()
    local old = parent:FindFirstChild("GoatHubMaintenance")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "GoatHubMaintenance"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.Parent = parent

local function create(class, props, parentObj)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parentObj
    return obj
end

local overlay = create("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0
}, gui)

local shadow = create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.52),
    Size = UDim2.fromOffset(340, 250),
    BackgroundColor3 = Color3.fromRGB(10, 10, 17),
    BackgroundTransparency = 1,
    BorderSizePixel = 0
}, overlay)

create("UICorner", {CornerRadius = UDim.new(0, 18)}, shadow)

local stroke = create("UIStroke", {
    Color = Color3.fromRGB(130, 75, 255),
    Thickness = 1.5,
    Transparency = 1
}, shadow)

local gradient = create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(105, 65, 255)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(30, 190, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(105, 65, 255))
    }),
    Rotation = 0
}, stroke)

local topLine = create("Frame", {
    Size = UDim2.new(1, 0, 0, 4),
    BackgroundColor3 = Color3.fromRGB(130, 80, 255),
    BorderSizePixel = 0
}, shadow)

create("UICorner", {CornerRadius = UDim.new(0, 18)}, topLine)

local logo = create("TextLabel", {
    Position = UDim2.new(0, 0, 0, 24),
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundTransparency = 1,
    Text = "GOAT HUB",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 29,
    Font = Enum.Font.GothamBlack
}, shadow)

local subtitle = create("TextLabel", {
    Position = UDim2.new(0, 0, 0, 62),
    Size = UDim2.new(1, 0, 0, 20),
    BackgroundTransparency = 1,
    Text = "PREMIUM SCRIPT",
    TextColor3 = Color3.fromRGB(135, 115, 255),
    TextSize = 10,
    Font = Enum.Font.GothamBold
}, shadow)

local divider = create("Frame", {
    Position = UDim2.new(0.12, 0, 0, 98),
    Size = UDim2.new(0.76, 0, 0, 1),
    BackgroundColor3 = Color3.fromRGB(55, 55, 75),
    BorderSizePixel = 0
}, shadow)

local status = create("TextLabel", {
    Position = UDim2.new(0, 0, 0, 113),
    Size = UDim2.new(1, 0, 0, 27),
    BackgroundTransparency = 1,
    Text = "●  UNDER MAINTENANCE",
    TextColor3 = Color3.fromRGB(255, 190, 75),
    TextSize = 13,
    Font = Enum.Font.GothamBold
}, shadow)

local message = create("TextLabel", {
    Position = UDim2.new(0.08, 0, 0, 147),
    Size = UDim2.new(0.84, 0, 0, 43),
    BackgroundTransparency = 1,
    Text = "Script đang trong quá trình cập nhật.\nBạn chưa thể sử dụng script này.",
    TextColor3 = Color3.fromRGB(205, 205, 220),
    TextSize = 12,
    Font = Enum.Font.Gotham,
    TextWrapped = true
}, shadow)

local barBack = create("Frame", {
    Position = UDim2.new(0.12, 0, 0, 202),
    Size = UDim2.new(0.76, 0, 0, 4),
    BackgroundColor3 = Color3.fromRGB(35, 35, 50),
    BorderSizePixel = 0
}, shadow)

create("UICorner", {CornerRadius = UDim.new(1, 0)}, barBack)

local bar = create("Frame", {
    Size = UDim2.new(0.25, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(130, 80, 255),
    BorderSizePixel = 0
}, barBack)

create("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)

local close = create("TextButton", {
    Position = UDim2.new(0.12, 0, 0, 218),
    Size = UDim2.new(0.76, 0, 0, 26),
    BackgroundColor3 = Color3.fromRGB(105, 65, 220),
    Text = "ĐÓNG",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, shadow)

create("UICorner", {CornerRadius = UDim.new(0, 8)}, close)

-- Entrance animation
TweenService:Create(overlay, TweenInfo.new(0.3), {
    BackgroundTransparency = 0.35
}):Play()

TweenService:Create(shadow, TweenInfo.new(0.4, Enum.EasingStyle.Back), {
    BackgroundTransparency = 0,
    Position = UDim2.fromScale(0.5, 0.5)
}):Play()

TweenService:Create(stroke, TweenInfo.new(0.4), {
    Transparency = 0
}):Play()

-- Loading animation
task.spawn(function()
    while gui.Parent do
        TweenService:Create(bar, TweenInfo.new(0.8, Enum.EasingStyle.Sine), {
            Position = UDim2.new(0.75, 0, 0, 0)
        }):Play()
        task.wait(0.8)
        TweenService:Create(bar, TweenInfo.new(0.8, Enum.EasingStyle.Sine), {
            Position = UDim2.new(0, 0, 0, 0)
        }):Play()
        task.wait(0.8)
    end
end)

-- Gradient animation
task.spawn(function()
    while gui.Parent do
        TweenService:Create(gradient, TweenInfo.new(3), {
            Rotation = 360
        }):Play()
        task.wait(3)
    end
end)

close.Activated:Connect(function()
    local tween = TweenService:Create(shadow, TweenInfo.new(0.2), {
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.55)
    })
    tween:Play()
    TweenService:Create(overlay, TweenInfo.new(0.2), {
        BackgroundTransparency = 1
    }):Play()
    tween.Completed:Wait()
    gui:Destroy()
end)
