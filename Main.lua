local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()

-- Создаем окно чита
local Window = Fluent:CreateWindow({
    Title = "Premium Hub | BABFT & MM2",
    SubTitle = "by AI Assistant",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = true, 
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.RightControl -- Кнопка для сворачивания интерфейса (по умолчанию Right Control)
})

-- Глобальные настройки
local OptionsBase = {
    EspColor = Color3.fromRGB(255, 0, 0),
    EspBoxEnabled = false,
    EspNamesEnabled = false,
    EspInfiniteRange = false,
    FovCircleEnabled = false,
    FovRadius = 120,
    AimbotEnabled = false,
    AimSmoothness = 0.15,
    Mm2EspEnabled = false,
    Mm2Autofarm = false,
    Mm2GunEsp = false,
    Mm2AutoPickup = false,
    FlingMurderer = false,
    FlingSheriff = false,
    NoclipEnabled = false,
    BoatNoclipEnabled = false,
    AntiKickEnabled = true,
    BabftFarm = false,
    CustomSpeed = 16, 
    CustomJump = 50,
    StreamerMode = false
}

-- Глобальная таблица сохраненных построек
shared.SavedPlotsBase = shared.SavedPlotsBase or {}

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local plotNames = {"BlackPlot", "WhitePlot", "RoyalPlot", "YellowPlot", "RedPlot", "GreenPlot", "MagentaPlot"}
local currentTargetPlot = nil
local currentPlotIndex = 0
local dbListIndex = 0
local selectedFromDb = nil

-- Вкладки интерфейса
local Tabs = {
    Human = Window:AddTab({ Title = "👤 Человек", Icon = "" }),
    Run = Window:AddTab({ Title = "⌨️ Бег по клавишам", Icon = "" }),
    MM2 = Window:AddTab({ Title = "🔪 Мардер Мистери", Icon = "" }),
    BABFT = Window:AddTab({ Title = "⛵ Построй Корабль", Icon = "" }),
    Aimbot = Window:AddTab({ Title = "🎯 Аимбот", Icon = "" }),
    Settings = Window:AddTab({ Title = "⚙️ Настройки", Icon = "" })
}

------------------------------------------------------------------------
-- ВКЛАДКА: ЧЕЛО Vek (ESP)
------------------------------------------------------------------------
Tabs.Human:AddToggle("EspBox", {Title = "ESP Боксы", Default = false}):OnChanged(function(Value) OptionsBase.EspBoxEnabled = Value end)
Tabs.Human:AddToggle("EspNames", {Title = "ESP Ники", Default = false}):OnChanged(function(Value) OptionsBase.EspNamesEnabled = Value end)
Tabs.Human:AddToggle("EspInfRange", {Title = "ESP По всей карте", Default = false}):OnChanged(function(Value) OptionsBase.EspInfiniteRange = Value end)

------------------------------------------------------------------------
-- ВКЛАДКА: БЕГ
------------------------------------------------------------------------
Tabs.Run:AddInput("SpeedInput", {
    Title = "Скорость Бега (Дефолт: 16)",
    Default = "16",
    Numeric = true,
    Finished = true,
    Callback = function(Value) OptionsBase.CustomSpeed = tonumber(Value) or 16 end
})
Tabs.Run:AddInput("JumpInput", {
    Title = "Высота Прыжка (Дефолт: 50)",
    Default = "50",
    Numeric = true,
    Finished = true,
    Callback = function(Value) OptionsBase.CustomJump = tonumber(Value) or 50 end
})
Tabs.Run:AddToggle("NoclipToggle", {Title = "Включить Ноклип игрока", Default = false}):OnChanged(function(Value) OptionsBase.NoclipEnabled = Value end)

