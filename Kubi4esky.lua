--[[\
 Kubi4esky Hub - MM2 Mobile Optimized Script for Delta Executor
 Author: Assistant
--]]

if not game:IsLoaded() then game.Loaded:Wait() end

-- Сервисы
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Переменные функций
_G.ESPEnabled = false
_G.KillAuraEnabled = false
_G.AimLockEnabled = false

-- Функция проверки на мобильное устройство
local isMobile = UserInputService.TouchEnabled

-------------------------------------------------------------------
-- GUI CREATION (Оптимизированный интерфейс)
-------------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Kubi4eskyHub_MM2"
ScreenGui.ResetOnSpawn = false
pcall(function()
 ScreenGui.Parent = CoreGui
end)
if ScreenGui.Parent ~= CoreGui then
 ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Главное окно
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, isMobile and 320 : 380, 0, isMobile and 240 : 280)
MainFrame.Position = UDim2.new(0.5, -160, 0.4, -120)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 12)
UICorner.Parent = MainFrame

-- Шапка
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopBarCorner = Instance.new("UICorner")
TopBarCorner.CornerRadius = UDim.new(0, 12)
TopBarCorner.Parent = TopBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -50, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "Kubi4esky Hub | MM2"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 16
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

-- Кнопка свертывания
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 30, 0, 30)
MinimizeBtn.Position = UDim2.new(1, -35, 0, 5)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
MinimizeBtn.Text = "-"
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.TextSize = 18
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.Parent = TopBar

local MinCorner = Instance.new("UICorner")
MinCorner.Parent = MinimizeBtn

-- Контейнер для кнопок
local Container = Instance.new("ScrollingFrame")
Container.Size = UDim2.new(1, -20, 1, -55)
Container.Position = UDim2.new(0, 10, 0, 48)
Container.BackgroundTransparency = 1
Container.BorderSizePixel = 0
Container.CanvasSize = UDim2.new(0, 0, 0, 160)
Container.ScrollBarThickness = 4
Container.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0, 10)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Parent = Container

-- Функция создания тумблеров (Toggle)
local function createToggle(name, callback)
 local ToggleBtn = Instance.new("TextButton")
 ToggleBtn.Size = UDim2.new(1, 0, 0, 42)
 ToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
 ToggleBtn.Text = "  " .. name .. ": [ OFF ]"
 ToggleBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
 ToggleBtn.TextSize = 14
 ToggleBtn.Font = Enum.Font.GothamMedium
 ToggleBtn.TextXAlignment = Enum.TextXAlignment.Left
 ToggleBtn.Parent = Container

 local Corner = Instance.new("UICorner")
 Corner.CornerRadius = UDim.new(0, 8)
 Corner.Parent = ToggleBtn

 local active = false
 ToggleBtn.MouseButton1Click:Connect(function()
  active = not active
  if active then
   ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 160, 90)
   ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
   ToggleBtn.Text = "  " .. name .. ": [ ON


]"
  else
   ToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
   ToggleBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
   ToggleBtn.Text = "  " .. name .. ": [ OFF ]"
  end
  callback(active)
 end)
end

-- Сворачивание GUI
local minimized = false
MinimizeBtn.MouseButton1Click:Connect(function()
 minimized = not minimized
 Container.Visible = not minimized
 MainFrame.Size = minimized and UDim2.new(0, isMobile and 320 : 380, 0, 40) : UDim2.new(0, isMobile and 320 : 380, 0, isMobile and 240 : 280)
 MinimizeBtn.Text = minimized and "+" : "-"
end)

-------------------------------------------------------------------
-- ФУНКЦИОНАЛ (ESP, KillAura, AimLock)
-------------------------------------------------------------------

-- Получение роли игрока
local function getRole(player)
 if not player.Character then return "Innocent" end
 local backpack = player:FindFirstChild("Backpack")
 local char = player.Character
 
 local function checkTool(t)
  if t:IsA("Tool") then
   if t.Name == "Knife" or t.Name == "MurdererKnife" then
    return "Murderer"
   elseif t.Name == "Gun" or t.Name == "SheriffGun" then
    return "Sheriff"
   end
  end
  return nil
 end

 for _, tool in ipairs(char:GetChildren()) do
  local role = checkTool(tool)
  if role then return role end
 end
 
 if backpack then
  for _, tool in ipairs(backpack:GetChildren()) do
   local role = checkTool(tool)
   if role then return role end
  end
 end
 
 return "Innocent"
