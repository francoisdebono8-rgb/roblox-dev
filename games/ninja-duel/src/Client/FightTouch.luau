-- (DEV 26/12, after the DESIGN's V7: docs/design/systeme/maquettes/a-integrer/combat*-telephone.svg) The phone's buttons
-- of the fight, in the menu's language: seals of ink in an arc round the thumb, each with its sign, the techniques with
-- the seals of the computer's row (Client/FightHud). Client/TouchControls keeps its buttons, what they send and when they
-- show: they become clear, go where the mock-up has them, and these are drawn under them. F3 puts the ones before back.
-- What the mock-up has not and the game needs is in the same ink: HEAVY in the middle of the arc, the awakening beside the
-- fourth technique, a fifth technique, and the six small ones under his plate. While he is taught (a lesson, his first
-- fight) each seal has its word: the lines he reads name the buttons.
-- Presentation only.
local RunService=game:GetService("RunService")
local Fighters=require(game:GetService("ReplicatedStorage").NinjaDuel.Fighters)
local FirstMinute=require(game:GetService("ReplicatedStorage").NinjaDuel.FirstMinute)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local C=I.C
local T={}
T.__index=T

-- The mock-up's places, a phone of 844 x 390: a centre from the bottom right corner (left, up), a side, a sign.
T.PLACE={
	Attack={58,60,88,"strike","Strike"},Jump={143,31,50,"jump","Jump"},Dodge={155,89,50,"dash","Dash"},
	Guard={30,140,48,"guard","Guard"},Substitute={209,29,46,"sub","Sub"},
	Heavy={98,150,52,"heavy","Heavy"},Awaken={172,268,48,"awaken","Awaken"}, -- (ours)
}
T.ULTIMATE={38,218,60}
T.JUTSU={z=56,{212,100},{202,158},{168,206},{114,236},{268,64}} -- (the fifth: ours)
-- Under his plate, two by two, from the top left. No sign is drawn yet for a grab nor for his tool: their word.
T.EXTRA={z=46,step=52,from={23,23}}
T.EXTRAS={Lock={1,"lock","Lock"},Chakra={2,"chakra","Chakra"},Arm={3,"kunai","Kunai"},Grab={4,"grab","Grab"},Tool={5,"tool","Tool"},Seals={6,"techniques","Seals"}}
-- (« premier-combat-telephone ») the button his lesson speaks of is lit and larger, for his thumb too; the others step
-- back: how much is left of a seal, of its sign. `side`: how large it becomes (the mock-up's is 78; ours has HEAVY beside
-- GUARD: 70, they do not touch; those at the foot a little less, for their word). It gives ground to the edge of the
-- screen it stands against (`shift`, its own pixels).
T.ASKED={side=70,sides={Jump=62,Substitute=60,Lock=64,Chakra=64,Arm=64,Grab=64,Tool=64,Seals=64},least=.12,most=.5,seal=.55,sign=.38,
	shift={Guard={-7,0},Jump={0,-6},Substitute={0,-8},Lock={2,4},Arm={2,0},Tool={2,0},Chakra={0,4}}}
-- (pure) The window's scale: the mock-up's own on its phone, never so small that a thumb misses.
function T.fit(size):number return math.clamp(math.min(size.X/760,size.Y/390),.6,1.5) end
function T.extraAt(i:number):(number,number) return T.EXTRA.from[1]+((i-1)%2)*T.EXTRA.step,T.EXTRA.from[2]+math.floor((i-1)/2)*T.EXTRA.step end

local function px(v) return v end
local function size(v) return math.max(v*F.EM,11) end
local function set(g,p,v) if g[p]~=v then g[p]=v end end
-- One action: a seal of night ink and its sign.
local function action(parent,name,z:number,sign:string?,word:string)
	local b=K.make("Frame",parent,{Name=name,BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(z,z),ZIndex=1})
	local s={box=b,scale=K.make("UIScale",b,{Scale=1}),pop={x=0,v=0},lit=false}
	s.disc=I.draw(b,"disc",C.night,{Size=UDim2.fromScale(1,1),ImageTransparency=.07,ZIndex=1})
	local at={Position=UDim2.fromScale(.24,.23),ZIndex=2}
	if sign then
		s.sign=if sign=="chakra" then I.icon(b,"chakra",10,C.ivory,at) else I.sign(b,sign,10,C.ivory,at)
		s.sign.Size=UDim2.fromScale(.52,.52)
	end
	s.word=F.words(b,11,"strong",C.ivory,{Name="Word",Text=word,AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,.5),
		Position=UDim2.fromScale(.5,if sign then .95 else .5),Size=UDim2.fromOffset(z*1.6,14),ZIndex=3})
	s.word.TextSize=if sign then 13 else 14
	F.halo(s.word,2)
	s.z,s.name=z,name
	s.always=sign==nil or name=="Awaken"
	s.word.Visible=s.always
	return s
