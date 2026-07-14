-- War Tycoon - Mobile Flight (все кнопки в одной панели)
local player = game.Players.LocalPlayer
local uis = game:GetService("UserInputService")
local run = game:GetService("RunService")

local enabled = false
local vehicle = nil
local primaryPart = nil
local bodyVel = nil
local connection = nil

-- Состояния кнопок
local btnUp = false
local btnDown = false
local btnLeft = false
local btnRight = false
local btnAscend = false
local btnDescend = false

-- Поиск техники
local function getOccupiedVehicle()
    local seat = player.Character and player.Character:FindFirstChild("VehicleSeat")
    if seat and seat.Parent and seat.Parent:IsA("Model") then return seat.Parent, seat end
    for _, v in pairs(workspace:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChild("VehicleSeat") then
            local seat = v:FindFirstChild("VehicleSeat")
            if seat and seat.Occupant == player.Character then return v, seat end
        end
    end
    return nil, nil
end

local function setupVehicle(veh)
    if not veh then return false end
    local part = veh:FindFirstChild("PrimaryPart") or veh:FindFirstChild("VehicleSeat") or veh:FindFirstChild("Handle")
    if not part then return false end
    primaryPart = part
    for _, bv in pairs(veh:GetDescendants()) do
        if bv:IsA("BodyVelocity") then bv:Destroy() end
    end
    bodyVel = Instance.new("BodyVelocity")
    bodyVel.Velocity = Vector3.new(0,0,0)
    bodyVel.MaxForce = Vector3.new(1e6,1e6,1e6)
    bodyVel.Parent = primaryPart
    return true
end

local function flyLoop()
    if not enabled or not vehicle or not bodyVel then return end
    local speedHor, speedVert, rotSpeed = 60, 40, 2
    local currentCF = primaryPart.CFrame
    if btnLeft then currentCF = currentCF * CFrame.Angles(0, rotSpeed*0.02, 0) end
    if btnRight then currentCF = currentCF * CFrame.Angles(0, -rotSpeed*0.02, 0) end
    local fwd = currentCF.LookVector
    local move = Vector3.new(0,0,0)
    if btnUp then move = move + fwd * speedHor end
    if btnDown then move = move - fwd * speedHor end
    local vert = 0
    if btnAscend then vert = speedVert end
    if btnDescend then vert = -speedVert end
    bodyVel.Velocity = move + Vector3.new(0, vert, 0)
    primaryPart.CFrame = currentCF
end

local function toggleFlight()
    enabled = not enabled
    if enabled then
        local veh = getOccupiedVehicle()
        if not veh then
            enabled = false
            statusText.Text = "Нет техники!"
            statusText.TextColor3 = Color3.new(1,0.6,0)
            return
        end
        vehicle = veh
        if not setupVehicle(veh) then
            enabled = false
            statusText.Text = "Ошибка!"
            statusText.TextColor3 = Color3.new(1,0,0)
            return
        end
        statusText.Text = "ПОЛЁТ ВКЛ"
        statusText.TextColor3 = Color3.new(0,1,0)
        toggleBtn.Text = "ВЫКЛ"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(200,80,80)
        if connection then connection:Disconnect() end
        connection = run.RenderStepped:Connect(flyLoop)
    else
        statusText.Text = "ПОЛЁТ ВЫКЛ"
        statusText.TextColor3 = Color3.new(1,0,0)
        toggleBtn.Text = "ВКЛ"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(80,200,80)
        if connection then connection:Disconnect(); connection = nil end
        if bodyVel then bodyVel:Destroy(); bodyVel = nil end
        vehicle = nil; primaryPart = nil
    end
end

-- GUI – одна панель
local gui = Instance.new("ScreenGui")
gui.Name = "FlightPanel"
gui.Parent = player.PlayerGui
gui.ResetOnSpawn = false

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 200, 0, 220)
panel.Position = UDim2.new(0.5, -100, 0.5, -110) -- по центру
panel.BackgroundColor3 = Color3.fromRGB(20,20,30)
panel.BackgroundTransparency = 0.3
panel.BorderSizePixel = 2
panel.BorderColor3 = Color3.fromRGB(0,200,255)
panel.Parent = gui

-- Заголовок
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0, 0.15,0)
title.Text = "FLIGHT MODE"
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundTransparency = 1
title.TextScaled = true
title.Font = Enum.Font.Bold
title.Parent = panel