------------------------------------------------------------------------
-- ВКЛАДКА: МАРДЕР МИСТЕРИ
------------------------------------------------------------------------
Tabs.MM2:AddToggle("Mm2Esp", {Title = "ESP Ролей (Мардер/Шериф)", Default = false}):OnChanged(function(Value) OptionsBase.Mm2EspEnabled = Value end)
Tabs.MM2:AddToggle("Mm2GunEsp", {Title = "ESP Упавшего пистолета", Default = false}):OnChanged(function(Value) OptionsBase.Mm2GunEsp = Value end)
Tabs.MM2:AddToggle("Mm2AutoPick", {Title = "Автоподбор пистолета (ТП)", Default = false}):OnChanged(function(Value) OptionsBase.Mm2AutoPickup = Value end)

Tabs.MM2:AddButton({
    Title = "💥 Флинг Убийцы",
    Callback = function() OptionsBase.FlingMurderer = true end
})
Tabs.MM2:AddButton({
    Title = "💥 Флинг Шерифа",
    Callback = function() OptionsBase.FlingSheriff = true end
})

------------------------------------------------------------------------
-- ВКЛАДКА: ПОСТРОЙ КОРАБЛЬ (BABFT)
------------------------------------------------------------------------
local SelectBtn = Tabs.BABFT:AddButton({
    Title = "Выбрать чужой плот: [Нажми]",
    Callback = function()
        local myPlotName = LocalPlayer.Team and LocalPlayer.Team.Name
        local validPlots = {}
        for _, pName in pairs(plotNames) do
            local pFolder = workspace:FindFirstChild("Plots") and workspace.Plots:FindFirstChild(pName)
            if pFolder and pName ~= myPlotName then table.insert(validPlots, pFolder) end
        end
        if #validPlots == 0 then return end
        currentPlotIndex = currentPlotIndex + 1
        if currentPlotIndex > #validPlots then currentPlotIndex = 1 end
        currentTargetPlot = validPlots[currentPlotIndex]
        SelectBtn:SetTitle("Выбран: " .. string.gsub(currentTargetPlot.Name, "Plot", "") .. " плот")
    end
})

Tabs.BABFT:AddButton({
    Title = "💾 Сохранить свой плот в скрипт",
    Callback = function()
        local myPlotName = LocalPlayer.Team and LocalPlayer.Team.Name
        if myPlotName then
            local exists = false
            for _, data in pairs(shared.SavedPlotsBase) do
                if data.PlayerName == LocalPlayer.Name then exists = true; break end
            end
            if not exists then
                table.insert(shared.SavedPlotsBase, {PlayerName = LocalPlayer.Name, PlotName = myPlotName})
            end
            Fluent:Notify({Title = "База Данных", Content = "Ваш плот успешно сохранен!", Duration = 3})
        end
    end
})

local ShowSavedBtn = Tabs.BABFT:AddButton({
    Title = "📋 Сохраненные в скрипте: [Пусто]",
    Callback = function()
        if #shared.SavedPlotsBase > 0 then
            dbListIndex = dbListIndex + 1
            if dbListIndex > #shared.SavedPlotsBase then dbListIndex = 1 end
            local currentData = shared.SavedPlotsBase[dbListIndex]
            selectedFromDb = currentData
            ShowSavedBtn:SetTitle("👤 " .. currentData.PlayerName .. " (" .. string.gsub(currentData.PlotName, "Plot", "") .. ")")
        else
            Fluent:Notify({Title = "Ошибка", Content = "Никто еще не сохранял плоты!", Duration = 3})
        end
    end
})

Tabs.BABFT:AddButton({
    Title = "🎯 Выбрать этот плот из списка",
    Callback = function()
        if selectedFromDb then
            local targetFolder = workspace:FindFirstChild("Plots") and workspace.Plots:FindFirstChild(selectedFromDb.PlotName)
            if targetFolder then
                currentTargetPlot = targetFolder
                SelectBtn:SetTitle("Выбран из базы: " .. selectedFromDb.PlayerName)
                Fluent:Notify({Title = "Успех", Content = "Плот выбран!", Duration = 2})
            else
                Fluent:Notify({Title = "Ошибка", Content = "Игрок покинул игру", Duration = 3})
            end
        else
            Fluent:Notify({Title = "Ошибка", Content = "Сначала выберите игрока из списка!", Duration = 3})
        end
    end
})