end
T.seal=action -- (Client/ControlsThumbs draws the same ones on his page of controls)

function T.new(touch)
	local self=setmetatable({touch=touch,on=false,seals={},jutsu={},clock=0,old={}},T)
	-- (« FightHud »: Client/InkSkin leaves what is under this name as it is drawn)
	local function holder(group) return K.make("Frame",group,{Name="FightHud",BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),ZIndex=0,Visible=false}) end
	self.holders={holder(touch.cluster),holder(touch.extras)}
	for name,p in T.PLACE do
		local s=action(self.holders[1],name,p[3],p[4],p[5]);s.box.Position=UDim2.fromOffset(-p[1],-p[2]);s.at=s.box.Position;self.seals[name]=s
	end
	for name,p in T.EXTRAS do
		local s=action(self.holders[2],name,T.EXTRA.z,p[2],p[3]);s.box.Position=UDim2.fromOffset(T.extraAt(p[1]));s.at=s.box.Position;self.seals[name]=s
	end
	for i,p in ipairs(T.JUTSU) do
		local q=F.seal(self.holders[1],i,true)
		q.box.Position=UDim2.fromOffset(-p[1],-p[2]);q.box.ZIndex=2
		F.fitSeal(q,T.JUTSU.z,px,size)
		q.word=F.words(q.box,11,"strong",C.ivory,{Name="Word",AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,.5),
			Position=UDim2.fromScale(.5,.06),Size=UDim2.fromOffset(110,14),ZIndex=6,Visible=false})
		q.word.TextSize=13;F.halo(q.word,2)
		self.jutsu[i]=q
	end
	local u=F.ultimate(self.holders[1],true)
	u.box.Position=UDim2.fromOffset(-T.ULTIMATE[1],-T.ULTIMATE[2])
	F.fitUltimate(u,T.ULTIMATE[3],px,size)
	self.ult=u
	-- the stick under his left thumb, in ink
	self.stick={I.draw(touch.base,"disc",C.night,{Name="Ink",Size=UDim2.fromScale(1,1),ImageTransparency=.58,ZIndex=0,Visible=false}),
		I.draw(touch.knob,"disc",C.ivory,{Name="Ink",Size=UDim2.fromScale(1.04,1.04),Position=UDim2.fromScale(-.02,-.02),ImageTransparency=.08,ZIndex=2,Visible=false})}
	-- the lesson's step passed over: a stroke of the brush
	local skip=touch.skipButton
	local s=K.make("Frame",skip,{Name="FightHud",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false})
	self.skipInk=I.draw(s,"stroke",C.night,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(1.35,.95),ImageTransparency=.12,ZIndex=1})
	self.skipWord=F.words(s,15,"strong",C.ivory,{Text="Skip step",AutomaticSize=Enum.AutomaticSize.None,Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=2})
	self.skipWord.TextSize=18
	self.skip=s
	self.conn=RunService.RenderStepped:Connect(function(dt) if self.on and touch.gui.Enabled then pcall(self.step,self,math.min(dt,.05)) end end)
	return self
end

-- (TouchControls, when the window or the look changes) the small ones stand under his plate, wherever it ends
function T.under(view):Vector2 return Vector2.new(12,math.max(100,math.ceil(F.foot(view.X,view.Y))+6)) end
function T:place(view)
	local at=T.under(view)
	self.touch.extras.Position=UDim2.fromOffset(at.X,if self.on then at.Y else 100)
