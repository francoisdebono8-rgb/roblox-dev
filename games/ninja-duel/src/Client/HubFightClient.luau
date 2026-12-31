-- His kit in the street, on his screen (26/11, passe 3, DEC-055, HUB-002;
-- François : « qu'on puisse utiliser nos attaques et tout quand on se balade,
-- ça y est pas »). The duel's keys work while he walks the village: the light
-- chain (LMB / pad □), the heavy blow (RMB tapped / pad △), the dash (Q / pad
-- ○), the guard held (F / pad L1), his jutsu (1 to 4 / pad R1 + a face button), a
-- light in the air is the air strike. His
-- body plays the move at once (Client/HubBody, the kit's clip), the server
-- is asked for it (the remote HubAct, Server/HubFight: everyone sees it, the
-- blow lands), and the blows that land flash and sound where they land (the
-- remote HubImpact).
-- Rules: Shared/HubFight. Client/HubMove steps it with the walk.
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Rules=require(Shared.HubFight)
local Text=require(Shared.Text)
local Controls=require(Shared.Controls)

local Fight={}
Fight.__index=Fight
-- RMB is also the camera's drag: a tap is the heavy blow, a drag is not.
Fight.TAP=.25
Fight.TAP_MOVE=8

local function remote(name)
	return Shared:FindFirstChild(name)
end

function Fight.new(move)
	local self=setmetatable({move=move,done={},act=nil,actAt=nil,lastLight=nil,lastLightAt=nil,guard=false,dashUntil=0,dashVelocity=nil,slowUntil=0,rmbAt=nil,rmbFrom=nil},Fight)
	-- (the robots and the filming: the walker's fight of this screen)
	Fight.current=self
	return self
end

-- (robots, filming) Holds the move `move`'s clip at time `t` on his body for
-- `seconds` (its blow is not asked of the server): a pose to look at.
function Fight:hold(move,t,seconds)
	local spec=Rules.Moves[move]
	if not spec then return false end
	local untilAt=os.clock()+(seconds or 2)
	task.spawn(function()
		while os.clock()<untilAt do
			self.act,self.actAt=spec.clip,os.clock()-(t or 0)
			task.wait()
		end
		self.act=nil
	end)
	return true
end

-- Whether his keys are the street's now: he walks the village (the walk was
-- stepped this instant), no text box has the keyboard, no kunai targets run.
function Fight:live()
	if os.clock()-(self.move and self.move.steppedAt or -10)>.5 then return false end
	if UIS:GetFocusedTextBox() then return false end
	local me=Players.LocalPlayer
	if me and me:GetAttribute("NinjaSolo")=="targets" then return false end
	-- (24/12) the button that closes a page or a card is not a dash behind it
	if self.blocked and self.blocked() then return false end
	local intro=me and me:GetAttribute("NinjaIntro")
	if intro=="fight" or intro=="create" then return false end
	return true
end

-- What a blow can turn to around `at`: other bodies (players, rogues, the
-- eight, the bandit, the Ōtsutsuki) and the training dummy.
function Fight.targets(character,at)
	local reach=Rules.STEP_REACH
	local params=OverlapParams.new()
	params.FilterType=Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances={character}
	local out,seen={},{}
	for _,part in workspace:GetPartBoundsInRadius(at,reach+1,params) do
		if part.Name=="Dummy" then table.insert(out,part.Position)
		else
			-- (25/12) and the duelists of the street, the masters: no Humanoid in them
			local model=Fight.person(part)
			local root=model and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
			if root and not seen[model] then seen[model]=true;table.insert(out,root.Position) end
		end
	end
	-- the villagers of this screen (Client/KonohaFolkFX: nothing of them can be queried)
	local folk=Fight.folk()
	for _,w in folk and folk.list or {} do
		if w.out and w.root and (w.root.Position-at).Magnitude<=reach then table.insert(out,w.root.Position) end
	end
	return out
end
-- (pure) Somebody a blow can meet: the model `part` belongs to, or nil.
Fight.PEOPLE={"NinjaRival","NinjaMaster","NinjaChallenge","NinjaBoss","NinjaThug","NinjaForestBandit"}
function Fight.person(part)
	local model=part:FindFirstAncestorOfClass("Model")
	while model and model:IsA("Model") and not model:IsA("WorldRoot") do
		if model:FindFirstChildOfClass("Humanoid") then return model end
		for _,name in Fight.PEOPLE do if model:GetAttribute(name)~=nil then return model end end
		model=model.Parent and model.Parent:FindFirstAncestorOfClass("Model") or (model.Parent and model.Parent:IsA("Model") and model.Parent or nil)
	end
	return nil
end
local folkFX=nil
function Fight.folk()
	if folkFX==nil then local ok,m=pcall(function() return require(script.Parent.KonohaFolkFX) end);folkFX=if ok then m else false end
	return folkFX or nil
end

local function kitDef()
	local kit=Players.LocalPlayer:GetAttribute("NinjaKit")
	if type(kit)~="string" then return nil end
	local ok,Fighters=pcall(function() return require(Shared.Fighters) end)
	local def=ok and Fighters[kit]
	return if type(def)=="table" then def else nil
end

-- A press waits this long for the blow before it (s).
Fight.QUEUE=.4
-- A move pressed: played now on his body, asked of the server.
function Fight:press(name)
	if not self:live() then return end
	local now=os.clock()
	local character=Players.LocalPlayer.Character
	local hum=character and character:FindFirstChildOfClass("Humanoid")
	local root=character and character:FindFirstChild("HumanoidRootPart")
	if not hum or not root then return end
	local airborne=hum.FloorMaterial==Enum.Material.Air
	local move=name
	if name=="Light" then
		if airborne then move="Air"
		else
			-- (25/12) hammered: the blow under way lands first, this one waits for it (Fight:step)
			if now<(self.lightUntil or 0) then self.queued=now;return end
			local order=Rules.string(kitDef())
			local n=Rules.chain(self.lastLight,self.lastLightAt,now,#order,self.lightHold)
			move=order[n]
			self.lastLight,self.lastLightAt=n,now
		end
	end
	local spec=Rules.blow(move,kitDef())
	if not spec then return end
	if spec.dash and airborne and self.airDashUsed then return end
	-- (the client keeps the server's gap: a press too soon is not shown either)
	self.grants=self.grants or {}
	if not Rules.grant(self.grants,move,now) then return end
	self.queued=nil
	self.lightHold=spec.hold;self.lightUntil=if spec.hold then now+spec.hold else nil
	-- the blow goes where he looks (the camera), not where he walked; to the
	-- body or dummy right there when one is near that way (Rules.aim)
	local step=nil
	if spec.contact then
		-- (25/12) running, the blow goes the way he runs: with a trackpad his lens
		-- looks somewhere else
		local look=if hum.MoveDirection.Magnitude>.3 then hum.MoveDirection else workspace.CurrentCamera.CFrame.LookVector
		local dir,gap=Rules.aim(root.Position,look,Fight.targets(character,root.Position),Rules.STEP_REACH)
		if dir then root.CFrame=CFrame.lookAt(root.Position,root.Position+dir) end
		self.slowUntil=now+(spec.slow or 0)
		-- (25/12, François: « déclencher un combat en patatant quelqu'un ») a step in
		-- when he is a little far: the blow reaches him
		local far=dir and gap and Rules.step(gap,spec)
		if far then step=far;self.dashVelocity=dir*(far/spec.contact);self.dashUntil=now+spec.contact*.96 end
		self:meetFolk(character,root,spec,now)
	end
	if spec.dash then
		-- (19/12, passe 5, Ninja Time's dash: one in the air) in the air, one
		-- dash until he lands (Fight.dashAllowed)
		if not Fight.dashAllowed(self,airborne) then return end
		local dir=hum.MoveDirection
		if dir.Magnitude<.1 then dir=root.CFrame.LookVector end
		dir=Vector3.new(dir.X,0,dir.Z)
		if dir.Magnitude>.05 then
			dir=dir.Unit
			self.dashVelocity=dir*spec.dash
			self.dashUntil=now+(spec.dashTime or .15)
			root.CFrame=CFrame.lookAt(root.Position,root.Position+dir)
		end
	end
	self.act,self.actAt=spec.clip,now
	-- (Client/InkStreet: the moves he has done, for the lesson)
	self.done[name]=true
	local r=remote("HubAct")
	-- the way he turned goes with it, and how far he steps in (the server's
	-- contact may come before either reaches it)
	if r then r:FireServer(move,root.CFrame.LookVector,step) end
end

-- The villagers this blow meets, at its contact (Client/KonohaFolkFX): they are on
-- this screen only. Beaten on, the server is told: somebody steps in for them.
function Fight:meetFolk(character,root,spec,pressed)
	task.delay(spec.contact,function()
		if not root.Parent or not self:live() then return end
		local folk=Fight.folk()
		if not folk then return end
		local cf,size=Rules.box(root.CFrame,spec)
		local struck,hits=folk.strike(cf,size,root.Position,os.clock())
		if not struck then return end
		Fight.impact({at=struck.root.Position+Vector3.new(0,.6,0),kind="hit",heavy=spec.kind=="Heavy"})
		if hits>=folk.STRUCK.HITS then
			table.clear(folk.hits)
			local r=remote("HubAct")
			-- (his blow seen through before the duel takes the screen)
			if r then task.delay(.25,function() r:FireServer("Folk") end) end
		end
	end)
end

-- (pure) Whether a dash may start: on the ground always (within its gap), in
-- the air once until he lands (HubFight.step gives it back on the ground).
function Fight.dashAllowed(self,airborne)
	if not airborne then return true end
	if self.airDashUsed then return false end
	self.airDashUsed=true
	return true
end

-- One frame (Client/HubMove, after the walk set his speed): the slow of a
-- blow, the guard's walk, the dash. Returns the clip to play and when it
-- began (Client/HubBody), or nil.
function Fight:step(dt,hum,root)
	local now=os.clock()
	if hum and hum.FloorMaterial~=Enum.Material.Air then self.airDashUsed=false end
	-- (25/12) the light he pressed during the one before, now that it is through
	if self.queued and now>=(self.lightUntil or 0) then
		local fresh=now-self.queued<Fight.QUEUE
		self.queued=nil
		if fresh and not self.guard and not self.charging then self:press("Light") end
	end
	if hum then
		if self.guard then hum.WalkSpeed=math.min(hum.WalkSpeed,Rules.GUARD_SPEED)
		elseif now<self.slowUntil then hum.WalkSpeed=math.min(hum.WalkSpeed,Rules.SLOW_SPEED) end
	end
	if root and self.dashVelocity and now<self.dashUntil then
		local v=root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity=Vector3.new(self.dashVelocity.X,math.max(v.Y,-2),self.dashVelocity.Z)
	elseif self.dashVelocity and now>=self.dashUntil then
		self.dashVelocity=nil
	end
	if self.guard then return "Guard",nil end
	if self.charging then
		if not self:live() then self:charge(false) else
			if hum then hum.WalkSpeed=math.min(hum.WalkSpeed,Rules.CHARGE_SPEED) end
			self:chargeMark(root)
			return "Charge",nil
		end
	end
	if self.techAt and self.techMoves and now-self.techAt<Fight.TECH_SHOW then return self.techMoves,self.techAt end
	return self.act,self.actAt
end

-- ------------------------------------------------------- his techniques
-- (19/12, passe commune 5, DEC-057, HUB-002; François: « le kit à tout
-- moment ») Keys 1 to 4: his kit's four techniques (Shared/HubFight.tech);
-- Z held (the pad's L2): his chakra charged. His body plays the technique at
-- once (its clips, Client/HubBody), the server grants it at its cooldown and
-- for its chakra (Server/HubFight.technique). A rush ("dash") carries him
-- onto what he aims at. The DESIGN's buttons call Fight.current:technique(i)
-- and :charge(on); their state is Fight.current:techs().
Fight.TECH_KEYS={[Enum.KeyCode.One]=1,[Enum.KeyCode.Two]=2,[Enum.KeyCode.Three]=3,[Enum.KeyCode.Four]=4}
-- (24/12, DEC-070) the pad's, as in the duel (Shared/Controls: R1 held + a face
-- button): there was no jutsu in the street with a pad, and R1 opened the duels
Fight.PAD_TECH={ButtonX=1,ButtonY=2,ButtonB=3,ButtonA=4}
-- (pure) What a pad's button does in the street: "tech" and its number, "talk" (someone
-- to talk to is there: the prompt has □), or the blow's name; nil: nothing of ours.
function Fight.padAct(key,modifier,prompt)
	local tech=Fight.PAD_TECH[key.Name]
	if modifier and tech then return "tech",tech end
	if key==Enum.KeyCode.ButtonX then return if prompt then "talk" else "Light" end
	if key==Enum.KeyCode.ButtonY then return "Heavy" end
	if key==Enum.KeyCode.ButtonB then return "Dodge" end
	return nil
end
Fight.TECH_SHOW=3          -- a technique's clips play this long at most
Fight.TECH_AIM=26          -- a rush turns to a body within this reach

-- (pure) What a technique shows on his screen: ready, or how long until, and
-- whether his chakra pays it. `cools`: {[move]=when it was used}.
-- `shut`: not learned yet (Rules.isShut): its padlock, and nothing goes off.
function Fight.techState(spec,cools,now,chakra,shut)
	if not spec then return nil end
	if shut then return {move=spec.move,id=spec.id,name=spec.name,kind=spec.kind,cost=spec.cost,left=0,paid=true,ready=false,locked=true} end
	local used=cools[spec.move]
	local left=if used then math.max(0,spec.gap-(now-used)) else 0
	return {move=spec.move,id=spec.id,name=spec.name,kind=spec.kind,cost=spec.cost,left=left,paid=(chakra or 0)>=spec.cost,ready=left<=0 and (chakra or 0)>=spec.cost}
end
-- His four techniques now (for the DESIGN's slots).
function Fight:techs()
	local def=kitDef()
	local out={}
	if not def then return out end
	local chakra=Players.LocalPlayer:GetAttribute("NinjaStreetChakra")
	local shut=Players.LocalPlayer:GetAttribute("NinjaShut")
	for i=1,4 do
		local spec=Rules.tech(def,i)
		if spec then out[i]=Fight.techState(spec,self.grants or {},os.clock(),if chakra==nil then math.huge else chakra,Rules.isShut(shut,spec.id)) end
	end
	return out
end
-- (pure) What a technique not learned yet says when he presses it. `word`: UI.lockWord's.
function Fight.shutWord(word)
	local level=string.match(word or "","^LEVEL (%d+)$")
	return if level then "Level "..level.." opens it on your tree" else "Learn it on your tree"
end
-- A word on his screen when a technique cannot go (no chakra yet, cooling down).
function Fight:tell(text,title)
	local now=os.clock()
	if now-(self.toldAt or -10)<1.5 then return end
	self.toldAt=now
	title=title or "CHAKRA"
	-- (DESIGN 19/12, passe 5) over his seals (Client/InkStreet), not a notification
	local okS,InkStreet=pcall(function() return require(script.Parent.InkStreet) end)
	if okS and InkStreet.current then InkStreet.current:say(title,text);return end
	pcall(function() game:GetService("StarterGui"):SetCore("SendNotification",{Title=title,Text=text,Duration=2}) end)
end
function Fight:technique(i)
	if not self:live() then return false end
	pcall(function() local S=require(script.Parent.InkStreet);if S.current then S.current:used() end end)
	local def=kitDef()
	local spec=def and Rules.tech(def,i)
	if not spec then return false end
	local character=Players.LocalPlayer.Character
	local hum=character and character:FindFirstChildOfClass("Humanoid")
	local root=character and character:FindFirstChild("HumanoidRootPart")
	if not hum or not root then return false end
	local now=os.clock()
	-- (25/12) not learned yet: it says so, as its card does in a duel
	if Rules.isShut(Players.LocalPlayer:GetAttribute("NinjaShut"),spec.id) then
		local okW,word=pcall(function() local UI=require(script.Parent.UI);return UI.lockWord(Players.LocalPlayer:GetAttribute("NinjaKit"),spec.id,UI.mastery()) end)
		self:tell(Fight.shutWord(if okW then word else nil),spec.name)
		return false
	end
	local chakra=Players.LocalPlayer:GetAttribute("NinjaStreetChakra")
	if chakra~=nil and chakra<spec.cost then
		local pad=string.sub(UIS:GetLastInputType().Name,1,7)=="Gamepad"
		self:tell("Not enough chakra: hold "..(if pad then Controls.padText("L2") elseif UIS.TouchEnabled and not UIS.KeyboardEnabled then "CHAKRA" else Controls.KeyLabel.Chakra).." to charge it");return false
	end
	self.grants=self.grants or {}
	if not Rules.grant(self.grants,spec.move,now,spec) then return false end
	if self.charging then self:charge(false) end
	-- where he looks; a rush turns to the body in its reach
	local look=workspace.CurrentCamera.CFrame.LookVector
	local reach=if spec.kind=="dash" then math.max(spec.dash or 0,Fight.TECH_AIM) else Rules.AIM_REACH
	local targets=Fight.targets(character,root.Position)
	if spec.kind=="dash" then
		local params=OverlapParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={character}
		targets={}
		for _,part in workspace:GetPartBoundsInRadius(root.Position,reach,params) do
			local model=part:FindFirstAncestorOfClass("Model")
			local h=model and model:FindFirstChildOfClass("Humanoid")
			local r=h and model:FindFirstChild("HumanoidRootPart")
			if part.Name=="Dummy" then table.insert(targets,part.Position) elseif r then table.insert(targets,r.Position) end
		end
	end
	local saved=Rules.AIM_REACH
	Rules.AIM_REACH=reach
	local dir=Rules.aim(root.Position,look,targets)
	Rules.AIM_REACH=saved
	if dir then root.CFrame=CFrame.lookAt(root.Position,root.Position+dir) end
	if spec.kind=="dash" and dir then
		self.dashVelocity=dir*(spec.dash/spec.dashTime)
		self.dashUntil=now+spec.dashTime
	end
	self.slowUntil=now+(spec.slow or 0)
	self.techMoves,self.techAt=spec.moves,now
	self.done.Tech=true
	local r=remote("HubAct")
	if r then r:FireServer(spec.move,root.CFrame.LookVector) end
	return true
end
-- Z held: his chakra charged (Server/HubFight.charge).
function Fight:charge(on)
	if on and not self:live() then return end
	if (self.charging==true)==(on==true) then return end
	self.charging=on==true
	if self.charging then self.done.Charge=true end
	pcall(function() local S=require(script.Parent.InkStreet);if S.current then S.current:used() end end)
	if not self.charging then self:chargeMark(nil) end
	local r=remote("HubAct")
	if r then r:FireServer(if self.charging then "ChargeOn" else "ChargeOff") end
end
-- The chakra rising round his feet while he charges (this screen; the
-- others see his pose; the ANIMATEUR's aura to come).
-- (DESIGN 19/12, passe 5) drawn by Client/InkMarks: his chakra's ring
-- painted on the ground; the plain disc below only if it cannot load.
local okMarks,InkMarks=pcall(function() return require(script.Parent.InkMarks) end)
function Fight:chargeMark(root)
	if okMarks and InkMarks and pcall(InkMarks.charge,root) then return end
	if not root then
		if self.ring then self.ring.Parent=nil end
		return
	end
	if not self.ring then
		local ring=Instance.new("Part")
		ring.Name="NinjaChargeRing";ring.Shape=Enum.PartType.Cylinder;ring.Material=Enum.Material.Neon
		ring.Anchored=true;ring.CanCollide=false;ring.CanQuery=false;ring.CanTouch=false;ring.CastShadow=false
		ring.Color=Color3.fromRGB(110,200,255)
		self.ring=ring
	end
	local t=os.clock()
	local pulse=1+.15*math.sin(t*14)
	self.ring.Size=Vector3.new(.12,5.5*pulse,5.5*pulse)
	self.ring.Transparency=.35+.2*math.sin(t*7)
	self.ring.CFrame=CFrame.new(root.Position-Vector3.new(0,2.9,0))*CFrame.Angles(0,0,math.pi/2)
	self.ring.Parent=workspace.CurrentCamera
end

-- The blows that land, for everyone near: the flash and the sound.
-- (27/11, OUTILLEUR passe 3, tools/sounds: the light blow lost under
-- Konoha's music, the challenge a half-second whoosh that was never played,
-- a crate's break a 5 s rock slide; measured again in Studio 27/11 at volume
-- 1: the duel's own hit 296 peak, Wood Break 379, the Kyoso taiko 319, the
-- old punch 132.) The light blow is the duel's own hit; the challenge is a
-- taiko stinger (APM, Roblox's library); a crate snaps like wood, a lantern
-- like stone. Volumes: what plays under the street's music (crest ~69).
Fight.SOUNDS={
	hit={id="rbxassetid://8595980577",volume=.4},
	heavy={id="rbxassetid://9117969717",volume=.5},
	wood={id="rbxassetid://9120801590",volume=.5},
	stone={id="rbxassetid://9118588165",volume=.5},
	challenge={id="rbxassetid://9046419161",volume=.45},
}
local SOUNDS=Fight.SOUNDS
-- (pure) Which sound a landed blow plays: its kind (Server/HubFight's tell),
-- whether heavy, and the material the server named.
function Fight.soundOf(kind,heavy,material)
	if kind=="challenge" then return "challenge" end
	local what=if kind=="worldbreak" or kind=="world" then material else kind
	if what=="wood" then return "wood" end
	if what=="stone" or what=="earth" or what=="brittle" or what=="metal" then return "stone" end
	return if heavy then "heavy" else "hit"
end
-- (pure) The flash's weight. A prop's break is its splinters, not a crater
-- in the ground under it (seen by the OUTILLEUR 26/11: green slabs of the
-- plaza's grass around a broken crate).
function Fight.weightOf(kind,heavy)
	if kind=="tech" then return if heavy then "heavy" else "medium" end
	if kind=="worldbreak" or heavy then return "heavy" end
	if kind=="challenge" then return "medium" end
	return "light"
end
-- (19/12) a technique's flash takes its element's colour (chakra blue else)
Fight.TINTS={Fire=Color3.fromRGB(255,140,60),Lightning=Color3.fromRGB(170,215,255),Wind=Color3.fromRGB(200,245,220),
	Water=Color3.fromRGB(90,160,255),Earth=Color3.fromRGB(214,180,120)}
function Fight.tint(element)
	return Fight.TINTS[element or ""] or Color3.fromRGB(110,200,255)
end
-- A prop's break: its pieces fly off it (wood: planks; stone: chips).
local function splinters(at,material)
	local wood=material=="wood"
	local tone=if wood then Color3.fromRGB(150,112,72) else Color3.fromRGB(150,144,132)
	local Debris=game:GetService("Debris")
	local Tween=game:GetService("TweenService")
	for k=1,9 do
		local p=Instance.new("Part")
		p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
		p.Size=if wood then Vector3.new(.22,.3,.9+math.random()*1.1) else Vector3.new(.5,.4,.45)
		p.Material=if wood then Enum.Material.Wood else Enum.Material.Slate
		p.Color=tone:Lerp(Color3.new(0,0,0),math.random()*.25)
		local a=(k/9)*math.pi*2+math.random()*.5
		local fly=Vector3.new(math.cos(a),.7+math.random()*.8,math.sin(a)).Unit
		p.CFrame=CFrame.new(at+Vector3.new(0,1,0))*CFrame.Angles(math.random()*6,math.random()*6,0)
		p.Parent=workspace
		Tween:Create(p,TweenInfo.new(.55,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
			{CFrame=p.CFrame*CFrame.Angles(math.random()*4,math.random()*4,0)+fly*(4+math.random()*4)+Vector3.new(0,-1.5,0),Transparency=1}):Play()
		Debris:AddItem(p,.6)
	end
end
function Fight.impact(payload)
	if type(payload)~="table" or typeof(payload.at)~="Vector3" then return end
	local at=payload.at
	local kind=payload.kind
	-- (STORY-001) a word to him alone (the Ōtsutsuki not open yet, his place
	-- taken): no flash, no sound
	if kind=="say" then
		-- (31/12) from someone who is there: his own page (Client/StoryScene)
		local okT,Story=pcall(function() return require(script.Parent.StoryScene) end)
		if okT and Story.current and type(payload.text)=="string" then
			local told,said=pcall(Story.current.answer,Story.current,tostring(payload.title or ""),payload.text)
			if told and said then return end
		end
		-- (DESIGN 19/12, passe 5) the street's words (a training post's count)
		-- over his seals (Client/InkStreet), not a notification
		local okS,InkStreet=pcall(function() return require(script.Parent.InkStreet) end)
		if okS and InkStreet.current and type(payload.text)=="string" then
			InkStreet.current:say(tostring(payload.title or ""),payload.text,4)
			return
		end
		if type(payload.text)=="string" then
			pcall(function() game:GetService("StarterGui"):SetCore("SendNotification",{Title=tostring(payload.title or ""),Text=payload.text,Duration=5}) end)
		end
		return
	end
	local heavy=payload.heavy==true
	pcall(function()
		local VfxHit=require(script.Parent.VfxHit)
		local me=Players.LocalPlayer.Character
		VfxHit.hit(Fight.weightOf(kind,heavy),at,{dir=Vector3.xAxis,ignore={me},tint=if kind=="tech" then Fight.tint(payload.element) else nil})
	end)
	if kind=="worldbreak" then pcall(splinters,at,payload.material) end
	pcall(function()
		local snd=SOUNDS[Fight.soundOf(kind,heavy,payload.material)]
		local anchor=Instance.new("Part")
		anchor.Anchored=true;anchor.CanCollide=false;anchor.CanQuery=false;anchor.CanTouch=false;anchor.Transparency=1
		anchor.Size=Vector3.new(.2,.2,.2);anchor.CFrame=CFrame.new(at);anchor.Parent=workspace
		local s=Instance.new("Sound");s.SoundId=snd.id;s.Volume=snd.volume;s.RollOffMaxDistance=140;s.RollOffMinDistance=10
		s.PlaybackSpeed=if kind=="challenge" then 1 else .95+math.random()*.1
		s.Parent=anchor;s:Play()
		game:GetService("Debris"):AddItem(anchor,4)
	end)
	-- a challenge: the two players are told (who struck whom)
	if kind=="challenge" then
		local me=Players.LocalPlayer
		local by=payload.by and Players:GetPlayerByUserId(payload.by)
		-- (DESIGN 26/11, passe 3) CHALLENGE! stamped over the other, the prompt to hit back
		local to=payload.to and Players:GetPlayerByUserId(payload.to)
		pcall(function()
			local Mark=require(script.Parent.ChallengeMark)
			if me and payload.to==me.UserId and by then Mark.show(true,by)
			elseif me and payload.by==me.UserId and to then Mark.show(false,to) end
		end)
	end
end

-- The keys (bound once).
-- The guard held (F, L1, a phone's seal), let go.
function Fight:holdGuard(on)
	if on then
		if not self:live() then return end
		self.guard=true;self.act,self.actAt="Guard",os.clock()
		local r=remote("HubAct");if r then r:FireServer("Guard") end
	else
		self.guard=false
		if self.act=="Guard" then self.act=nil end
	end
end
function Fight:bind()
	if self.bound then return end
	self.bound=true
	-- (24/12) someone to talk to: □ is his, not a blow in his face
	local prompts=0
	pcall(function()
		local PPS=game:GetService("ProximityPromptService")
		PPS.PromptShown:Connect(function() prompts+=1 end)
		PPS.PromptHidden:Connect(function() prompts=math.max(0,prompts-1) end)
	end)
	local function modifier() return UIS:IsGamepadButtonDown(Enum.UserInputType.Gamepad1,Controls.Gamepad.Modifier) end
	-- R1 + × is the fourth jutsu, not a jump: taken before Roblox's own controls
	pcall(function()
		game:GetService("ContextActionService"):BindActionAtPriority("NinjaPadJutsu4",function(_,state)
			if state~=Enum.UserInputState.Begin or not modifier() or not self:live() then return Enum.ContextActionResult.Pass end
			self:technique(4)
			return Enum.ContextActionResult.Sink
		end,false,3000,Enum.KeyCode.ButtonA)
	end)
	UIS.InputBegan:Connect(function(input,processed)
		if processed then return end
		local t,k=input.UserInputType,input.KeyCode
		local act,number=Fight.padAct(k,modifier(),prompts>0)
		if act=="tech" then if number~=4 then self:technique(number) end
		elseif act=="talk" then return
		elseif act then self:press(act)
		elseif t==Enum.UserInputType.MouseButton1 then self:press("Light")
		elseif t==Enum.UserInputType.MouseButton2 then self.rmbAt=os.clock();self.rmbFrom=UIS:GetMouseLocation()
		elseif k==Enum.KeyCode.Q then self:press("Dodge")
		elseif k==Enum.KeyCode.F or k==Enum.KeyCode.ButtonL1 then
			self:holdGuard(true)
		elseif Fight.TECH_KEYS[k] then self:technique(Fight.TECH_KEYS[k])
		elseif k==Enum.KeyCode.Z or k==Enum.KeyCode.ButtonL2 then self:charge(true)
		end
	end)
	UIS.InputEnded:Connect(function(input)
		local t,k=input.UserInputType,input.KeyCode
		if t==Enum.UserInputType.MouseButton2 and self.rmbAt then
			local held=os.clock()-self.rmbAt
			local moved=(UIS:GetMouseLocation()-(self.rmbFrom or UIS:GetMouseLocation())).Magnitude
			self.rmbAt=nil
			if held<=Fight.TAP and moved<=Fight.TAP_MOVE then self:press("Heavy") end
		elseif k==Enum.KeyCode.F or k==Enum.KeyCode.ButtonL1 then
			self:holdGuard(false)
		elseif k==Enum.KeyCode.Z or k==Enum.KeyCode.ButtonL2 then self:charge(false)
		end
	end)
	task.spawn(function()
		local r=Shared:WaitForChild("HubImpact",30)
		if r then r.OnClientEvent:Connect(Fight.impact) end
	end)
end

return Fight