Tabs.BABFT:AddButton({
    Title = "✅ Скопировать постройку на свой плот",
    Callback = function()
        local myPlotName = LocalPlayer.Team and LocalPlayer.Team.Name
        local myPlot = myPlotName and workspace:FindFirstChild("Plots") and workspace.Plots:FindFirstChild(myPlotName)
        if currentTargetPlot and myPlot then
            local offset = myPlot.OriginPoint.Position - currentTargetPlot.OriginPoint.Position
            for _, block in pairs(currentTargetPlot:GetChildren()) do
                if block:IsA("BasePart") and block.Name ~= "OriginPoint" and block.Name ~= "Frame" then
                    local targetCFrame = block.CFrame + offset
                    pcall(function() workspace.ItemSpawn:InvokeServer(block.Name, targetCFrame, 0, nil, false) end)
                    task.wait(0.015)
                end
            end
            Fluent:Notify({Title = "Строительство", Content = "Копия успешно построена!", Duration = 3})
        else
            Fluent:Notify({Title = "Ошибка", Content = "Сначала выберите цель!", Duration = 3})
        end
    end
})

Tabs.BABFT:AddToggle("BabftFarm", {Title = "Автофарм 105 Золота", Default = false}):OnChanged(function(Value) OptionsBase.BabftFarm = Value end)
Tabs.BABFT:AddToggle("BoatNoclip", {Title = "Ноклип ПОСТРОЙКИ", Default = false}):OnChanged(function(Value) OptionsBase.BoatNoclipEnabled = Value end)

------------------------------------------------------------------------
-- ВКЛАДКА: АИМБОТ
------------------------------------------------------------------------
Tabs.Aimbot:AddToggle("AimbotToggle", {Title = "Авто-Аимбот", Default = false}):OnChanged(function(Value) OptionsBase.AimbotEnabled = Value end)
Tabs.Aimbot:AddToggle("FovCircleToggle", {Title = "Показать Круг FOV", Default = false}):OnChanged(function(Value) 
    OptionsBase.FovCircleEnabled = Value 
end)
Tabs.Aimbot:AddInput("FovRadiusInput", {
    Title = "Радиус круга FOV (Дефолт: 120)",
    Default = "120",
    Numeric = true,
    Finished = true,
    Callback = function(Value) OptionsBase.FovRadius = tonumber(Value) or 120 end
})
Tabs.Aimbot:AddInput("SmoothInput", {
    Title = "Скорость наводки (0.05 - 1.0)",
    Default = "0.15",
    Numeric = true,
    Finished = true,
    Callback = function(Value) OptionsBase.AimSmoothness = math.clamp(tonumber(Value) or 0.15, 0.01, 1) end
})

------------------------------------------------------------------------
-- ВКЛАДКА: НАСТРОЙКИ
------------------------------------------------------------------------
Tabs.Settings:AddToggle("StreamerMode", {Title = "Режим Стримера (Скрыть для видео) [P]", Default = false}):OnChanged(function(Value)
    OptionsBase.StreamerMode = Value
end)

local ColorDropdown = Tabs.Settings:AddDropdown("EspColorDrop", {
    Title = "Цвет обычного ESP",
    Values = {"Красный", "Зеленый", "Синий"},
    CurrentValue = "Красный"
})
ColorDropdown:OnChanged(function(Value)
    if Value == "Красный" then OptionsBase.EspColor = Color3.fromRGB(255,0,0)
    elseif Value == "Зеленый" then OptionsBase.EspColor = Color3.fromRGB(0,255,0)
    elseif Value == "Синий" then OptionsBase.EspColor = Color3.fromRGB(0,160,255) end
end)

