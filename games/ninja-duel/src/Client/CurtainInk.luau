-- (DEV 26/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/chargement*.svg) The first screen: while the village
-- is built behind it, a brush paints the great gate, and the stroke under the name is how far it is. Drawn over
-- Client/Curtain's dark, which keeps deciding how long it holds; while the drawings are made there is only the night.
--   local ink=CurtainInk.new(back,failed)   `failed`: called once if it cannot be drawn: the curtain shows its own name
--   ink:step(part,state)                    0..1, what is ready; `state`: Client/Curtain's
--   ink:leave(seconds)                      it fades
-- Presentation only.
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local V={}
V.__index=V
-- the mock-ups' places, in heights of the screen: the brush and the gate {top, side}; the name {top, its capitals}; the stroke
-- under it {under the name's top, in capitals, its thickness}; the two lines {baseline, size}
V.WIDE={brush={-.10,1.12},gate={.01,.70},name={.655,112/900},stroke={1.24,18/900},tip={.905,23/900},state={.945,17/900}}
V.PHONE={brush={-.10,1.12},gate={.01,.70},name={.650,52/390},stroke={1.28,9/390},tip={.925,15/390},state={.975,13/390}}
V.CUT={gap=.62/14,shift=1.7/14}
V.EDGE=.098 -- the night round the letters, in capitals
V.BRUSH,V.RIDGES,V.LEFT,V.DIM=Color3.fromHex("#4A66B8"),Color3.fromHex("#5E79C4"),Color3.fromHex("#42507F"),Color3.fromHex("#9AA6CF")
V.NAME="NINJA DUEL"
V.EACH=6 -- s a line is read before the next
-- What is worth knowing before a fight. Each is a rule of the game (Client/ControlsSheet, Server/Combat).
V.TIPS={
	"Guard at the last moment: he staggers, you strike",
	"A guard covers your front. A grab goes through it",
	"Struck? Dodge right then: a log takes the rest",
	"Hit someone in the street. If he hits back, it is a duel",
	"Hold your chakra, then strike: the blow is charged",
	"Run at a wall and do not stop: you go up",
	"Fake a heavy blow: he guards too soon",
	"Badly hurt? That is when you can awaken",
}
-- (pure) What the village is doing: the line under it, from what is really waited for.
function V.doing(state:any,progress:number?):string
	if state.loading then
		local p=progress or 0
		return if p<.34 then "The guards are lighting the lanterns" elseif p<.67 then "The market is opening" else "The masters are waking up"
	end
	if state.heard==false then return "Waiting for the village to answer" end
	if state.hub and state.stands==false then return "The houses are going up" end
	return "Almost there"
end
-- (pure) How much of the gate is painted when `part` of the village is ready: whole at six tenths, as the mock-up has it.
function V.painted(part:number):number return math.clamp(.16+part*1.36,0,1) end
V.REACH=.75 -- how far the brush's edge goes past the picture, on both sides (its slant)
local function ease(t:number,from:number,long:number):number local k=math.clamp((t-from)/long,0,1);return 1-(1-k)^3 end

-- ------------------------------------------------------------------ making
function V.new(back,failed:(()->())?)
	local F=require(script.Parent.FightHud)
	local self=setmetatable({back=back,F=F,first=math.random(1,#V.TIPS),shown=1},V)
	local C=I.C
	local root=K.make("Frame",back,{Name="CurtainInk",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=2})
	self.root=root
	self.tip=F.words(root,23,"half",C.ivory,{Name="Tip",AnchorPoint=Vector2.new(.5,0),TextXAlignment=Enum.TextXAlignment.Center,TextTransparency=1,ZIndex=6})
	self.work=F.words(root,17,"body",V.DIM,{Name="Doing",AnchorPoint=Vector2.new(.5,0),TextXAlignment=Enum.TextXAlignment.Center,TextTransparency=1,ZIndex=6})
	self.saidAt=os.clock()
	task.spawn(function()
		-- (the letters first: one picture; then the ground, the brush and the gate, one after the other)
		local ok=false
		pcall(function() ok=I.ready() end)
		if not ok or not root.Parent then if not ok and failed then root.Visible=false;self.broken=true;failed() end return end
		self.nameAt=os.clock()
		for _,q in {{"ridges",V.RIDGES,1},{"dots",C.ivory,1},{"sp_map",V.BRUSH,2},{"map",Color3.new(1,1,1),3}} do
			local g=I.draw(root,q[1],q[2],{ImageTransparency=1,ZIndex=q[3]})
			self[q[1]]=g
			-- (what a brush lays: it is seen up to where the brush is)
			if q[3]>1 then self["wipe_"..q[1]]=K.make("UIGradient",g,{Rotation=16,Offset=Vector2.new(-V.REACH,0),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.46,0),NumberSequenceKeypoint.new(.56,1),NumberSequenceKeypoint.new(1,1)})}) end
			pcall(I.art,q[1])
			g:SetAttribute("At",os.clock())
			self.laid=nil
		end
	end)
	return self
end

-- ------------------------------------------------------------------ places
function V:lay(view)
	local M=if view.Y<560 and view.X>view.Y then V.PHONE else V.WIDE
	local W,H=view.X,view.Y
	-- (a window taller than wide: the name still fits it)
	local h=math.min(H,W*.92)
	local mid=W/2
	local function y(v) return H/2+(v-.5)*h end
	local function put(t,baseline,v) local z=math.max(v*h*self.F.EM,K.LEAST.read);t.TextSize=z;t.Size=UDim2.fromOffset(0,z);t.Position=UDim2.fromOffset(mid,y(baseline)-z*self.F.BASE/self.F.EM) end
	put(self.tip,M.tip[1],M.tip[2]);put(self.work,M.state[1],M.state[2])
	if self.ridges then self.ridges.Position=UDim2.fromOffset(0,H*.52);self.ridges.Size=UDim2.fromOffset(W,H*.48) end
	-- (large at its top right, as the picture has them)
	if self.dots then local k=math.max(W/1600,.5);self.dots.Position=UDim2.fromOffset(W-640*k,0);self.dots.Size=UDim2.fromOffset(640*k,512*k) end
	for name,q in {sp_map=M.brush,map=M.gate} do local g=self[name];if g then g.Position=UDim2.fromOffset(mid-q[2]*h/2,y(q[1]));g.Size=UDim2.fromOffset(q[2]*h,q[2]*h) end end
	-- (its letters are made again for another window only, not for each picture that comes)
	local size=view.X.."|"..view.Y
	if self.nameAt and self.named~=size then
		self.named=size
		if self.name then self.name:Destroy() end
		local cap=M.name[2]*h
		local f=K.make("Frame",self.root,{Name="GameName",BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),ZIndex=4})
		self.name=f
		self.letters,self.edge={},{}
		local word=I.word(f,cap,I.C.ivory,{ZIndex=5},V.CUT);word.set(V.NAME,true)
		f.Position=UDim2.fromOffset(mid-word.width/2,y(M.name[1]))
		for _,d in word.gui:GetDescendants() do if d:IsA("ImageLabel") then table.insert(self.letters,d) end end
		-- the night round them, where they lie on the brush
		local r=V.EDGE*cap
		for k=1,8 do
			local a=k/8*2*math.pi
			local e=I.word(f,cap,I.C.night,{ZIndex=4,Position=UDim2.fromOffset(math.cos(a)*r,math.sin(a)*r)},V.CUT);e.set(V.NAME,true)
			for _,d in e.gui:GetDescendants() do if d:IsA("ImageLabel") then table.insert(self.edge,d) end end
		end
		self.width=word.width
		-- how far it is
		self.bar=self.bar or require(script.Parent.InkBar).new(self.root,I.C.red,V.LEFT,5)
		self.bar:lay(mid-word.width/2,y(M.name[1])+cap*M.stroke[1],word.width,M.stroke[2]*h)
	end
	self.laid=view.X.."|"..view.Y.."|"..tostring(self.nameAt)
