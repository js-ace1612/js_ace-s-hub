local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "js_ace's Hub",
   LoadingTitle = "js_ace's Hub",
   LoadingSubtitle = "by js_ace",
   Theme = _G.AcesHubTheme or "Amethyst",
   ConfigurationSaving = {
      Enabled = true,
      FolderName = "js_acesHub",
      FileName = "Config"
   },
   Discord = {
      Enabled = false,
   },
   KeySystem = false,
})

-- Tabs
local AimbotTab = Window:CreateTab("Aimbot", 4483362458)
local ESPTab = Window:CreateTab("ESP", 4483362458)
local TeleportTab = Window:CreateTab("Teleport", 4483362458)
local MiscTab = Window:CreateTab("Misc", 4483362458)
local TrollTab = Window:CreateTab("Troll", 4483362458)
local AvatarTab = Window:CreateTab("Avatar", 4483362458)
local SettingsTab = Window:CreateTab("Settings", 4483362458)
local ChangelogTab = Window:CreateTab("Changelog", 4483362458)

-- =====================
-- SERVICES
-- =====================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local InsertService = game:GetService("InsertService")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- =====================
-- ESP STORAGE
-- =====================
local ESPObjects = {}
local ESPEnabled = false
local TracerEnabled = false
local NameTagEnabled = false
local DistanceEnabled = false
local ESPColor = Color3.fromRGB(255, 0, 0)

local function removeESP(player)
   if ESPObjects[player] then
      for _, obj in pairs(ESPObjects[player]) do
         if obj and obj.Remove then obj:Remove()
         elseif obj and obj.Destroy then pcall(function() obj:Destroy() end) end
      end
      ESPObjects[player] = nil
   end
end

local function createESP(player)
   if player == LocalPlayer then return end
   removeESP(player)
   ESPObjects[player] = {}

   if player.Character then
      local highlight = Instance.new("Highlight")
      highlight.Parent = player.Character
      highlight.FillColor = ESPColor
      highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
      highlight.Name = "js_aceESP"
      table.insert(ESPObjects[player], highlight)
   end

   local tracer = Drawing.new("Line")
   tracer.Thickness = 1.5
   tracer.Color = ESPColor
   tracer.Transparency = 1
   tracer.Visible = false
   table.insert(ESPObjects[player], tracer)

   local nameTag = Drawing.new("Text")
   nameTag.Size = 14
   nameTag.Color = Color3.fromRGB(255, 255, 255)
   nameTag.Outline = true
   nameTag.Center = true
   nameTag.Visible = false
   nameTag.Text = player.Name
   table.insert(ESPObjects[player], nameTag)

   local distTag = Drawing.new("Text")
   distTag.Size = 13
   distTag.Color = ESPColor
   distTag.Outline = true
   distTag.Center = true
   distTag.Visible = false
   table.insert(ESPObjects[player], distTag)
end

RunService.RenderStepped:Connect(function()
   for _, player in pairs(Players:GetPlayers()) do
      if player == LocalPlayer then continue end
      local objs = ESPObjects[player]
      if not objs then continue end

      local char = player.Character
      local localChar = LocalPlayer.Character
      if not char or not localChar then continue end

      local hrp = char:FindFirstChild("HumanoidRootPart")
      local localHRP = localChar:FindFirstChild("HumanoidRootPart")
      if not hrp or not localHRP then continue end

      local screenPos, onScreen = Camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 2.5, 0))
      local screenPos2D = Vector2.new(screenPos.X, screenPos.Y)
      local localHRPScreen = Camera:WorldToViewportPoint(localHRP.Position)

      local distStuds = (hrp.Position - localHRP.Position).Magnitude
      local distKM = string.format("%.2f km", distStuds * 0.0003)

      local tracer = objs[2]
      if tracer then
         tracer.Visible = TracerEnabled and onScreen
         tracer.Color = ESPColor
         tracer.From = Vector2.new(localHRPScreen.X, localHRPScreen.Y)
         tracer.To = screenPos2D
      end

      local nameTag = objs[3]
      if nameTag then
         nameTag.Visible = NameTagEnabled and onScreen
         nameTag.Position = Vector2.new(screenPos2D.X, screenPos2D.Y - 20)
         nameTag.Text = player.Name
      end

      local distTag = objs[4]
      if distTag then
         distTag.Visible = DistanceEnabled and onScreen
         distTag.Color = ESPColor
         distTag.Position = Vector2.new(screenPos2D.X, screenPos2D.Y - 6)
         distTag.Text = distKM
      end
   end
end)

Players.PlayerRemoving:Connect(function(player)
   removeESP(player)
end)

-- =====================
-- AIMBOT LOGIC
-- =====================
local AimbotSettings = {
   Enabled = false,
   Smoothness = 0.2,
   FOV = 150,
   TargetPart = "Head",
   TeamCheck = false,
   VisibilityCheck = false,
   TriggerBot = false,
   ShowFOV = false,
}

local fovCircle = Drawing.new("Circle")
fovCircle.Visible = false
fovCircle.Thickness = 1.5
fovCircle.Color = Color3.fromRGB(255, 0, 0)
fovCircle.Filled = false
fovCircle.NumSides = 64
fovCircle.Radius = AimbotSettings.FOV
fovCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

local function isTeammate(player)
   if not AimbotSettings.TeamCheck then return false end
   return player.Team == LocalPlayer.Team
end

local function isVisible(part)
   if not AimbotSettings.VisibilityCheck then return true end
   local origin = Camera.CFrame.Position
   local ray = Ray.new(origin, (part.Position - origin).Unit * 1000)
   local hit = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character})
   return hit and hit:IsDescendantOf(part.Parent)
end

local function getClosestPlayer()
   local closest = nil
   local shortestDist = AimbotSettings.FOV
   local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

   for _, player in pairs(Players:GetPlayers()) do
      if player ~= LocalPlayer and player.Character and not isTeammate(player) then
         local char = player.Character
         local part = char:FindFirstChild(AimbotSettings.TargetPart) or char:FindFirstChild("HumanoidRootPart")
         local humanoid = char:FindFirstChild("Humanoid")
         if part and humanoid and humanoid.Health > 0 then
            local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
            if onScreen then
               local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
               if dist < shortestDist and isVisible(part) then
                  shortestDist = dist
                  closest = part
               end
            end
         end
      end
   end
   return closest
end