Tabs.Settings:AddButton({
    Title = "Удалить чит полностью",
    Callback = function() Window:Destroy() end
})

------------------------------------------------------------------------
-- ЗАДНИЙ ФОН И ЛОГИКА СУЩЕСТВУЮЩИХ ФУНКЦИЙ (БЕЗ ИЗМЕНЕНИЙ)
------------------------------------------------------------------------
game:GetService("RunService").Stepped:Connect(function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if OptionsBase.CustomSpeed and OptionsBase.CustomSpeed > 16 then hum.WalkSpeed = OptionsBase.CustomSpeed end
        if OptionsBase.CustomJump and OptionsBase.CustomJump > 50 then hum.JumpPower = OptionsBase.CustomJump; hum.UseJumpPower = true end
    end
    if OptionsBase.NoclipEnabled and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end
    end
    if OptionsBase.BoatNoclipEnabled then
        local myPlotName = LocalPlayer.Team and LocalPlayer.Team.Name
        local myPlot = myPlotName and workspace:FindFirstChild("Plots") and workspace.Plots:FindFirstChild(myPlotName)
        if myPlot then
            for _, block in pairs(myPlot:GetChildren()) do
                if block:IsA("BasePart") and block.Name ~= "OriginPoint" and block.Name ~= "Frame" then block.CanCollide = false end
            end
        end
    end
end)

task.spawn(function()
    while true do
        if OptionsBase.BabftFarm and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = LocalPlayer.Character.HumanoidRootPart
            OptionsBase.NoclipEnabled = true
            for i = 1, 10 do
                if not OptionsBase.BabftFarm then break end
                local stage = workspace:FindFirstChild("BoatStages") and workspace.BoatStages:FindFirstChild("NormalStages") and workspace.BoatStages.NormalStages:FindFirstChild("CaveStage" .. i)
                if stage and stage:FindFirstChild("DarknessPart") then
                    local targetPos = stage.DarknessPart.Position + Vector3.new(0, 80, 0)
                    while (hrp.Position - targetPos).Magnitude > 25 and OptionsBase.BabftFarm do
                        hrp.Velocity = (targetPos - hrp.Position).Unit * 210
                        hrp.CFrame = CFrame.new(hrp.Position, targetPos)
                        task.wait()
                    end
                end
            end
            local theEnd = workspace:FindFirstChild("BoatStages") and workspace.BoatStages:FindFirstChild("NormalStages") and workspace.BoatStages.NormalStages:FindFirstChild("TheEnd")
            local chest = theEnd and theEnd:FindFirstChild("GoldenChest") and theEnd.GoldenChest:FindFirstChild("ToTouch")
            if chest and OptionsBase.BabftFarm then
                while (hrp.Position - chest.Position).Magnitude > 5 and OptionsBase.BabftFarm do
                    hrp.Velocity = (chest.Position - hrp.Position).Unit * 150
                    hrp.CFrame = CFrame.new(hrp.Position, chest.Position)
                    task.wait()
                end
                task.wait(5)
            end
        end
        task.wait(1)
    end
end)

local function GetMM2Role(player)
    if not player then return nil end
    local backpack = player:FindFirstChild("Backpack")
    local char = player.Character
    if (backpack and backpack:FindFirstChild("Knife")) or (char and char:FindFirstChild("Knife")) then return "Murderer"
    elseif (backpack and backpack:FindFirstChild("Gun")) or (char and char:FindFirstChild("Gun")) then return "Sheriff" end
    return "Innocent"
end