-- Кнопка включения (в верхней части панели)
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0.6, 0, 0.2, 0)
toggleBtn.Position = UDim2.new(0.2, 0, 0.15, 0)
toggleBtn.Text = "ВКЛ"
toggleBtn.TextColor3 = Color3.new(0,0,0)
toggleBtn.BackgroundColor3 = Color3.fromRGB(80,200,80)
toggleBtn.BorderSizePixel = 1
toggleBtn.Parent = panel

local statusText = Instance.new("TextLabel")
statusText.Size = UDim2.new(0.8,0, 0.12,0)
statusText.Position = UDim2.new(0.1,0, 0.37,0)
statusText.Text = "ПОЛЁТ ВЫКЛ"
statusText.TextColor3 = Color3.new(1,0,0)
statusText.BackgroundTransparency = 1
statusText.TextScaled = true
statusText.Font = Enum.Font.Bold
statusText.Parent = panel

-- Функция создания кнопки управления (цветная)
local function makeCtrl(parent, x, y, w, h, text, color)
    local btn = Instance.new("ImageButton")
    btn.Size = UDim2.new(0, w, 0, h)
    btn.Position = UDim2.new(0, x, 0, y)
    btn.BackgroundColor3 = color
    btn.BackgroundTransparency = 0.4
    btn.BorderSizePixel = 1
    btn.BorderColor3 = Color3.new(1,1,1)
    btn.Image = "rbxassetid://0"
    btn.Parent = parent
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1,0,1,0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.new(1,1,1)
    lbl.TextScaled = true
    lbl.Font = Enum.Font.Bold
    lbl.Parent = btn
    return btn
end

-- Кнопки управления (начинаются с y=0.5 от панели, т.е. ~110px)
local startY = 110
-- Ascend (▲)
local asc = makeCtrl(panel, 75, startY, 40, 40, "▲", Color3.fromRGB(0,150,255))
asc.MouseButton1Down:Connect(function() btnAscend = true end)
asc.MouseButton1Up:Connect(function() btnAscend = false end)
asc.TouchEnded:Connect(function() btnAscend = false end)

-- Стрелки
local up = makeCtrl(panel, 75, startY+45, 40, 40, "↑", Color3.fromRGB(255,200,0))
up.MouseButton1Down:Connect(function() btnUp = true end)
up.MouseButton1Up:Connect(function() btnUp = false end)
up.TouchEnded:Connect(function() btnUp = false end)

local down = makeCtrl(panel, 75, startY+90, 40, 40, "↓", Color3.fromRGB(255,200,0))
down.MouseButton1Down:Connect(function() btnDown = true end)
down.MouseButton1Up:Connect(function() btnDown = false end)
down.TouchEnded:Connect(function() btnDown = false end)

local left = makeCtrl(panel, 30, startY+45, 40, 40, "◄", Color3.fromRGB(255,200,0))
left.MouseButton1Down:Connect(function() btnLeft = true end)
left.MouseButton1Up:Connect(function() btnLeft = false end)
left.TouchEnded:Connect(function() btnLeft = false end)

local right = makeCtrl(panel, 120, startY+45, 40, 40, "►", Color3.fromRGB(255,200,0))
right.MouseButton1Down:Connect(function() btnRight = true end)
right.MouseButton1Up:Connect(function() btnRight = false end)
right.TouchEnded:Connect(function() btnRight = false end)

-- Descend (▼)
local desc = makeCtrl(panel, 120, startY+90, 40, 40, "▼", Color3.fromRGB(0,150,255))
desc.MouseButton1Down:Connect(function() btnDescend = true end)
desc.MouseButton1Up:Connect(function() btnDescend = false end)
desc.TouchEnded:Connect(function() btnDescend = false end)

-- Подсказка
local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1,0, 0.1,0)
hint.Position = UDim2.new(0,0, 0.9,0)
hint.Text = "удерживай для движения"
hint.TextColor3 = Color3.new(0.7,0.7,0.7)
hint.BackgroundTransparency = 1
hint.TextScaled = true
hint.Font = Enum.Font.SourceSans
hint.Parent = panel

-- Событие кнопки включения
toggleBtn.MouseButton1Click:Connect(toggleFlight)

-- Перетаскивание панели (для удобства)
local drag = false
local dragStart, startPos
panel.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        drag = true
        dragStart = input.Position
        startPos = panel.Position
    end
end)
panel.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        drag = false
    end
end)
uis.InputChanged:Connect(function(input)
    if drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)