-- =====================
-- NOCLIP LOGIC
-- =====================
local noClipEnabled = false
RunService.Stepped:Connect(function()
   if noClipEnabled and LocalPlayer.Character then
      for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
         if part:IsA("BasePart") then
            part.CanCollide = false
         end
      end
   end
end)

-- =====================
-- ANTI FLING
-- =====================
local antiFlingEnabled = false
local antiFlingConnection = nil

local function startAntiFling()
   antiFlingConnection = RunService.Heartbeat:Connect(function()
      if not antiFlingEnabled then return end
      local char = LocalPlayer.Character
      if not char then return end
      local hrp = char:FindFirstChild("HumanoidRootPart")
      if not hrp then return end
      for _, obj in pairs(hrp:GetChildren()) do
         if obj:IsA("BodyVelocity") and obj.Name ~= "js_FlyVel" then
            if obj.Velocity.Magnitude > 100 then obj.Velocity = Vector3.new(0,0,0) end
         end
         if obj:IsA("BodyForce") and obj.Name ~= "js_FlyFloat" then obj:Destroy() end
         if obj:IsA("RocketPropulsion") then obj:Destroy() end
      end
      if hrp.AssemblyLinearVelocity.Magnitude > 200 then
         hrp.AssemblyLinearVelocity = Vector3.new(0,0,0)
      end
   end)
end

local function stopAntiFling()
   if antiFlingConnection then
      antiFlingConnection:Disconnect()
      antiFlingConnection = nil
   end
end

-- =====================
-- FLING LOGIC
-- =====================
local function flingPlayer(targetPlayer)
   local char = LocalPlayer.Character
   local targetChar = targetPlayer and targetPlayer.Character
   if not char or not targetChar then return end

   local hrp = char:FindFirstChild("HumanoidRootPart")
   local targetHRP = targetChar:FindFirstChild("HumanoidRootPart")
   local targetHum = targetChar:FindFirstChild("Humanoid")
   if not hrp or not targetHRP or not targetHum then return end
   if targetHum.Health <= 0 then return end

   local behindTarget = targetHRP.CFrame * CFrame.new(0, 0, 1.5)
   hrp.CFrame = behindTarget
   wait(0.05)

   local dir = (targetHRP.Position - hrp.Position).Unit
   local horizontalForce = dir * math.random(300, 500)
   local verticalForce = Vector3.new(0, math.random(250, 400), 0)
   local totalVelocity = horizontalForce + verticalForce

   local bv = Instance.new("BodyVelocity")
   bv.Velocity = totalVelocity
   bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
   bv.Parent = targetHRP

   local dominantAxis = math.random(1, 3)
   local ax = dominantAxis == 1 and math.random(80, 150) or math.random(-30, 30)
   local ay = dominantAxis == 2 and math.random(80, 150) or math.random(-30, 30)
   local az = dominantAxis == 3 and math.random(80, 150) or math.random(-30, 30)

   local ba = Instance.new("BodyAngularVelocity")
   ba.AngularVelocity = Vector3.new(ax, ay, az)
   ba.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
   ba.Parent = targetHRP

   game:GetService("Debris"):AddItem(bv, 0.3)
   game:GetService("Debris"):AddItem(ba, 0.3)

   local safePos = hrp.Position + Vector3.new(0, 5, 0)
   wait(0.1)
   hrp.CFrame = CFrame.new(safePos)
end

-- =====================
-- FLIGHT
-- =====================
local flyEnabled = false
local flySpeed = 50
local flyKeybind = Enum.KeyCode.F
local flyConnection = nil
local flyBodyVel = nil
local flyBodyGyro = nil

local function startFly()
   local char = LocalPlayer.Character
   if not char then return end
   local hrp = char:FindFirstChild("HumanoidRootPart")
   local hum = char:FindFirstChild("Humanoid")
   if not hrp or not hum then return end

   hum.PlatformStand = true

   flyBodyVel = Instance.new("BodyVelocity")
   flyBodyVel.Name = "js_FlyVel"
   flyBodyVel.Velocity = Vector3.new(0, 0, 0)
   flyBodyVel.MaxForce = Vector3.new(1e9, 1e9, 1e9)
   flyBodyVel.Parent = hrp

   flyBodyGyro = Instance.new("BodyGyro")
   flyBodyGyro.Name = "js_FlyGyro"
   flyBodyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
   flyBodyGyro.P = 1e4
   flyBodyGyro.CFrame = hrp.CFrame
   flyBodyGyro.Parent = hrp

   flyConnection = RunService.Heartbeat:Connect(function()
      if not flyEnabled then return end
      local c = LocalPlayer.Character
      if not c then return end
      local h = c:FindFirstChild("HumanoidRootPart")
      if not h then return end

      local vel = Vector3.new(0, 0, 0)
      local camCF = Camera.CFrame

      if UserInputService:IsKeyDown(Enum.KeyCode.W) then vel = vel + camCF.LookVector * flySpeed end
      if UserInputService:IsKeyDown(Enum.KeyCode.S) then vel = vel - camCF.LookVector * flySpeed end
      if UserInputService:IsKeyDown(Enum.KeyCode.A) then vel = vel - camCF.RightVector * flySpeed end
      if UserInputService:IsKeyDown(Enum.KeyCode.D) then vel = vel + camCF.RightVector * flySpeed end
      if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0, flySpeed, 0) end
      if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then vel = vel - Vector3.new(0, flySpeed, 0) end

      flyBodyVel.Velocity = vel
      flyBodyGyro.CFrame = camCF
   end)
end

local function stopFly()
   flyEnabled = false
   if flyConnection then flyConnection:Disconnect() flyConnection = nil end
   if flyBodyVel then flyBodyVel:Destroy() flyBodyVel = nil end
   if flyBodyGyro then flyBodyGyro:Destroy() flyBodyGyro = nil end
   local char = LocalPlayer.Character
   if not char then return end
   local hum = char:FindFirstChild("Humanoid")
   if hum then hum.PlatformStand = false end
end

UserInputService.InputBegan:Connect(function(input, gpe)
   if gpe then return end
   if input.KeyCode == flyKeybind then
      flyEnabled = not flyEnabled
      if flyEnabled then
         startFly()
         Rayfield:Notify({ Title = "Flight", Content = "Flying! WASD to move, Space/Shift up/down.", Duration = 3 })
      else
         stopFly()
         Rayfield:Notify({ Title = "Flight", Content = "Flight disabled.", Duration = 3 })
      end
   end
end)

-- =====================
-- SPIN FLING
-- =====================
local spinEnabled = false
local spinSpeed = 50
local spinConnection = nil
local spinFloatPos = nil

