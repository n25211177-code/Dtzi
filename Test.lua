--// Touch Fling - Visual Only (Lite)
--// Оптимизировано для слабых устройств
--// Ragdoll Engine | Place ID: 5683833663

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

-- // НАСТРОЙКИ
local Settings = {
    Enabled = false,
    FlingPower = 200
}

-- // GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TouchFlingLite"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local Button = Instance.new("TextButton")
Button.Size = UDim2.fromOffset(120, 35)
Button.Position = UDim2.new(1, -130, 0.5, -17)
Button.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
Button.Text = "FLING: OFF"
Button.TextColor3 = Color3.fromRGB(255, 255, 255)
Button.Font = Enum.Font.GothamBold
Button.TextSize = 13
Button.AutoButtonColor = false
Button.Parent = ScreenGui

Instance.new("UICorner", Button).CornerRadius = UDim.new(0, 8)

local function updateButton()
    if Settings.Enabled then
        Button.Text = "FLING: ON"
        Button.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
    else
        Button.Text = "FLING: OFF"
        Button.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    end
end

Button.MouseButton1Click:Connect(function()
    Settings.Enabled = not Settings.Enabled
    updateButton()
end)

-- // ПРОСТОЙ ВИЗУАЛЬНЫЙ ФЛИНГ (без клонирования всех частей)
local function simpleFling(target)
    local root = target:FindFirstChild("HumanoidRootPart")
        or target:FindFirstChild("Torso")
        or target:FindFirstChild("UpperTorso")

    if not root then return end

    local playerRoot = LocalPlayer.Character
        and (LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            or LocalPlayer.Character:FindFirstChild("Torso"))

    if not playerRoot then return end

    -- Просто создаём одну сферу как "душу" цели
    local ghost = Instance.new("Part")
    ghost.Size = Vector3.new(2, 2, 2)
    ghost.Shape = Enum.PartType.Ball
    ghost.Position = root.Position
    ghost.Anchored = true
    ghost.CanCollide = false
    ghost.Material = Enum.Material.Neon
    ghost.Color = target == LocalPlayer.Character and Color3.fromRGB(0, 100, 255) or Color3.fromRGB(255, 50, 50)
    ghost.Transparency = 0.3
    ghost.Parent = workspace

    local direction = (root.Position - playerRoot.Position).Unit
    if direction.Magnitude == 0 then
        direction = Vector3.new(0, 1, 0)
    end

    -- Анимируем полёт сферы
    spawn(function()
        local startPos = ghost.Position
        local velocity = direction * Settings.FlingPower

        for t = 0, 1, 0.05 do
            if not ghost.Parent then break end
            local time = t * 1.5
            ghost.Position = startPos
                + velocity * time
                + Vector3.new(0, workspace.Gravity * time * time * 0.5, 0)

            ghost.Size = ghost.Size:Lerp(Vector3.new(0.1, 0.1, 0.1), t * 0.3)
            task.wait()
        end

        ghost:Destroy()
    end)
end

-- // КУЛДАУН
local lastTouch = 0
local COOLDOWN = 0.5 -- секунды между флингами

-- // ОБРАБОТКА КАСАНИЙ
local touchConnection

local function enableTouch()
    if touchConnection then
        touchConnection:Disconnect()
    end

    local character = LocalPlayer.Character
    if not character then return end

    local playerRoot = character:FindFirstChild("HumanoidRootPart")
        or character:FindFirstChild("Torso")

    if not playerRoot then return end

    touchConnection = playerRoot.Touched:Connect(function(hit)
        if not Settings.Enabled then return end

        -- Кулдаун
        local now = tick()
        if now - lastTouch < COOLDOWN then return end
        lastTouch = now

        local target = hit.Parent
        if not target then return end
        if target == character then return end

        if target:IsA("Model") then
            simpleFling(target)
        end
    end)
end

LocalPlayer.CharacterAdded:Connect(function(character)
    task.wait(0.5)
    enableTouch()
end)

if LocalPlayer.Character then
    task.wait(0.5)
    enableTouch()
end

-- // RightShift
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        Settings.Enabled = not Settings.Enabled
        updateButton()
    end
end)

print("Touch Fling Lite - Loaded")
