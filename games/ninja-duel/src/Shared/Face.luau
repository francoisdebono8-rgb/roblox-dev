-- Cartoon faces drawn in 2D on the head (user 29/10 14:07: "il manque une
-- expression faciale énorme"). Each eye and the mouth is a SurfaceGui on its
-- own invisible plate laid tangent to the round head, so the drawing hugs the
-- curve. The server builds the face (Face.build); the client drives it
-- (Face.set with an expression name, Face.blink, Face.tint for the
-- Sharingan / fox eyes). Nothing here touches gameplay.
local Face={}

-- The head the looks are built on (Server/Looks.form): the classic rounded
-- Head mesh, upright and round in plan, 0.9 in radius, straight-sided from
-- STRAIGHT below to STRAIGHT above the centre, rounding off beyond.
Face.Head=Vector3.new(.9,.93,.9)
Face.Radius=Face.Head.X
local STRAIGHT=.5
local PPS=320

local function new(class,props,parent)
	local i=Instance.new(class)
	for k,v in props do (i::any)[k]=v end
	if parent then i.Parent=parent end
	return i
end
local function round(parent,radius)
	return new("UICorner",{CornerRadius=UDim.new(radius or .5,0)},parent)
end

-- A plate tangent to the head at `angle` (degrees, + toward the fighter's
-- right) and height `y` (head space), facing out.
-- The squarer head of the Blender looks (tools/blender/nd_look.HEAD_PROFILE,
-- same numbers): (y, half-width, half-depth, squareness).
Face.BoxProfile={{-.95,.55,.56,2.6},{-.82,.74,.74,2.8},{-.55,.86,.83,3.2},{-.2,.9,.86,3.4},
	{.25,.9,.86,3.4},{.6,.86,.83,3.2},{.84,.72,.72,2.8},{.95,.45,.46,2.4}}
local SHAPE="can"
function Face.useShape(shape) SHAPE=shape or "can" end
function Face.boxSection(y)
	local P=Face.BoxProfile
	if y<=P[1][1] then return P[1][2],P[1][3],P[1][4] end
	for i=1,#P-1 do
		local a,b=P[i],P[i+1]
		if y<=b[1] then
			local t=(y-a[1])/(b[1]-a[1])
			return a[2]+(b[2]-a[2])*t,a[3]+(b[3]-a[3])*t,a[4]+(b[4]-a[4])*t
		end
	end
	local l=P[#P];return l[2],l[3],l[4]
end
local function onBox(angle,y,out)
	local hx,hz,n=Face.boxSection(y)
	local x=math.sin(math.rad(angle))*hx
	local t=math.min(.999,math.abs(x)/hx)
	local z=-hz*(1-t^n)^(1/n)
	local gx=math.sign(x)*t^(n-1)/hx
	local gz=-((math.abs(z)/hz)^(n-1))/hz
	local _,hz2=Face.boxSection(y+.02)
	local _,hz1=Face.boxSection(y-.02)
	local dbdy=(hz2-hz1)/.04
	local nrm=Vector3.new(gx,-dbdy*math.abs(gz),gz).Unit
	local p=Vector3.new(x,y,z)+nrm*(out or .006)
	return CFrame.lookAt(p,p+nrm)
end
function Face.onHead(angle,y,out)
	if SHAPE=="box" then return onBox(angle,y,out) end
	local h=Face.Head
	local a=math.rad(angle)
	local over=math.max(0,math.abs(y)-STRAIGHT)/(h.Y-STRAIGHT)
	local k=math.sqrt(math.max(0,1-over*over))
	local p=Vector3.new(h.X*k*math.sin(a),y,-h.Z*k*math.cos(a))
	local tilt=math.sign(y)*over
	local n=(Vector3.new(math.sin(a)*k,0,-math.cos(a)*k)+Vector3.new(0,tilt,0)).Unit
	p+=n*(out or .006)
	return CFrame.lookAt(p,p+n)
end
-- The angle (degrees) at which the head's surface is `x` studs off centre at
-- height `y`.
function Face.angleAt(x,y)
	if SHAPE=="box" then
		local hx=Face.boxSection(y)
		return math.deg(math.asin(math.clamp(x/hx,-1,1)))
	end
	local h=Face.Head
	local over=math.max(0,math.abs(y)-STRAIGHT)/(h.Y-STRAIGHT)
	local k=math.sqrt(math.max(.05,1-over*over))
	return math.deg(math.asin(math.clamp(x/(h.X*k),-1,1)))
end

local function plate(model,name,size,cf)
	local head=model:FindFirstChild("Head")
	if not head then return nil,nil end
	local p=new("Part",{Name=name,Size=Vector3.new(size.X,size.Y,.02),Transparency=1,CanCollide=false,CanQuery=false,CanTouch=false,
		Massless=true,Anchored=false,CastShadow=false,CFrame=head.CFrame*cf})
	new("WeldConstraint",{Part0=head,Part1=p},p)
	p.Parent=model
	local gui=new("SurfaceGui",{Name="Drawing",Face=Enum.NormalId.Front,SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud,PixelsPerStud=PPS,
		LightInfluence=.55,Brightness=1.15,ZOffset=1,ClipsDescendants=false,ResetOnSpawn=false},p)
	return p,gui
end

-- Positions and sizes in studs on a plate of size `w` x `h`, origin at its
-- centre, y down.
local function at(w,h,x,y) return UDim2.fromScale(.5+x/w,.5+y/h) end
local function sz(w,h,x,y) return UDim2.fromScale(x/w,y/h) end

local EW,EH=.62,.82 -- eye plate
local MW,MH=.7,.42 -- mouth plate

-- (13/11, issue #73, François) The Sharingan, one per fighter and per form:
-- real commas (tomoe), not dots; how many is a setting, easy to change back
-- ("forme de base" = outside the awakening; the awakened count is François's
-- "oui peut-être": he judges it in play). Only Itachi has the Mangekyō at this
-- age, and only at given moments (his Tsukuyomi): Face.mangekyoFor.
Face.SHARINGAN={
	Lion={base=2,awake=3},    -- Sasuke (awake: the Curse Mark)
	Copycat={base=2,awake=3}, -- Kakashi, one eye (awake: the uncovered Sharingan)
	Mirage={base=3,awake=3,mangekyo=true}, -- Itachi
	Flicker={base=3,awake=3}, -- Shisui (no Mangekyō yet: Wave2)
	Rival={base=3,awake=3},   -- Madara, child
}
local ALIAS={Sasuke="Lion",Kakashi="Copycat",Itachi="Mirage",Shisui="Flicker",Madara="Rival"}
function Face.tomoeFor(id,awake)
	local s=Face.SHARINGAN[id or ""] or Face.SHARINGAN[ALIAS[id or ""] or ""]
	if not s then return 3 end
	return math.clamp(if awake then (s.awake or s.base) else s.base,1,3)
end
-- Where the commas sit for 1, 2 or 3 (degrees, 0 = right, screen y down).
Face.TOMOE_LAYOUT={{-90},{-90,90},{-90,30,150}}
local INK=Color3.fromRGB(16,8,10)
-- One comma: a round head and a tail that tapers off along the ring,
-- trailing behind the way the pattern turns.
local function comma(parent,i)
	local head=new("Frame",{Name="Tomoe",AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromScale(.22,.22),BackgroundColor3=INK,BorderSizePixel=0,ZIndex=3},parent)
	round(head,.5)
	local tail=new("Frame",{Name="Tail",AnchorPoint=Vector2.new(0,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(1.5,.78),
		BackgroundColor3=INK,BorderSizePixel=0,ZIndex=3},head)
	round(tail,.5)
	new("UIGradient",{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.55,0),NumberSequenceKeypoint.new(1,.85)})},tail)
	head:SetAttribute("Slot",i)
	return head
end
-- Places `count` commas (1-3) on a drawing made by Face.drawSharingan.
function Face.setTomoe(drawing,count)
	if not drawing then return end
	count=math.clamp(count or 3,1,3)
	local layout=Face.TOMOE_LAYOUT[count]
	for _,t in drawing:GetChildren() do
		if t.Name=="Tomoe" then
			local slot=t:GetAttribute("Slot") or 1
			local deg=layout[slot]
			t.Visible=deg~=nil
			if deg then
				local a=math.rad(deg)
				t.Position=UDim2.fromScale(.5+.3*math.cos(a),.5+.3*math.sin(a))
				-- the tail follows the ring backward (the pattern turns clockwise)
				t.Rotation=deg-90-24
			end
		end
	end
	drawing:SetAttribute("Tomoe",count)
end
-- The Sharingan drawn into `parent` (an iris, or a billboard): a square
-- overlay with the dark ring the commas ride on.
function Face.drawSharingan(parent,count)
	local d=new("Frame",{Name="Sharingan",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(1,1),
		BackgroundTransparency=1,Visible=false,ZIndex=2},parent)
	new("UIAspectRatioConstraint",{AspectRatio=1},d)
	local ring=new("Frame",{Name="Ring",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.6,.6),BackgroundTransparency=1,ZIndex=2},d)
	round(ring,.5)
	new("UIStroke",{Thickness=2,Color=INK,Transparency=.15},ring)
	for i=1,3 do comma(d,i) end
	Face.setTomoe(d,count or 3)
	return d