local function startSpin()
   local char = LocalPlayer.Character
   if not char then return end
   local hrp = char:FindFirstChild("HumanoidRootPart")
   if not hrp then return end

   spinFloatPos = hrp.Position.Y + 3

   if hrp:FindFirstChild("js_SpinVel") then hrp:FindFirstChild("js_SpinVel"):Destroy() end
   if hrp:FindFirstChild("js_SpinPos") then hrp:FindFirstChild("js_SpinPos"):Destroy() end

   local bav = Instance.new("BodyAngularVelocity")
   bav.Name = "js_SpinVel"
   bav.AngularVelocity = Vector3.new(spinSpeed, spinSpeed, spinSpeed)
   bav.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
   bav.Parent = hrp

   local bp = Instance.new("BodyPosition")
   bp.Name = "js_SpinPos"
   bp.MaxForce = Vector3.new(0, math.huge, 0)
   bp.P = 1e5
   bp.D = 1e3
   bp.Position = Vector3.new(hrp.Position.X, spinFloatPos, hrp.Position.Z)
   bp.Parent = hrp

   spinConnection = RunService.Heartbeat:Connect(function()
      if not spinEnabled then return end
      local c = LocalPlayer.Character
      if not c then return end
      local h = c:FindFirstChild("HumanoidRootPart")
      if not h then return end

      local bp2 = h:FindFirstChild("js_SpinPos")
      if bp2 then
         bp2.Position = Vector3.new(h.Position.X, spinFloatPos, h.Position.Z)
      end

      for _, player in pairs(Players:GetPlayers()) do
         if player ~= LocalPlayer and player.Character then
            local targetHRP = player.Character:FindFirstChild("HumanoidRootPart")
            if targetHRP then
               local dist = (h.Position - targetHRP.Position).Magnitude
               if dist < 6 then
                  local bv = Instance.new("BodyVelocity")
                  bv.Velocity = (targetHRP.Position - h.Position).Unit * spinSpeed * 3 + Vector3.new(0, spinSpeed, 0)
                  bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                  bv.Parent = targetHRP

                  local ba = Instance.new("BodyAngularVelocity")
                  ba.AngularVelocity = Vector3.new(math.random(-50,50), math.random(-50,50), math.random(-50,50))
                  ba.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
                  ba.Parent = targetHRP

                  game:GetService("Debris"):AddItem(bv, 0.15)
                  game:GetService("Debris"):AddItem(ba, 0.15)
               end
            end
         end
      end
   end)
end

local function stopSpin()
   if spinConnection then spinConnection:Disconnect() spinConnection = nil end
   local char = LocalPlayer.Character
   if not char then return end
   local hrp = char:FindFirstChild("HumanoidRootPart")
   if not hrp then return end
   if hrp:FindFirstChild("js_SpinVel") then hrp:FindFirstChild("js_SpinVel"):Destroy() end
   if hrp:FindFirstChild("js_SpinPos") then hrp:FindFirstChild("js_SpinPos"):Destroy() end
end

-- =====================
-- TROLL LOGIC
-- =====================

-- follow player (shadow them constantly)
local followEnabled = false
local followTarget = nil
local followConnection = nil

local function startFollow(targetPlayer)
   followTarget = targetPlayer
   followConnection = RunService.Heartbeat:Connect(function()
      if not followEnabled then return end
      local char = LocalPlayer.Character
      local targetChar = followTarget and followTarget.Character
      if not char or not targetChar then return end
      local hrp = char:FindFirstChild("HumanoidRootPart")
      local targetHRP = targetChar:FindFirstChild("HumanoidRootPart")
      if not hrp or not targetHRP then return end
      local hum = char:FindFirstChild("Humanoid")
      if hum then
         hum:MoveTo(targetHRP.Position + targetHRP.CFrame.LookVector * -3)
      end
   end)
end

local function stopFollow()
   followEnabled = false
   if followConnection then followConnection:Disconnect() followConnection = nil end
   followTarget = nil
end

-- stare at player (force camera to look at them)
local stareEnabled = false
local stareTarget = nil
local stareConnection = nil

local function startStare(targetPlayer)
   stareTarget = targetPlayer
   stareConnection = RunService.RenderStepped:Connect(function()
      if not stareEnabled or not stareTarget then return end
      local targetChar = stareTarget.Character
      if not targetChar then return end
      local targetHRP = targetChar:FindFirstChild("HumanoidRootPart")
      if not targetHRP then return end
      local char = LocalPlayer.Character
      if not char then return end
      local hrp = char:FindFirstChild("HumanoidRootPart")
      if not hrp then return end
      -- rotate our HRP to face them (others see this)
      hrp.CFrame = CFrame.new(hrp.Position, Vector3.new(targetHRP.Position.X, hrp.Position.Y, targetHRP.Position.Z))
   end)
end

local function stopStare()
   stareEnabled = false
   if stareConnection then stareConnection:Disconnect() stareConnection = nil end
   stareTarget = nil
end

-- invisible (make char transparent locally + network ownership trick)
local invisEnabled = false
local originalTransparencies = {}

local function setInvis(enabled)
   local char = LocalPlayer.Character
   if not char then return end
   if enabled then
      for _, part in pairs(char:GetDescendants()) do
         if part:IsA("BasePart") or part:IsA("Decal") then
            originalTransparencies[part] = part.Transparency
            part.Transparency = 1
         end
      end
   else
      for part, trans in pairs(originalTransparencies) do
         if part and part.Parent then
            part.Transparency = trans
         end
      end
      originalTransparencies = {}
   end
end

-- chat spam (local chat bubbles via TextChatService or legacy chat)
local function spamChat(message, times)
   local textChat = game:GetService("TextChatService")
   local channel = nil
   pcall(function()
      channel = textChat.TextChannels:FindFirstChild("RBXGeneral")
   end)
   for i = 1, times do
      pcall(function()
         if channel then
            channel:SendAsync(message)
         else
            -- fallback legacy
            game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents") and
            game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(message, "All")
         end
      end)
      wait(0.5)
   end
end

-- tool spam (equip/unequip rapidly to make tool flicker for others)
local toolSpamEnabled = false
local toolSpamConnection = nil

local function startToolSpam()
   toolSpamConnection = RunService.Heartbeat:Connect(function()
      if not toolSpamEnabled then return end
      local char = LocalPlayer.Character
      if not char then return end
      local backpack = LocalPlayer:FindFirstChild("Backpack")
      if not backpack then return end
      local tool = backpack:FindFirstChildOfClass("Tool") or char:FindFirstChildOfClass("Tool")
      if not tool then return end
      if tool.Parent == char then
         tool.Parent = backpack
      else
         tool.Parent = char
      end
      wait(0.05)
   end)
