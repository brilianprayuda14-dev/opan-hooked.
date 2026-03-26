-- Opan Hooked (Full Assist – HAMPIR AUTO)

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local camera = workspace.CurrentCamera
local player = Players.LocalPlayer

local enabled = true
local smoothness = 0.38 -- Halus banget nempel
local FOV_RADIUS = 85   -- fokus target
local predictionPower = 0.22
local fov = nil

-- HAPUS GUI LAMA
pcall(function()
    game.CoreGui:FindFirstChild("OpanHooked"):Destroy()
end)

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "OpanHooked"
gui.Parent = game.CoreGui

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0,180,0,100)
frame.Position = UDim2.new(0,20,0.4,0)
frame.BackgroundColor3 = Color3.fromRGB(20,20,30)
frame.Active = true
frame.Draggable = true

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1,0,0,25)
title.BackgroundTransparency = 1
title.Text = "Opan Hooked"
title.TextColor3 = Color3.new(1,1,1)
title.TextScaled = true

local toggle = Instance.new("TextButton", frame)
toggle.Size = UDim2.new(1,-10,0,40)
toggle.Position = UDim2.new(0,5,0,30)
toggle.Text = "ON"
toggle.TextScaled = true

-- RGB effect
task.spawn(function()
    local h = 0
    while true do
        if enabled then
            h = (h + 0.02) % 1
            local c = Color3.fromHSV(h,1,1)
            toggle.BackgroundColor3 = c
            frame.BorderColor3 = c
        end
        task.wait(0.03)
    end
end)

toggle.MouseButton1Click:Connect(function()
    enabled = not enabled
    toggle.Text = enabled and "ON" or "OFF"
    if not enabled then
        toggle.BackgroundColor3 = Color3.fromRGB(255,0,0)
    end
end)

-- FOV circle
fov = Drawing.new("Circle")
fov.Radius = FOV_RADIUS
fov.Thickness = 2
fov.Filled = false
fov.Transparency = 1

-- Cari target dekat crosshair
local function getTarget()
    local closest = nil
    local shortest = FOV_RADIUS

    for _,v in pairs(Players:GetPlayers()) do
        if v ~= player and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = v.Character.HumanoidRootPart
            local pos, visible = camera:WorldToViewportPoint(hrp.Position)
            if visible then
                local dist = (Vector2.new(pos.X,pos.Y) - Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)).Magnitude
                if dist < shortest then
                    shortest = dist
                    closest = v
                end
            end
        end
    end
    return closest
end

-- RenderStepped → smooth aim + prediction
RunService.RenderStepped:Connect(function()
    if not enabled then return end
    fov.Position = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
    local target = getTarget()
    if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = target.Character.HumanoidRootPart
        local predicted = hrp.Position + (hrp.Velocity * predictionPower)
        local camPos = camera.CFrame.Position
        camera.CFrame = camera.CFrame:Lerp(CFrame.new(camPos, predicted), smoothness)
    end
end)

print("Opan Hooked FULL Assist Loaded")