end
-- Itachi's Mangekyō: a black pinwheel of three curved blades round the pupil.
function Face.drawMangekyo(parent)
	local d=new("Frame",{Name="Mangekyo",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(1,1),
		BackgroundTransparency=1,Visible=false,ZIndex=2},parent)
	new("UIAspectRatioConstraint",{AspectRatio=1},d)
	local core=new("Frame",{Name="Core",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.3,.3),BackgroundColor3=INK,BorderSizePixel=0,ZIndex=3},d)
	round(core,.5)
	for k=0,2 do
		local a=k*120
		-- each blade: out from the pupil, then bent along the rim
		for _,seg in {{r=.13,len=.34,bend=10,w=.2,off=0},{r=.33,len=.3,bend=62,w=.16,off=22},{r=.44,len=.16,bend=95,w=.1,off=38}} do
			local ang=math.rad(a+seg.off)
			local blade=new("Frame",{Name="Blade",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5+seg.r*math.cos(ang),.5+seg.r*math.sin(ang)),
				Size=UDim2.fromScale(seg.len,seg.w),Rotation=a+seg.bend,BackgroundColor3=INK,BorderSizePixel=0,ZIndex=3},d)
			round(blade,.5)
		end
	end
	local rim=new("Frame",{Name="Rim",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.94,.94),BackgroundTransparency=1,ZIndex=2},d)
	round(rim,.5)
	new("UIStroke",{Thickness=2,Color=INK,Transparency=.3},rim)
	return d