end

local function stopToolSpam()
   toolSpamEnabled = false
   if toolSpamConnection then toolSpamConnection:Disconnect() toolSpamConnection = nil end
   -- make sure tool ends up in backpack
   local char = LocalPlayer.Character
   if not char then return end
   local tool = char:FindFirstChildOfClass("Tool")
   if tool then tool.Parent = LocalPlayer:FindFirstChild("Backpack") end
end

-- clicktp (teleport to wherever you click)
local clickTpEnabled = false
local clickTpConnection = nil

local function startClickTp()
   clickTpConnection = UserInputService.InputBegan:Connect(function(input, gpe)
      if gpe or not clickTpEnabled then return end
      if input.UserInputType == Enum.UserInputType.MouseButton1 then
         local mouse = LocalPlayer:GetMouse()
         local target = mouse.Hit
         if target then
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
               char.HumanoidRootPart.CFrame = target * CFrame.new(0, 3, 0)
            end
         end
      end
   end)
end

local function stopClickTp()
   clickTpEnabled = false
   if clickTpConnection then clickTpConnection:Disconnect() clickTpConnection = nil end
end

-- loop tp on target (keeps teleporting to them every second)
local loopTpEnabled = false
local loopTpTarget = nil
local loopTpConnection = nil

local function startLoopTp(targetPlayer)
   loopTpTarget = targetPlayer
   loopTpConnection = RunService.Heartbeat:Connect(function()
      if not loopTpEnabled then return end
      local char = LocalPlayer.Character
      local targetChar = loopTpTarget and loopTpTarget.Character
      if not char or not targetChar then return end
      local hrp = char:FindFirstChild("HumanoidRootPart")
      local targetHRP = targetChar:FindFirstChild("HumanoidRootPart")
      if not hrp or not targetHRP then return end
      hrp.CFrame = targetHRP.CFrame * CFrame.new(0, 0, -2)
   end)
end

local function stopLoopTp()
   loopTpEnabled = false
   if loopTpConnection then loopTpConnection:Disconnect() loopTpConnection = nil end
   loopTpTarget = nil
end

-- fake lag (rapidly set velocity to 0 making movement janky for others to see)
local fakeLagEnabled = false
local fakeLagConnection = nil

local function startFakeLag()
   fakeLagConnection = RunService.Heartbeat:Connect(function()
      if not fakeLagEnabled then return end
      local char = LocalPlayer.Character
      if not char then return end
      local hrp = char:FindFirstChild("HumanoidRootPart")
      if not hrp then return end
      -- alternate between zeroing velocity rapidly = makes your character stutter on others screens
      hrp.AssemblyLinearVelocity = Vector3.new(
         math.random(-5, 5),
         hrp.AssemblyLinearVelocity.Y,
         math.random(-5, 5)
      )
   end)
end

local function stopFakeLag()
   fakeLagEnabled = false
   if fakeLagConnection then fakeLagConnection:Disconnect() fakeLagConnection = nil end
end

-- =====================
-- RAINBOW + AIMBOT LOOP
-- =====================
local hue = 0
RunService.RenderStepped:Connect(function()
   hue = (hue + 0.002) % 1
   fovCircle.Color = Color3.fromHSV(hue, 1, 1)
   fovCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
   fovCircle.Radius = AimbotSettings.FOV
   fovCircle.Visible = AimbotSettings.ShowFOV

   if AimbotSettings.Enabled then
      local target = getClosestPlayer()
      if target then
         local _, onScreen = Camera:WorldToViewportPoint(target.Position)
         if onScreen then
            local currentCFrame = Camera.CFrame
            local targetCFrame = CFrame.new(currentCFrame.Position, target.Position)
            Camera.CFrame = currentCFrame:Lerp(targetCFrame, AimbotSettings.Smoothness)

            if AimbotSettings.TriggerBot then
               local mouse = LocalPlayer:GetMouse()
               local target2 = mouse.Target
               if target2 and target2.Parent then
                  local hitPlayer = Players:GetPlayerFromCharacter(target2.Parent)
                  if hitPlayer and hitPlayer ~= LocalPlayer then
                     local vui = game:GetService("VirtualInputManager")
                     vui:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                     wait(0.05)
                     vui:SendMouseButtonEvent(0, 0, 0, false, game, 0)
                  end
               end
            end
         end
      end
   end
end)

-- =====================
-- AIMBOT TAB
-- =====================
AimbotTab:CreateSection("Aimbot Settings")
AimbotTab:CreateToggle({ Name = "Enable Aimbot", CurrentValue = false, Flag = "AimbotEnabled", Callback = function(v) AimbotSettings.Enabled = v end })
AimbotTab:CreateToggle({ Name = "Show FOV Circle", CurrentValue = false, Flag = "ShowFOV", Callback = function(v) AimbotSettings.ShowFOV = v end })
AimbotTab:CreateToggle({ Name = "Team Check", CurrentValue = false, Flag = "TeamCheck", Callback = function(v) AimbotSettings.TeamCheck = v end })
AimbotTab:CreateToggle({ Name = "Visibility Check", CurrentValue = false, Flag = "VisCheck", Callback = function(v) AimbotSettings.VisibilityCheck = v end })
AimbotTab:CreateToggle({ Name = "Trigger Bot", CurrentValue = false, Flag = "TriggerBot", Callback = function(v) AimbotSettings.TriggerBot = v end })
AimbotTab:CreateSlider({ Name = "Smoothness", Range = {1,100}, Increment = 1, Suffix = "%", CurrentValue = 20, Flag = "AimbotSmooth", Callback = function(v) AimbotSettings.Smoothness = v/100 end })
AimbotTab:CreateSlider({ Name = "FOV Size", Range = {10,500}, Increment = 5, Suffix = "px", CurrentValue = 150, Flag = "AimbotFOV", Callback = function(v) AimbotSettings.FOV = v end })
AimbotTab:CreateDropdown({ Name = "Target Part", Options = {"Head","HumanoidRootPart","UpperTorso","Torso"}, CurrentOption = {"Head"}, Flag = "TargetPart", Callback = function(v) AimbotSettings.TargetPart = v[1] end })

