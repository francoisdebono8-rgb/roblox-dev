-- (DEV 26/12, after the DESIGN's V7: passage-de-rang.svg, progression.svg) The plate of a rank, as it is worn on the
-- headband: La Porte cut in it, and its metal is the rank's (Shared/Ranked.Ranks). Four drawings one over the other
-- (Client/InkDuel « duel_plate… »), so that any metal goes in and that a blow can split it.
--   Plate.new(parent,rank,z,{part,alpha,ZIndex…})   `z`: the mock-up's size (the plate is 1.32 z by .74 z), its middle at the
--                                                   parent's place; `part`: "left" or "right", half of it
--   plate.rank(id)   another metal;   plate.see(v)  0..1
-- Presentation only.
local I=require(script.Parent.Ink)
local K=require(script.Parent.PageKit)
local C=I.C
local Plate={}
Plate.METAL={Academy=Color3.fromHex("#B98A5A"),Genin=Color3.fromHex("#C9CED8"),Chunin=Color3.fromHex("#D08B4E"),Jonin=Color3.fromHex("#DDE3EE"),Anbu=Color3.fromHex("#E9B760"),Kage=Color3.fromHex("#E84B3C")}
Plate.OFF=Color3.fromHex("#3A4676") -- one he has not
Plate.WORD={wood="wooden",iron="iron",bronze="bronze",silver="silver",gold="gold",crimson="crimson"}
Plate.SIZE=Vector2.new(1.32,.74)
local W,H=528,296
local LAYERS={{"duel_plate_line",C.night,0},{"duel_plate",nil,0},{"duel_plate_light",Color3.new(1,1,1),.65},{"duel_plate_cut",C.night,0}}
-- (pure) « The silver plate »
function Plate.name(emblem:string?):string return "The "..(Plate.WORD[emblem or ""] or "new").." plate" end
function Plate.new(parent,id:string,z:number,o)
	o=o or {}
	local gui=K.make("Frame",parent,{Name="Plate",BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),ZIndex=o.ZIndex or 1})
	for k,v in o do if k~="part" and k~="alpha" and k~="ZIndex" then (gui::any)[k]=v end end
	local p={gui=gui,layers={},alpha=o.alpha or 1}
	local half=o.part~=nil
	for i,l in LAYERS do
		local g=I.draw(gui,l[1],l[2],{ZIndex=(o.ZIndex or 1)+i-1})
		p.layers[i]=g
		if half then
			local right=o.part=="right"
			g.ImageRectOffset=Vector2.new(if right then W/2 else 0,0);g.ImageRectSize=Vector2.new(W/2,H)
		end
	end
	function p.size(q:number)
		local w,h=q*Plate.SIZE.X,q*Plate.SIZE.Y
		for _,g in p.layers do
			g.Size=UDim2.fromOffset(if half then w/2 else w,h)
			g.Position=UDim2.fromOffset(if o.part=="right" then 0 else -w/2,-h/2)
		end
	end
	function p.rank(rank:string?) p.layers[2].ImageColor3=Plate.METAL[rank or ""] or Plate.OFF;p.layers[3].Visible=Plate.METAL[rank or ""]~=nil end
	function p.see(v:number) for i,l in LAYERS do p.layers[i].ImageTransparency=1-(1-l[3])*v*p.alpha end end
	p.size(z);p.rank(id);p.see(1)
	return p
end
return Plate
