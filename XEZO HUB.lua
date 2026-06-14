-- =============================================================================
-- XEZO HUB — ANTI-KICK STABLE VERSION
-- =============================================================================

local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local upSwapActive = false

local player = Players.LocalPlayer
local flags = { infJump = false, flyLeft = false, flyRight = false, flySpeed = 60, autoGrab = false, antiRagdoll = false, autoBet = false }
local keybinds = { flySpeed = nil, infJump = nil, flyLeft = nil, flyRight = nil, autoGrab = nil, antiRagdoll = nil, autoBet = nil }
local buttonRefs = {}
local isVisible = true
-- Уменьшил интенсивность для обхода киков
local autoBetSpeed = 35 

local function getChar() return player.Character end

local function updateButtonUI(flagKey, state)
    local btn = buttonRefs[flagKey]
    if btn then
        btn.BackgroundColor3 = state and Color3.fromRGB(138, 43, 226) or Color3.fromRGB(52, 52, 64)
        btn.Text = state and "ВКЛ" or "ВЫКЛ"
    end
end

local function toggleSpeedValue()
    flags.flySpeed = (flags.flySpeed == 60) and 30 or 60
    if speedButtonRef then speedButtonRef.Text = "Скорость: " .. tostring(flags.flySpeed) end
end

-- ИНТЕРФЕЙС
local screenGui = Instance.new("ScreenGui", CoreGui)
local mainFrame = Instance.new("Frame", screenGui)
mainFrame.Size = UDim2.new(0, 460, 0, 424); mainFrame.Position = UDim2.new(0.5, -230, 0.5, -212); mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20); mainFrame.Active = true; mainFrame.Draggable = true
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 8)

local header = Instance.new("TextButton", mainFrame)
header.Size = UDim2.new(1, 0, 0, 40); header.Text = "XEZO HUB — LAG-FREE & PUSH FIX"; header.TextColor3 = Color3.new(1,1,1); header.Font = Enum.Font.GothamBold; header.TextSize = 14; header.BackgroundColor3 = Color3.fromRGB(25, 20, 32)
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 8)
header.MouseButton1Click:Connect(function() 
    isVisible = not isVisible
    for _, child in pairs(mainFrame:GetChildren()) do if child ~= header then child.Visible = isVisible end end
end)

local container = Instance.new("Frame", mainFrame)
container.Size = UDim2.new(1, -20, 1, -55); container.Position = UDim2.new(0, 10, 0, 45); container.BackgroundTransparency = 1

local currentY = 0

local function createRow(labelText, isSpeed, flagKey)
    local frame = Instance.new("Frame", container); frame.Size = UDim2.new(1, 0, 0, 38); frame.Position = UDim2.new(0, 0, 0, currentY); frame.BackgroundColor3 = Color3.fromRGB(26, 24, 33); Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)
    local lbl = Instance.new("TextLabel", frame); lbl.Size = UDim2.new(0.5, -10, 1, 0); lbl.Position = UDim2.new(0, 10, 0, 0); lbl.Text = labelText; lbl.TextColor3 = Color3.new(1,1,1); lbl.Font = Enum.Font.Gotham; lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.BackgroundTransparency = 1
    
    local bindBtn = Instance.new("TextButton", frame); bindBtn.Size = UDim2.new(0, 70, 0, 22); bindBtn.Position = UDim2.new(1, -170, 0.5, -11); bindBtn.Text = "Бинд: NONE"; bindBtn.TextColor3 = Color3.fromRGB(150, 140, 170); bindBtn.Font = Enum.Font.Gotham; bindBtn.TextSize = 9; bindBtn.BackgroundColor3 = Color3.fromRGB(35, 32, 45); Instance.new("UICorner", bindBtn).CornerRadius = UDim.new(0, 4)
    local actionBtn = Instance.new("TextButton", frame); actionBtn.Size = UDim2.new(0, 75, 0, 22); actionBtn.Position = UDim2.new(1, -85, 0.5, -11); actionBtn.BackgroundColor3 = isSpeed and Color3.fromRGB(40, 40, 50) or Color3.fromRGB(52, 52, 64); actionBtn.Text = isSpeed and "Скорость: 60" or "ВЫКЛ"; actionBtn.TextColor3 = isSpeed and Color3.fromRGB(138, 43, 226) or Color3.new(1,1,1); actionBtn.Font = Enum.Font.GothamBold; actionBtn.TextSize = 9; Instance.new("UICorner", actionBtn).CornerRadius = UDim.new(0, 4)
    
    if isSpeed then speedButtonRef = actionBtn; actionBtn.MouseButton1Click:Connect(toggleSpeedValue)
    else 
        buttonRefs[flagKey] = actionBtn
        actionBtn.MouseButton1Click:Connect(function()
            flags[flagKey] = not flags[flagKey]
            updateButtonUI(flagKey, flags[flagKey])
        end) 
    end
    
    local waiting = false
    bindBtn.MouseButton1Click:Connect(function() waiting = true; bindBtn.Text = "[...]" end)
    UserInputService.InputBegan:Connect(function(input, gpe)
        if waiting and not gpe then keybinds[flagKey] = input.KeyCode; bindBtn.Text = "Бинд: " .. input.KeyCode.Name; waiting = false end
    end)
    currentY = currentY + 44
