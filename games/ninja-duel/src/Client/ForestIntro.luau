-- The way in, on this screen (26/11, DEC-054; the server's Server/Forest).
-- The player attribute NinjaIntro says where a new player is:
--   forest  his first steps, toward the clearing where the bandit waits
--   fight   the bandit (the duel's own screen)
--   path    the bandit down: the path to the great gate
--   create  at the gate's foot: his ninja (the DESIGN's card, Client/
--           CreatorPanel; else the wardrobe or the outfit card)
-- At "create" the card opens by itself; closed, the server lets him into
-- Konoha (action IntroDone). A short line says where to go meanwhile (the
-- CM's words replace these, the DESIGN's look the label's).
local Players=game:GetService("Players")
local Intro={}
Intro.__index=Intro

Intro.HINT={
	forest="FOLLOW THE PATH",
	-- (19/12) the bandit drops in front of him (Server/Forest.ambush)
	ambush="WATCH OUT!",
	path="THE GREAT GATE IS AHEAD",
	create="MAKE YOUR NINJA, THEN ENTER KONOHA",
}

function Intro.new(hub)
	local self=setmetatable({hub=hub,opened=false,sent=false,label=nil},Intro)
	-- (26/11, seen in Studio: « FOLLOW THE PATH » stayed over the bandit's duel)
	-- the line only while he walks (the village client steps only then)
	pcall(function()
		game:GetService("RunService").Heartbeat:Connect(function()
			if self.label and self.label.Visible and not self.hub.active then self.label.Visible=false end
		end)
	end)
	return self
end
function Intro.stage()
	local ok,stage=pcall(function() return Players.LocalPlayer:GetAttribute("NinjaIntro") end)
	return if ok then stage else nil
end
-- (27/12, the DESIGN's run: « Follow the path », a line of before) With his pages on, it is said as the village's goal is
-- (Client/Say, Client/VillageHud): five seconds, then the forest alone; again when he has stood still a while.
Intro.HOLD=5.2
Intro.STILL=7
Intro.SIGN={ambush="strike"}
-- (27/12, the DESIGN's run again: the old line of keys, « SHIFT RUN • SPACE TWICE: LEAP », over every page) After the way, what
-- his body can do, one thing at a time, while he walks: gone as soon as he has done it, never asked of who does it already.
-- `keys`, `pad`, `touch`: what he has in hand.
Intro.TIPS={
	{id="run",sign="run",keys="Hold Shift to run",pad="Press L3 to run",touch="Tap Run to go faster"},
	{id="leap",sign="jump",keys="Press Space twice to leap",pad="Press × twice to leap",touch="Tap Jump twice to leap"},
}
Intro.TIP={hold=7,gap=2.4,walked=1.2} -- s: how long one stays, the quiet between two, how long he has walked before one
-- (pure) The next one to say: the first he has not done nor been told; none where he has better to do (`stage`: the way).
function Intro.next(stage:string?,done:any,said:any):any?
	if stage~="forest" and stage~="path" then return nil end
	for _,tip in Intro.TIPS do if not done[tip.id] and not said[tip.id] then return tip end end
	return nil
end
-- What his body has done since he came: he ran, he leapt a second time in the air.
function Intro:watch(speed:number)
	local move=self.hub.move
	local M=require(script.Parent.HubMove)
	self.did=self.did or {}
	if speed>(M.WALK+M.RUN)/2 then self.did.run=true end
	if move and move.leapAt then self.did.leap=true end
	return self.did
end
function Intro:tell(text,stage)
	local Say=require(script.Parent.Say)
	if self.label then self.label.Visible=false end
	local card=self.hub.ui and self.hub.ui.creator
	-- (a page over the walk, the one who speaks: nothing over them)
	if not text or self.hub.active~=true or self.hub.panelOpen==true or (card and card:shown()) then
		if self.told then self.told.gone();self.told=nil end
		self.toldFor=nil;self.tip=nil
		return
	end
	local now=os.clock()
	local character=Players.LocalPlayer.Character
	local root=character and character:FindFirstChild("HumanoidRootPart")
	local v=root and root.AssemblyLinearVelocity or Vector3.zero
	local speed=(v*Vector3.new(1,0,1)).Magnitude
	if speed>2 then self.stoodAt=nil;self.walkedAt=self.walkedAt or now elseif not self.stoodAt then self.stoodAt=now;self.walkedAt=nil end
	local done=self:watch(speed)
	local lost=self.stoodAt~=nil and now-math.max(self.stoodAt,(self.toldAt or 0)+Intro.HOLD)>Intro.STILL
	if text==self.toldFor and not lost then
		-- one that is said: until he does it, or its time is over
		if self.tip then
			if done[self.tip.id] or now-self.toldAt>Intro.TIP.hold then
				if self.told then self.told.gone();self.told=nil end
				self.tip=nil;self.quietAt=now
			end
			return
		end
		self.said=self.said or {}
		local tip=Intro.next(stage,done,self.said)
		local quiet=if self.quietAt then self.quietAt+Intro.TIP.gap else (self.toldAt or 0)+Intro.HOLD+.5
		if not tip or not self.walkedAt or now-self.walkedAt<Intro.TIP.walked or now<quiet then return end
		self.said[tip.id]=true;self.tip=tip;self.toldAt=now
		local hand=if self.hub.input then self.hub:input() else "keys"
		local phrase=if hand=="pad" then require(game:GetService("ReplicatedStorage").NinjaDuel.Controls).padText(tip.pad) elseif hand=="touch" then tip.touch else tip.keys
		self.told=Say.say(tip.sign,phrase,{key="the way in",hold=Intro.TIP.hold})
		return
	end
	self.tip,self.quietAt=nil,nil
	self.toldFor,self.toldAt=text,now
	self.told=Say.say(Intro.SIGN[stage] or "way",require(script.Parent.FightHud).plain(text),{key="the way in",hold=Intro.HOLD})
end
function Intro:hint(text,stage)
	local on=false
	pcall(function() on=require(script.Parent.Say).on() end)
	if on then return self:tell(text,stage) end
	local ui=self.hub.ui
	local gui=ui and ui.gui
	if not gui then return end
	if not self.label then
		local label=Instance.new("TextLabel")
		label.Name="ForestHint";label.BackgroundTransparency=1;label.AnchorPoint=Vector2.new(.5,0)
		label.Position=UDim2.new(.5,0,0,96);label.Size=UDim2.fromOffset(520,30)
		label.Font=Enum.Font.Bangers;label.TextScaled=true;label.TextColor3=Color3.fromRGB(246,238,220)
		label.TextStrokeTransparency=.35;label.TextStrokeColor3=Color3.fromRGB(30,24,20)
		label.Parent=gui
		self.label=label
	end
	self.label.Text=text or ""
	-- (not over the gate's card, which says it itself)
	local card=ui.creator
	self.label.Visible=text~=nil and self.hub.active==true and not (card and card:shown())
end
-- (26/11, DESIGN passe 2) At the gate's foot: the DESIGN's card (Client/
-- CreatorPanel; ENTER KONOHA sends "Create", the server dresses him and lets
-- him in), else the wardrobe or the outfit card (closed: "IntroDone").
Intro.RETRY=4
function Intro.panel(ui)
	return ui and (ui.creator or ui.wardrobe or ui.outfitPanel)
end
-- (21/12) The arrival's three shots (Client/ArrivalShot), once, on his first
-- steps in the forest. True while they play.
function Intro:release()
	local shot=self.shot
	self.shot=nil
	if not shot then return end
	if shot.input then shot.input:Disconnect() end
	pcall(function()
		local camera=workspace.CurrentCamera
		camera.FieldOfView=70;camera.CameraType=Enum.CameraType.Custom
	end)
end
function Intro:arrival(dt,stage)
	if stage~="forest" then self:release();return false end
	local character=Players.LocalPlayer.Character
	local root=character and character:FindFirstChild("HumanoidRootPart")
	local hum=character and character:FindFirstChildOfClass("Humanoid")
	if not (root and hum) then return self.shot~=nil end
	local Shot=require(script.Parent.ArrivalShot)
	if not self.arrived then
		self.arrived=true
		local HubMap=require(game:GetService("ReplicatedStorage").NinjaDuel.HubMap)
		local to=HubMap.Origin+HubMap.Forest.gate-root.Position
		local flat=Vector3.new(to.X,0,to.Z)
		if flat.Magnitude<1 then return false end
		local shot={t=0,at=root.Position,ahead=flat.Unit,pressed=false}
		self.shot=shot
		pcall(function()
			shot.input=game:GetService("UserInputService").InputBegan:Connect(function(input)
				local kind=input.UserInputType
				if kind~=Enum.UserInputType.MouseMovement and kind~=Enum.UserInputType.Focus and shot.t>=Shot.GRACE then shot.pressed=true end
			end)
		end)
	end
	local shot=self.shot
	if not shot then return false end
	shot.t+=math.min(dt or 0,.1)
	local eye,look,fov=Shot.view(shot.t,shot.at,shot.ahead)
	if not eye or Shot.skipped(shot.t,hum.MoveDirection.Magnitude>.1,shot.pressed) then self:release();return false end
	local camera=workspace.CurrentCamera
	camera.CameraType=Enum.CameraType.Scriptable
	camera.CFrame=CFrame.lookAt(eye,look);camera.FieldOfView=fov
	return true
end
-- Every frame of the walk (Client/HubClient:step).
function Intro:step(dt)
	local stage=Intro.stage()
	local hub=self.hub
	local ui=hub.ui
	local ok,playing=pcall(self.arrival,self,dt,stage)
	if not ok then self:release() end
	-- (the line waits for the end of the shots)
	self:hint(if stage and not (ok and playing) then Intro.HINT[stage] else nil,stage)
	if stage~="create" then
		self.opened=false
		if stage==nil then self.sent=false end
		return
	end
	if self.sent then return end
	local panel=Intro.panel(ui)
	if not panel then self.sent=true;hub.send("IntroDone",{});return end
	local card=panel==ui.creator
	if not self.opened then
		if not panel:shown() then
			if card then panel:show() else panel:show(hub.kits or ui.kits) end
		end
		self.opened=panel:shown();self.closedAt=nil
	elseif not panel:shown() then
		if not card then
			self.sent=true
			hub.send("IntroDone",{})
			return
		end
		-- ENTER KONOHA sent "Create": the server lets him in (the stage goes).
		-- Still at the gate a while after (the message lost): the card again.
		local now=os.clock()
		self.closedAt=self.closedAt or now
		if now-self.closedAt>Intro.RETRY then self.opened=false;self.closedAt=nil end
	end
end

return Intro
