-- Phone and tablet controls (audit 04/11: the experience is open to phones and
-- tablets, and a touch player reached a duel with no way to move or strike;
-- Roblox's own controls are off, Main.client).
--
-- Left half: a floating stick where the thumb lands (pushed to the edge it
-- runs). Right half, empty screen: drag to turn the camera.
-- (23/12, seen at 844 x 390: □ △ ○ × on a phone, seventeen buttons of 30 to 45 px
-- in the middle of the view, black pictograms on ink) By words, on arcs under the
-- right thumb: STRIKE in the corner; DASH, HEAVY, JUMP round it, GUARD (held) and
-- SUB along the foot; his jutsu on the outer arc, on paper; the ultimate and the
-- awakening over them only once they are ready. What serves less stands small on
-- the left, under his plate: lock, chakra (held), kunai, grab, tool, seals (the
-- jutsu's second page). The tutorial's step skip under them.
-- Every button sends the same packets as a key (Input); the server validates
-- them all. Shown only on a touch screen, in the player's own duel.
local UIS=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local Players=game:GetService("Players")
local Fighters=require(game:GetService("ReplicatedStorage").NinjaDuel.Fighters)
-- (QA 12/11) capitals that keep the long vowels and accents.
local Text=require(game:GetService("ReplicatedStorage").NinjaDuel.Text)
local Bare=require(game:GetService("ReplicatedStorage").NinjaDuel.Config).Bare
local FirstMinute=require(game:GetService("ReplicatedStorage").NinjaDuel.FirstMinute)
-- (DESIGN 23/11, the A06: « le bouton RASENGAN illisible ») the jutsu buttons
-- show the technique's pictogram, its word on an ink strip under it
local okA,UIAssets=pcall(function() return require(game:GetService("ReplicatedStorage").NinjaDuel.UIAssets) end)
if not okA then UIAssets=nil end

local Touch={};Touch.__index=Touch
Touch.REFERENCE=390 -- the design height (a phone held sideways)
local INK=Color3.fromRGB(14,12,18)
local PAPER=Color3.fromRGB(244,236,220)
local RED=Color3.fromRGB(196,40,46)
local GOLD=Color3.fromRGB(232,184,72)
local MUTED=Color3.fromRGB(120,112,104)

-- (23/12, seen in Studio at an iPhone's size: LOCK at 15 px beside CHAKRA at 9, SUB
-- bigger than GUARD, each word blown up to its own button) The words in the title's
-- narrow capitals, as on the village's buttons (Client/InkStreet), one size to a family.
local okF,TITLE=pcall(function() return Font.new("rbxasset://fonts/families/Oswald.json",Enum.FontWeight.Bold) end)
-- (as large as the longest of each family allows: CHAKRA, GUARD, ULTIMATE, WHIRLWIND)
Touch.WORD={extra=21,blow=26,strike=38,peak=21,jutsu=18}

local function new(class,props,parent)
	local o=Instance.new(class)
	for k,v in props do o[k]=v end
	o.Parent=parent
	return o
end
local function round(o,r) new("UICorner",{CornerRadius=UDim.new(r or .5,0)},o) end
local function isPress(io)
	return io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1
end

function Touch.new(input,send,getState,toggleLock,camera)
	local self=setmetatable({input=input,send=send,getState=getState,toggleLock=toggleLock,camera=camera,
		held={},page=false,chakra=false,buttons={},jutsu={}},Touch)
	if not UIS.TouchEnabled then return self end
	local gui=new("ScreenGui",{Name="NinjaTouch",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=8,Enabled=false,
		ZIndexBehavior=Enum.ZIndexBehavior.Sibling},Players.LocalPlayer:WaitForChild("PlayerGui"))
	self.gui=gui
	-- (each group scales about its own corner; the rows are stacked by hand)
	local scale={Scale=1}
	self.scale=scale

	-- The stick (drawn where the thumb lands).
	local base=new("Frame",{Name="StickBase",Size=UDim2.fromOffset(116,116),AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=INK,
		BackgroundTransparency=.55,Visible=false},gui)
	round(base);new("UIStroke",{Color=PAPER,Transparency=.6,Thickness=2},base)
	local knob=new("Frame",{Name="Knob",Size=UDim2.fromOffset(52,52),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
		BackgroundColor3=PAPER,BackgroundTransparency=.25},base)
	round(knob)
	self.base,self.knob=base,knob

	local function button(parent,name,label,center,size,color,down,up,word)
		local b=new("TextButton",{Name=name,Text=label,Size=UDim2.fromOffset(size,size),AnchorPoint=Vector2.new(.5,.5),
			Position=UDim2.fromOffset(center.X,center.Y),BackgroundColor3=color or INK,BackgroundTransparency=.3,AutoButtonColor=false,
			TextColor3=PAPER,Font=Enum.Font.BuilderSansExtraBold,TextScaled=true,Active=true},parent)
		if okF then b.FontFace=TITLE end
		new("UITextSizeConstraint",{MinTextSize=8,MaxTextSize=word or Touch.WORD.blow},b)
		round(b);new("UIStroke",{Color=PAPER,Transparency=.45,Thickness=1.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},b)
		-- (23/12, drawn at a phone's size, tools/ui: CHAKRA and ULTIMATE under 7 px)
		-- the middle line of a round button is nearly as wide as the button
		new("UIPadding",{PaddingLeft=UDim.new(.1,0),PaddingRight=UDim.new(.1,0),PaddingTop=UDim.new(.2,0),PaddingBottom=UDim.new(.2,0)},b)
		b.InputBegan:Connect(function(io)
			if not isPress(io) or self.held[io] then return end
			self.held[io]={button=b,up=up}
			self:pressed(b,true)
			if down then down() end
		end)
		b.InputEnded:Connect(function(io) self:release(io) end)
		self.buttons[name]=b
		return b
	end
	self.button=button

	-- The fight cluster: every place counted from the screen's bottom right.
	local cluster=new("Frame",{Name="Cluster",Size=UDim2.fromOffset(0,0),Position=UDim2.fromScale(1,1),BackgroundTransparency=1},gui)
	self.cluster=cluster
	local P=Touch.PLACE
	local function from(name) local p=P[name] return Vector2.new(-p[1],-p[2]) end
	local function act(action) return function() self:press(action) end end
	button(cluster,"Attack","STRIKE",from("Attack"),P.Attack[3],RED,act("Attack"),nil,Touch.WORD.strike)
	button(cluster,"Heavy","HEAVY",from("Heavy"),P.Heavy[3],nil,act("Heavy"))
	button(cluster,"Dodge","DASH",from("Dodge"),P.Dodge[3],nil,act("Dodge"))
	button(cluster,"Jump","JUMP",from("Jump"),P.Jump[3],nil,function() self.send("PadJump");self:used() end,function() self.send("JumpOff") end)
	button(cluster,"Guard","GUARD",from("Guard"),P.Guard[3],nil,function()
		self.guarding=true;self.send("Guard");self:used()
	end,function() self.guarding=false;self.send("GuardOff") end)
	button(cluster,"Substitute","SUB",from("Substitute"),P.Substitute[3],nil,act("Substitute"))
	button(cluster,"Ultimate","ULTIMATE",from("Ultimate"),P.Ultimate[3],GOLD,act("Ultimate"),nil,Touch.WORD.peak)
	button(cluster,"Awaken","AWAKEN",from("Awaken"),P.Awaken[3],RED,act("Awaken"),nil,Touch.WORD.peak)
	self.buttons.Ultimate.TextColor3=INK

	-- His jutsu (the quick slots; SEALS: the second page), on the outer arc.
	local row=cluster
	self.jutsuIcon,self.jutsuWord={},{}
	for i=1,5 do
		local at=Touch.jutsuAt(i)
		local b=button(row,"Jutsu"..i,"",Vector2.new(-at[1],-at[2]),P.JUTSU,nil,function()
			if self.page then self.send("Seal"..i) else self:press("Technique"..i) end
			self:used()
		end,function() self.send("SealRelease") end)
		local pad=b:FindFirstChildOfClass("UIPadding");if pad then pad:Destroy() end
		-- (the pictograms are drawn in black: they stand on paper)
		local paper=new("Frame",{Name="Paper",Size=UDim2.fromScale(.86,.86),Position=UDim2.fromScale(.07,.07),BackgroundColor3=PAPER,BorderSizePixel=0,ZIndex=1},b)
		round(paper)
		-- (23/12, seen: Client/InkSkin turned it to ink, black drawings on black)
		paper:SetAttribute("OwnColors",true)
		self.jutsuPaper=self.jutsuPaper or {};self.jutsuPaper[i]=paper
		self.jutsuIcon[i]=new("ImageLabel",{Name="Icon",Size=UDim2.new(.58,0,.58,0),Position=UDim2.fromScale(.21,.09),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,Image="",ZIndex=2},b)
		local word=new("TextLabel",{Name="Word",Size=UDim2.new(1,10,.3,0),Position=UDim2.new(0,-5,.7,0),BackgroundColor3=INK,BackgroundTransparency=0,
			TextColor3=PAPER,Font=Enum.Font.BuilderSansExtraBold,TextScaled=true,Text=tostring(i),ZIndex=3},b)
		if okF then word.FontFace=TITLE end
		new("UICorner",{CornerRadius=UDim.new(0,4)},word)
		new("UITextSizeConstraint",{MinTextSize=7,MaxTextSize=Touch.WORD.jutsu},word)
		self.jutsuWord[i]=word
		self.jutsu[i]=b
	end
	-- The rest, small, on the left under his plate: two columns of three.
	local extras=new("Frame",{Name="Extras",Size=UDim2.fromOffset(0,0),Position=UDim2.fromOffset(12,100),BackgroundTransparency=1},gui)
	local list={{"Lock","LOCK",function() self.toggleLock() end},{"Chakra","CHAKRA",function() self.chakra=true end,function() self.chakra=false end},
		{"Arm","KUNAI",act("Arm")},{"Grab","GRAB",act("Grab")},{"Tool","TOOL",act("Tool")},
		{"Seals","SEALS",function() self.page=not self.page;self:refreshPage() end}}
	for i,e in list do
		local at=Touch.extraAt(i)
		-- (square with round corners: their word takes the whole width, and they do
		-- not read as blows)
		local b=button(extras,e[1],e[2],Vector2.new(at[1],at[2]),P.EXTRA,nil,e[3],e[4],Touch.WORD.extra)
		local c=b:FindFirstChildOfClass("UICorner");if c then c.CornerRadius=UDim.new(.26,0) end
		local pad=b:FindFirstChildOfClass("UIPadding");if pad then pad.PaddingLeft=UDim.new(.03,0);pad.PaddingRight=UDim.new(.03,0) end
	end
	self.sealsButton=self.buttons.Seals
	self.extras=extras
	self.skipButton=button(gui,"SkipStep","SKIP STEP",Vector2.new(0,0),60,nil,function() self.skipAt=os.clock() end,function()
		local held=os.clock()-(self.skipAt or os.clock())
		-- (26/12) his first fight's coach has no step to pass (a tap did nothing): it says he knows how to fight
		self.send(if held>=1 or self.coached then "TutorialSkip" else "TutorialStep")
	end)
	self.skipButton.AnchorPoint=Vector2.new(.5,0);self.skipButton.Position=UDim2.new(.5,0,1,-60);self.skipButton.Size=UDim2.fromOffset(124,52)
	round(self.skipButton,.25)
	local scales={}
	for _,group in {cluster,extras,base,self.skipButton} do table.insert(scales,new("UIScale",{Scale=1},group)) end
	local function fit()
		-- (B0, 04/11) under the health plates, whatever is ready
		local size=workspace.CurrentCamera.ViewportSize
		local s=if self.skin and self.skin.on then require(script.Parent.FightTouch).fit(size) else Touch.fit(size)
		if self.skin then self.skin:place(size) end
		scale.Scale=s
		for _,u in scales do u.Scale=s end
	end
	self.refit=fit
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit);fit()

	-- The stick and the camera drag: touches that no button took.
	UIS.TouchStarted:Connect(function(io,processed)
		if processed or not gui.Enabled then return end
		local size=workspace.CurrentCamera.ViewportSize
		local p=io.Position
		if p.X<size.X*.45 and not self.stickTouch then
			self.stickTouch=io;self.origin=Vector2.new(p.X,p.Y)
			base.Position=UDim2.fromOffset(p.X,p.Y);base.Visible=true
			knob.Position=UDim2.fromScale(.5,.5)
			self.input.touch=true
		elseif p.X>=size.X*.45 and not self.camTouch then
			self.camTouch=io;self.camLast=Vector2.new(p.X,p.Y)
		end
	end)
	UIS.TouchMoved:Connect(function(io)
		if io==self.stickTouch and self.origin then
			local d=Vector2.new(io.Position.X,io.Position.Y)-self.origin
			local radius=52*scale.Scale
			local v=d/radius
			if v.Magnitude>1 then v=v.Unit end
			self.input.touchStick=Vector2.new(v.X,-v.Y)
			-- pushed to the edge: the run
			self.input.sprinting=v.Magnitude>.92
			knob.Position=UDim2.new(.5,v.X*52,.5,v.Y*52)
		elseif io==self.camTouch and self.camLast then
			local p=Vector2.new(io.Position.X,io.Position.Y)
			local d=p-self.camLast;self.camLast=p
			self.camera.look=Vector2.new(math.clamp(d.X/7,-1.6,1.6),math.clamp(-d.Y/9,-1.2,1.2))
			self.camDriven=os.clock()
		end
	end)
	UIS.TouchEnded:Connect(function(io)
		self:release(io)
		if io==self.stickTouch then
			self.stickTouch=nil;self.origin=nil;base.Visible=false
			self.input.touchStick=Vector2.zero;self.input.sprinting=false
		elseif io==self.camTouch then
			self.camTouch=nil;self.camera.look=Vector2.zero
		end
	end)
	-- A drag is a nudge, not a held stick: the turn eases out between moves.
	RunService.RenderStepped:Connect(function()
		if self.camTouch and self.camDriven and os.clock()-self.camDriven>.05 then self.camera.look=self.camera.look*.5 end
	end)
	UIS.LastInputTypeChanged:Connect(function(kind)
		if kind==Enum.UserInputType.Touch then self.input.touch=true
		elseif kind~=Enum.UserInputType.MouseMovement and kind~=Enum.UserInputType.Focus then self.input.touch=false end
	end)
	self.input.touch=UIS:GetLastInputType()==Enum.UserInputType.Touch or not UIS.KeyboardEnabled
	return self
end
-- (pure) Where each button stands: its centre from the screen's bottom right
-- (px left, px up, at scale 1) and its size.
Touch.PLACE={JUTSU=62,EXTRA=54,
	Attack={64,66,96},Dodge={62,170,66},Heavy={140,138,66},Jump={164,54,66},Guard={238,52,64},Substitute={308,52,58},
	Ultimate={60,316,70},Awaken={134,304,62}}
Touch.ARC={r=178,from=88,to=158,n=4}
function Touch.jutsuAt(i)
	-- (a fifth one, where a kit has it: over the guard)
	if i==5 then return {300,124} end
	local A=Touch.ARC
	local a=math.rad(A.from+(A.to-A.from)*(i-1)/(A.n-1))
	return {Touch.PLACE.Attack[1]-math.cos(a)*A.r,Touch.PLACE.Attack[2]+math.sin(a)*A.r}
end
function Touch.extraAt(i) return {28+((i-1)%2)*60,28+math.floor((i-1)/2)*60} end
function Touch.fit(size):number return math.clamp(math.min((size.Y-98)/352,size.X/760),.6,1.5) end
-- (26/12, the DESIGN's V7) Behind the switch, these buttons in the menu's ink (Client/FightTouch): the same ones, what they
-- send and when they show are here. nil: the paint above.
function Touch:look()
	local on=false
	pcall(function() on=require(script.Parent.UI).fightHud()~=nil end)
	if on and self.skin==nil then
		local ok,made=pcall(function() return require(script.Parent.FightTouch).new(self) end)
		if not ok then warn("[FightTouch] "..tostring(made)) end
		self.skin=ok and made or false
	end
	if self.skin and self.skin.on~=on then
		self.skin:turn(on)
		if not on then self:refreshPage() end
	end
	return if on and self.skin then self.skin else nil
end
function Touch:pressed(b,down)
	if self.skin and self.skin.on then self.skin:press(b,down) else b.BackgroundTransparency=if down then .05 else .3 end
end
-- A press with the chakra button held goes out infused (Input: chakraOn).
function Touch:press(action)
	if self.chakra then self.send(action,{chakra=true}) else self.send(action) end
	self:used()
end
-- The page closes after one seal jutsu, like letting go of L2 + R1 on a pad.
function Touch:used()
	self.input.touch=true
end
function Touch:release(io)
	local h=self.held[io]
	if not h then return end
	self.held[io]=nil
	self:pressed(h.button,false)
	if h.up then h.up() end
	if self.page and h.button.Name:match("^Jutsu") then self.page=false;self:refreshPage() end
end
function Touch:releaseAll()
	for io in table.clone(self.held) do self:release(io) end
	if self.stickTouch then self.stickTouch=nil;self.origin=nil;if self.base then self.base.Visible=false end end
	self.input.touchStick=Vector2.zero
	if self.camTouch then self.camTouch=nil;self.camera.look=Vector2.zero end
	self.chakra=false
end
-- (pure) `s` cut to `n` letters (UTF-8: never inside a letter).
function Touch.cut(s,n)
	local ok,len=pcall(utf8.len,s)
	if not ok or not len or len<=n then return string.sub(s,1,if ok and len then #s else n) end
	return string.sub(s,1,utf8.offset(s,n+1)-1)
end
-- The extras' buttons and the press each makes (Config.Bare: refused bare-handed).
Touch.EXTRA_PRESS={Substitute="Substitute",Arm="Arm",Chakra="ChakraLoad",Awaken="Awaken",Ultimate="Ultimate"}
local function short(name)
	name=Text.upper(tostring(name or ""))
	-- the jutsu's own word: its last one, cut to fit a thumb-sized button
	local last=name:match("([%w%-]+)%s*$") or name
	-- (18/12, JOUEUR-002: « KONOHA G\xC5 » cut inside a letter) nine letters, not bytes
	return Touch.cut(last,9)
end
function Touch:refreshPage()
	if not self.gui then return end
	self.sealsButton.BackgroundColor3=if self.page then GOLD else INK
	self.sealsButton.TextColor3=if self.page then INK else PAPER
	self:labels(self.lastHuman)
end
function Touch:labels(h)
	if not h then return end
	local def=Fighters[h.fighterId or ""]
	local list=if self.page then (def and def.SealJutsu or {}) else (h.techniques or {})
	for i,b in self.jutsu do
		local spec=list[i]
		b.Visible=spec~=nil
		if spec and not (self.skin and self.skin.on) then
			local word=short(spec.name or spec.Name)
			local icon=UIAssets and UIAssets.id(UIAssets.iconName(spec.id or spec.Id or "")) or ""
			local img=self.jutsuIcon and self.jutsuIcon[i]
			if img then
				img.Image=icon or ""
				img.Visible=(icon or "")~=""
				self.jutsuWord[i].Text=word
				-- no picture yet: the word fills the button
				self.jutsuWord[i].Size=if img.Visible then UDim2.new(1,4,.36,0) else UDim2.new(1,4,.6,0)
				self.jutsuWord[i].Position=if img.Visible then UDim2.new(0,-2,.66,0) else UDim2.new(0,-2,.2,0)
				b.Text=""
			else b.Text=word end
			-- (18/12, DEC-056, JOUEUR-005: « chaque sceau considéré comme disponible
			-- sur sa page ») the seal page reads the server's sealReady too
			local seal=self.page and h.sealReady and h.sealReady[i]
			local state=if self.page then seal else spec
			local ready=state~=nil and (state.remaining or 0)==0 and (h.chakra or 0)>=(state.cost or 0)
			if self.page and not h.sealReady then ready=false end
			b.BackgroundColor3=if self.page then Color3.fromRGB(150,110,40) else INK
			b.BackgroundTransparency=if ready then .15 else .45
			if self.jutsuPaper then self.jutsuPaper[i].BackgroundTransparency=if ready then 0 else .55 end
			if img then img.ImageTransparency=if ready then 0 else .55;self.jutsuWord[i].TextColor3=if ready then PAPER else MUTED end
			b.TextColor3=if ready then PAPER else MUTED
		end
	end
	self.sealsButton.Visible=def~=nil and def.SealJutsu~=nil
end
-- Every game packet.
function Touch:render(data)
	if not self.gui then return end
	-- (23/12, seen: over the names of « VS ») with the duel's own HUD: not in the
	-- presentation, nor under an ultimate (`hudOff`, Main)
	local show=data.phase=="Duel" and not data.spectate and self.input.touch==true and not self.hudOff
	if self.gui.Enabled and not show then self:releaseAll() end
	self.gui.Enabled=show
	if not show then self.page=false;return end
	local h=data.human
	self.lastHuman=h
	local skin=self:look()
	self:labels(h)
	if h then
		-- (they come when they are ready: a grey button of no use took their place)
		-- (26/12) in the DESIGN's arc its place is its own: it fills there, as on a computer
		self.buttons.Ultimate.Visible=h.ultimateReady==true or (skin~=nil and (h.ultimate or 0)>0 and data.first==nil and data.bare~=true)
		-- (26/12) why it did not go, on the button itself (Ultimates.said)
		self.buttons.Ultimate.Text=if type(h.ultimateSay)=="string" then h.ultimateSay else "ULTIMATE"
		self.buttons.Awaken.Visible=h.awakenReady==true
		self.buttons.Lock.BackgroundColor3=if self.camera.locked then RED else INK
		self.buttons.Chakra.BackgroundColor3=if self.chakra then Color3.fromRGB(60,120,220) else INK
	end
	self.coached=data.lesson~=nil
	self.skipButton.Visible=data.tutorial~=nil or self.coached
	self.skipButton.Text=if self.coached then "SKIP TIPS" else "SKIP STEP"
	-- (B1 lot 2) the first minute and its duel: the core cluster and the
	-- signature only; grab, tool, the extras and the seal page come next duel.
	local first=data.first~=nil
	if first and self.page then self.page=false;self:refreshPage() end
	self.extras.Visible=not first
	self.buttons.Grab.Visible=not first
	self.buttons.Tool.Visible=not first
	self.buttons.Substitute.Visible=not first
	-- (26/12: « He's guarding: grab him », « Tap GRAB », and no GRAB on a phone in his first fight) what the coach asks for
	-- comes with his line, and stays: it is his from then on
	if self.givenFor~=data.epoch then self.givenFor=data.epoch;self.given={} end
	local asked=if first then FirstMinute.asked(data.tutorial,data.firstSlot) else nil
	if asked and self.buttons[asked] then self.given[asked]=true end
	if first then
		self.sealsButton.Visible=false
		-- (18/12, JOUEUR-005) the jutsu the coach asks for (the server's firstSlot)
		for i,b in self.jutsu do if i~=data.firstSlot then b.Visible=false end end
	end
	-- (18/12, DEC-056, JOUEUR-002: the forest's fight offered Lee's tool and four
	-- of his seals the server refuses) bare hands: only what answers
	local bare=data.bare==true
	if bare and self.page then self.page=false;self:refreshPage() end
	if bare then
		self.sealsButton.Visible=false
		for _,b in self.jutsu do b.Visible=false end
		self.buttons.Tool.Visible=not Bare.Refused.Tool
		self.extras.Visible=true
	end
	for name,press in Touch.EXTRA_PRESS do
		local b=self.buttons[name]
		if b and bare and Bare.Refused[press] then b.Visible=false
		elseif b and (name=="Arm" or name=="Chakra") then b.Visible=true
		elseif b and name=="Substitute" then b.Visible=not first end
	end
	-- (after the bare hands' rule: the coach never asks for what they refuse) Of the small ones, only those: the group
	-- stays away until his next duel, but for the bandit's fight, whose LOCK was there
	self.buttons.Lock.Visible=not first or bare or self.given.Lock==true
	if first then
		if not bare then self.buttons.Chakra.Visible=false;self.buttons.Arm.Visible=false end
		for name in self.given do
			local b=self.buttons[name]
			b.Visible=true
			if b.Parent==self.extras then self.extras.Visible=true end
		end
	end
	if skin then
		local ok,err=pcall(skin.draw,skin,data)
		if not ok and not self.skinSaid then self.skinSaid=true;warn("[FightTouch] "..tostring(err)) end
	end
end
return Touch
