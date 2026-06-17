--[[
	MEGA AIMBOT v5 — RAYFIELD GUI
	ОСНОВАН НА ПРИМЕРЕ FunScripts
]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- ============================================================
-- ПЕРЕМЕННЫЕ
-- ============================================================
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- ============================================================
-- НАСТРОЙКИ (СОХРАНЯЮТСЯ АВТОМАТИЧЕСКИ)
-- ============================================================
local settings = {
    Enabled = true,
    AimKeyMobile = true,
    TeamCheck = false,
    WallCheck = false,
    VisibleCheck = false,
    IgnoreFriends = false,
    TargetPart = "Head",
    Smoothness = 5,
    Prediction = 0.165,
    FOV = 180,
    ShowFOV = true,
    ShowTargetLine = true,
    ShowTargetInfo = true,
    FOVColor = Color3.fromRGB(255, 50, 50),
    AutoShoot = false,
    TriggerBot = false,
    Airshot = false,
    Knockback = false
}

-- ============================================================
-- ОБЪЕКТЫ ОТРИСОВКИ (DRAWING)
-- ============================================================
local fovCircle = Drawing.new("Circle")
fovCircle.Visible = false
fovCircle.Radius = settings.FOV
fovCircle.Thickness = 2
fovCircle.Color = settings.FOVColor
fovCircle.Position = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
fovCircle.NumSides = 64
fovCircle.Filled = false

local targetLine = Drawing.new("Line")
targetLine.Visible = false
targetLine.Thickness = 2
targetLine.Color = Color3.fromRGB(255, 50, 50)

local targetInfo = Drawing.new("Text")
targetInfo.Visible = false
targetInfo.Color = Color3.fromRGB(255, 255, 255)
targetInfo.Size = 18
targetInfo.Center = true
targetInfo.Outline = true

-- ============================================================
-- ПЛАВАЮЩАЯ КНОПКА ДЛЯ ТЕЛЕФОНОВ
-- ============================================================
local floatingButton = Instance.new("ImageButton")
floatingButton.Size = UDim2.new(0, 55, 0, 55)
floatingButton.Position = UDim2.new(0.85, 0, 0.85, 0)
floatingButton.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
floatingButton.BackgroundTransparency = 0.15
floatingButton.Image = "rbxassetid://7641916668"
floatingButton.ScaleType = Enum.ScaleType.Fit
floatingButton.Parent = game:GetService("CoreGui")
floatingButton.ZIndex = 1000

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(1, 0)
buttonCorner.Parent = floatingButton

-- ПЕРЕТАСКИВАНИЕ КНОПКИ
local buttonDragActive = false
local buttonDragStartPos = Vector2.new()
local buttonStartPosition = UDim2.new()

floatingButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        buttonDragActive = true
        buttonDragStartPos = input.Position
        buttonStartPosition = floatingButton.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if buttonDragActive then
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - buttonDragStartPos
            local newXOffset = buttonStartPosition.X.Offset + delta.X
            local newYOffset = buttonStartPosition.Y.Offset + delta.Y
            local screenSize = workspace.CurrentCamera.ViewportSize
            local btnSize = floatingButton.AbsoluteSize
            floatingButton.Position = UDim2.new(0, math.clamp(newXOffset, 0, screenSize.X - btnSize.X), 0, math.clamp(newYOffset, 0, screenSize.Y - btnSize.Y))
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        buttonDragActive = false
    end
end)

-- ОТКРЫТИЕ/ЗАКРЫТИЕ ОКНА ЧЕРЕЗ КНОПКУ
local windowVisible = true
floatingButton.MouseButton1Click:Connect(function()
    windowVisible = not windowVisible
    if windowVisible then
        Window:SetVisible(true)
    else
        Window:SetVisible(false)
    end
end)