end

createRow("Смена скорости (30 / 60)", true, "flySpeed")
createRow("Бесконечный прыжок", false, "infJump")
createRow("ЛЕВО ПОЛЕТ", false, "flyLeft")
createRow("ПРАВО ПОЛЕТ", false, "flyRight")
createRow("Зажим Е (Без лагов)", false, "autoGrab")
createRow("AntiRagdoll (No Knockback)", false, "antiRagdoll")
createRow("AutoBet", false, "autoBet")

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    for flagKey, code in pairs(keybinds) do
        if code == input.KeyCode then
            if flagKey == "flySpeed" then toggleSpeedValue()
            else
                flags[flagKey] = not flags[flagKey]
                updateButtonUI(flagKey, flags[flagKey])
            end
        end
    end
end)

RunService.Heartbeat:Connect(function()
    local char = getChar()
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    if flags.antiRagdoll then root.Velocity = Vector3.new(0, root.Velocity.Y, 0) end
    if flags.autoGrab then VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game) end
    
    if flags.autoBet then
        local target = nil
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                target = p.Character.HumanoidRootPart; break
            end
        end
        -- Используем MoveTo для Humanoid — это самый "честный" способ движения, 
        -- за который почти никогда не кикает
        if target and (target.Position - root.Position).Magnitude > 8 then
            char:FindFirstChild("Humanoid"):MoveTo(target.Position)
        end
    end
    
    if flags.flyLeft then root.Velocity = Vector3.new(-root.CFrame.RightVector.X * flags.flySpeed, root.Velocity.Y, -root.CFrame.RightVector.Z * flags.flySpeed)
    elseif flags.flyRight then root.Velocity = Vector3.new(root.CFrame.RightVector.X * flags.flySpeed, root.Velocity.Y, root.CFrame.RightVector.Z * flags.flySpeed) end
    
    if flags.infJump and UserInputService:IsKeyDown(Enum.KeyCode.Space) then root.Velocity = Vector3.new(root.Velocity.X, 42, root.Velocity.Z) end
end)

local function executeUpSwap()
    local char = getChar()
    if not char then return end
    
    -- Ищем предмет с именем "Brainrot" (название по умолчанию)
    local tool = char:FindFirstChildOfClass("Tool")
    if tool and tool.Name:lower():find("brainrot") then
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then
            root.Velocity = Vector3.new(root.Velocity.X, 100, root.Velocity.Z) -- Подкидывание
            tool.Parent = player.Backpack -- Убираем из рук
        end
    end
end

-- [ИНТЕГРАЦИЯ В ИНИЦИАЛИЗАЦИЮ]
-- (Добавьте эту строку в блок createToggleWithBind)
createToggleWithBind("upSwap", "UpSwap (Brainrot)", Color3.fromRGB(255, 69, 0), function(s) 
    upSwapActive = s 
end)

-- [ОБНОВЛЕНИЕ БЛОКА BIND ВНУТРИ RunService (или InputBegan)]
-- Для активации по бинду:
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    -- ... (ваш текущий код) ...
    
    -- Логика UpSwap по бинду
    if binds.upSwap and input.KeyCode == binds.upSwap and upSwapActive then
        executeUpSwap()
    end
end)