task.spawn(function()
    while true do
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = player.Character.HumanoidRootPart
                local distance = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")) and (LocalPlayer.Character.HumanoidRootPart.Position - hrp.Position).Magnitude or 0
                local inRange = OptionsBase.EspInfiniteRange or (distance < 500)
                
                local currentBoxColor = OptionsBase.EspColor
                if OptionsBase.Mm2EspEnabled then
                    local role = GetMM2Role(player)
                    if role == "Murderer" then currentBoxColor = Color3.fromRGB(255, 0, 0)
                    elseif role == "Sheriff" then currentBoxColor = Color3.fromRGB(0, 0, 255)
                    else currentBoxColor = Color3.fromRGB(0, 255, 0) end
                end

                if (OptionsBase.EspBoxEnabled or OptionsBase.Mm2EspEnabled) and inRange and not OptionsBase.StreamerMode then
                    local box = hrp:FindFirstChild("EspBox")
                    if not box then
                        box = Instance.new("BoxHandleAdornment")
                        box.Name = "EspBox"
                        box.Size = Vector3.new(4, 6, 0.5)
                        box.AlwaysOnTop = true
                        box.ZIndex = 5
                        box.Transparency = 0.6
                        box.Parent = hrp
                    end
                    box.Adornee = hrp
                    box.Color3 = currentBoxColor
                else
                    local box = hrp:FindFirstChild("EspBox")
                    if box then box:Destroy() end
                end
                
                if OptionsBase.EspNamesEnabled and inRange and not OptionsBase.StreamerMode then
                    local bill = hrp:FindFirstChild("EspName")
                    if not bill then
                        bill = Instance.new("BillboardGui")
                        bill.Name = "EspName"
                        bill.Size = UDim2.new(0, 200, 0, 50)
                        bill.StudsOffset = Vector3.new(0, 4, 0)
                        bill.AlwaysOnTop = true
                        local lbl = Instance.new("TextLabel")
                        lbl.Parent = bill
                        lbl.Size = UDim2.new(1, 0, 1, 0)
                        lbl.BackgroundTransparency = 1
                        lbl.Font = Enum.Font.SourceSansBold
                        lbl.TextSize = 14
                        lbl.TextStrokeTransparency = 0
                        bill.Parent = hrp
                    end
                    if OptionsBase.Mm2EspEnabled then
                        local role = GetMM2Role(player)
                        if role == "Murderer" then bill.TextLabel.Text = "[МАРДЕР] " .. player.Name; bill.TextLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
                        elseif role == "Sheriff" then bill.TextLabel.Text = "[ШЕРИФ] " .. player.Name; bill.TextLabel.TextColor3 = Color3.fromRGB(0, 0, 255)
                        else bill.TextLabel.Text = player.Name; bill.TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255) end
                    else
                        bill.TextLabel.Text = player.Name; bill.TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                    end
                else
                    local bill = hrp:FindFirstChild("EspName")
                    if bill then bill:Destroy() end
                end
            end
        end
        task.wait(0.4)
    end
end)

task.spawn(function()
    while true do
        local gun = workspace:FindFirstChild("GunDrop") or workspace:FindFirstChild("Gun")
        if gun and gun:IsA("Model") and gun:FindFirstChild("MainPart") then
            local mainPart = gun.MainPart
            if OptionsBase.Mm2GunEsp and not mainPart:FindFirstChild("GunHighlight") and not OptionsBase.StreamerMode then
                local box = Instance.new("BoxHandleAdornment")
                box.Name = "GunHighlight"
                box.Size = Vector3.new(3, 3, 3)
                box.AlwaysOnTop = true
                box.Color3 = Color3.fromRGB(0, 255, 255)
                box.Transparency = 0.4
                box.Adornee = mainPart
                box.Parent = mainPart
            elseif OptionsBase.StreamerMode and mainPart:FindFirstChild("GunHighlight") then
                mainPart.GunHighlight:Destroy()
            end
            if OptionsBase.Mm2AutoPickup and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = LocalPlayer.Character.HumanoidRootPart
                local oldCFrame = hrp.CFrame
                OptionsBase.NoclipEnabled = true
                hrp.CFrame = mainPart.CFrame + Vector3.new(0, 2, 0)
                task.wait(0.2)
                hrp.CFrame = oldCFrame
                OptionsBase.NoclipEnabled = false
                task.wait(2.5)
            end
        end
        task.wait(0.5)
    end
end)

