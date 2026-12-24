--!strict
-- (DESIGN 18/12, version 2) The ink HUD's pure parts (Client/InkHud draws):
-- the chakra's colours, the eight's states, the cut title's geometry.
-- Headless: tests/InkHud.spec.luau.
local Text=require(game:GetService("ReplicatedStorage").NinjaDuel.Text)
local Ink={}
-- The five natures of the ninja's tree (Shared/NinjaTree, the player's
-- NinjaNature attribute); without one, the wind's jade of the canvas.
Ink.CHAKRA={
	Fire=Color3.fromRGB(255,122,69),Wind=Color3.fromRGB(111,227,193),Lightning=Color3.fromRGB(185,168,255),
	Earth=Color3.fromRGB(217,163,95),Water=Color3.fromRGB(91,176,255),
}
Ink.NATURE_NAME={Fire="Fire",Wind="Wind",Lightning="Lightning",Earth="Earth",Water="Water"}
Ink.DEFAULT="Wind"
Ink.INK=Color3.fromRGB(20,16,17)
Ink.CREAM=Color3.fromRGB(242,237,228)
Ink.GOLD=Color3.fromRGB(227,181,102)
Ink.SEAL=Color3.fromRGB(184,32,42)
-- The cut's angle (degrees) and the halves' slide (px at scale 1).
Ink.CUT={angle=-4,slide=3,at=.56}
-- The eight prodigies' faces (assets/ui/v2/nd_face_*.png), by kit.
Ink.FACES={Legion="nd_face_naruto",Lion="nd_face_sasuke",Leaf="nd_face_lee",GentleFist="nd_face_neji",
	Sand="nd_face_gaara",Copycat="nd_face_kakashi",Mirage="nd_face_itachi",Flashstep="nd_face_minato"}
Ink.STARTERS={Legion=true,Lion=true,Leaf=true}

function Ink.chakraOf(nature:any):Color3
	return Ink.CHAKRA[nature] or Ink.CHAKRA[Ink.DEFAULT]
end
-- The chip under his name: his nature, or what to do to get one.
function Ink.natureLine(nature:any):string
	local n=Ink.NATURE_NAME[nature]
	return if n then "Chakra · "..n else "No nature yet"
end
-- The eight's states (pure): beaten (his seal), target (ringed with his
-- chakra), unmet (ink). Before the first win the three at the gate are the
-- targets; after it, the next unbeaten one in the board's order.
function Ink.eightStates(c:any,order:{string}):{[string]:string}
	local out={}
	local beaten=(c and c.beaten) or {}
	local any=false
	for _,kit in order do if beaten[kit] then any=true end end
	local nextOne=nil
	for _,kit in (c and c.order) or order do
		if not beaten[kit] and not nextOne then nextOne=kit end
	end
	for _,kit in order do
		if beaten[kit] then out[kit]="beaten"
		elseif (not any and Ink.STARTERS[kit]) or (any and kit==nextOne) then out[kit]="target"
		else out[kit]="unmet" end
	end
	return out
end
-- Where the top-left corner of a child must sit inside a turned clipping
-- window so that, turned back, it lands at `want` (container px): the
-- window's centre `wc`, its size `ws`, the child's size `cs`, the turn `deg`.
function Ink.unturn(want:Vector2,cs:Vector2,wc:Vector2,ws:Vector2,deg:number):Vector2
	local d=(want+cs/2)-wc
	local r=math.rad(-deg)
	local x=d.X*math.cos(r)-d.Y*math.sin(r)
	local y=d.X*math.sin(r)+d.Y*math.cos(r)
	return Vector2.new(ws.X/2+x-cs.X/2,ws.Y/2+y-cs.Y/2)
end

-- (23/12, seen in Studio: « THE LOUDMOUTH, THE AVENGER, THE HARD WORKER » ran out
-- of its ink, over a tree) The goal's brush stroke fades from two thirds of its
-- length: it is drawn as long as its words need, no further than the map (`room`).
-- `right`: where the words end; all in the stroke's own units.
Ink.STROKE_FULL=.64
function Ink.strokeWidth(right:number,width:number,room:number?):number
	return math.clamp(right/Ink.STROKE_FULL,width,math.max(width,room or width))
end

Ink.ORDER={"Legion","Lion","Leaf","GentleFist","Sand","Copycat","Mirage","Flashstep"}
-- (24/12, Studio: « YOUR FIRST DUEL » across the screen, coming back from it) (pure) A
-- goal's band {chapter, head, sub, hold, style} that waited behind a page, and is no
-- longer the goal (`goal`): not said. A level, a rank (its style) is always said.
function Ink.stale(b:any,goal:any):boolean
	return b~=nil and b[1]==nil and b[5]==nil and type(goal)=="string" and goal~="" and Text.upper(b[2] or "")~=Text.upper(goal)
end
return Ink