end
-- (client) Itachi's eyes turn to the Mangekyō for `seconds` (Effects reads it).
function Face.mangekyoFor(model,seconds,clock)
	if not model then return end
	pcall(function() model:SetAttribute("NDMangekyoUntil",(clock or os.clock)()+seconds) end)
end
function Face.mangekyoOn(model,clock)
	local ok,v=pcall(function() return model:GetAttribute("NDMangekyoUntil") end)
	return ok and type(v)=="number" and v>(clock or os.clock)()
end

-- spec fields (all optional): iris, irisDark, pupil (false = none), style
-- ("normal" | "round" | "pale" | "ringed"), sclera (Vector2 studs), eyeX,
-- eyeY, brow (Color3, false = none), browThick, lash, skin, mood (the idle
-- expression), mouth (false = hidden), cheeks ("whiskers", "line"), lids (0-1 resting
-- droop).
function Face.build(model,spec)
	spec=spec or {}
	-- Headless tests have no UI classes: the face is cosmetic, skip it.
	if UDim==nil or UDim2==nil or ColorSequence==nil or Vector2==nil then model:SetAttribute("FaceMood",spec.mood or "calm");return nil end
	local eyes=model:FindFirstChild("Eyes");if eyes then eyes.Transparency=1 end
	local lash=spec.lash or Color3.fromRGB(28,24,30)
	local sclera=spec.sclera or Vector2.new(.34,.3)
	local face={spec=spec,eyes={},model=model}
	local ex=spec.eyeX or .32
	local ey=spec.eyeY or -.06
	local eyeAngle=Face.angleAt(ex,ey)
	for _,s in {-1,1} do
		local part,gui=plate(model,"FaceEye",Vector2.new(EW,EH),Face.onHead(s*eyeAngle,ey))
		if not gui then continue end
		local e={side=s,part=part,gui=gui}
		-- The white: clipped so the lids and the look can cut the iris.
		e.white=new("CanvasGroup",{Name="White",AnchorPoint=Vector2.new(.5,.5),Position=at(EW,EH,0,0),Size=sz(EW,EH,sclera.X,sclera.Y),
			BackgroundColor3=Color3.fromRGB(250,250,246),BorderSizePixel=0},gui)
		round(e.white,.5)
		local iw=sclera.X*(if spec.style=="round" then .5 else .56)
		local ih=sclera.Y*(if spec.style=="round" then .62 else .8)
		e.iris=new("Frame",{Name="Iris",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.56),Size=UDim2.fromScale(iw/sclera.X,ih/sclera.Y),
			BackgroundColor3=spec.iris or Color3.fromRGB(70,110,200),BorderSizePixel=0},e.white)
		round(e.iris,.5)
		e.gradient=new("UIGradient",{Rotation=90,Color=ColorSequence.new(spec.irisDark or (spec.iris or Color3.fromRGB(70,110,200)):Lerp(Color3.new(),.45),spec.iris or Color3.fromRGB(70,110,200))},e.iris)
		if spec.style=="ringed" then new("UIStroke",{Thickness=3,Color=(spec.iris or Color3.new()):Lerp(Color3.new(),.5)},e.iris) end
		if spec.pupil~=false then
			e.pupil=new("Frame",{Name="Pupil",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.52),Size=UDim2.fromScale(.42,.42),
				BackgroundColor3=Color3.fromRGB(16,14,20),BorderSizePixel=0},e.iris)
			round(e.pupil,.5)
		end
		-- The Sharingan (real commas, their number per fighter: Face.SHARINGAN),
		-- shown by Face.tint(..., "sharingan"); the Mangekyō only for those
		-- who have it (spec.mangekyo).
		e.tomoe={}
		e.sharingan=Face.drawSharingan(e.iris,spec.tomoe or 3)
		e.sharingan.Visible=spec.sharingan==true
		if spec.mangekyo then e.mangekyo=Face.drawMangekyo(e.iris) end
		e.shine=new("Frame",{Name="Shine",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.34,.3),Size=UDim2.fromScale(.32,.26),
			BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0},e.iris)
		round(e.shine,.5)
		e.shine2=new("Frame",{Name="Shine",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.66,.74),Size=UDim2.fromScale(.14,.12),
			BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,BackgroundTransparency=.2},e.iris)
		round(e.shine2,.5)
		if spec.style=="pale" then
			e.iris.BackgroundColor3=spec.iris or Color3.fromRGB(226,222,240)
			e.gradient.Color=ColorSequence.new(Color3.fromRGB(200,196,224),spec.iris or Color3.fromRGB(236,232,248))
			e.shine.Visible=false;e.shine2.Visible=false
		end
		-- The dark ring Gaara never sleeps off.
		if spec.ring then
			e.ring=new("Frame",{Name="Ring",AnchorPoint=Vector2.new(.5,.5),Position=at(EW,EH,0,0),Size=sz(EW,EH,sclera.X+.08,sclera.Y+.09),BackgroundTransparency=1,ZIndex=0},gui)
			round(e.ring,.5)
			new("UIStroke",{Thickness=12,Color=spec.ring,Transparency=.05},e.ring)
		end
		-- The upper lash line and its flick at the outer corner.
		e.lash=new("Frame",{Name="Lash",AnchorPoint=Vector2.new(.5,.5),Size=sz(EW,EH,sclera.X*1.06,spec.lashThick or .05),BackgroundColor3=lash,BorderSizePixel=0,ZIndex=3},gui)
		round(e.lash,.5)
		e.flick=new("Frame",{Name="Flick",AnchorPoint=Vector2.new(.5,.5),Size=sz(EW,EH,.09,.04),BackgroundColor3=lash,BorderSizePixel=0,ZIndex=3},gui)
		round(e.flick,.5)
		-- The upper lid: skin over the top of the white, lowered to narrow the
		-- eye. It lives inside the white so it is clipped to its round shape.
		e.lid=new("Frame",{Name="Lid",AnchorPoint=Vector2.new(.5,1),Position=UDim2.fromScale(.5,0),Size=UDim2.fromScale(1.3,1),
			Visible=false,BackgroundColor3=spec.skin or Color3.fromRGB(246,214,186),BorderSizePixel=0,ZIndex=2},e.white)
		-- Closed-eye strokes: a curve (blink, KO), a ^ (happy), a > (hurt).
		e.closed={}
		for k=1,2 do
			local c=new("Frame",{Name="Closed",AnchorPoint=Vector2.new(.5,.5),Size=sz(EW,EH,sclera.X*.62,.05),BackgroundColor3=lash,BorderSizePixel=0,Visible=false,ZIndex=3},gui)
			round(c,.5)
			e.closed[k]=c
		end
		if spec.brow~=false then
			e.brow=new("Frame",{Name="Brow",AnchorPoint=Vector2.new(.5,.5),Size=sz(EW,EH,sclera.X*(spec.browWide or 1.05),spec.browThick or .055),
				BackgroundColor3=spec.brow or lash,BorderSizePixel=0,ZIndex=4},gui)
			round(e.brow,.5)
		end
		-- Whisker marks on the cheek, below and outside the eye.
		if spec.cheeks=="whiskers" then
			for k=0,2 do
				local w=new("Frame",{Name="Whisker",AnchorPoint=Vector2.new(.5,.5),Position=at(EW,EH,s*-.06,.24+k*.07),Size=sz(EW,EH,.26,.022),
					Rotation=s*-(8-k*8),BackgroundColor3=Color3.fromRGB(96,62,48),BorderSizePixel=0},gui)
				round(w,.5)
			end
		end
		-- (01/01, DESIGN) one thin stroke on each cheek (the tournament's examiner)
		if spec.cheeks=="line" then
			local w=new("Frame",{Name="CheekLine",AnchorPoint=Vector2.new(.5,.5),Position=at(EW,EH,s*.05,.27),Size=sz(EW,EH,.15,.018),
				Rotation=s*-38,BackgroundColor3=Color3.fromRGB(120,82,66),BorderSizePixel=0},gui)
			round(w,.5)
		end
		table.insert(face.eyes,e)
	end
	if spec.mouth~=false then
		local part,gui=plate(model,"FaceMouth",Vector2.new(MW,MH),Face.onHead(0,spec.mouthY or -.42))
		if gui then
			local m={part=part,gui=gui}
			local lip=spec.lip or Color3.fromRGB(110,56,52)
			-- A short line (calm), its curved version (smile), an open mouth
			-- with a tongue (shout, hurt), teeth (grin, grit).
			m.line=new("Frame",{Name="Line",AnchorPoint=Vector2.new(.5,.5),Position=at(MW,MH,0,0),Size=sz(MW,MH,.16,.028),BackgroundColor3=lip,BorderSizePixel=0},gui)
			round(m.line,.5)
			m.curveBox=new("Frame",{Name="Curve",AnchorPoint=Vector2.new(.5,0),Position=at(MW,MH,0,-.01),Size=sz(MW,MH,.3,.12),BackgroundTransparency=1,ClipsDescendants=true},gui)
			m.curve=new("Frame",{Name="Arc",AnchorPoint=Vector2.new(.5,1),Position=UDim2.fromScale(.5,1),Size=UDim2.fromScale(.8,1.9),BackgroundTransparency=1},m.curveBox)
			round(m.curve,.5)
			m.curveStroke=new("UIStroke",{Thickness=8,Color=lip},m.curve)
			m.open=new("CanvasGroup",{Name="Open",AnchorPoint=Vector2.new(.5,.5),Position=at(MW,MH,0,.03),Size=sz(MW,MH,.22,.16),BackgroundColor3=Color3.fromRGB(86,26,32),BorderSizePixel=0},gui)
			round(m.open,.5)
			m.tongue=new("Frame",{Name="Tongue",AnchorPoint=Vector2.new(.5,0),Position=UDim2.fromScale(.5,.6),Size=UDim2.fromScale(.7,.6),BackgroundColor3=Color3.fromRGB(226,104,110),BorderSizePixel=0},m.open)
			round(m.tongue,.5)
			m.upper=new("Frame",{Name="Teeth",AnchorPoint=Vector2.new(.5,0),Position=UDim2.fromScale(.5,0),Size=UDim2.fromScale(1,.26),BackgroundColor3=Color3.fromRGB(250,248,242),BorderSizePixel=0},m.open)
			m.teeth=new("Frame",{Name="Grit",AnchorPoint=Vector2.new(.5,.5),Position=at(MW,MH,0,.02),Size=sz(MW,MH,.24,.085),BackgroundColor3=Color3.fromRGB(250,248,242),BorderSizePixel=0},gui)
			round(m.teeth,.35)
			new("UIStroke",{Thickness=5,Color=lip},m.teeth)
			new("Frame",{Name="Gap",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.new(1,-4,0,3),BackgroundColor3=lip:Lerp(Color3.new(1,1,1),.35),BorderSizePixel=0},m.teeth)
			face.mouth=m
		end
	end
	model:SetAttribute("FaceMood",spec.mood or "calm")
	model:SetAttribute("FaceLids",spec.lids or 0)
	Face.set(face,spec.mood or "calm")
	return face
end

-- Expressions: eye shape, brow, mouth.
--   eye  open | narrow | wide | closed | happy | squeeze | ko
--   brow calm | angry | worry | up | flat
--   mouth line | smile | smirk | grin | open | shout | grit | o | frown
Face.Moods={
	calm={eye="open",brow="calm",mouth="line"},
	cool={eye="narrow",brow="flat",mouth="line"},
	lazy={eye="lazy",brow="flat",mouth="line"},
	cheer={eye="open",brow="up",mouth="grin"},
	gentle={eye="open",brow="calm",mouth="smile"},
	smirk={eye="narrow",brow="flat",mouth="smirk"},
	smug={eye="open",brow="angry",mouth="smirk"},
	stare={eye="narrow",brow="flat",mouth="line"},
	fierce={eye="open",brow="angry",mouth="grit"},
	fight={eye="narrow",brow="angry",mouth="grit"},
	focus={eye="narrow",brow="angry",mouth="line"},
	shout={eye="narrow",brow="angry",mouth="shout"},
	hurt={eye="squeeze",brow="worry",mouth="open"},
	stun={eye="wide",brow="worry",mouth="o"},
	ko={eye="ko",brow="worry",mouth="o"},
	win={eye="happy",brow="up",mouth="grin"},
}
local function look(face) return face end

function Face.find(model)
	local face={model=model,eyes={},spec={}}
	for _,p in model:GetChildren() do
		if p.Name=="FaceEye" then
			local gui=p:FindFirstChild("Drawing")
			if gui then
				local white=gui:FindFirstChild("White")
				local iris=white and white:FindFirstChild("Iris")
				local e={part=p,gui=gui,white=white,iris=iris,pupil=iris and iris:FindFirstChild("Pupil"),lid=white and white:FindFirstChild("Lid"),
					lash=gui:FindFirstChild("Lash"),flick=gui:FindFirstChild("Flick"),brow=gui:FindFirstChild("Brow"),ring=gui:FindFirstChild("Ring"),
					gradient=iris and iris:FindFirstChildOfClass("UIGradient"),closed={},tomoe={}}
				for _,c in gui:GetChildren() do if c.Name=="Closed" then table.insert(e.closed,c) end end
				if iris then
					for _,t in iris:GetChildren() do if t.Name=="Tomoe" then table.insert(e.tomoe,t) end end -- (places built before 13/11)
					e.sharingan=iris:FindFirstChild("Sharingan");e.mangekyo=iris:FindFirstChild("Mangekyo")
				end
				e.side=if (model:FindFirstChild("Head") and (model.Head.CFrame:PointToObjectSpace(p.Position).X>0)) then 1 else -1
				table.insert(face.eyes,e)
			end
		elseif p.Name=="FaceMouth" then
			local gui=p:FindFirstChild("Drawing")
			if gui then
				local curveBox=gui:FindFirstChild("Curve")
				local open=gui:FindFirstChild("Open")
				face.mouth={part=p,gui=gui,line=gui:FindFirstChild("Line"),curveBox=curveBox,curve=curveBox and curveBox:FindFirstChild("Arc"),
					open=open,tongue=open and open:FindFirstChild("Tongue"),upper=open and open:FindFirstChild("Teeth"),teeth=gui:FindFirstChild("Grit")}
			end
		end
	end
	if #face.eyes==0 then return nil end
	return face
end

-- A frame's resting box, kept as attributes so a client that finds the face
-- (Face.find) reads the built size, not the narrowed one the server set.
local function restOf(obj)
	local size,pos=obj:GetAttribute("RestSize"),obj:GetAttribute("RestPos")
	if not size then
		size,pos=obj.Size,obj.Position
		obj:SetAttribute("RestSize",size);obj:SetAttribute("RestPos",pos)
	end
	return {size=size,pos=pos}
end
local function coverOf(eye,droop)
	return if eye=="narrow" then .3 elseif eye=="lazy" then .5 elseif eye=="wide" then 0 else droop
end
local function eyeShape(e,eye,brow,droop,browEye)
	local s=e.side
	local white=e.white
	if not white then return end
	-- The white's resting box, read back from its build size.
	e.base=e.base or restOf(white)
	local bx,by=e.base.size.X.Scale,e.base.size.Y.Scale
	local px,py=e.base.pos.X.Scale,e.base.pos.Y.Scale
	local open=eye=="open" or eye=="narrow" or eye=="wide" or eye=="lazy"
	white.Visible=open
	if e.ring then e.ring.Visible=true end
	-- Lid: how much of the white it covers (0 open .. 1 shut), and its slant.
	local cover=coverOf(eye,droop)
	local tilt=if brow=="angry" then 14 elseif brow=="worry" then -10 elseif brow=="flat" then 7 else 0
	local height=if eye=="wide" then by*1.12 else by
	-- A narrowed eye is a shorter white whose top edge comes down to the lash
	-- line (user 29/10 15:58: the skin-coloured lid drawn over the white is
	-- not clipped on a 3D face and showed as a pale box above the eye).
	local shown=height*(1-cover)
	white.Size=UDim2.fromScale(bx*(if eye=="wide" then 1.06 else 1),shown)
	white.Position=UDim2.fromScale(px,py+height*cover/2)
	if e.lid then e.lid.Visible=false end
	if e.ring then
		e.ringBase=e.ringBase or restOf(e.ring).size
		e.ring.Size=UDim2.fromScale(e.ringBase.X.Scale,e.ringBase.Y.Scale-height+shown)
		e.ring.Position=white.Position
	end
	if e.iris then
		e.irisBase=e.irisBase or restOf(e.iris)
		local ib=e.irisBase
		-- The iris keeps its size and place on the face; the shortened white
		-- trims its top (it slides down to sit inside).
		local ih=ib.size.Y.Scale*height
		local cy=py-height/2+ib.pos.Y.Scale*height
		local top=py-height/2+height*cover
		local h=math.min(ih,shown*.96)
		cy=math.max(cy,top+h/2)
		e.iris.Size=UDim2.fromScale(ib.size.X.Scale,h/math.max(shown,1e-3))
		e.iris.Position=UDim2.fromScale(.5,(cy-top)/math.max(shown,1e-3))
		-- (Audit 04/11) a fox tint keeps its slit through blinks and moods.
		if e.pupil then e.pupil.Size=if e.tintKind=="fox" then UDim2.fromScale(.16,.62) elseif eye=="wide" then UDim2.fromScale(.26,.26) else UDim2.fromScale(.42,math.min(.9,.42*ih/h)) end
	end
	-- Lash line rides the lid edge.
	local top=py-height/2+height*cover
	if e.lash then
		e.lash.Visible=open
		e.lash.Position=UDim2.fromScale(px,top+.008)
		e.lash.Rotation=s*tilt
		e.flick.Visible=open
		e.flick.Position=UDim2.fromScale(px-s*bx*.52,top+.02)
		e.flick.Rotation=s*-24
	end
	-- Closed strokes.
	local c1,c2=e.closed[1],e.closed[2]
	if c1 and c2 then
		c1.Visible=not open;c2.Visible=false
		local w=bx*.62
		if eye=="closed" or eye=="ko" then
			c1.Position=UDim2.fromScale(px,py+.03);c1.Rotation=0;c1.Size=UDim2.fromScale(w*1.2,c1.Size.Y.Scale)
		elseif eye=="happy" then
			-- ^ : two strokes meeting above the eye's centre.
			c2.Visible=true
			c1.Size=UDim2.fromScale(w*.62,c1.Size.Y.Scale);c2.Size=c1.Size
			c1.Position=UDim2.fromScale(px-bx*.17,py+.02);c1.Rotation=-34
			c2.Position=UDim2.fromScale(px+bx*.17,py+.02);c2.Rotation=34
		elseif eye=="squeeze" then
			-- > < : the point toward the nose.
			c2.Visible=true
			c1.Size=UDim2.fromScale(w*.66,c1.Size.Y.Scale);c2.Size=c1.Size
			c1.Position=UDim2.fromScale(px-s*bx*.02,py-.018);c1.Rotation=s*-26
			c2.Position=UDim2.fromScale(px-s*bx*.02,py+.05);c2.Rotation=s*26
		end
	end
	if e.brow then
		local up=if brow=="up" then -.045 elseif brow=="worry" then -.03 elseif brow=="angry" then .035 elseif brow=="flat" then .015 else .012
		local angle=if brow=="angry" then 20 elseif brow=="worry" then -16 elseif brow=="up" then -4 elseif brow=="flat" then 7 else -3
		-- The brow sits just above the lid edge (user 29/10: no gap between
		-- brows and narrowed eyes); a blink keeps it where the mood put it.
		local lidTop=py-height/2+height*coverOf(browEye or eye,droop)
		e.brow.Position=UDim2.fromScale(px+s*.012,lidTop-.1/EH+up)
		e.brow.Rotation=s*angle
	end
end

local function mouthShape(m,mouth)
	if not m or not m.line then return end
	-- (01/01, DESIGN, Studio) the smirk: the line, longer, up on one side. A turned frame does not clip: its arc was a whole ring.
	m.curveBox.Visible=mouth=="smile"
	local smirk=mouth=="smirk"
	m.line.Visible=mouth=="line" or mouth=="frown" or smirk
	m.line.Rotation=if smirk then -12 else 0
	m.line.Size=if smirk then sz(MW,MH,.24,.028) else sz(MW,MH,.16,.028)
	local open=mouth=="open" or mouth=="shout" or mouth=="o" or mouth=="grin"
	m.open.Visible=open
	if mouth=="shout" then m.open.Size=sz(MW,MH,.26,.22)
	elseif mouth=="grin" then m.open.Size=sz(MW,MH,.34,.15)
	elseif mouth=="o" then m.open.Size=sz(MW,MH,.1,.11)
	else m.open.Size=sz(MW,MH,.24,.13) end
	if m.upper then m.upper.Visible=mouth=="grin" or mouth=="shout";m.upper.Size=UDim2.fromScale(1,if mouth=="grin" then .42 else .26) end
	if m.tongue then m.tongue.Visible=mouth~="o" end
	m.teeth.Visible=mouth=="grit"
end

-- Apply an expression by name (Face.Moods) to a face from Face.build or
-- Face.find. Returns the face.
function Face.set(face,name,blink)
	if not face then return end
	local mood=Face.Moods[name] or Face.Moods.calm
	local eye=mood.eye
	if blink and (eye=="open" or eye=="narrow" or eye=="lazy" or eye=="wide") then eye="closed" end
	local droop=(face.spec and face.spec.lids) or 0
	if face.model then droop=face.model:GetAttribute("FaceLids") or droop end
	for _,e in face.eyes do eyeShape(e,eye,mood.brow,droop,mood.eye) end
	mouthShape(face.mouth,mood.mouth)
	face.current=name;face.blinking=blink
	return face
end

-- Iris colour override (nil restores): "sharingan" shows the commas
-- (`count` of them, 1-3, default 3), "mangekyo" the Mangekyō where the face
-- has one (else the three commas). `only` (-1 his left, 1 his right) tints one
-- eye: Kakashi's single Sharingan; the other eye is restored.
function Face.tint(face,tint,kind,only,count)
	if not face then return end
	for _,e in face.eyes do
		if not e.iris then continue end
		e.restore=e.restore or {color=e.iris.BackgroundColor3,gradient=e.gradient and e.gradient.Color}
		-- this eye's colour (nil: restored)
		local color=if tint~=nil and not (only and e.side~=only) then tint else nil
		if color then
			e.iris.BackgroundColor3=color
			if e.gradient then e.gradient.Color=ColorSequence.new(color:Lerp(Color3.new(),.35),color) end
		else
			e.iris.BackgroundColor3=e.restore.color
			if e.gradient and e.restore.gradient then e.gradient.Color=e.restore.gradient end
		end
		local mangekyo=color~=nil and kind=="mangekyo" and e.mangekyo~=nil
		local sharingan=color~=nil and (kind=="sharingan" or (kind=="mangekyo" and not mangekyo))
		for _,t in e.tomoe do t.Visible=sharingan end
		if e.sharingan then
			e.sharingan.Visible=sharingan
			if sharingan then Face.setTomoe(e.sharingan,if kind=="mangekyo" then 3 else count) end
		end
		if e.mangekyo then e.mangekyo.Visible=mangekyo end
		e.tintKind=if color then kind else nil
		if e.pupil then
			e.pupil.Visible=not mangekyo
			e.pupil.Size=if kind=="fox" and color then UDim2.fromScale(.16,.62) elseif sharingan then UDim2.fromScale(.26,.26) else UDim2.fromScale(.42,.42)
		end
		e.gui.LightInfluence=if color then .1 else .55
	end
end
Face.look=look
-- (24/12, Studio: a rival's head white on the page, in the street, on his clone) A new
-- Roblox head wears its face as its mesh's picture, with clear parts where the skin
-- shows; the engine fills them with the skin's colour only in a living model (a Humanoid
-- in it, in the world). A copy without one, or in a ViewportFrame, is white there. The
-- skin's colour then, and the same picture laid on it as a Decal, which keeps its clear
-- parts. Returns whether it changed anything.
function Face.pictured(head)
	local ok,id=pcall(function() return head:IsA("MeshPart") and head.TextureID or "" end)
	return ok and type(id)=="string" and id~=""
end
function Face.onSkin(model)
	local head=model and model:FindFirstChild("Head")
	if not head or not Face.pictured(head) or head:FindFirstChildOfClass("SurfaceAppearance") then return false end
	local decal=Instance.new("Decal")
	decal.Name="face";decal.Face=Enum.NormalId.Front;decal.Texture=head.TextureID
	head.TextureID=""
	decal.Parent=head
	return true
end

return Face