end

-- 1. ESP Функция
local espHighlights = {}
local function updateESP()
 for _, player in ipairs(Players:GetPlayers()) do
  if player ~= LocalPlayer then
   local char = player.Character
   if char then
    local hl = espHighlights[player]
    if not hl and _G.ESPEnabled then
     hl = Instance.new("Highlight")
     hl.Adornee = char
     hl.Parent = char
     hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
     espHighlights[player] = hl
    end

    if hl then
     hl.Enabled = _G.ESPEnabled
     if _G.ESPEnabled then
      local role = getRole(player)
      if role == "Murderer" then
       hl.FillColor = Color3.fromRGB(255, 50, 50) -- Красный
       hl.OutlineColor = Color3.fromRGB(255, 255, 255)
      elseif role == "Sheriff" then
       hl.FillColor = Color3.fromRGB(50, 100, 255) -- Синий
       hl.OutlineColor = Color3.fromRGB(255, 255, 255)
      else
       local hasGunDrop = false
       for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name == "GunDrop" and player.Character and (obj.Position - player.Character.PrimaryPart.Position).Magnitude < 5 then
         hasGunDrop = true
        end
       end
       
       if hasGunDrop then
        hl.FillColor = Color3.fromRGB(255, 255, 0) -- Желтый (герой)
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
       else
        hl.Enabled = false
       end
      end
     end
    end
   end
  end
 end
end

createToggle("ESP Roles", function(state)
 _G.ESPEnabled = state
 if not state then
  for _, hl in pairs(espHighlights) do
   hl.Enabled = false
  end
 end
end)

-- 2. Kill Aura (Автоудар для убийцы)
local function runKillAura()
 if not _G.KillAuraEnabled then return end
 local char = LocalPlayer.Character
 if not char or not char:FindFirstChild("HumanoidRootPart") then return end
 
 local tool = char:FindFirstChildOfClass("Tool")
 if tool and (tool.Name == "Knife" or tool.Name == "MurdererKnife") then
  for _, player in ipairs(Players:GetPlayers()) do
   if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
    local targetRoot = player.Character.HumanoidRootPart
    local distance = (char.HumanoidRootPart.Position - targetRoot.Position).Magnitude
    if distance <= 18 then
     pcall(function()
      tool:Activate()
     end)
    end
   end
  end
 end
end

createToggle("Kill Aura (Murder)", function(state)
 _G.KillAuraEnabled = state
end)

-- 3. Aim-Lock (Автонаводка для пистолета)
local function runAimLock()
 if not _G.AimLockEnabled then return end
 local char = LocalPlayer.Character
 if not char then return end
 
 local tool =
Orville's Ideas and Interests
obj.Name


char:FindFirstChildOfClass("Tool")
 local hasGun = tool and (tool.Name == "Gun" or tool.Name == "SheriffGun")
 
 if hasGun then
  local closestTarget = nil
  local shortestDistance = math.huge
  
  for _, player in ipairs(Players:GetPlayers()) do
   if player ~= LocalPlayer and getRole(player) == "Murderer" then
    local targetChar = player.Character
    if targetChar and targetChar:FindFirstChild("HumanoidRootPart") then
     local dist = (char.HumanoidRootPart.Position - targetChar.HumanoidRootPart.Position).Magnitude
     if dist < shortestDistance then
      shortestDistance = dist
      closestTarget = targetChar.HumanoidRootPart
     end
    end
   end
  end
  
  if closestTarget then
   Camera.CFrame = CFrame.new(Camera.CFrame.Position, closestTarget.Position)
  end
 end
end

createToggle("Aim-Lock (Gun)", function(state)
 _G.AimLockEnabled = state
end)

-------------------------------------------------------------------
-- ОБЩИЙ ЦИКЛ ОБРАБОТКИ
-------------------------------------------------------------------
RunService.Heartbeat:Connect(function()
 if _G.ESPEnabled then
  updateESP()
 end
 if _G.KillAuraEnabled then
  runKillAura()
 end
 if _G.AimLockEnabled then
  runAimLock()
 end
end)

print("Kubi4esky Hub Loaded Successfully via Delta!")
