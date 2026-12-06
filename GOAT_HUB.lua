local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "GOAT_HUB"
screenGui.Parent = playerGui

local button = Instance.new("TextButton")
button.Name = "FloatingButton"
button.Size = UDim2.fromOffset(55, 55)
button.Position = UDim2.new(0, 20, 0.5, -27)
button.Text = "G"
button.TextSize = 25
button.Parent = screenGui