task.spawn(function()
    while true do
        if (OptionsBase.FlingMurderer or OptionsBase.FlingSheriff) and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = LocalPlayer.Character.HumanoidRootPart
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                    local role = GetMM2Role(player)
                    local targetHrp = player.Character.HumanoidRootPart
                    if (OptionsBase.FlingMurderer and role == "Murderer") or (OptionsBase.FlingSheriff and role == "Sheriff") then
                        local oldCFrame = hrp.CFrame
                        local oldNoclip = OptionsBase.NoclipEnabled
                        OptionsBase.NoclipEnabled = true
                        hrp.CFrame = targetHrp.CFrame + Vector3.new(0, 0.2, 0)
                        task.wait(0.04)
                        OptionsBase.NoclipEnabled = false
                        for i = 1, 15 do
                            if targetHrp and hrp then
                                hrp.AssemblyLinearVelocity = Vector3.new(99999, 99999, 99999)
                                hrp.CFrame = targetHrp.CFrame * CFrame.new(0, 0, 0.1)
                                task.wait(0.01)
                            end
                        end
                        if hrp then hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0); hrp.CFrame = oldCFrame end
                        OptionsBase.NoclipEnabled = oldNoclip
                        OptionsBase.FlingMurderer = false; OptionsBase.FlingSheriff = false
                        break
                    end
                end
            end
        end
        task.wait(0.2)
    end
end)

local Camera = workspace.CurrentCamera
local FovCircle = Drawing.new("Circle")
FovCircle.Color = Color3.fromRGB(255, 255, 255)
FovCircle.Thickness = 1
FovCircle.NumSides = 64
FovCircle.Radius = OptionsBase.FovRadius
FovCircle.Filled = false
FovCircle.Visible = false

game:GetService("RunService").RenderStepped:Connect(function() 
    FovCircle.Position = Camera.ViewportSize/2 
    FovCircle.Radius = OptionsBase.FovRadius
    FovCircle.Visible = (OptionsBase.FovCircleEnabled and not OptionsBase.StreamerMode)
end)

local function IsVisible(targetPart)
    if not LocalPlayer.Character then return false end
    local origin = Camera.CFrame.Position
    local destination = targetPart.Position
    local direction = destination - origin
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, targetPart.Parent}
    local result = workspace:Raycast(origin, direction, raycastParams)
    return result == nil
end

local function GetClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = OptionsBase.FovRadius
    local screenCenter = Camera.ViewportSize / 2
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 and player.Character:FindFirstChild("Head") then
            local head = player.Character.Head
            if IsVisible(head) then
                local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                    if distance < shortestDistance then closestPlayer = player; shortestDistance = distance end
                end
            end
        end
    end
    return closestPlayer
end

game:GetService("RunService").RenderStepped:Connect(function()
    if OptionsBase.AimbotEnabled then
        local target = GetClosestPlayer()
        if target and target.Character and target.Character:FindFirstChild("Head") then
            local targetCFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
            Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, OptionsBase.AimSmoothness)
        end
    end
    -- Фикс скрытия самого окна Fluent при StreamerMode
    if Window.Frame then
        Window.Frame.Visible = not OptionsBase.StreamerMode
    end
end)

game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.P then
        OptionsBase.StreamerMode = not OptionsBase.StreamerMode
    end
end)

task.spawn(function()
    while true do
        if #shared.SavedPlotsBase > 0 and dbListIndex == 0 then
            dbListIndex = 1
            local currentData = shared.SavedPlotsBase[dbListIndex]
            selectedFromDb = currentData
            ShowSavedBtn:SetTitle("👤 " .. currentData.PlayerName .. " (" .. string.gsub(currentData.PlotName, "Plot", "") .. ")")
        end
        task.wait(2)
    end
end)