-- =====================
-- ESP TAB
-- =====================
ESPTab:CreateSection("Visuals")
ESPTab:CreateToggle({ Name = "Player ESP", CurrentValue = false, Flag = "PlayerESP", Callback = function(v)
   ESPEnabled = v
   if v then for _, p in pairs(Players:GetPlayers()) do createESP(p) end
   else for _, p in pairs(Players:GetPlayers()) do removeESP(p) end end
end })
ESPTab:CreateToggle({ Name = "Tracers", CurrentValue = false, Flag = "Tracers", Callback = function(v) TracerEnabled = v end })
ESPTab:CreateToggle({ Name = "Name Tags", CurrentValue = false, Flag = "NameTags", Callback = function(v) NameTagEnabled = v end })
ESPTab:CreateToggle({ Name = "Show Distance", CurrentValue = false, Flag = "ShowDistance", Callback = function(v) DistanceEnabled = v end })
ESPTab:CreateColorPicker({ Name = "ESP Color", Color = Color3.fromRGB(255,0,0), Flag = "ESPColor", Callback = function(v) ESPColor = v end })

-- =====================
-- TELEPORT TAB
-- =====================
TeleportTab:CreateSection("Teleport")
TeleportTab:CreateButton({ Name = "Teleport to Spawn", Callback = function()
   local char = LocalPlayer.Character
   if char then char.HumanoidRootPart.CFrame = CFrame.new(0,5,0) end
   Rayfield:Notify({ Title = "Teleported", Content = "Teleported to Spawn!", Duration = 3 })
end })
TeleportTab:CreateButton({ Name = "Teleport to Nearest Player", Callback = function()
   for _, player in pairs(Players:GetPlayers()) do
      if player ~= LocalPlayer and player.Character then
         LocalPlayer.Character.HumanoidRootPart.CFrame = player.Character.HumanoidRootPart.CFrame
         break
      end
   end
end })
TeleportTab:CreateButton({ Name = "Teleport to Random Player", Callback = function()
   local plrs = {}
   for _, player in pairs(Players:GetPlayers()) do
      if player ~= LocalPlayer and player.Character then table.insert(plrs, player) end
   end
   if #plrs > 0 then
      local r = plrs[math.random(1,#plrs)]
      LocalPlayer.Character.HumanoidRootPart.CFrame = r.Character.HumanoidRootPart.CFrame
      Rayfield:Notify({ Title = "Teleported", Content = "Teleported to "..r.Name.."!", Duration = 3 })
   else
      Rayfield:Notify({ Title = "Error", Content = "No other players found!", Duration = 3 })
   end
end })
TeleportTab:CreateInput({ Name = "Teleport to Player", PlaceholderText = "Player Name", RemoveTextAfterFocusLost = false, Flag = "TeleportPlayer", Callback = function(Text)
   local target = Players:FindFirstChild(Text)
   if target and target.Character then
      LocalPlayer.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame
      Rayfield:Notify({ Title = "Teleported", Content = "Teleported to "..Text, Duration = 3 })
   else
      Rayfield:Notify({ Title = "Error", Content = "Player not found!", Duration = 3 })
   end
end })

-- =====================
-- MISC TAB
-- =====================
MiscTab:CreateSection("Misc Features")
MiscTab:CreateToggle({ Name = "No Clip", CurrentValue = false, Flag = "NoClip", Callback = function(v)
   noClipEnabled = v
   if not v and LocalPlayer.Character then
      for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
         if part:IsA("BasePart") then part.CanCollide = true end
      end
   end
end })
MiscTab:CreateToggle({ Name = "Infinite Jump", CurrentValue = false, Flag = "InfiniteJump", Callback = function(v)
   _G.InfiniteJump = v
   if v then
      UserInputService.JumpRequest:Connect(function()
         if _G.InfiniteJump then LocalPlayer.Character.Humanoid:ChangeState("Jumping") end
      end)
   end
end })
MiscTab:CreateToggle({ Name = "Anti AFK", CurrentValue = false, Flag = "AntiAFK", Callback = function(v)
   if v then
      local vu = game:GetService("VirtualUser")
      LocalPlayer.Idled:Connect(function()
         vu:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
         wait(1)
         vu:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
      end)
   end
end })
MiscTab:CreateToggle({ Name = "Anti Fling", CurrentValue = false, Flag = "AntiFling", Callback = function(v)
   antiFlingEnabled = v
   if v then startAntiFling() Rayfield:Notify({ Title = "Anti Fling", Content = "Protected from flings.", Duration = 3 })
   else stopAntiFling() end
end })

MiscTab:CreateSection("Fling")
MiscTab:CreateInput({ Name = "Fling Player", PlaceholderText = "Player Name", RemoveTextAfterFocusLost = false, Flag = "FlingTarget", Callback = function(Text)
   local target = Players:FindFirstChild(Text)
   if target then flingPlayer(target) Rayfield:Notify({ Title = "Flung!", Content = "Flung "..Text, Duration = 3 })
   else Rayfield:Notify({ Title = "Error", Content = "Player not found!", Duration = 3 }) end
end })
MiscTab:CreateButton({ Name = "Fling Nearest Player", Callback = function()
   local nearest, shortestDist = nil, math.huge
   local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
   if not hrp then return end
   for _, player in pairs(Players:GetPlayers()) do
      if player ~= LocalPlayer and player.Character then
         local targetHRP = player.Character:FindFirstChild("HumanoidRootPart")
         if targetHRP then
            local dist = (hrp.Position - targetHRP.Position).Magnitude
            if dist < shortestDist then shortestDist = dist nearest = player end
         end
      end
   end
   if nearest then flingPlayer(nearest) Rayfield:Notify({ Title = "Flung!", Content = "Flung "..nearest.Name, Duration = 3 })
   else Rayfield:Notify({ Title = "Error", Content = "No players found!", Duration = 3 }) end
end })

MiscTab:CreateSection("Flight")
MiscTab:CreateToggle({ Name = "Enable Flight", CurrentValue = false, Flag = "FlightEnabled", Callback = function(v)
   if v then flyEnabled = true startFly() Rayfield:Notify({ Title = "Flight", Content = "Press "..tostring(flyKeybind.Name).." to toggle.", Duration = 5 })
   else stopFly() end
end })
MiscTab:CreateSlider({ Name = "Flight Speed", Range = {10,300}, Increment = 5, Suffix = "spd", CurrentValue = 50, Flag = "FlySpeed", Callback = function(v) flySpeed = v end })
MiscTab:CreateDropdown({ Name = "Flight Keybind", Options = {"F","G","H","J","K","L","Z","X","C","V","B","N","M"}, CurrentOption = {"F"}, Flag = "FlyKeybind", Callback = function(v)
   flyKeybind = Enum.KeyCode[v[1]]
   Rayfield:Notify({ Title = "Keybind Set", Content = "Flight keybind set to "..v[1], Duration = 3 })
end })

MiscTab:CreateSection("Spin Fling")
MiscTab:CreateToggle({ Name = "Spin Fling", CurrentValue = false, Flag = "SpinFling", Callback = function(v)
   spinEnabled = v
   if v then startSpin() Rayfield:Notify({ Title = "Spin Fling", Content = "Walk into players to fling them.", Duration = 4 })
   else stopSpin() end
end })
MiscTab:CreateSlider({ Name = "Spin Speed", Range = {10,500}, Increment = 5, Suffix = "spd", CurrentValue = 50, Flag = "SpinSpeed", Callback = function(v)
   spinSpeed = v
   if spinEnabled then stopSpin() startSpin() end
end })

MiscTab:CreateSection("Movement")
MiscTab:CreateSlider({ Name = "Walk Speed", Range = {16,500}, Increment = 1, Suffix = "Speed", CurrentValue = 16, Flag = "WalkSpeed", Callback = function(v) LocalPlayer.Character.Humanoid.WalkSpeed = v end })
MiscTab:CreateSlider({ Name = "Jump Power", Range = {50,500}, Increment = 1, Suffix = "Power", CurrentValue = 50, Flag = "JumpPower", Callback = function(v) LocalPlayer.Character.Humanoid.JumpPower = v end })

MiscTab:CreateSection("Game")
MiscTab:CreateButton({ Name = "Rejoin Game", Callback = function()
   game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
end })
MiscTab:CreateButton({ Name = "Copy Game ID", Callback = function()
   setclipboard(tostring(game.PlaceId))
   Rayfield:Notify({ Title = "Copied!", Content = "Game ID: "..tostring(game.PlaceId), Duration = 3 })
end })

-- =====================
-- TROLL TAB
-- =====================
TrollTab:CreateSection("Follow")

TrollTab:CreateInput({
   Name = "Follow Player",
   PlaceholderText = "Player Name",
   RemoveTextAfterFocusLost = false,
   Flag = "FollowTarget",
   Callback = function(Text)
      local target = Players:FindFirstChild(Text)
      if target then
         followEnabled = true
         startFollow(target)
         Rayfield:Notify({ Title = "Following", Content = "Now following "..Text, Duration = 3 })
      else
         Rayfield:Notify({ Title = "Error", Content = "Player not found!", Duration = 3 })
      end
   end,
})

TrollTab:CreateButton({
   Name = "Stop Following",
   Callback = function()
      stopFollow()
      Rayfield:Notify({ Title = "Stopped", Content = "No longer following anyone.", Duration = 3 })
   end,
})

TrollTab:CreateSection("Stare")

TrollTab:CreateInput({
   Name = "Stare at Player",
   PlaceholderText = "Player Name",
   RemoveTextAfterFocusLost = false,
   Flag = "StareTarget",
   Callback = function(Text)
      local target = Players:FindFirstChild(Text)
      if target then
         stareEnabled = true
         startStare(target)
         Rayfield:Notify({ Title = "Staring", Content = "Staring at "..Text.." (others can see)", Duration = 3 })
      else
         Rayfield:Notify({ Title = "Error", Content = "Player not found!", Duration = 3 })
      end
   end,
})

TrollTab:CreateButton({
   Name = "Stop Staring",
   Callback = function()
      stopStare()
      Rayfield:Notify({ Title = "Stopped", Content = "Stopped staring.", Duration = 3 })
   end,
})

TrollTab:CreateSection("Visibility")

TrollTab:CreateToggle({
   Name = "Invisible (Local)",
   CurrentValue = false,
   Flag = "Invisible",
   Callback = function(Value)
      invisEnabled = Value
      setInvis(Value)
      Rayfield:Notify({ Title = "Invisible", Content = Value and "You are now invisible locally." or "Visibility restored.", Duration = 3 })
   end,
})

TrollTab:CreateSection("Loop TP")

TrollTab:CreateInput({
   Name = "Loop TP to Player",
   PlaceholderText = "Player Name",
   RemoveTextAfterFocusLost = false,
   Flag = "LoopTpTarget",
   Callback = function(Text)
      local target = Players:FindFirstChild(Text)
      if target then
         loopTpEnabled = true
         startLoopTp(target)
         Rayfield:Notify({ Title = "Loop TP", Content = "Constantly teleporting to "..Text, Duration = 3 })
      else
         Rayfield:Notify({ Title = "Error", Content = "Player not found!", Duration = 3 })
      end
   end,
})

TrollTab:CreateButton({
   Name = "Stop Loop TP",
   Callback = function()
      stopLoopTp()
      Rayfield:Notify({ Title = "Stopped", Content = "Loop TP disabled.", Duration = 3 })
   end,
})

TrollTab:CreateSection("Click TP")

TrollTab:CreateToggle({
   Name = "Click to Teleport",
   CurrentValue = false,
   Flag = "ClickTp",
   Callback = function(Value)
      clickTpEnabled = Value
      if Value then
         startClickTp()
         Rayfield:Notify({ Title = "Click TP", Content = "Click anywhere to teleport there.", Duration = 3 })
      else
         stopClickTp()
      end
   end,
})

TrollTab:CreateSection("Tool Spam")

TrollTab:CreateToggle({
   Name = "Tool Spam",
   CurrentValue = false,
   Flag = "ToolSpam",
   Callback = function(Value)
      toolSpamEnabled = Value
      if Value then
         startToolSpam()
         Rayfield:Notify({ Title = "Tool Spam", Content = "Rapidly equipping/unequipping tool.", Duration = 3 })
      else
         stopToolSpam()
      end
   end,
})

TrollTab:CreateSection("Fake Lag")

TrollTab:CreateToggle({
   Name = "Fake Lag",
   CurrentValue = false,
   Flag = "FakeLag",
   Callback = function(Value)
      fakeLagEnabled = Value
      if Value then
         startFakeLag()
         Rayfield:Notify({ Title = "Fake Lag", Content = "You now appear laggy to others.", Duration = 3 })
      else
         stopFakeLag()
         Rayfield:Notify({ Title = "Fake Lag", Content = "Fake lag disabled.", Duration = 3 })
      end
   end,
})

TrollTab:CreateSection("Chat")

TrollTab:CreateInput({
   Name = "Chat Spam",
   PlaceholderText = "Message to spam",
   RemoveTextAfterFocusLost = false,
   Flag = "ChatSpam",
   Callback = function(Text)
      if Text ~= "" then
         Rayfield:Notify({ Title = "Spamming", Content = "Sending 5x: "..Text, Duration = 3 })
         spamChat(Text, 5)
      end
   end,
})

TrollTab:CreateSection("Freeze")

TrollTab:CreateInput({
   Name = "Freeze Player",
   PlaceholderText = "Player Name",
   RemoveTextAfterFocusLost = false,
   Flag = "FreezeTarget",
   Callback = function(Text)
      local target = Players:FindFirstChild(Text)
      if not target or not target.Character then
         Rayfield:Notify({ Title = "Error", Content = "Player not found!", Duration = 3 })
         return
      end
      local targetHRP = target.Character:FindFirstChild("HumanoidRootPart")
      if not targetHRP then return end
      -- anchor them via BodyPosition locked to current spot
      local bp = Instance.new("BodyPosition")
      bp.Name = "js_Freeze"
      bp.MaxForce = Vector3.new(1e9, 1e9, 1e9)
      bp.P = 1e9
      bp.D = 1e4
      bp.Position = targetHRP.Position
      bp.Parent = targetHRP
      game:GetService("Debris"):AddItem(bp, 5)
      Rayfield:Notify({ Title = "Frozen", Content = Text.." frozen for 5 seconds.", Duration = 3 })
   end,
})

-- =====================
-- AVATAR TAB
-- =====================
local equippedAccessories = {}
local currentEmoteTrack = nil

local function searchCatalog(query, assetType)
   local url = "https://catalog.roblox.com/v1/search/items?category=Accessories&keyword=" .. game:GetService("HttpService"):UrlEncode(query) .. "&limit=10&salesTypeFilter=1"
   if assetType == "Emote" then
      url = "https://catalog.roblox.com/v1/search/items?category=Emotes&keyword=" .. game:GetService("HttpService"):UrlEncode(query) .. "&limit=10&salesTypeFilter=1"
   end
   local success, result = pcall(function() return game:HttpGet(url) end)
   if not success then return nil end
   local parsed = game:GetService("HttpService"):JSONDecode(result)
   return parsed and parsed.data or nil
end

local function equipAccessory(assetId)
   local char = LocalPlayer.Character
   if not char then return false end
   local success, model = pcall(function() return InsertService:LoadAsset(assetId) end)
   if not success or not model then return false end
   local accessory = model:FindFirstChildOfClass("Accessory")
   if not accessory then model:Destroy() return false end
   accessory.Parent = char
   table.insert(equippedAccessories, accessory)
   model:Destroy()
   return true
end

local function clearAccessories()
   for _, acc in pairs(equippedAccessories) do
      if acc and acc.Parent then acc:Destroy() end
   end
   equippedAccessories = {}
end

local function playEmote(animId)
   local char = LocalPlayer.Character
   if not char then return false end
   local hum = char:FindFirstChild("Humanoid")
   if not hum then return false end
   if currentEmoteTrack then pcall(function() currentEmoteTrack:Stop() end) currentEmoteTrack = nil end
   local animator = hum:FindFirstChild("Animator") or hum:FindFirstChildOfClass("Animator")
   if not animator then return false end
   local anim = Instance.new("Animation")
   anim.AnimationId = "rbxassetid://" .. tostring(animId)
   local success, track = pcall(function() return animator:LoadAnimation(anim) end)
   if not success or not track then return false end
   track:Play()
   currentEmoteTrack = track
   return true
end

AvatarTab:CreateSection("Accessory Search")
AvatarTab:CreateParagraph({ Title = "How to use", Content = "Search for accessories by name. Results pop up as notifications with their IDs. Paste the ID into the equip field below." })
AvatarTab:CreateInput({ Name = "Search Accessories", PlaceholderText = "e.g. Dominus, Korblox...", RemoveTextAfterFocusLost = false, Flag = "AccessorySearch", Callback = function(Text)
   Rayfield:Notify({ Title = "Searching...", Content = "Looking up: "..Text, Duration = 2 })
   local results = searchCatalog(Text, "Accessory")
   if not results or #results == 0 then
      Rayfield:Notify({ Title = "No Results", Content = "Nothing found for: "..Text, Duration = 3 })
      return
   end
   for i = 1, math.min(5, #results) do
      local item = results[i]
      Rayfield:Notify({ Title = item.name or "Unknown", Content = "Asset ID: "..tostring(item.id or "?").." — paste into Equip field", Duration = 6 })
      wait(0.3)
   end
end })
AvatarTab:CreateInput({ Name = "Equip Accessory by ID", PlaceholderText = "Paste Asset ID here", RemoveTextAfterFocusLost = false, Flag = "EquipAccessory", Callback = function(Text)
   local id = tonumber(Text)
   if not id then Rayfield:Notify({ Title = "Error", Content = "Invalid asset ID.", Duration = 3 }) return end
   local success = equipAccessory(id)
   if success then Rayfield:Notify({ Title = "Equipped!", Content = "Accessory loaded locally.", Duration = 3 })
   else Rayfield:Notify({ Title = "Failed", Content = "Could not equip. Check ID or game permissions.", Duration = 4 }) end
end })
AvatarTab:CreateButton({ Name = "Clear All Accessories", Callback = function()
   clearAccessories()
   Rayfield:Notify({ Title = "Cleared", Content = "All local accessories removed.", Duration = 3 })
end })

AvatarTab:CreateSection("Emotes")
AvatarTab:CreateParagraph({ Title = "Default Emote IDs", Content = "Dance: 507771019 | Wave: 507770239 | Point: 507770453 | Cheer: 507770677 | Laugh: 507770818 | Dance2: 507776043 | Dance3: 507776965 | Salute: 3360689775" })
AvatarTab:CreateDropdown({ Name = "Quick Emotes", Options = {"Dance","Wave","Point","Cheer","Laugh","Dance2","Dance3","Salute"}, CurrentOption = {"Wave"}, Flag = "QuickEmote", Callback = function(Option)
   local emoteIds = { Dance=507771019, Wave=507770239, Point=507770453, Cheer=507770677, Laugh=507770818, Dance2=507776043, Dance3=507776965, Salute=3360689775 }
   local id = emoteIds[Option[1]]
   if id then
      local success = playEmote(id)
      if success then Rayfield:Notify({ Title = "Emote", Content = "Playing "..Option[1], Duration = 3 })
      else Rayfield:Notify({ Title = "Failed", Content = "Could not play emote.", Duration = 3 }) end
   end
end })
AvatarTab:CreateInput({ Name = "Play Emote by Animation ID", PlaceholderText = "e.g. 507771019", RemoveTextAfterFocusLost = false, Flag = "EmoteID", Callback = function(Text)
   local id = tonumber(Text)
   if not id then Rayfield:Notify({ Title = "Error", Content = "Invalid animation ID.", Duration = 3 }) return end
   local success = playEmote(id)
   if success then Rayfield:Notify({ Title = "Playing Emote", Content = "Animation "..Text.." started.", Duration = 3 })
   else Rayfield:Notify({ Title = "Failed", Content = "Could not play animation.", Duration = 3 }) end
end })
AvatarTab:CreateButton({ Name = "Stop Current Emote", Callback = function()
   if currentEmoteTrack then
      pcall(function() currentEmoteTrack:Stop() end)
      currentEmoteTrack = nil
      Rayfield:Notify({ Title = "Stopped", Content = "Emote stopped.", Duration = 3 })
   else
      Rayfield:Notify({ Title = "Nothing Playing", Content = "No active emote to stop.", Duration = 3 })
   end
end })

AvatarTab:CreateSection("Emote Search")
AvatarTab:CreateInput({ Name = "Search Emotes", PlaceholderText = "e.g. Robot, Floss...", RemoveTextAfterFocusLost = false, Flag = "EmoteSearch", Callback = function(Text)
   local results = searchCatalog(Text, "Emote")
   if not results or #results == 0 then
      Rayfield:Notify({ Title = "No Results", Content = "Nothing found for: "..Text, Duration = 3 })
      return
   end
   for i = 1, math.min(5, #results) do
      local item = results[i]
      Rayfield:Notify({ Title = item.name or "Unknown", Content = "Asset ID: "..tostring(item.id or "?").." — paste into Play Emote field", Duration = 6 })
      wait(0.3)
   end
end })

-- =====================
-- SETTINGS TAB
-- =====================
SettingsTab:CreateSection("UI Settings")
SettingsTab:CreateDropdown({ Name = "UI Theme", Options = {"Default","Amethyst","Ocean","Fuchsia","Light","DarkBlue","Aqua","Green","Red","Pink"}, CurrentOption = {_G.AcesHubTheme or "Amethyst"}, Flag = "UITheme", Callback = function(Option)
   _G.AcesHubTheme = Option[1]
   Rayfield:Notify({ Title = "Theme Changed", Content = "Re-execute to apply "..Option[1].."!", Duration = 4 })
end })
SettingsTab:CreateButton({ Name = "Destroy GUI", Callback = function()
   fovCircle:Remove()
   stopSpin() stopFly() stopAntiFling() stopFollow() stopStare() stopLoopTp() stopClickTp() stopToolSpam() stopFakeLag()
   clearAccessories()
   if currentEmoteTrack then pcall(function() currentEmoteTrack:Stop() end) end
   for _, player in pairs(Players:GetPlayers()) do removeESP(player) end
   Rayfield:Destroy()
end })
SettingsTab:CreateButton({ Name = "Save Config", Callback = function()
   Rayfield:SaveConfiguration()
   Rayfield:Notify({ Title = "Saved", Content = "Config saved successfully!", Duration = 3 })
end })

-- =====================
-- CHANGELOG TAB
-- =====================
ChangelogTab:CreateSection("v1.9 — Troll Tab")
ChangelogTab:CreateParagraph({ Title = "What's New", Content = "Added full Troll tab with FE-compatible features: Follow Player (shadows target using MoveTo), Stare (rotates your HRP to face them, others see it), Invisible (local transparency), Loop TP (constantly teleports to target), Click TP (click anywhere to tp), Tool Spam (flickers tool on/off), Fake Lag (stutters your character on others screens), Chat Spam, Freeze Player (BodyPosition for 5s)." })

ChangelogTab:CreateSection("v1.8 — Avatar Tab")
ChangelogTab:CreateParagraph({ Title = "What's New", Content = "Added Avatar tab with Roblox catalog accessory search, equip by asset ID, clear accessories, quick emote dropdown, play emote by ID, stop emote, emote catalog search." })

ChangelogTab:CreateSection("v1.7 — Changelog Added")
ChangelogTab:CreateParagraph({ Title = "What's New", Content = "Added changelog tab so you can track every update. Each version gets its own section." })

ChangelogTab:CreateSection("v1.6 — Fling Overhaul")
ChangelogTab:CreateParagraph({ Title = "Changes", Content = "Teleports behind target before firing. 0.05s physics settle. Randomized horizontal (300-500) and vertical (250-400) force. Dominant axis spin. Health check. Debris timer 0.3s. Self reset uses current pos offset." })

ChangelogTab:CreateSection("v1.5 — Flight + Hover Fix")
ChangelogTab:CreateParagraph({ Title = "Changes", Content = "Full flight with WASD + Space/Shift, speed slider, keybind dropdown. Spin hover fixed with BodyPosition locked on Y only." })

ChangelogTab:CreateSection("v1.4 — Spin Fling + Anti Fling")
ChangelogTab:CreateParagraph({ Title = "Changes", Content = "Spin Fling on all 3 axes, walk into players to launch them. Anti Fling kills external BodyVelocity/BodyForce." })

ChangelogTab:CreateSection("v1.3 — ESP Overhaul")
ChangelogTab:CreateParagraph({ Title = "Changes", Content = "Drawing API ESP. Tracers from HRP. Name Tags. Distance in km. Color picker. Auto-removes on leave." })

ChangelogTab:CreateSection("v1.2 — Teleport + Misc")
ChangelogTab:CreateParagraph({ Title = "Changes", Content = "Teleport to Spawn/Nearest/Random/by name. No Clip fixed. Infinite Jump. Anti AFK. Walk Speed. Jump Power. Rejoin. Copy Game ID." })

ChangelogTab:CreateSection("v1.1 — Aimbot")
ChangelogTab:CreateParagraph({ Title = "Changes", Content = "Universal aimbot with rainbow FOV, smoothness, FOV size, target part, team check, visibility check, trigger bot." })

ChangelogTab:CreateSection("v1.0 — Initial Release")
ChangelogTab:CreateParagraph({ Title = "Changes", Content = "js_ace's Hub launched. 10 themes, persists between re-executes. Settings tab." })

Rayfield:LoadConfiguration()
