local R=loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local W=R:CreateWindow({Name="js_ace's Hub",LoadingTitle="js_ace's Hub",LoadingSubtitle="by js_ace",Theme=_G.AcesHubTheme or"Amethyst",ConfigurationSaving={Enabled=true,FolderName="js_acesHub",FileName="Config"},Discord={Enabled=false},KeySystem=false})
local P=game:GetService("Players")
local RS=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local IS=game:GetService("InsertService")
local HS=game:GetService("HttpService")
local Cam=workspace.CurrentCamera
local LP=P.LocalPlayer
local function T(n) return W:CreateTab(n,4483362458) end
local AT=T("Aimbot") local ET=T("ESP") local TT=T("Teleport") local MT=T("Misc") local TrT=T("Troll") local AvT=T("Avatar") local ST=T("Settings") local CLT=T("Changelog")
local EO,EE,TrE,NE,DE,EC={},false,false,false,false,Color3.fromRGB(255,0,0)
local function rESP(p) if EO[p] then for _,o in pairs(EO[p]) do pcall(function() if o.Remove then o:Remove() else o:Destroy() end end) end EO[p]=nil end end
local function cESP(p)
	if p==LP then return end rESP(p) EO[p]={}
	if p.Character then local h=Instance.new("Highlight") h.Parent=p.Character h.FillColor=EC h.OutlineColor=Color3.new(1,1,1) h.Name="js_aceESP" table.insert(EO[p],h) end
	local tr=Drawing.new("Line") tr.Thickness=1.5 tr.Color=EC tr.Transparency=1 tr.Visible=false table.insert(EO[p],tr)
	local nt=Drawing.new("Text") nt.Size=14 nt.Color=Color3.new(1,1,1) nt.Outline=true nt.Center=true nt.Visible=false nt.Text=p.Name table.insert(EO[p],nt)
	local dt=Drawing.new("Text") dt.Size=13 dt.Color=EC dt.Outline=true dt.Center=true dt.Visible=false table.insert(EO[p],dt)
end
RS.RenderStepped:Connect(function()
	for _,p in pairs(P:GetPlayers()) do
		if p==LP then continue end local o=EO[p] if not o then continue end
		local c,lc=p.Character,LP.Character if not c or not lc then continue end
		local h,lh=c:FindFirstChild("HumanoidRootPart"),lc:FindFirstChild("HumanoidRootPart") if not h or not lh then continue end
		local sp,on=Cam:WorldToViewportPoint(h.Position+Vector3.new(0,2.5,0))
		local s2=Vector2.new(sp.X,sp.Y)
		local ls=Cam:WorldToViewportPoint(lh.Position)
		local dk=string.format("%.2f km",(h.Position-lh.Position).Magnitude*0.0003)
		if o[2] then o[2].Visible=TrE and on o[2].Color=EC o[2].From=Vector2.new(ls.X,ls.Y) o[2].To=s2 end
		if o[3] then o[3].Visible=NE and on o[3].Position=Vector2.new(s2.X,s2.Y-20) o[3].Text=p.Name end
		if o[4] then o[4].Visible=DE and on o[4].Color=EC o[4].Position=Vector2.new(s2.X,s2.Y-6) o[4].Text=dk end
	end
end)
P.PlayerRemoving:Connect(rESP)
local AS={Enabled=false,Smoothness=0.2,FOV=150,TargetPart="Head",TeamCheck=false,VisibilityCheck=false,TriggerBot=false,ShowFOV=false}
local fc=Drawing.new("Circle") fc.Visible=false fc.Thickness=1.5 fc.Color=Color3.fromRGB(255,0,0) fc.Filled=false fc.NumSides=64 fc.Radius=150 fc.Position=Vector2.new(Cam.ViewportSize.X/2,Cam.ViewportSize.Y/2)
local function isTM(p) return AS.TeamCheck and p.Team==LP.Team end
local function isVis(pt) if not AS.VisibilityCheck then return true end local o=Cam.CFrame.Position local h=workspace:FindPartOnRayWithIgnoreList(Ray.new(o,(pt.Position-o).Unit*1000),{LP.Character}) return h and h:IsDescendantOf(pt.Parent) end
local function getCP()
	local cl,sd=nil,AS.FOV local ctr=Vector2.new(Cam.ViewportSize.X/2,Cam.ViewportSize.Y/2)
	for _,p in pairs(P:GetPlayers()) do
		if p~=LP and p.Character and not isTM(p) then
			local pt=p.Character:FindFirstChild(AS.TargetPart) or p.Character:FindFirstChild("HumanoidRootPart")
			local hm=p.Character:FindFirstChild("Humanoid")
			if pt and hm and hm.Health>0 then local sp,on=Cam:WorldToViewportPoint(pt.Position) if on then local d=(Vector2.new(sp.X,sp.Y)-ctr).Magnitude if d<sd and isVis(pt) then sd=d cl=pt end end end
		end
	end return cl