end

-- ------------------------------------------------------------------ on, off
-- The paint of the buttons before it, put away and given back: what each had is kept.
local function put(old,g,k,v) old[g]=old[g] or {};if old[g][k]==nil then old[g][k]=g[k] end;g[k]=v end
function T:turn(on:boolean)
	if on==self.on then return end
	self.on=on
	local touch=self.touch
	for _,h in self.holders do h.Visible=on end
	for _,d in self.stick do d.Visible=on end
	self.skip.Visible=on
	if on then
		local old={};self.old=old
		local function clear(g)
			put(old,g,"BackgroundTransparency",1)
			if g:IsA("TextButton") or g:IsA("TextLabel") then put(old,g,"TextTransparency",1) end
			for _,c in g:GetChildren() do
				if c:IsA("UIStroke") then put(old,c,"Enabled",false)
				elseif c.Name=="Paper" or c.Name=="Icon" or c.Name=="Word" then put(old,c,"Visible",false) end
			end
		end
		for _,b in touch.buttons do clear(b) end
		clear(touch.base);clear(touch.knob)
		for name,s in self.seals do
			local b=touch.buttons[name];local p=T.PLACE[name]
			put(old,b,"Position",s.at);put(old,b,"Size",UDim2.fromOffset(if p then p[3] else T.EXTRA.z,if p then p[3] else T.EXTRA.z))
		end
		local u=T.ULTIMATE
		put(old,touch.buttons.Ultimate,"Position",self.ult.box.Position);put(old,touch.buttons.Ultimate,"Size",UDim2.fromOffset(u[3]+8,u[3]+8))
		for i,q in self.jutsu do put(old,touch.jutsu[i],"Position",q.box.Position);put(old,touch.jutsu[i],"Size",UDim2.fromOffset(T.JUTSU.z,T.JUTSU.z)) end
	else
		for g,kept in self.old do for k,v in kept do g[k]=v end end
		self.old={}
	end
	touch:refit()
end
-- His thumb on one of them, then off it.
function T:press(b,down:boolean)
	local s=self.seals[b.Name] or (b==self.touch.buttons.Ultimate and self.ult) or nil
	if not s then for i,j in self.touch.jutsu do if j==b then s=self.jutsu[i] end end end
	if not s then return end
	s.down=down
	s.to=T.goal(s)
	if down and s.pop.x==0 then s.pop.x=-.02 end
end
-- (pure) How much larger a button of `z` pixels is once the lesson speaks of it.
function T.forward(z:number,name:string?):number return math.clamp((T.ASKED.sides[name or ""] or T.ASKED.side)/z-1,T.ASKED.least,T.ASKED.most) end
-- (pure) Where a button goes to: given under the thumb, forward when the lesson speaks of it.
function T.goal(s):number?
	local x=(if s.asked then T.forward(s.z or T.JUTSU.z,s.name) else 0)+(if s.down then -.10 else 0)
	return if x~=0 then x else nil
end