end

-- ------------------------------------------------------------------ what moves
function V:step(part:number,state:any?,progress:number?)
	if self.broken or not self.root.Parent then return end
	local now=os.clock()
	local view=self.root.AbsoluteSize
	if self.laid~=view.X.."|"..view.Y.."|"..tostring(self.nameAt) then self:lay(view) end
	local v=if self.left then 1-math.clamp((now-self.left)/self.leaves,0,1) else 1
	if state and not self.left then
		local i=(self.first-1+math.floor((now-self.saidAt)/V.EACH))%#V.TIPS+1
		if self.tip.Text~=V.TIPS[i] then self.tip.Text=V.TIPS[i];self.tipAt=now end
		self.work.Text=V.doing(state,progress)
	end
	self.part=part
	local n=if self.nameAt then ease(now-self.nameAt,0,.25)*v else 0
	for _,g in self.letters or {} do g.ImageTransparency=1-n end
	for _,g in self.edge or {} do g.ImageTransparency=1-n end
	if self.bar then self.bar:set(part);self.bar.back.ImageTransparency=1-n;self.bar.fill.ImageTransparency=1-n end
	self.tip.TextTransparency=1-ease(now-(self.tipAt or now),.10,.30)*v;self.work.TextTransparency=1-ease(now-self.saidAt,.10,.30)*v
	for name,most in {ridges=.26,dots=.08,sp_map=.95,map=1} do
		local g=self[name];local at=g and g:GetAttribute("At")
		if at then g.ImageTransparency=1-most*ease(now-at,0,.35)*v end
	end
	-- its blue stroke in one go; then the brush paints the gate from the left as the village stands up
	local whole=self.left~=nil or K.reduced()
	if self.wipe_sp_map then self.wipe_sp_map.Offset=Vector2.new(V.REACH*(if whole then 1 else 2*ease(now-(self.sp_map:GetAttribute("At") or now),0,.55)-1),0) end
	if self.wipe_map then
		self.seen=(self.seen or 0)+(V.painted(part)-(self.seen or 0))*.08
		self.wipe_map.Offset=Vector2.new(V.REACH*(if whole then 1 else 2*self.seen-1),0)
	end
end
function V:leave(seconds:number) if not self.left then self.left=os.clock();self.leaves=math.max(seconds,.01) end end
return V