-- ============================================================
-- ОСНОВНАЯ ЛОГИКА АИМБОТА
-- ============================================================
function getClosestTarget()
    local closestTarget = nil
    local shortestDistance = settings.FOV
    local mousePos
    
    if settings.AimKeyMobile then
        mousePos = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    else
        mousePos = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    end

    for _, target in pairs(Players:GetPlayers()) do
        if target ~= LocalPlayer and target.Character and target.Character:FindFirstChild("Humanoid") and target.Character.Humanoid.Health > 0 then
            if settings.IgnoreFriends and target:IsFriendsWith(LocalPlayer.UserId) then
                continue
            end
            if settings.TeamCheck and target.Team == LocalPlayer.Team then
                continue
            end
            
            local targetPart
            if settings.TargetPart == "Random" then
                local parts = {"Head", "Torso", "HumanoidRootPart", "LeftArm", "RightArm"}
                targetPart = target.Character:FindFirstChild(parts[math.random(1, #parts)])
            else
                targetPart = target.Character:FindFirstChild(settings.TargetPart)
            end
            if not targetPart then
                targetPart = target.Character:FindFirstChild("Head")
            end
            
            if targetPart then
                local screenPos, onScreen = camera:WorldToScreenPoint(targetPart.Position)
                if onScreen then
                    local distance = (mousePos - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
                    if distance < shortestDistance then
                        if settings.VisibleCheck then
                            local ray = Ray.new(camera.CFrame.Position, (targetPart.Position - camera.CFrame.Position).Unit * 1000)
                            local hit, pos = workspace:FindPartOnRay(ray, LocalPlayer.Character)
                            if hit and hit:IsDescendantOf(target.Character) then
                                closestTarget = {Part = targetPart, Player = target, ScreenPos = screenPos}
                                shortestDistance = distance
                            end
                        else
                            closestTarget = {Part = targetPart, Player = target, ScreenPos = screenPos}
                            shortestDistance = distance
                        end
                    end
                end
            end
        end
    end
    return closestTarget
end

-- ============================================================
-- СОЗДАНИЕ ОКНА RAYFIELD
-- ============================================================
local Window = Rayfield:CreateWindow({
    Name = "🎯 MEGA AIMBOT v5 🎯",
    Icon = 0,
    LoadingTitle = "MEGA AIMBOT v5",
    LoadingSubtitle = "by ItzKonst | Xeno Port",
    Theme = "Default",
    DisableRayfieldPrompts = false,
    DisableBuildWarnings = false,
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "MegaAimbot",
        FileName = "MegaAimbotSettings"
    },
    Discord = {
        Enabled = false,
        Invite = "noinvitelink",
        RememberJoins = true
    },
    KeySystem = false
})

-- ============================================================
-- УВЕДОМЛЕНИЕ О ЗАГРУЗКЕ
-- ============================================================
Rayfield:Notify({
    Title = "MEGA AIMBOT v5",
    Content = "Загружено! Нажмите K или красную кнопку",
    Duration = 6.5,
    Image = nil
})

-- ============================================================
-- ВКЛАДКА "ОСНОВНОЕ"
-- ============================================================
local MainTab = Window:CreateTab("🎯 Основное", nil)

MainTab:CreateSection("Управление")

MainTab:CreateToggle({
    Name = "Включить аимбот",
    CurrentValue = settings.Enabled,
    Flag = "AimbotEnabled",
    Callback = function(Value)
        settings.Enabled = Value
    end
})

MainTab:CreateToggle({
    Name = "Мобильный режим (авто-цель по центру)",
    CurrentValue = settings.AimKeyMobile,
    Flag = "MobileMode",
    Callback = function(Value)
        settings.AimKeyMobile = Value
    end
})

MainTab:CreateSection("Проверки")

MainTab:CreateToggle({
    Name = "Не целиться в тиммейтов",
    CurrentValue = settings.TeamCheck,
    Flag = "TeamCheck",
    Callback = function(Value)
        settings.TeamCheck = Value
    end
})

MainTab:CreateToggle({
    Name = "Проверка стен (Raycast)",
    CurrentValue = settings.WallCheck,
    Flag = "WallCheck",
    Callback = function(Value)
        settings.WallCheck = Value
    end
})

MainTab:CreateToggle({
    Name = "Проверка видимости",
    CurrentValue = settings.VisibleCheck,
    Flag = "VisibleCheck",
    Callback = function(Value)
        settings.VisibleCheck = Value
    end
})

MainTab:CreateToggle({
    Name = "Игнорировать друзей",
    CurrentValue = settings.IgnoreFriends,
    Flag = "IgnoreFriends",
    Callback = function(Value)
        settings.IgnoreFriends = Value
    end
})

-- ============================================================
-- ВКЛАДКА "ПРИЦЕЛ"
-- ============================================================
local AimTab = Window:CreateTab("⚙️ Прицел", nil)

AimTab:CreateSection("Параметры прицеливания")

AimTab:CreateSlider({
    Name = "Плавность",
    Range = {1, 20},
    Increment = 1,
    Suffix = "x",
    CurrentValue = settings.Smoothness,
    Flag = "Smoothness",
    Callback = function(Value)
        settings.Smoothness = Value
    end
})

AimTab:CreateSlider({
    Name = "Предсказание движения",
    Range = {0, 1},
    Increment = 0.005,
    Suffix = "с",
    CurrentValue = settings.Prediction,
    Flag = "Prediction",
    Callback = function(Value)
        settings.Prediction = Value
    end
})

AimTab:CreateSlider({
    Name = "Радиус FOV",
    Range = {30, 360},
    Increment = 1,
    Suffix = "°",
    CurrentValue = settings.FOV,
    Flag = "FOV",
    Callback = function(Value)
        settings.FOV = Value
        fovCircle.Radius = Value
    end
})

AimTab:CreateSection("Часть тела")

AimTab:CreateDropdown({
    Name = "Цель",
    Options = {"Head", "Torso", "HumanoidRootPart", "Random"},
    CurrentOption = {settings.TargetPart},
    MultipleOptions = false,
    Flag = "TargetPart",
    Callback = function(Options)
        settings.TargetPart = Options[1]
    end
})

-- ============================================================
-- ВКЛАДКА "ВИЗУАЛ"
-- ============================================================
local VisualTab = Window:CreateTab("👁️ Визуал", nil)

VisualTab:CreateSection("Отображение")

VisualTab:CreateToggle({
    Name = "Показывать FOV круг",
    CurrentValue = settings.ShowFOV,
    Flag = "ShowFOV",
    Callback = function(Value)
        settings.ShowFOV = Value
    end
})

VisualTab:CreateToggle({
    Name = "Линия до цели",
    CurrentValue = settings.ShowTargetLine,
    Flag = "ShowTargetLine",
    Callback = function(Value)
        settings.ShowTargetLine = Value
    end
})

VisualTab:CreateToggle({
    Name = "Информация о цели",
    CurrentValue = settings.ShowTargetInfo,
    Flag = "ShowTargetInfo",
    Callback = function(Value)
        settings.ShowTargetInfo = Value
    end
})

VisualTab:CreateSection("Цвета")

VisualTab:CreateColorPicker({
    Name = "Цвет FOV",
    Color = settings.FOVColor,
    Flag = "FOVColor",
    Callback = function(Value)
        settings.FOVColor = Value
        fovCircle.Color = Value
    end
})

-- ============================================================
-- ВКЛАДКА "ЭКСТРА"
-- ============================================================
local ExtraTab = Window:CreateTab("💥 Экстра", nil)

ExtraTab:CreateSection("Дополнительные функции")

ExtraTab:CreateToggle({
    Name = "Авто-стрельба",
    CurrentValue = settings.AutoShoot,
    Flag = "AutoShoot",
    Callback = function(Value)
        settings.AutoShoot = Value
    end
})

ExtraTab:CreateToggle({
    Name = "Триггер бот (стреляет при прицеле)",
    CurrentValue = settings.TriggerBot,
    Flag = "TriggerBot",
    Callback = function(Value)
        settings.TriggerBot = Value
    end
})

ExtraTab:CreateToggle({
    Name = "Эйршот (усиление к воздушным)",
    CurrentValue = settings.Airshot,
    Flag = "Airshot",
    Callback = function(Value)
        settings.Airshot = Value
    end
})

ExtraTab:CreateToggle({
    Name = "Нокбек (отдача цели)",
    CurrentValue = settings.Knockback,
    Flag = "Knockback",
    Callback = function(Value)
        settings.Knockback = Value
    end
})

ExtraTab:CreateSection("Информация")

ExtraTab:CreateParagraph({
    Title = "MEGA AIMBOT v5",
    Content = "Разработано для Xeno Executor\n\nФункции:\n• Аимбот с выбором части тела\n• Предсказание движения\n• FOV круг\n• Авто-стрельба\n• Триггер бот\n• Эйршот\n• Нокбек\n\nУправление:\nПлавающая кнопка - открыть/закрыть GUI\nМобильный режим - авто-цель по центру\nНажми K для открытия/закрытия"
})

-- ============================================================
-- ОСНОВНОЙ ЦИКЛ АИМБОТА
-- ============================================================
RunService.RenderStepped:Connect(function()
    fovCircle.Radius = settings.FOV
    fovCircle.Visible = settings.ShowFOV
    fovCircle.Position = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    fovCircle.Color = settings.FOVColor

    if settings.Enabled then
        local targetData = getClosestTarget()
        
        if targetData then
            local target = targetData.Part
            local targetPos = target.Position
            
            if settings.Prediction > 0 and target.Parent and target.Parent:FindFirstChild("HumanoidRootPart") then
                local velocity = target.Parent.HumanoidRootPart.Velocity
                targetPos = targetPos + velocity * settings.Prediction
            end
            
            if settings.Airshot and target.Parent and target.Parent:FindFirstChild("Humanoid") then
                local humanoid = target.Parent.Humanoid
                if humanoid.FloorMaterial == Enum.Material.Air then
                    targetPos = targetPos + Vector3.new(0, 2, 0)
                end
            end
            
            local targetCFrame = CFrame.new(camera.CFrame.Position, targetPos)
            camera.CFrame = camera.CFrame:Lerp(targetCFrame, 1 / settings.Smoothness)
            
            if settings.ShowTargetLine then
                targetLine.Visible = true
                targetLine.From = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y)
                targetLine.To = Vector2.new(targetData.ScreenPos.X, targetData.ScreenPos.Y)
            else
                targetLine.Visible = false
            end
            
            if settings.ShowTargetInfo then
                targetInfo.Visible = true
                targetInfo.Position = Vector2.new(targetData.ScreenPos.X, targetData.ScreenPos.Y - 50)
                targetInfo.Text = targetData.Player.Name .. " [" .. math.floor(targetData.Player.Character.Humanoid.Health) .. "HP]"
            else
                targetInfo.Visible = false
            end
            
            if settings.AutoShoot then
                local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                if tool and tool:FindFirstChild("RemoteFunction") then
                    tool:Activate()
                end
            end
            
            if settings.TriggerBot then
                local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
                local distToCenter = (center - Vector2.new(targetData.ScreenPos.X, targetData.ScreenPos.Y)).Magnitude
                if distToCenter < 50 then
                    local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                    if tool and tool:FindFirstChild("RemoteFunction") then
                        tool:Activate()
                    end
                end
            end
            
            if settings.Knockback and target.Parent and target.Parent:FindFirstChild("HumanoidRootPart") then
                local root = target.Parent.HumanoidRootPart
                local direction = (root.Position - camera.CFrame.Position).Unit
                root.Velocity = root.Velocity + direction * 50
            end
        else
            targetLine.Visible = false
            targetInfo.Visible = false
        end
    else
        targetLine.Visible = false
        targetInfo.Visible = false
    end
end)

-- ============================================================
-- ПЕРЕЗАГРУЗКА ПРИ РЕСПАВНЕ
-- ============================================================
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    -- Ничего не делаем, аимбот работает через camera
end)

print("[MEGA AIMBOT v5] ЗАГРУЖЕН!")
print("[MEGA AIMBOT v5] 4 ВКЛАДКИ | ПЛАВАЮЩАЯ КНОПКА | КЛАВИША K")