-- ------------------------------------------------------------------ what is told
function T:draw(data)
	if not self.on then return end
	local touch,h=self.touch,data.human
	local taught=data.tutorial~=nil or data.first~=nil
	local now=os.clock()
	if now>(self.stillAt or 0) then self.stillAt=now+2;self.still=K.reduced() end
	-- what is on stays lit: he is locked on, his chakra is held, the seals' page is open, he guards
	-- (the awakening comes when it is ready: lit, as the ultimate is)
	local lit={Awaken=true,Lock=touch.camera.locked==true,Chakra=touch.chakra==true,Seals=touch.page==true,Guard=touch.guarding==true}
	-- (« on the thing itself ») what the lesson asks for now: one button, or a technique's number
	local tut=data.tutorial
	local asked,slot=FirstMinute.asked(tut,data.firstSlot)
	local walks=type(tut)=="table" and not tut.done and (tut.id=="move" or tut.id=="sprint")
	local one=asked~=nil or slot~=nil or walks
	for name,s in self.seals do
		set(s.box,"Visible",touch.buttons[name].Visible)
		s.asked=name==asked
		s.to=T.goal(s)
		local on=lit[name]==true or s.asked
		local back=one and not s.asked
		set(s.disc,"ImageColor3",if on then C.ivory elseif s.down then C.indigo else C.night)
		set(s.disc,"ImageTransparency",if back then 1-T.ASKED.seal elseif s.asked then 0 else .07)
		if s.sign then set(s.sign,"ImageColor3",if on then C.ink else C.ivory);set(s.sign,"ImageTransparency",if back then 1-T.ASKED.sign else 0) end
		set(s.word,"Visible",s.always or taught)
		-- (on its own seal a word without a sign is ink; under a seal, on the picture, ivory)
		set(s.word,"TextColor3",if s.sign==nil and s.asked then C.ink else C.ivory)
		set(s.word,"TextTransparency",if back then 1-T.ASKED.sign-.2 else 0)
		local shift=s.asked and T.ASKED.shift[name] or nil
		local place=if shift then s.at+UDim2.fromOffset(shift[1],shift[2]) else s.at
		local z=math.round(s.z*(if s.asked then 1+T.forward(s.z,name) else 1))
		set(s.box,"Position",place)
		set(touch.buttons[name],"Position",place);set(touch.buttons[name],"Size",UDim2.fromOffset(z,z))
	end
	-- the stick under his left thumb: it is what he moves with
	set(self.stick[1],"ImageColor3",if walks then C.ivory else C.night);set(self.stick[1],"ImageTransparency",if walks then .35 else .58)
	set(self.stick[2],"ImageColor3",if walks then C.ink else C.ivory)
	set(self.skipWord,"Text",if data.lesson then "I know how to fight" else "Skip step")
	set(self.skipInk,"Size",UDim2.fromScale(if data.lesson then 2 else 1.35,.95))
	local def=Fighters[h and h.fighterId or ""]
	for i,q in self.jutsu do
		local shows=h~=nil and touch.jutsu[i].Visible
		set(q.box,"Visible",shows)
		if not shows then q.id=nil;continue end
		local id,name,cost,view
		if touch.page then
			local spec=def and def.SealJutsu and def.SealJutsu[i]
			if not spec then q.box.Visible=false;continue end
			local st=h.sealReady and h.sealReady[i]
			id,name,cost=spec.Id,spec.Name,spec.Cost
			view=F.tech({remaining=st and st.remaining or 0,cost=cost,condition=h.sealReady~=nil},h,q.id==id and q.whole or nil)
		else
			local t=h.techniques and h.techniques[i]
			if not t then q.box.Visible=false;continue end
			id,name,cost=t.id,t.card or t.name,t.cost
			view=F.tech(t,h,q.id==id and q.whole or nil)
		end
		F.fill(q,id,view,F.sign(id),cost,touch.page==true)
		set(q.word,"Visible",taught);if taught then set(q.word,"Text",name) end
		q.asked=i==slot
		q.to=T.goal(q)
		local z=math.round(T.JUTSU.z*(if q.asked then 1+T.forward(T.JUTSU.z) else 1))
		set(touch.jutsu[i],"Size",UDim2.fromOffset(z,z))
		F.light(q,q.asked,one and not q.asked,view)
	end
	set(self.ult.box,"Visible",h~=nil and touch.buttons.Ultimate.Visible)
	if h then
		F.fillUltimate(self.ult,h)
		self.ult.asked=asked=="Ultimate";self.ult.to=T.goal(self.ult)
	end
end
function T:step(dt:number)
	self.clock+=dt
	local now=os.clock()
	for _,s in self.seals do if s.box.Visible then F.give(s,dt,now) end end
	for _,q in self.jutsu do if q.box.Visible then F.give(q,dt,now) end end
	local u=self.ult
	if u.box.Visible then
		F.give(u,dt,now)
		if u.on and not self.still then u.ink.Rotation=(self.clock*20)%360 end
	end
end
return T