end
local NC=false
RS.Stepped:Connect(function() if NC and LP.Character then for _,p in pairs(LP.Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end end end)
local AF,AFC=false,nil
local function sAF() AFC=RS.Heartbeat:Connect(function() if not AF then return end local c=LP.Character if not c then return end local h=c:FindFirstChild("HumanoidRootPart") if not h then return end for _,o in pairs(h:GetChildren()) do if o:IsA("BodyVelocity") and o.Name~="js_FlyVel" and o.Velocity.Magnitude>100 then o.Velocity=Vector3.zero end if o:IsA("BodyForce") and o.Name~="js_FlyFloat" then o:Destroy() end if o:IsA("RocketPropulsion") then o:Destroy() end end if h.AssemblyLinearVelocity.Magnitude>200 then h.AssemblyLinearVelocity=Vector3.zero end end) end
local function stAF() if AFC then AFC:Disconnect() AFC=nil end end
local function fling(tp)
	local c,tc=LP.Character,tp and tp.Character if not c or not tc then return end
	local h,th,thm=c:FindFirstChild("HumanoidRootPart"),tc:FindFirstChild("HumanoidRootPart"),tc:FindFirstChild("Humanoid")
	if not h or not th or not thm or thm.Health<=0 then return end
	h.CFrame=th.CFrame*CFrame.new(0,0,1.5) wait(0.05)
	local dir=(th.Position-h.Position).Unit
	local bv=Instance.new("BodyVelocity") bv.Velocity=dir*math.random(300,500)+Vector3.new(0,math.random(250,400),0) bv.MaxForce=Vector3.new(1e9,1e9,1e9) bv.Parent=th
	local da=math.random(1,3) local ba=Instance.new("BodyAngularVelocity") ba.AngularVelocity=Vector3.new(da==1 and math.random(80,150) or math.random(-30,30),da==2 and math.random(80,150) or math.random(-30,30),da==3 and math.random(80,150) or math.random(-30,30)) ba.MaxTorque=Vector3.new(1e9,1e9,1e9) ba.Parent=th
	game:GetService("Debris"):AddItem(bv,0.3) game:GetService("Debris"):AddItem(ba,0.3)
	wait(0.1) h.CFrame=CFrame.new(h.Position+Vector3.new(0,5,0))
end
local FE,FS,FK,FC,FV,FG=false,50,Enum.KeyCode.F,nil,nil,nil
local function sFly()
	local c=LP.Character if not c then return end local h,hm=c:FindFirstChild("HumanoidRootPart"),c:FindFirstChild("Humanoid") if not h or not hm then return end
	hm.PlatformStand=true
	FV=Instance.new("BodyVelocity") FV.Name="js_FlyVel" FV.Velocity=Vector3.zero FV.MaxForce=Vector3.new(1e9,1e9,1e9) FV.Parent=h
	FG=Instance.new("BodyGyro") FG.Name="js_FlyGyro" FG.MaxTorque=Vector3.new(1e9,1e9,1e9) FG.P=1e4 FG.CFrame=h.CFrame FG.Parent=h
	FC=RS.Heartbeat:Connect(function()
		if not FE then return end local c2=LP.Character if not c2 then return end local h2=c2:FindFirstChild("HumanoidRootPart") if not h2 then return end
		local v=Vector3.zero local cf=Cam.CFrame
		if UIS:IsKeyDown(Enum.KeyCode.W) then v=v+cf.LookVector*FS end
		if UIS:IsKeyDown(Enum.KeyCode.S) then v=v-cf.LookVector*FS end
		if UIS:IsKeyDown(Enum.KeyCode.A) then v=v-cf.RightVector*FS end
		if UIS:IsKeyDown(Enum.KeyCode.D) then v=v+cf.RightVector*FS end
		if UIS:IsKeyDown(Enum.KeyCode.Space) then v=v+Vector3.new(0,FS,0) end
		if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then v=v-Vector3.new(0,FS,0) end
		FV.Velocity=v FG.CFrame=cf
	end)
end
local function stFly() FE=false if FC then FC:Disconnect() FC=nil end if FV then FV:Destroy() FV=nil end if FG then FG:Destroy() FG=nil end local c=LP.Character if c and c:FindFirstChild("Humanoid") then c.Humanoid.PlatformStand=false end end
UIS.InputBegan:Connect(function(i,g) if g then return end if i.KeyCode==FK then FE=not FE if FE then sFly() R:Notify({Title="Flight",Content="WASD+Space/Shift",Duration=3}) else stFly() end end end)
local SpE,SpS,SpC,SpY=false,50,nil,nil
local function sSpin()
	local c=LP.Character if not c then return end local h=c:FindFirstChild("HumanoidRootPart") if not h then return end
	SpY=h.Position.Y+3
	for _,n in pairs({"js_SpinVel","js_SpinPos"}) do if h:FindFirstChild(n) then h:FindFirstChild(n):Destroy() end end
	local bav=Instance.new("BodyAngularVelocity") bav.Name="js_SpinVel" bav.AngularVelocity=Vector3.new(SpS,SpS,SpS) bav.MaxTorque=Vector3.new(math.huge,math.huge,math.huge) bav.Parent=h
	local bp=Instance.new("BodyPosition") bp.Name="js_SpinPos" bp.MaxForce=Vector3.new(0,math.huge,0) bp.P=1e5 bp.D=1e3 bp.Position=Vector3.new(h.Position.X,SpY,h.Position.Z) bp.Parent=h
	SpC=RS.Heartbeat:Connect(function()
		if not SpE then return end local c2=LP.Character if not c2 then return end local h2=c2:FindFirstChild("HumanoidRootPart") if not h2 then return end
		local bp2=h2:FindFirstChild("js_SpinPos") if bp2 then bp2.Position=Vector3.new(h2.Position.X,SpY,h2.Position.Z) end
		for _,p in pairs(P:GetPlayers()) do if p~=LP and p.Character then local th=p.Character:FindFirstChild("HumanoidRootPart") if th and (h2.Position-th.Position).Magnitude<6 then local bv=Instance.new("BodyVelocity") bv.Velocity=(th.Position-h2.Position).Unit*SpS*3+Vector3.new(0,SpS,0) bv.MaxForce=Vector3.new(1e9,1e9,1e9) bv.Parent=th local ba=Instance.new("BodyAngularVelocity") ba.AngularVelocity=Vector3.new(math.random(-50,50),math.random(-50,50),math.random(-50,50)) ba.MaxTorque=Vector3.new(1e9,1e9,1e9) ba.Parent=th game:GetService("Debris"):AddItem(bv,0.15) game:GetService("Debris"):AddItem(ba,0.15) end end end
	end)
end
local function stSpin() if SpC then SpC:Disconnect() SpC=nil end local c=LP.Character if not c then return end local h=c:FindFirstChild("HumanoidRootPart") if not h then return end for _,n in pairs({"js_SpinVel","js_SpinPos"}) do if h:FindFirstChild(n) then h:FindFirstChild(n):Destroy() end end end
local FlwE,FlwT,FlwC=false,nil,nil
local function sFlw(t) FlwT=t FlwC=RS.Heartbeat:Connect(function() if not FlwE then return end local c,tc=LP.Character,FlwT and FlwT.Character if not c or not tc then return end local h,th=c:FindFirstChild("HumanoidRootPart"),tc:FindFirstChild("HumanoidRootPart") if not h or not th then return end local hm=c:FindFirstChild("Humanoid") if hm then hm:MoveTo(th.Position+th.CFrame.LookVector*-3) end end) end
local function stFlw() FlwE=false if FlwC then FlwC:Disconnect() FlwC=nil end FlwT=nil end
local StE,StT,StC=false,nil,nil
local function sSt(t) StT=t StC=RS.RenderStepped:Connect(function() if not StE or not StT then return end local tc=StT.Character if not tc then return end local th=tc:FindFirstChild("HumanoidRootPart") if not th then return end local c=LP.Character if not c then return end local h=c:FindFirstChild("HumanoidRootPart") if not h then return end h.CFrame=CFrame.new(h.Position,Vector3.new(th.Position.X,h.Position.Y,th.Position.Z)) end) end
local function stSt() StE=false if StC then StC:Disconnect() StC=nil end StT=nil end
local InvE,OT=false,{}
local function setInv(e) local c=LP.Character if not c then return end if e then for _,p in pairs(c:GetDescendants()) do if p:IsA("BasePart") or p:IsA("Decal") then OT[p]=p.Transparency p.Transparency=1 end end else for p,t in pairs(OT) do if p and p.Parent then p.Transparency=t end end OT={} end end
local LTE,LTT,LTC=false,nil,nil
local function sLT(t) LTT=t LTC=RS.Heartbeat:Connect(function() if not LTE then return end local c,tc=LP.Character,LTT and LTT.Character if not c or not tc then return end local h,th=c:FindFirstChild("HumanoidRootPart"),tc:FindFirstChild("HumanoidRootPart") if not h or not th then return end h.CFrame=th.CFrame*CFrame.new(0,0,-2) end) end
local function stLT() LTE=false if LTC then LTC:Disconnect() LTC=nil end LTT=nil end
local CTE,CTC=false,nil
local function sCT() CTC=UIS.InputBegan:Connect(function(i,g) if g or not CTE then return end if i.UserInputType==Enum.UserInputType.MouseButton1 then local m=LP:GetMouse() if m.Hit then local c=LP.Character if c and c:FindFirstChild("HumanoidRootPart") then c.HumanoidRootPart.CFrame=m.Hit*CFrame.new(0,3,0) end end end end) end
local function stCT() CTE=false if CTC then CTC:Disconnect() CTC=nil end end
local TSE,TSC=false,nil
local function sTSp() TSC=RS.Heartbeat:Connect(function() if not TSE then return end local c=LP.Character if not c then return end local bp=LP:FindFirstChild("Backpack") if not bp then return end local t=bp:FindFirstChildOfClass("Tool") or c:FindFirstChildOfClass("Tool") if not t then return end t.Parent=t.Parent==c and bp or c wait(0.05) end) end
local function stTSp() TSE=false if TSC then TSC:Disconnect() TSC=nil end local c=LP.Character if c then local t=c:FindFirstChildOfClass("Tool") if t then t.Parent=LP:FindFirstChild("Backpack") end end end
local FLE,FLC=false,nil
local function sFkL() FLC=RS.Heartbeat:Connect(function() if not FLE then return end local c=LP.Character if not c then return end local h=c:FindFirstChild("HumanoidRootPart") if not h then return end h.AssemblyLinearVelocity=Vector3.new(math.random(-5,5),h.AssemblyLinearVelocity.Y,math.random(-5,5)) end) end
local function stFkL() FLE=false if FLC then FLC:Disconnect() FLC=nil end end
local function spamChat(msg,n) local tc=game:GetService("TextChatService") local ch=nil pcall(function() ch=tc.TextChannels:FindFirstChild("RBXGeneral") end) for i=1,n do pcall(function() if ch then ch:SendAsync(msg) else game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(msg,"All") end end) wait(0.5) end end
local EqA,CET={},nil
local function srchCat(q,t) local url="https://catalog.roblox.com/v1/search/items?category="..(t=="Emote" and"Emotes"or"Accessories").."&keyword="..HS:UrlEncode(q).."&limit=10&salesTypeFilter=1" local ok,r=pcall(function() return game:HttpGet(url) end) if not ok then return nil end local pd=HS:JSONDecode(r) return pd and pd.data or nil end
local function eqAcc(id) local c=LP.Character if not c then return false end local ok,m=pcall(function() return IS:LoadAsset(id) end) if not ok or not m then return false end local a=m:FindFirstChildOfClass("Accessory") if not a then m:Destroy() return false end a.Parent=c table.insert(EqA,a) m:Destroy() return true end
local function clrAcc() for _,a in pairs(EqA) do if a and a.Parent then a:Destroy() end end EqA={} end
local function playEm(id) local c=LP.Character if not c then return false end local hm=c:FindFirstChild("Humanoid") if not hm then return false end if CET then pcall(function() CET:Stop() end) CET=nil end local an=hm:FindFirstChild("Animator") or hm:FindFirstChildOfClass("Animator") if not an then return false end local a=Instance.new("Animation") a.AnimationId="rbxassetid://"..id local ok,tr=pcall(function() return an:LoadAnimation(a) end) if not ok or not tr then return false end tr:Play() CET=tr return true end
local hue=0
RS.RenderStepped:Connect(function()
	hue=(hue+0.002)%1 fc.Color=Color3.fromHSV(hue,1,1) fc.Position=Vector2.new(Cam.ViewportSize.X/2,Cam.ViewportSize.Y/2) fc.Radius=AS.FOV fc.Visible=AS.ShowFOV
	if AS.Enabled then local tg=getCP() if tg then local _,on=Cam:WorldToViewportPoint(tg.Position) if on then local cf=Cam.CFrame Cam.CFrame=cf:Lerp(CFrame.new(cf.Position,tg.Position),AS.Smoothness)
		if AS.TriggerBot then local m=LP:GetMouse() local t2=m.Target if t2 and t2.Parent then local hp=P:GetPlayerFromCharacter(t2.Parent) if hp and hp~=LP then local v=game:GetService("VirtualInputManager") v:SendMouseButtonEvent(0,0,0,true,game,0) wait(0.05) v:SendMouseButtonEvent(0,0,0,false,game,0) end end end end end end
end)
local function N(t,c) R:Notify({Title=t,Content=c,Duration=3}) end
local function getP(n) return P:FindFirstChild(n) end
AT:CreateSection("Aimbot")
AT:CreateToggle({Name="Enable Aimbot",CurrentValue=false,Flag="AimE",Callback=function(v) AS.Enabled=v end})
AT:CreateToggle({Name="Show FOV Circle",CurrentValue=false,Flag="AimF",Callback=function(v) AS.ShowFOV=v end})
AT:CreateToggle({Name="Team Check",CurrentValue=false,Flag="AimTC",Callback=function(v) AS.TeamCheck=v end})
AT:CreateToggle({Name="Visibility Check",CurrentValue=false,Flag="AimVC",Callback=function(v) AS.VisibilityCheck=v end})
AT:CreateToggle({Name="Trigger Bot",CurrentValue=false,Flag="AimTB",Callback=function(v) AS.TriggerBot=v end})
AT:CreateSlider({Name="Smoothness",Range={1,100},Increment=1,Suffix="%",CurrentValue=20,Flag="AimSm",Callback=function(v) AS.Smoothness=v/100 end})
AT:CreateSlider({Name="FOV Size",Range={10,500},Increment=5,Suffix="px",CurrentValue=150,Flag="AimFV",Callback=function(v) AS.FOV=v end})
AT:CreateDropdown({Name="Target Part",Options={"Head","HumanoidRootPart","UpperTorso","Torso"},CurrentOption={"Head"},Flag="AimTP",Callback=function(v) AS.TargetPart=v[1] end})
ET:CreateSection("Visuals")
ET:CreateToggle({Name="Player ESP",CurrentValue=false,Flag="ESPE",Callback=function(v) EE=v if v then for _,p in pairs(P:GetPlayers()) do cESP(p) end else for _,p in pairs(P:GetPlayers()) do rESP(p) end end end})
ET:CreateToggle({Name="Tracers",CurrentValue=false,Flag="ESPT",Callback=function(v) TrE=v end})
ET:CreateToggle({Name="Name Tags",CurrentValue=false,Flag="ESPN",Callback=function(v) NE=v end})
ET:CreateToggle({Name="Show Distance",CurrentValue=false,Flag="ESPD",Callback=function(v) DE=v end})
ET:CreateColorPicker({Name="ESP Color",Color=Color3.fromRGB(255,0,0),Flag="ESPC",Callback=function(v) EC=v end})
TT:CreateSection("Teleport")
TT:CreateButton({Name="Teleport to Spawn",Callback=function() local c=LP.Character if c then c.HumanoidRootPart.CFrame=CFrame.new(0,5,0) end N("Teleported","To Spawn!") end})
TT:CreateButton({Name="Teleport to Nearest",Callback=function() for _,p in pairs(P:GetPlayers()) do if p~=LP and p.Character then LP.Character.HumanoidRootPart.CFrame=p.Character.HumanoidRootPart.CFrame break end end end})
TT:CreateButton({Name="Teleport to Random",Callback=function() local pl={} for _,p in pairs(P:GetPlayers()) do if p~=LP and p.Character then table.insert(pl,p) end end if #pl>0 then local r=pl[math.random(1,#pl)] LP.Character.HumanoidRootPart.CFrame=r.Character.HumanoidRootPart.CFrame N("Teleported","To "..r.Name) else N("Error","No players!") end end})
TT:CreateInput({Name="Teleport to Player",PlaceholderText="Name",RemoveTextAfterFocusLost=false,Flag="TpP",Callback=function(t) local p=getP(t) if p and p.Character then LP.Character.HumanoidRootPart.CFrame=p.Character.HumanoidRootPart.CFrame N("Teleported","To "..t) else N("Error","Not found!") end end})
MT:CreateSection("Misc")
MT:CreateToggle({Name="No Clip",CurrentValue=false,Flag="NC",Callback=function(v) NC=v if not v and LP.Character then for _,p in pairs(LP.Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=true end end end end})
MT:CreateToggle({Name="Infinite Jump",CurrentValue=false,Flag="IJ",Callback=function(v) _G.IJ=v if v then UIS.JumpRequest:Connect(function() if _G.IJ then LP.Character.Humanoid:ChangeState("Jumping") end end) end end})
MT:CreateToggle({Name="Anti AFK",CurrentValue=false,Flag="AAFK",Callback=function(v) if v then local vu=game:GetService("VirtualUser") LP.Idled:Connect(function() vu:Button2Down(Vector2.zero,Cam.CFrame) wait(1) vu:Button2Up(Vector2.zero,Cam.CFrame) end) end end})
MT:CreateToggle({Name="Anti Fling",CurrentValue=false,Flag="AFl",Callback=function(v) AF=v if v then sAF() N("Anti Fling","Protected!") else stAF() end end})
MT:CreateSection("Fling")
MT:CreateInput({Name="Fling Player",PlaceholderText="Name",RemoveTextAfterFocusLost=false,Flag="FlP",Callback=function(t) local p=getP(t) if p then fling(p) N("Flung!",t) else N("Error","Not found!") end end})
MT:CreateButton({Name="Fling Nearest",Callback=function() local nr,sd=nil,math.huge local h=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") if not h then return end for _,p in pairs(P:GetPlayers()) do if p~=LP and p.Character then local th=p.Character:FindFirstChild("HumanoidRootPart") if th then local d=(h.Position-th.Position).Magnitude if d<sd then sd=d nr=p end end end end if nr then fling(nr) N("Flung!",nr.Name) else N("Error","No players!") end end})
MT:CreateSection("Flight")
MT:CreateToggle({Name="Enable Flight",CurrentValue=false,Flag="FlE",Callback=function(v) if v then FE=true sFly() N("Flight","Press "..FK.Name.." to toggle") else stFly() end end})
MT:CreateSlider({Name="Flight Speed",Range={10,300},Increment=5,Suffix="spd",CurrentValue=50,Flag="FlS",Callback=function(v) FS=v end})
MT:CreateDropdown({Name="Flight Keybind",Options={"F","G","H","J","K","L","Z","X","C","V","B","N","M"},CurrentOption={"F"},Flag="FlK",Callback=function(v) FK=Enum.KeyCode[v[1]] N("Keybind","Set to "..v[1]) end})
MT:CreateSection("Spin Fling")
MT:CreateToggle({Name="Spin Fling",CurrentValue=false,Flag="SpF",Callback=function(v) SpE=v if v then sSpin() N("Spin Fling","Walk into players!") else stSpin() end end})
MT:CreateSlider({Name="Spin Speed",Range={10,500},Increment=5,Suffix="spd",CurrentValue=50,Flag="SpS",Callback=function(v) SpS=v if SpE then stSpin() sSpin() end end})
MT:CreateSection("Movement")
MT:CreateSlider({Name="Walk Speed",Range={16,500},Increment=1,Suffix="spd",CurrentValue=16,Flag="WS",Callback=function(v) LP.Character.Humanoid.WalkSpeed=v end})
MT:CreateSlider({Name="Jump Power",Range={50,500},Increment=1,Suffix="pow",CurrentValue=50,Flag="JP",Callback=function(v) LP.Character.Humanoid.JumpPower=v end})
MT:CreateSection("Game")
MT:CreateButton({Name="Rejoin",Callback=function() game:GetService("TeleportService"):Teleport(game.PlaceId,LP) end})
MT:CreateButton({Name="Copy Game ID",Callback=function() setclipboard(tostring(game.PlaceId)) N("Copied!","ID: "..game.PlaceId) end})
TrT:CreateSection("Follow")
TrT:CreateInput({Name="Follow Player",PlaceholderText="Name",RemoveTextAfterFocusLost=false,Flag="FlwP",Callback=function(t) local p=getP(t) if p then FlwE=true sFlw(p) N("Following",t) else N("Error","Not found!") end end})
TrT:CreateButton({Name="Stop Following",Callback=function() stFlw() N("Stopped","No longer following.") end})
TrT:CreateSection("Stare")
TrT:CreateInput({Name="Stare at Player",PlaceholderText="Name",RemoveTextAfterFocusLost=false,Flag="StP",Callback=function(t) local p=getP(t) if p then StE=true sSt(p) N("Staring",t) else N("Error","Not found!") end end})
TrT:CreateButton({Name="Stop Staring",Callback=function() stSt() N("Stopped","Stopped staring.") end})
TrT:CreateSection("Visibility")
TrT:CreateToggle({Name="Invisible (Local)",CurrentValue=false,Flag="Inv",Callback=function(v) InvE=v setInv(v) N("Invisible",v and"You are invisible."or"Visible again.") end})
TrT:CreateSection("Loop TP")
TrT:CreateInput({Name="Loop TP to Player",PlaceholderText="Name",RemoveTextAfterFocusLost=false,Flag="LTP",Callback=function(t) local p=getP(t) if p then LTE=true sLT(p) N("Loop TP","Locked onto "..t) else N("Error","Not found!") end end})
TrT:CreateButton({Name="Stop Loop TP",Callback=function() stLT() N("Stopped","Loop TP off.") end})
TrT:CreateSection("Click TP")
TrT:CreateToggle({Name="Click to Teleport",CurrentValue=false,Flag="CTP",Callback=function(v) CTE=v if v then sCT() N("Click TP","Click anywhere!") else stCT() end end})
TrT:CreateSection("Tool Spam")
TrT:CreateToggle({Name="Tool Spam",CurrentValue=false,Flag="TSp",Callback=function(v) TSE=v if v then sTSp() N("Tool Spam","Flickering tool!") else stTSp() end end})
TrT:CreateSection("Fake Lag")
TrT:CreateToggle({Name="Fake Lag",CurrentValue=false,Flag="FkL",Callback=function(v) FLE=v if v then sFkL() N("Fake Lag","You appear laggy.") else stFkL() end end})
TrT:CreateSection("Chat")
TrT:CreateInput({Name="Chat Spam",PlaceholderText="Message",RemoveTextAfterFocusLost=false,Flag="CS",Callback=function(t) if t~="" then spamChat(t,5) N("Spamming","Sent 5x: "..t) end end})
TrT:CreateSection("Freeze")
TrT:CreateInput({Name="Freeze Player (5s)",PlaceholderText="Name",RemoveTextAfterFocusLost=false,Flag="FrP",Callback=function(t) local p=getP(t) if not p or not p.Character then N("Error","Not found!") return end local th=p.Character:FindFirstChild("HumanoidRootPart") if not th then return end local bp=Instance.new("BodyPosition") bp.MaxForce=Vector3.new(1e9,1e9,1e9) bp.P=1e9 bp.D=1e4 bp.Position=th.Position bp.Parent=th game:GetService("Debris"):AddItem(bp,5) N("Frozen",t.." frozen 5s!") end})
AvT:CreateSection("Accessories")
AvT:CreateParagraph({Title="Usage",Content="Search accessories, results show as notifications with IDs. Paste ID to equip."})
AvT:CreateInput({Name="Search Accessories",PlaceholderText="e.g. Dominus...",RemoveTextAfterFocusLost=false,Flag="AS",Callback=function(t) local r=srchCat(t,"Acc") if not r or #r==0 then N("No Results",t) return end for i=1,math.min(5,#r) do R:Notify({Title=r[i].name or"?",Content="ID: "..tostring(r[i].id or"?"),Duration=6}) wait(0.3) end end})
AvT:CreateInput({Name="Equip by ID",PlaceholderText="Asset ID",RemoveTextAfterFocusLost=false,Flag="EqA",Callback=function(t) local id=tonumber(t) if not id then N("Error","Invalid ID") return end if eqAcc(id) then N("Equipped!","Local only.") else N("Failed","Check ID/permissions.") end end})
AvT:CreateButton({Name="Clear Accessories",Callback=function() clrAcc() N("Cleared","Accessories removed.") end})
AvT:CreateSection("Emotes")
AvT:CreateParagraph({Title="Quick IDs",Content="Dance:507771019 Wave:507770239 Point:507770453 Cheer:507770677 Laugh:507770818 Dance2:507776043 Dance3:507776965 Salute:3360689775"})
AvT:CreateDropdown({Name="Quick Emotes",Options={"Dance","Wave","Point","Cheer","Laugh","Dance2","Dance3","Salute"},CurrentOption={"Wave"},Flag="QE",Callback=function(v) local ids={Dance=507771019,Wave=507770239,Point=507770453,Cheer=507770677,Laugh=507770818,Dance2=507776043,Dance3=507776965,Salute=3360689775} local id=ids[v[1]] if id then if playEm(id) then N("Emote",v[1]) else N("Failed","Try another.") end end end})
AvT:CreateInput({Name="Play Emote by ID",PlaceholderText="Animation ID",RemoveTextAfterFocusLost=false,Flag="EmID",Callback=function(t) local id=tonumber(t) if not id then N("Error","Invalid ID") return end if playEm(id) then N("Playing",t) else N("Failed","Could not play.") end end})
AvT:CreateButton({Name="Stop Emote",Callback=function() if CET then pcall(function() CET:Stop() end) CET=nil N("Stopped","Emote stopped.") else N("None","Nothing playing.") end end})
AvT:CreateSection("Emote Search")
AvT:CreateInput({Name="Search Emotes",PlaceholderText="e.g. Robot...",RemoveTextAfterFocusLost=false,Flag="EmS",Callback=function(t) local r=srchCat(t,"Emote") if not r or #r==0 then N("No Results",t) return end for i=1,math.min(5,#r) do R:Notify({Title=r[i].name or"?",Content="ID: "..tostring(r[i].id or"?"),Duration=6}) wait(0.3) end end})
ST:CreateSection("Settings")
ST:CreateDropdown({Name="UI Theme",Options={"Default","Amethyst","Ocean","Fuchsia","Light","DarkBlue","Aqua","Green","Red","Pink"},CurrentOption={_G.AcesHubTheme or"Amethyst"},Flag="Theme",Callback=function(v) _G.AcesHubTheme=v[1] N("Theme","Re-execute to apply "..v[1]) end})
ST:CreateButton({Name="Destroy GUI",Callback=function() fc:Remove() stSpin() stFly() stAF() stFlw() stSt() stLT() stCT() stTSp() stFkL() clrAcc() if CET then pcall(function() CET:Stop() end) end for _,p in pairs(P:GetPlayers()) do rESP(p) end R:Destroy() end})
ST:CreateButton({Name="Save Config",Callback=function() R:SaveConfiguration() N("Saved","Config saved!") end})
CLT:CreateSection("v1.9 — Troll Tab") CLT:CreateParagraph({Title="Added",Content="Follow, Stare, Invisible, Loop TP, Click TP, Tool Spam, Fake Lag, Chat Spam, Freeze — all FE."})
CLT:CreateSection("v1.8 — Avatar Tab") CLT:CreateParagraph({Title="Added",Content="Catalog search, equip by ID, clear accessories, quick emotes, play by ID, stop emote, emote search."})
CLT:CreateSection("v1.7 — Changelog") CLT:CreateParagraph({Title="Added",Content="This changelog tab."})
CLT:CreateSection("v1.6 — Fling Overhaul") CLT:CreateParagraph({Title="Changed",Content="Behind-target tp, physics settle, randomized forces, dominant axis spin, health check, longer debris."})
CLT:CreateSection("v1.5 — Flight + Hover") CLT:CreateParagraph({Title="Changed",Content="Full flight system. Y-locked BodyPosition hover fix."})
CLT:CreateSection("v1.4 — Spin + AntiFling") CLT:CreateParagraph({Title="Changed",Content="Spin Fling all axes. Anti Fling kills external forces."})
CLT:CreateSection("v1.3 — ESP") CLT:CreateParagraph({Title="Changed",Content="Drawing API ESP, tracers from HRP, name tags, distance in km."})
CLT:CreateSection("v1.2 — Teleport + Misc") CLT:CreateParagraph({Title="Changed",Content="All teleport options, no clip fix, infinite jump, anti afk, speed/jump."})
CLT:CreateSection("v1.1 — Aimbot") CLT:CreateParagraph({Title="Changed",Content="Rainbow FOV, smoothness, target part, team/vis check, trigger bot."})
CLT:CreateSection("v1.0 — Release") CLT:CreateParagraph({Title="Changed",Content="Initial release. Rayfield UI, 10 themes, settings tab."})
R:LoadConfiguration()
