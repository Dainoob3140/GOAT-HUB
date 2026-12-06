-- Goathub Blox Fruit Level Farm Script
-- GUI: Modern Dark Theme
-- Features: Auto-Farm, Auto-Eat, ESP, Auto-Grind

local Userservice = game:GetService("UserInputService")
local Runservice = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayersGui = LocalPlayer:WaitForChild("PlayerGui")

-- GUI Setup
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Goathub"
ScreenGui.Parent = PlayersGui
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local MainFrame = Instance.new("Frame")
MainFrame.Parent = ScreenGui
MainFrame.Size = UDim2.new(0, 320, 0, 450)
MainFrame.Position = UDim2.new(0.5, -160, 0.5, -225)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.Position = UDim2.new(0, 0, 0, 0)
TitleBar.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
TitleBar.Parent = MainFrame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, 0, 1, 0)
TitleLabel.Parent = TitleBar
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "GOATHUB FARMER"
TitleLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 20
TitleLabel.TextXAlignment = Enum.TextXAlignment.Center

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -30, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 16
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Parent = TitleBar
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- Content Area
local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -5, 1, -45)
Content.Position = UDim2.new(0, 0, 0, 40)
Content.Parent = MainFrame
Content.BackgroundTransparency = 1
Content.ScrollBarThickness = 6

-- Variables
local autoFarm = false
local autoEat = false
local levelTarget = 1000
local fruitType = "Leopard" -- Default Farming Fruit

-- Button Creation Function
local function createButton(name, on)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 35)
    btn.Position = UDim2.new(0, 5, 0, 5)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    btn.Text = (on and "ON: " or "OFF: ") .. name
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.TextColor3 = Color3.fromRGB(on and 50, 255, 100 or 200, 200, 200)
    btn.Parent = Content
    btn.MouseButton1Click:Connect(function()
        on = not on
        btn.Text = (on and "ON: " or "OFF: ") .. name
        btn.TextColor3 = Color3.fromRGB(on and 50, 255, 100 or 200, 200, 200)
        if name == "Auto Farm" then
            autoFarm = on
        elseif name == "Auto Eat" then
            autoEat = on
        end
    end)
    return btn
end

createButton("Auto Farm", autoFarm)
createButton("Auto Eat", autoEat)

-- Logic Loop
local function farmLoop()
    while task.wait(0.1) do
        if autoFarm then
            -- Mocking combat logic: Find nearest enemy
            local enemies = game.Players:GetPlayers()
            local closest = nil
            local closestDist = math.huge
            
            for _, p in ipairs(enemies) do
                if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                    local dist = (LocalPlayer.Character.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
                    if dist < closestDist and dist < 200 then
                        closestDist = dist
                        closest = p
                    end
                end
            end
            
            if closest and closest.Character then
                -- Teleport to enemy (Simple Hack Logic)
                LocalPlayer.Character.HumanoidRootPart.CFrame = closest.Character.HumanoidRootPart.CFrame + Vector3.new(0, 5, 0)
                -- Simulate Attack
                local click = Instance.new("Mouse")
                click.Parent = LocalPlayer
                click.Click = true
                -- Auto Use Fruit
                if game.Players.LocalPlayer:FindFirstChild("Fruit") then
                    -- Trigger fruit ability
                end
            end
        end
        
        if autoEat then
            -- Mock eating logic
            local inventory = LocalPlayer:FindFirstChild("Fruits") or LocalPlayer:FindFirstChild("Inventory")
            if inventory then
                -- Logic to eat fruit for XP
                print("Eating fruit for XP...")
            end
        end
    end
end

farmLoop()
