-- The things to do alone in Konoha, on screen and in the world (21/11, étape 3
-- DEV 4, DEC-047). The server runs them (Server/SoloPlay, Shared/Solo); this
-- draws what the player needs while he does them, in the manga page's ink:
--   * the prompts: the race's post, the targets' mark, a challenger's
--     ACCEPT (they send SoloRace, SoloTargets, SoloChallenge);
--   * the race: the next ring on its roof (a column of light seen from the
--     street, a halo on the roof, its number), the one after it dimmer; the
--     clock, the ring count, the countdown;
--   * the targets: the boards he hit hidden for him, the clock, hits and
--     misses; the throw (R, R2, the mouse's click, THROW on a phone) aimed
--     where he points, the kunai seen flying;
--   * the end: FINISH and the time, NEW BEST, the mastery earned; why a run
--     did not count;
--   * the board of the best times over the race's post; the challenger's line.
-- It reads the player's attributes (SoloPlay's header). Presentation only:
-- every rule is the server's. The DESIGN may restyle any of it.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local PPS=game:GetService("ProximityPromptService")
local TweenService=game:GetService("TweenService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Solo=require(Shared.Solo)
local HubMap=require(Shared.HubMap)
local PlayTexts=require(Shared.PlayTexts)
local SayBubble=require(script.Parent.SayBubble)

local View={}
-- (18/12) the rooftop race's board: 12 x 10 studs, seen within 90 studs
-- (the gate's scene looks at the street from 118 studs)
View.BOARD_STUDS=Vector2.new(12,10)
View.BOARD_REACH=90
View.__index=View
local S=HubMap.Scale or 1
local GLOW=Color3.fromRGB(255,120,48)

-- Why a run did not count, said to him.
-- Why a run gave no time: the CM's words (Shared/PlayTexts.RaceEnds, 21/11).
View.FAIL=PlayTexts.RaceEnds
-- The line of an end (pure): {title, line, sub}.
function View.endLines(what,time,best,gain,new)
	if what=="finish" or what=="done" then
		local title=if what=="finish" then "FINISH" else "ALL HIT"
		-- (22/11) the race's medal (Shared/Solo.Race.medals)
		local medal=if what=="finish" and time then Solo.medal(time/100) else nil
		if medal then title=medal.name.."!" end
		local tone=if medal then medal.id else "done"
		local line=Solo.clock(time or 0)
		local sub=if new then "NEW BEST!" elseif best then "BEST "..Solo.clock(best) else ""
		if gain and gain>0 then sub..=(if sub~="" then "   •   " else "").."+"..gain.." XP" end
		return {title=title,line=line,sub=sub,tone=tone}
	elseif what=="won" or what=="lost" then
		local sub=if gain and gain>0 then "+"..gain.." XP" else ""
		return {title=if what=="won" then "CHALLENGE WON" else "CHALLENGE LOST",line="",sub=sub,tone=if what=="won" then "gold" else nil}
	end
	local why=string.match(tostring(what),"^fail:(.+)$")
	return {title="NO TIME",line="",sub=View.FAIL[why or ""] or "TRY AGAIN"}
end

-- (23/12, seen in Studio, a whole race run: « GOLD! » in the red of « NO TIME », as flat)
-- An end's colour: its medal's, the card's cream once done without one; what did not count
-- keeps the red (nil).
View.TONES={gold=Color3.fromRGB(240,190,92),silver=Color3.fromRGB(190,208,224),bronze=Color3.fromRGB(222,148,98),done=Color3.fromRGB(242,237,228)}

-- (pure) What to do now in `kind` ("race", "targets"), `done` rings or boards
-- behind him, on `input` ("touch", "pad", anything else: the keyboard).
function View.howTo(kind,done,input)
	if done>0 then return nil end
	if kind=="targets" then
		return if input=="touch" then "LOOK AT A BOARD  •  THROW" elseif input=="pad" then "LOOK AT A BOARD  •  R2" else "CLICK A BOARD TO THROW A KUNAI"
	elseif kind=="race" then return "RUN THROUGH THE LIT RING, OVER THE ROOFS" end
	return nil
end

function View.new(kit,gui,send,walking)
	local self=setmetatable({kit=kit,gui=gui,send=send,walking=walking or function() return true end,rings={},serial=nil,hidden={},bubbles={}},View)
	local M=kit.MANGA
	self.M=M
	-- the clock: an ink case at the top, the page's paper text
	-- (23/12, the playtest F160: the black case covered the top of the screen)
	-- slimmer; the district's name and the goal wait while it runs (InkHud.show)
	local case=kit.frame(gui,UDim2.new(.5,-140,0,12),UDim2.fromOffset(280,88),M.ink,.08)
	case.Name="SoloClock";case.Visible=false;case.ZIndex=40
	kit.create("UIStroke",case,{Color=M.paper,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	local brush=kit.frame(case,UDim2.fromOffset(18,-4),UDim2.new(.32,0,0,8),M.red,0);brush.Rotation=-1;brush.ZIndex=41
	self.what=kit.text(case,"",UDim2.fromOffset(12,7),UDim2.new(1,-24,0,18),15,M.redSoft,kit.STRONG_FONT or kit.BODY_FONT,Enum.TextXAlignment.Center);self.what.ZIndex=41
	self.clock=kit.text(case,"0:00.00",UDim2.fromOffset(12,22),UDim2.new(1,-24,0,42),38,M.paper,kit.TITLE_FONT,Enum.TextXAlignment.Center);self.clock.ZIndex=41
	self.count=kit.text(case,"",UDim2.fromOffset(12,63),UDim2.new(1,-24,0,20),16,M.cream,kit.BODY_FONT,Enum.TextXAlignment.Center);self.count.ZIndex=41
	self.case=case
	-- the countdown, big, under the clock (23/12, F161: it sat on his ninja's head)
	self.go=kit.text(gui,"",UDim2.new(.5,-150,0,136),UDim2.fromOffset(300,120),104,M.paper,kit.TITLE_FONT,Enum.TextXAlignment.Center)
	self.go.Visible=false;self.go.ZIndex=42
	kit.create("UIStroke",self.go,{Color=M.ink,Thickness=6,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	-- the end: a red stamp on a paper case
	local stamp=kit.frame(gui,UDim2.new(.5,-230,.24,0),UDim2.fromOffset(460,170),M.paper,0)
	stamp.Visible=false;stamp.ZIndex=44;stamp.Rotation=-2
	kit.create("UIStroke",stamp,{Color=M.ink,Thickness=5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.stampTitle=kit.text(stamp,"",UDim2.fromOffset(16,10),UDim2.new(1,-32,0,56),52,M.red,kit.TITLE_FONT,Enum.TextXAlignment.Center);self.stampTitle.ZIndex=45
	self.stampLine=kit.text(stamp,"",UDim2.fromOffset(16,66),UDim2.new(1,-32,0,50),44,M.ink,kit.TITLE_FONT,Enum.TextXAlignment.Center);self.stampLine.ZIndex=45
	self.stampSub=kit.text(stamp,"",UDim2.fromOffset(16,118),UDim2.new(1,-32,0,40),22,M.brown or M.ink,kit.STRONG_FONT or kit.BODY_FONT,Enum.TextXAlignment.Center);self.stampSub.ZIndex=45
	-- (its colour comes by the brush stroke too, on the card's top edge)
	local stroke=kit.frame(stamp,UDim2.new(.5,-70,0,-5),UDim2.fromOffset(140,9),M.red,0);stroke.Rotation=1;stroke.ZIndex=46
	self.stampStroke=stroke
	self.stamp=stamp;self.stampScale=kit.create("UIScale",stamp,{Scale=1})
	-- (23/12, the playtest: nothing said how a kunai is thrown) what to do,
	-- under the clock, until he has done it once
	self.how=kit.text(gui,"",UDim2.new(.5,-260,0,106),UDim2.fromOffset(520,30),20,M.paper,kit.STRONG_FONT or kit.BODY_FONT,Enum.TextXAlignment.Center)
	self.how.Visible=false;self.how.ZIndex=41
	kit.create("UIStroke",self.how,{Color=M.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	-- the crosshair and THROW (a phone, a pad) while the targets run
	self.cross=kit.text(gui,"+",UDim2.new(.5,-20,.5,-24),UDim2.fromOffset(40,40),40,M.paper,kit.TITLE_FONT,Enum.TextXAlignment.Center)
	self.cross.Visible=false;self.cross.ZIndex=40
	kit.create("UIStroke",self.cross,{Color=M.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	self.throwButton=kit.button(gui,"THROW",UDim2.new(1,-190,1,-250),UDim2.fromOffset(150,72),function() self:throw(nil) end,M.red)
	self.throwButton.Visible=false;self.throwButton.ZIndex=40;self.throwButton.TextColor3=M.paper
	if require(script.Parent.StreetInk).on() then
		local ok,err=pcall(self.ink,self,brush,stroke)
		if not ok then warn("[SoloView] "..tostring(err)) end
	end
	return self
end
-- (31/12, François: no old menu style beside the new one) The same things at the same places while the DESIGN's screens are on: the
-- clock on a brush of night, the end on a piece of linen, the street's own letters (Client/StreetInk).
function View:ink(brush,stroke)
	local Street=require(script.Parent.StreetInk)
	local I=require(script.Parent.Ink)
	local C=I.C
	self.said=Street.say
	Street.night(self.case,58);brush.Visible=false
	Street.word(self.what,{16,"half",C.haze,false});Street.word(self.clock,{34,"strong",C.ivory,false});Street.word(self.count,{16,"half",C.ivory,false})
	Street.word(self.go,{84,"strong",C.ivory,5});Street.word(self.how,{20,"half",C.ivory,3});Street.word(self.cross,{36,"half",C.ivory,2.5})
	self.cloth=Street.linen(self.stamp);stroke.Visible=false
	Street.word(self.stampTitle,{34,"strong",C.ink,false});Street.word(self.stampLine,{44,"strong",C.ink,false});Street.word(self.stampSub,{19,"half",C.soft or C.ink,false})
	self.underTitle=I.shape(self.stamp,"trait",C.red,{Name="Under",AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,56),Size=UDim2.fromOffset(150,12),ZIndex=45})
	-- his thumb's: the red of every page
	local b=self.throwButton
	b.BackgroundTransparency=1;b:SetAttribute("OwnColors",true);b.Text=""
	for _,d in b:GetChildren() do if d:IsA("UIStroke") or d:IsA("UICorner") then d:Destroy() end end
	I.shape(b,"trait",C.red,{Name="Red",Size=UDim2.fromScale(1,1),ZIndex=40})
	Street.word(self.kit.text(b,"Throw",UDim2.fromScale(0,0),UDim2.fromScale(.92,1),23,C.ivory,self.kit.TITLE_FONT,Enum.TextXAlignment.Center),{23,"strong",Color3.new(1,1,1),false}).ZIndex=41
end
-- What is said, as this screen writes it.
function View:words(t:string):string return if self.said then self.said(t) else t end

-- ------------------------------------------------------------------ the world
local function neon(parent,name,size,cf,color,transparency)
	local p=Instance.new("Part")
	p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=Enum.Material.Neon;p.Transparency=transparency or 0
	p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
	p.Parent=parent
	return p
end
function View:folder()
	if self.world and self.world.Parent then return self.world end
	local f=Instance.new("Folder");f.Name="NinjaSoloView";f.Parent=workspace
	self.world=f
	return f
end
-- A ring of the race: a column of light, a halo of sixteen strokes on the
-- roof, its number. `dim`: the one after the next.
function View:buildRing(i,dim)
	local at=Solo.ring(i)
	local r=Solo.Race.rings[i]
	local floor=Solo.world(r[1],r[2],r[3])
	local m=Instance.new("Model");m.Name="Ring"..i;m.Parent=self:folder()
	local alpha=if dim then .78 else .35
	neon(m,"Column",Vector3.new(90,1.6,1.6),CFrame.new(floor+Vector3.new(0,45,0))*CFrame.Angles(0,0,math.pi/2),GLOW,alpha+.15)
	local radius=Solo.Race.radius*S*.8
	local strokes={}
	for k=1,16 do
		local a=k/16*math.pi*2
		local p=neon(m,"Halo",Vector3.new(2.2,.3,.5),CFrame.new(at+Vector3.new(math.cos(a)*radius,0,math.sin(a)*radius))*CFrame.Angles(0,-a+math.pi/2,0),GLOW,alpha)
		table.insert(strokes,{part=p,a=a})
	end
	local holder=neon(m,"Number",Vector3.new(.2,.2,.2),CFrame.new(at+Vector3.new(0,6,0)),GLOW,1)
	local bill=Instance.new("BillboardGui");bill.Size=UDim2.fromOffset(90,90);bill.AlwaysOnTop=not dim;bill.LightInfluence=0;bill.MaxDistance=900
	bill.Parent=holder
	local label=self.kit.text(bill,tostring(i),UDim2.fromScale(0,0),UDim2.fromScale(1,1),if dim then 34 else 56,self.M.paper,self.kit.TITLE_FONT,Enum.TextXAlignment.Center)
	label.TextTransparency=if dim then .4 else 0
	self.kit.create("UIStroke",label,{Color=self.M.ink,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	if self.said then local C=require(script.Parent.Ink).C;require(script.Parent.StreetInk).word(label,{if dim then 30 else 48,"strong",C.ivory,4}) end
	return {model=m,strokes=strokes,at=at,radius=radius}
end
function View:showRings(next)
	local want={}
	if next and Solo.Race.rings[next] then want[next]=false end
	if next and Solo.Race.rings[next+1] then want[next+1]=true end
	for i,ring in self.rings do
		if want[i]==nil or ring.dim~=want[i] then pcall(function() ring.model:Destroy() end);self.rings[i]=nil end
	end
	for i,dim in want do
		if not self.rings[i] then local ring=self:buildRing(i,dim);ring.dim=dim;self.rings[i]=ring end
	end
end
-- The boards he hit, hidden for him only (the others still see them up).
-- (25/12, the profiler: .7 ms of every frame, the whole village searched for them)
-- found once, looked for again once a second while they are not there.
function View:targets(now)
	local t=self.targetsAt
	if t and t.Parent then return t end
	if now<(self.targetsNext or 0) then return nil end
	self.targetsNext=now+1
	local hub=workspace:FindFirstChild("NinjaDuelHub")
	self.targetsAt=hub and hub:FindFirstChild("KunaiTargets",true) or nil
	return self.targetsAt
end
function View:boards(up)
	local targets=self:targets(os.clock())
	if not targets then return end
	for i in Solo.Targets.boards do
		local down=up~=nil and string.sub(up,i,i)=="0"
		local board=targets:FindFirstChild("Target"..i)
		if board and self.hidden[i]~=down then
			self.hidden[i]=down
			for _,p in board:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier=if down then 1 else 0 end end
		end
	end
end

-- ------------------------------------------------------------------ the throw
function View:aim(screen)
	local camera=workspace.CurrentCamera
	local character=Players.LocalPlayer.Character
	local root=character and character:FindFirstChild("HumanoidRootPart")
	if not camera or not root then return nil end
	local ray=if screen then camera:ViewportPointToRay(screen.X,screen.Y) else camera:ViewportPointToRay(camera.ViewportSize.X/2,camera.ViewportSize.Y/2)
	local origin=root.Position+Vector3.new(0,1.5,0)
	-- the board the eye points at (the same test as the server's), else far along it
	local up={}
	local raw=Players.LocalPlayer:GetAttribute("NinjaSoloUp") or ""
	for i in Solo.Targets.boards do up[i]=string.sub(raw,i,i)~="0" end
	local i=Solo.hitBoard({up=up},ray.Origin,ray.Direction.Unit)
	local point=if i then Solo.board(i) else ray.Origin+ray.Direction.Unit*80
	return origin,(point-origin).Unit,i
end
function View:throw(screen)
	if Players.LocalPlayer:GetAttribute("NinjaSolo")~="targets" then return end
	local now=os.clock()
	if now-(self.lastThrow or 0)<Solo.Targets.gap then return end
	self.lastThrow=now
	local origin,direction=self:aim(screen)
	if not origin then return end
	self.send("SoloThrow",{toward=direction})
	-- the kunai seen flying (where the server's test will find it)
	pcall(function()
		local up={}
		local raw=Players.LocalPlayer:GetAttribute("NinjaSoloUp") or ""
		for k in Solo.Targets.boards do up[k]=string.sub(raw,k,k)~="0" end
		local _,hit,distance=Solo.hitBoard({up=up},origin,direction)
		local goal=hit or origin+direction*60
		local kunai=neon(self:folder(),"Kunai",Vector3.new(.25,.25,1.6),CFrame.lookAt(origin,goal),Color3.fromRGB(40,40,46),0)
		kunai.Material=Enum.Material.Metal
		local time=math.clamp((distance or 60)/140,.08,.45)
		TweenService:Create(kunai,TweenInfo.new(time,Enum.EasingStyle.Linear),{CFrame=CFrame.lookAt(goal,goal+direction)}):Play()
		game:GetService("Debris"):AddItem(kunai,time+(if hit then 1.2 else .05))
	end)
end

-- ------------------------------------------------------------------ the loop
-- (23/12, seen in Studio on a phone: « NO TIME » over the walker for 4 s, half of it
-- empty) The end's card, from the window's height and whether it has a time to say: its
-- scale, its height, where its last line stands, how long it stays. (pure)
function View.stampFit(height,timed)
	return math.clamp(height/720,.7,1.2),if timed then 170 else 112,if timed then 118 else 64,if timed then 4.5 else 2.6
end
function View:stampShow(lines)
	self.stampTitle.Text=self:words(lines.title);self.stampLine.Text=lines.line;self.stampSub.Text=self:words(lines.sub)
	local timed=lines.line~=""
	self.stampLine.Visible=timed
	local ok,h=pcall(function() return workspace.CurrentCamera.ViewportSize.Y end)
	local scale,tall,sub,stay=View.stampFit(if ok and h then h else 720,timed)
	self.stampScale.Scale=scale
	self.stamp.AnchorPoint=Vector2.new(.5,0);self.stamp.Position=UDim2.fromScale(.5,.2)
	self.stamp.Size=UDim2.fromOffset(460,tall);self.stampSub.Position=UDim2.fromOffset(16,sub)
	-- (the red it was built with, once the ink's skin has passed over it)
	self.stampRed=self.stampRed or self.stampTitle.TextColor3
	local tone=View.TONES[lines.tone or ""]
	-- (on the linen the title is ink: the stroke under it has the medal's colour)
	if self.cloth then
		self.cloth(460,tall);self.underTitle.ImageColor3=if lines.tone=="done" then require(script.Parent.Ink).C.night else tone or require(script.Parent.Ink).C.red
	else self.stampTitle.TextColor3=tone or self.stampRed end
	if self.stampStroke then self.stampStroke.BackgroundColor3=tone or self.M.red end
	self.stamp.Visible=true
	self.stampUntil=os.clock()+stay
	View.cardUntil=self.stampUntil
	if tone then self:cheer(scale,tone) end
end
-- He did it: the card lands with a spring, and the light of a gain bursts at his feet
-- (Client/GainFX; EFFECTS: LOW keeps the card and drops both).
function View:cheer(scale,tone)
	pcall(function()
		if require(script.Parent.VfxKit).calm==true then return end
		self.stampScale.Scale=scale*1.3
		TweenService:Create(self.stampScale,TweenInfo.new(.38,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=scale}):Play()
		local character=Players.LocalPlayer.Character
		require(script.Parent.GainFX).burst(character and character:FindFirstChild("HumanoidRootPart"),tone,1.1)
	end)
end
-- (23/12, seen in Studio: « NO TIME » over the next street's name) the card of an end is
-- still up: the top of the screen is its own, as it was the clock's (HubClient asks)
function View.cardUp(now)
	return (now or os.clock())<(View.cardUntil or 0)
end
function View:frame(dt)
	local me=Players.LocalPlayer
	local kind=me:GetAttribute("NinjaSolo")
	local walking=self.walking()
	local serverNow=workspace:GetServerTimeNow()
	local at=me:GetAttribute("NinjaSoloAt") or serverNow
	-- the end of something done: the stamp, once
	local serial=me:GetAttribute("NinjaSoloSerial")
	if self.serial==nil then self.serial=serial or 0 end
	if serial and serial~=self.serial then
		self.serial=serial
		self.ending=View.endLines(me:GetAttribute("NinjaSoloEnd"),me:GetAttribute("NinjaSoloTime"),me:GetAttribute("NinjaSoloBest"),me:GetAttribute("NinjaSoloGain"),me:GetAttribute("NinjaSoloNew"))
	end
	-- (23/12, the playtest: « CHALLENGE WON » over the duel's own card) once he walks again
	if self.ending and walking then self:stampShow(self.ending);self.ending=nil end
	if self.stamp.Visible and os.clock()>(self.stampUntil or 0) then self.stamp.Visible=false end
	self.case.Visible=kind~=nil and walking
	-- (his own clock runs: the board of the best times over the post, behind it, waits)
	if self.board then self.board.Enabled=kind==nil end
	local left=at-serverNow
	self.go.Visible=kind~=nil and walking and left>-.6
	if self.go.Visible then self.go.Text=if left>0 then tostring(math.ceil(left)) else self:words("GO!") end
	if kind then
		self.clock.Text=Solo.clock(math.max(0,serverNow-at)*100)
		if kind=="race" then
			local next=me:GetAttribute("NinjaSoloNext") or 1
			self.what.Text=self:words("ROOFTOP RACE")
			-- the medal still in reach, under the clock
			local inReach=Solo.medal(math.max(0,serverNow-at))
			self.count.Text=self:words(string.format("RING %d / %d",math.min(next,#Solo.Race.rings),#Solo.Race.rings)
				..(if inReach then string.format("   •   %s %s",inReach.name,Solo.clock(inReach.time*100)) else ""))
			self:showRings(next)
		else
			local up=me:GetAttribute("NinjaSoloUp") or ""
			local _,hit=string.gsub(up,"0","")
			local misses=me:GetAttribute("NinjaSoloMisses") or 0
			self.what.Text=self:words("KUNAI TARGETS")
			self.count.Text=self:words(string.format("HIT %d / %d",hit,#Solo.Targets.boards)..(if misses>0 then string.format("   •   MISSED %d (+%d s)",misses,misses*Solo.Targets.miss) else ""))
			self:showRings(nil)
		end
	else
		self:showRings(nil)
	end
	local how=nil
	if kind and walking then
		local behind=if kind=="race" then (me:GetAttribute("NinjaSoloNext") or 1)-1 else select(2,string.gsub(me:GetAttribute("NinjaSoloUp") or "","0",""))
		how=View.howTo(kind,behind,if UIS.TouchEnabled and not UIS.KeyboardEnabled then "touch" elseif UIS:GetLastInputType()==Enum.UserInputType.Gamepad1 then "pad" else "keys")
	end
	self.how.Visible=how~=nil
	if how then self.how.Text=self:words(how) end
	if kind~="race" then self:boards(if kind=="targets" then me:GetAttribute("NinjaSoloUp") else nil) end
	local throwing=kind=="targets" and walking
	self.cross.Visible=throwing and (UIS.MouseBehavior==Enum.MouseBehavior.LockCenter or UIS.TouchEnabled or UIS.GamepadEnabled)
	self.throwButton.Visible=throwing and UIS.TouchEnabled
	-- the halos turn
	self.spin=(self.spin or 0)+dt*.8
	for _,ring in self.rings do
		for _,s in ring.strokes do
			local a=s.a+self.spin
			s.part.CFrame=CFrame.new(ring.at+Vector3.new(math.cos(a)*ring.radius,math.sin(self.spin*3+s.a)*.4,math.sin(a)*ring.radius))*CFrame.Angles(0,-a+math.pi/2,0)
		end
	end
	self:extras(dt)
end
-- The board of the best times over the race's post, the challenger's line.
function View:extras(dt)
	self.slow=(self.slow or 0)-dt
	if self.slow>0 then return end
	self.slow=2
	local hub=workspace:FindFirstChild("NinjaDuelHub")
	if not hub then return end
	pcall(function()
		-- (26/12, measured in Studio: the whole village searched for its post every two seconds, for good) found once
		local post=self.post
		if not (post and post.Parent) and os.clock()>=(self.postAt or 0) then
			self.postAt=os.clock()+15
			post=hub:FindFirstChild("RooftopRace",true);self.post=post
		end
		local anchor=post and post:FindFirstChild("Anchor")
		if anchor and not self.board then
			-- (18/12, JOUEUR-001, seen in Studio: from the gate, 118 studs away,
			-- a 300 x 250 px white card stood over the street in the Ōtsutsuki's
			-- scene, its title cut by the letterbox) a sign sized in studs,
			-- smaller with the distance like the dare's bubble, seen near the post
			local bill=Instance.new("BillboardGui");bill.Name="SoloBoard";bill.Size=UDim2.fromScale(View.BOARD_STUDS.X,View.BOARD_STUDS.Y);bill.StudsOffset=Vector3.new(0,16,0)
			bill.LightInfluence=0;bill.MaxDistance=View.BOARD_REACH;bill.Parent=anchor
			local page=self.kit.frame(bill,UDim2.fromScale(0,0),UDim2.fromScale(1,1),self.M.paper,0)
			self.kit.create("UIStroke",page,{Color=self.M.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
			local title=self.kit.text(page,"ROOFTOP RACE",UDim2.fromScale(.04,.02),UDim2.fromScale(.92,.14),30,self.M.red,self.kit.TITLE_FONT,Enum.TextXAlignment.Center)
			self.boardRows=self.kit.text(page,"",UDim2.fromScale(.05,.18),UDim2.fromScale(.9,.64),19,self.M.ink,self.kit.BODY_FONT,Enum.TextXAlignment.Left)
			self.boardRows.TextYAlignment=Enum.TextYAlignment.Top
			self.boardMine=self.kit.text(page,"",UDim2.fromScale(.05,.85),UDim2.fromScale(.9,.12),19,self.M.ink,self.kit.STRONG_FONT or self.kit.BODY_FONT,Enum.TextXAlignment.Center)
			for label,most in {[title]=30,[self.boardRows]=19,[self.boardMine]=19} do
				label.TextScaled=true
				self.kit.create("UITextSizeConstraint",label,{MaxTextSize=most,MinTextSize=6})
			end
			if self.said then
				local Street,C=require(script.Parent.StreetInk),require(script.Parent.Ink).C
				page.BackgroundColor3=C.linen;page:SetAttribute("OwnColors",true)
				for _,d in page:GetChildren() do if d:IsA("UIStroke") then d.Color=C.night end end
				title.Text=self.said(title.Text)
				Street.word(title,{nil,"strong",C.ink,false});Street.word(self.boardRows,{nil,"half",C.ink,false});Street.word(self.boardMine,{nil,"strong",C.ink,false})
			end
			self.board=bill
		end
		if self.boardRows then
			local lines={}
			local value=game:GetService("ReplicatedStorage"):FindFirstChild("NinjaDuelBoards")
			value=value and value:FindFirstChild("Rooftops")
			local data=value and game:GetService("HttpService"):JSONDecode(value.Value)
			for k,row in (data and data.rows) or {} do
				if k>6 then break end
				table.insert(lines,string.format("%d.  %s   %s",row.rank or k,string.sub(tostring(row.name or "?"),1,16),row.text or Solo.clock(row.value)))
			end
			self.boardRows.Text=if #lines>0 then table.concat(lines,"\n") else "No time yet: be the first!"
			local best=Players.LocalPlayer:GetAttribute("NinjaSoloBest")
			self.boardMine.Text=if best and Players.LocalPlayer:GetAttribute("NinjaSoloEnd")=="finish" then self:words("YOUR BEST  "..Solo.clock(best)) else self:words("E AT THE POST: GO!")
		end
	end)
	-- the challenger's line over his head: (DESIGN 23/11, passe 1: « la bulle
	-- sous le HUD ») a speech bubble sized in studs, so it stays over his head
	-- at any distance instead of a 320 px card that filled a phone's top;
	-- gone when his dare is.
	pcall(function()
		local masters=hub:FindFirstChild("Masters")
		for _,model in (masters and masters:GetChildren()) or {} do
			local line=model:GetAttribute("NinjaChallengeLine")
			local bill=self.bubbles[model]
			if bill and (not line or bill:GetAttribute("Line")~=line) then bill:Destroy();self.bubbles[model]=nil;bill=nil end
			if line and not bill then
				local head=model:FindFirstChild("Head") or model.PrimaryPart
				if head then
					-- (18/12) the game's manga bubble, one builder (Client/SayBubble)
					-- (24/12) a rival's: once he is near, his tag from afar (Client/RivalTags)
					bill=SayBubble.make(self.kit,head,line,{name="Dare",reach=if model:GetAttribute("NinjaRival") then 26 else nil})
					self.bubbles[model]=bill
				end
			end
		end
		for model in self.bubbles do if not model.Parent then self.bubbles[model]=nil end end
	end)
end

function View:start()
	PPS.PromptTriggered:Connect(function(prompt)
		if not self.walking() then return end
		local kind=prompt:GetAttribute("NinjaSolo")
		if kind=="race" then self.send("SoloRace",{}) elseif kind=="targets" then self.send("SoloTargets",{}) end
		local kit=prompt:GetAttribute("NinjaChallenge")
		if kit then self.send("SoloChallenge",{kit=kit}) end
		-- (24/12, DEC-070) a rival of his ladder, met in the street: the duel is here
		local rival=prompt:GetAttribute("NinjaRival")
		if rival then self.send("Rival",{id=rival,street=true}) end
	end)
	UIS.InputBegan:Connect(function(input,processed)
		if processed or Players.LocalPlayer:GetAttribute("NinjaSolo")~="targets" then return end
		if input.KeyCode==Enum.KeyCode.R or input.KeyCode==Enum.KeyCode.ButtonR2 then self:throw(nil)
		elseif input.UserInputType==Enum.UserInputType.MouseButton1 then self:throw(UIS:GetMouseLocation()) end
	end)
	RunService.RenderStepped:Connect(function(dt) pcall(self.frame,self,dt) end)
	return self
end

return View
