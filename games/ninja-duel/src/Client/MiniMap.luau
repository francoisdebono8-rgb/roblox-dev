-- Konoha's minimap and big map (DESIGN, step 3, DEC-047), drawn from
-- Shared/KonohaLayout: its districts in their colours, its streets in cream,
-- its places (Pois) as ink seals, the masters' homes as red seals and the
-- things to do alone as gold stars. A page of the manga: paper, ink ring.
--
-- The minimap: a window under the place box (Client/HubLayout's hud), the
-- village sliding under a red arrow (the player, turned with the camera);
-- the nearest place written at its foot. Tap it, or M, for the big map: the
-- whole village, every place named, and the list of things to do.
-- Presentation only: positions come from the character, nothing is sent.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Layout=require(Shared.KonohaLayout)
-- (23/12, DEV) the round village's own (Shared/RoundVillage), once it is on
local okRound,Round=pcall(function() return require(Shared.RoundVillage) end)
if okRound and Round.on and not Layout.Plan then Layout=Round.layout(Layout) end
local HubMap=require(Shared.HubMap) -- its Origin: KonohaLayout's base frame
-- (DESIGN 26/11, passe 2: « la carte dessinée de Konoha, pas un plan de blocs »)
-- the drawn map (assets/ui/map_konoha.png, generate_map.py) under the seals
-- once uploaded; until then, the plan of blocks
local okA,UIAssets=pcall(function() return require(Shared.UIAssets) end)
local DRAWN=okA and UIAssets.id and UIAssets.id("map_konoha") or nil
if DRAWN=="" then DRAWN=nil end
if Layout.Plan then DRAWN=nil end -- (21/12) it is the old village's drawing
if Layout.Round then DRAWN=nil end -- (23/12) drawn from its own data (drawRound)

local Map={}
Map.DRAWN=DRAWN
Map.__index=Map

Map.SIZE=208        -- the minimap's window (px)
Map.ZOOM=1.25       -- px per base stud in the minimap
Map.BIG=1.55        -- px per base stud on the big map
-- (23/12) the round village is twice as wide: its own zooms (its layout is in
-- the world's studs), the same ground seen on the round map as before
if Layout.Round then Map.ZOOM=.62;Map.BIG=.47 end
-- The things to do alone (step 3), by place: what the gold star says.
Map.TODO={
	Training={"TRAINING DUMMIES","Hit stuff."},
	Rooftops={"ROOFTOP RACE","Beat the clock."},
	Market={"KUNAI TARGETS","Don't miss."},
	Hall={"DUEL THE AI","Or hit DUELS anywhere."},
}
-- (21/12) in the village of François's plan the boards hang up a lane of their own
if Layout.Plan or Layout.Round then Map.TODO.Targets=Map.TODO.Market;Map.TODO.Market=nil end

-- ------------------------------------------------------------------ pure
-- A world position into the layout's base frame (x, z in base studs).
function Map.toBase(position:Vector3)
	local rel=position-HubMap.Origin
	local s=Layout.Scale or 1
	return rel.X/s,rel.Z/s
end
-- A base position into map pixels, the map's top-left at (-HalfX, MinZ).
function Map.toPixels(x,z,zoom)
	return (x+Layout.HalfX)*zoom,(z-Layout.MinZ)*zoom
end
-- The map's size in pixels at a zoom.
function Map.extent(zoom)
	return 2*Layout.HalfX*zoom,(Layout.MaxZ-Layout.MinZ)*zoom
end
-- The kind of a place's seal: "todo", "master" or "place".
function Map.kind(poi)
	if Map.TODO[poi.id] then return "todo" elseif poi.master then return "master" end
	return "place"
end
-- The nearest named place to a base position, within `reach` studs.
function Map.nearest(x,z,reach)
	local best,dist=nil,reach or 60
	for _,p in Layout.Pois do
		if not p.far then
			local d=math.sqrt((p.at.X-x)^2+(p.at.Y-z)^2)
			if d<dist then best,dist=p,d end
		end
	end
	return best
end
-- The big map's list: the things to do, in a fixed order.
function Map.todoList()
	local out={}
	for _,p in Layout.Pois do
		local t=Map.TODO[p.id]
		if t then table.insert(out,{id=p.id,title=t[1],line=t[2],place=p.name}) end
	end
	return out
end

-- ------------------------------------------------------------------ drawing
-- (23/12) The round village drawn by the map itself, from Shared/RoundMap: the
-- streets, the river, the roofs, the places and the trees of François's own
-- plan, where they stand (assets/ui/generate_map_round.py).
-- In tiles of TILE studs: the round map only shows the ones near him.
Map.TILE=240
Map.WOOD=Color3.fromRGB(116,146,92)
Map.WATER=Color3.fromRGB(112,158,186)
Map.LAWN=Color3.fromRGB(222,206,164)
Map.ROAD=Color3.fromRGB(238,224,190)
Map.PAVED=Color3.fromRGB(196,190,178)
Map.WALLED=Color3.fromRGB(176,186,132)
Map.GREAT=Color3.fromRGB(92,78,68)
local function drawRound(kit,village,zoom)
	local okR,Shapes=pcall(function() return require(Shared.RoundMap) end)
	if not okR then return nil end
	local M=kit.MANGA
	local O=HubMap.Origin
	local function px(x,z) return Map.toPixels(x-O.X,z-O.Z,zoom) end
	local tiles={}
	-- `layer`: what lies over what across the whole map (a tile's frame draws all
	-- it holds at its own height): 2 water, 3 roads, 4 paved, 5 trees, 6 roofs
	local function tileOf(x,z,layer)
		local k=math.floor(x/Map.TILE)..","..math.floor(z/Map.TILE)..","..layer
		local t=tiles[k]
		if not t then
			local ox,oy=px(math.floor(x/Map.TILE)*Map.TILE,math.floor(z/Map.TILE)*Map.TILE)
			local f=kit.frame(village,UDim2.fromOffset(ox,oy),UDim2.fromOffset(Map.TILE*zoom,Map.TILE*zoom),M.paper,1)
			f.Name="Tile";f.BorderSizePixel=0;f.ZIndex=layer
			t={frame=f,ox=ox,oy=oy,x=(math.floor(x/Map.TILE)+.5)*Map.TILE-O.X,z=(math.floor(z/Map.TILE)+.5)*Map.TILE-O.Z}
			tiles[k]=t
		end
		return t
	end
	local function shape(x,z,w,h,color,round,turn,layer)
		local t=tileOf(x,z,layer)
		local cx,cy=px(x,z)
		local f=kit.frame(t.frame,UDim2.fromOffset(cx-t.ox,cy-t.oy),UDim2.fromOffset(math.max(2,w*zoom),math.max(2,h*zoom)),color,0)
		f.AnchorPoint=Vector2.new(.5,.5);f.BorderSizePixel=0
		if turn and turn~=0 then f.Rotation=turn end
		if round then kit.create("UICorner",f,{CornerRadius=UDim.new(.5,0)}) end
		return f
	end
	-- a round street, or the wall: an empty disc under a stroke as wide as it is
	local function ring(x,z,inner,width,color,order,fill)
		local cx,cy=px(x,z)
		local f=kit.frame(village,UDim2.fromOffset(cx,cy),UDim2.fromOffset(inner*2*zoom,inner*2*zoom),fill or color,if fill then 0 else 1)
		f.AnchorPoint=Vector2.new(.5,.5);f.BorderSizePixel=0;f.ZIndex=order
		kit.create("UICorner",f,{CornerRadius=UDim.new(.5,0)})
		kit.create("UIStroke",f,{Color=color,Thickness=math.max(2,width*zoom),ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		return f
	end
	-- the ground inside the wall
	ring(0,-2898,Shapes.Wall,12,M.red,1,Map.LAWN)
	for _,w in Shapes.Ponds do shape(w[1],w[2],w[3]*2,w[3]*2,Map.WATER,true,nil,2) end
	for _,r in Shapes.River do shape(r[1],r[2],r[3],r[4],Map.WATER,false,r[5],2) end
	for _,r in Shapes.Rings do ring(r[1],r[2],r[3]-r[4]/2,r[4],if r[5]==1 then Map.PAVED else Map.ROAD,if r[5]==1 then 4 else 3) end
	for _,r in Shapes.Streets do shape(r[1],r[2],r[3],r[4],if r[6]==1 then Map.PAVED else Map.ROAD,false,r[5],if r[6]==1 then 4 else 3) end
	for _,w in Shapes.Woods do shape(w[1],w[2],w[3]*2,w[3]*2,Map.WOOD,true,nil,5) end
	for _,r in Shapes.Roofs do
		local c=Shapes.Colors[r[6]]
		shape(r[1],r[2],r[3],r[4],Color3.fromRGB(c[1],c[2],c[3]),r[7]==1,r[5],6)
	end
	-- the great places, plain: a plate where each stands (its seal says which),
	-- on its own green when it has a wall round it
	for _,h in Shapes.Halls do
		local walled=h[6]==2
		local f=shape(h[1],h[2],h[3],h[4],if walled then Map.WALLED else Map.GREAT,h[6]==1,h[5],if walled then 4 else 6)
		if walled then kit.create("UIStroke",f,{Color=Map.GREAT,Thickness=math.max(1,3*zoom),ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
	end
	return tiles
end
-- (pure) The tiles a window of `half` px at `zoom` shows round (x, z), relative
-- to HubMap.Origin: whether tile `t` is one.
function Map.tileSeen(t,x,z,half,zoom)
	local reach=half/zoom+Map.TILE*.75
	return math.abs(t.x-x)<reach and math.abs(t.z-z)<reach
end
local function drawVillage(kit,parent,zoom,tier,labels)
	local M=kit.MANGA
	local w,h=Map.extent(zoom)
	local village=kit.frame(parent,UDim2.fromOffset(0,0),UDim2.fromOffset(w,h),M.back or M.paper,0)
	village.Name="Village"
	if Map.DRAWN then
		kit.create("ImageLabel",village,{Name="Drawn",Image=Map.DRAWN,Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Stretch})
	end
	local tiles=if Layout.Round and not Map.DRAWN then drawRound(kit,village,zoom) else nil
	for _,d in (if Map.DRAWN then {} else Layout.Districts) do
		local x,y=Map.toPixels(d.x0,d.z0,zoom)
		local f=kit.frame(village,UDim2.fromOffset(x,y),UDim2.fromOffset((d.x1-d.x0)*zoom,(d.z1-d.z0)*zoom),d.color,.35)
		f.BorderSizePixel=0
		local named=false
		for _,p in Layout.Pois do if p.name==d.name then named=true end end
		if labels and not named then
			local t=kit.text(f,d.name,UDim2.fromOffset(4,2),UDim2.new(1,-8,0,14),11,M.ink,kit.STRONG_FONT or kit.BODY_FONT)
			t.TextTransparency=.35
		end
	end
	for _,s in (if Map.DRAWN then {} else Layout.Streets) do
		local ax,ay=Map.toPixels(s.a.X,s.a.Y,zoom)
		local bx,by=Map.toPixels(s.b.X,s.b.Y,zoom)
		local len=math.sqrt((bx-ax)^2+(by-ay)^2)
		local street=kit.frame(village,UDim2.fromOffset((ax+bx)/2,(ay+by)/2),UDim2.fromOffset(len+s.width*zoom,math.max(3,s.width*zoom*.6)),M.paper,0)
		street.AnchorPoint=Vector2.new(.5,.5)
		street.Rotation=math.deg(math.atan2(by-ay,bx-ax))
	end
	-- (23/11, DEV, François: « la carte n'est vraiment pas complète ») the
	-- roofs of the plan, as the village is built (tools/village): the rows of
	-- houses in their quarter's colour, the landmarks in ink, the walkways
	for _,b in Layout.Buildings do
		local bw,bd=b[4],b[5]
		if (b[7] or 0)%180==90 then bw,bd=bd,bw end
		local x,y=Map.toPixels(b[2]-bw/2,b[3]-bd/2,zoom)
		local quarter=Layout.districtAt(b[2],b[3])
		local tint=if b[9] then M.ink elseif quarter then quarter.color:Lerp(M.ink,.45) else M.ink
		local roof=kit.frame(village,UDim2.fromOffset(x,y),UDim2.fromOffset(math.max(2,bw*zoom),math.max(2,bd*zoom)),tint,if b[9] then .1 else .2)
		roof.BorderSizePixel=0
	end
	for _,br in Layout.Bridges or {} do
		local ax,ay=Map.toPixels(br[1],br[2],zoom)
		local bx,by=Map.toPixels(br[4],br[5],zoom)
		local plank=kit.frame(village,UDim2.fromOffset(math.min(ax,bx)-1,math.min(ay,by)-1),UDim2.fromOffset(math.abs(bx-ax)+2,math.abs(by-ay)+2),M.ink,.3)
		plank.BorderSizePixel=0
	end
	local seals,names={},{}
	for _,p in Layout.poisFor(tier) do
		if not p.far then
			local x,y=Map.toPixels(p.at.X,p.at.Y,zoom)
			local kind=Map.kind(p)
			-- (23/12, seen: eight red dots, which is whose?) on the big map a
			-- master's home is his face
			local face=if labels and kind=="master" then Map.faceOf(p.master) else nil
			local size=if face then 38 elseif kind=="place" then 12 else 18
			local seal=kit.frame(village,UDim2.fromOffset(x,y),UDim2.fromOffset(size,size),
				if kind=="todo" then (M.gold or Color3.fromRGB(232,178,48)) elseif kind=="master" then M.red else M.ink,0)
			seal.AnchorPoint=Vector2.new(.5,.5);seal.Rotation=if kind=="todo" then 45 else 0
			seal.ZIndex=12 -- over the drawn village's layers
			kit.create("UIStroke",seal,{Color=M.paper,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
			if kind~="todo" then
				local round=kit.create("UICorner",seal,{});round.CornerRadius=UDim.new(.5,0)
			end
			seal.Name=p.id
			seals[p.id]=seal
			if face then
				seal.BackgroundColor3=M.ink;seal.ZIndex=14
				local img=kit.create("ImageLabel",seal,{Name="Face",Image=face,ScaleType=Enum.ScaleType.Crop,BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=15})
				local round=kit.create("UICorner",img,{});round.CornerRadius=UDim.new(.5,0)
			end
			if labels and (not Map.DRAWN or kind=="todo") then
				-- near the east edge the name reads leftwards of its seal (`left`: a
				-- crowded spot, where it would run over the next one's)
				local east=x>w-230 or p.left==true
				-- (23/12) a thing to do says what it is; the list beside the map says where
				local off=if face then 22 else 12
				local t=kit.text(village,if kind=="todo" then Map.TODO[p.id][1] else p.name,UDim2.fromOffset(if east then x-240-off else x+off,y-9),UDim2.fromOffset(240,18),13,M.ink,kit.STRONG_FONT or kit.BODY_FONT,
					if east then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left)
				t.ZIndex=13
				kit.create("UIStroke",t,{Color=M.paper,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
				table.insert(names,{label=t,poi=p,kind=kind,face=face~=nil,x=x,y=y,east=east})
			end
		end
	end
	return village,seals,tiles,names
end
-- A master's drawn face (Client/InkLogic.FACES), or nil.
function Map.faceOf(master)
	local ok,id=pcall(function() return UIAssets.id(require(script.Parent.InkLogic).FACES[master]) end)
	return if ok then id else nil
end

local function arrow(kit,parent,size)
	local M=kit.MANGA
	-- a red arrowhead: a turned square cut by its parent's clip, with a cream rim
	local holder=kit.frame(parent,UDim2.fromScale(.5,.5),UDim2.fromOffset(size,size),M.paper,1)
	holder.AnchorPoint=Vector2.new(.5,.5);holder.ZIndex=30
	local tip=kit.frame(holder,UDim2.fromScale(.5,.42),UDim2.fromOffset(size*.62,size*.62),M.red,0)
	tip.AnchorPoint=Vector2.new(.5,.5);tip.Rotation=45;tip.ZIndex=31
	kit.create("UIStroke",tip,{Color=M.paper,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	local dot=kit.frame(holder,UDim2.fromScale(.5,.5),UDim2.fromOffset(size*.4,size*.4),M.ink,0)
	dot.AnchorPoint=Vector2.new(.5,.5);dot.ZIndex=32
	local round=kit.create("UICorner",dot,{});round.CornerRadius=UDim.new(.5,0)
	return holder
end

-- Is this press for the map: nobody over it, nothing that came or went with it.
local function free(self) local is=true;pcall(function() local P=require(script.Parent.PageKit);is=if self.root.Visible then P.free(self) else P.free() end);return is end
function Map.new(kit,gui)
	local self=setmetatable({kit=kit},Map)
	local M=kit.MANGA
	local STRONG=kit.STRONG_FONT or kit.BODY_FONT
	-- the minimap
	local mini=kit.button(gui,"",UDim2.fromOffset(18,110),UDim2.fromOffset(Map.SIZE,Map.SIZE+30),function() self:openBig() end,M.paper)
	mini.Name="MiniMap";mini.Visible=false;mini.ZIndex=20;mini.ClipsDescendants=false
	-- (23/11, A06) never turned: Roblox does not clip a turned frame's
	-- children, and the whole village then spills over the phone's left side
	kit.create("UIStroke",mini,{Color=M.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.mini=mini
	self.miniScale=kit.create("UIScale",mini,{Scale=1})
	local window=kit.frame(mini,UDim2.fromOffset(6,6),UDim2.fromOffset(Map.SIZE-12,Map.SIZE-12),M.back or M.paper,0)
	window.ClipsDescendants=true;window.ZIndex=21
	self.window=window
	self.village,self.miniSeals,self.tiles=drawVillage(kit,window,Map.ZOOM,2,false)
	self.arrow=arrow(kit,window,22)
	self.placeLabel=kit.text(mini,"",UDim2.fromOffset(6,Map.SIZE-2),UDim2.new(1,-50,0,26),15,M.ink,STRONG)
	self.placeLabel.TextScaled=true
	kit.create("UITextSizeConstraint",self.placeLabel,{MaxTextSize=15,MinTextSize=9})
	local key=kit.text(mini,"M",UDim2.new(1,-40,0,Map.SIZE-2),UDim2.fromOffset(32,24),15,M.cream,STRONG,Enum.TextXAlignment.Center)
	key.BackgroundTransparency=0;key.BackgroundColor3=M.ink
	self.mKey=key
	-- the big map
	-- (23/11, François: « la carte prend tout l'écran ») the game stays seen
	-- around it: a lighter veil, the card at most 86 % of the screen
	local root=kit.frame(gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),M.ink,.55)
	root.Visible=false;root.ZIndex=70;root.Active=true;root.Name="BigMap"
	self.root=root
	pcall(function()
		local function fit()
			local v=workspace.CurrentCamera.ViewportSize
			self:buildBig(v.Y<560 and v.X>v.Y)
			-- (a phone: the map takes the screen's height)
			self.bigScale.Scale=if self.phone then kit.fitScale(Vector2.new(v.X,v.Y),self.W+10,self.H+10,1) else kit.fitScale(Vector2.new(v.X*.86,(v.Y-58)*.86),self.W+24,self.H+24,1)
		end
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit);fit()
	end)
	if not self.bigCard then self:buildBig(false) end
	pcall(function()
		game:GetService("UserInputService").InputBegan:Connect(function(input,processed)
			if processed or not free(self) then return end
			if require(Shared.Controls).isMap(input.KeyCode) then
				-- (from the menu too: `asked`, Client/HubClient)
				if self.root.Visible then self:closeBigMap() elseif self.mini.Visible or (self.asked and self.asked()) then self:openBig() end
			elseif self.root.Visible and (input.KeyCode==Enum.KeyCode.Escape or input.KeyCode==Enum.KeyCode.ButtonB) then
				self:closeBigMap()
			end
		end)
	end)
	return self
end

-- (23/12, drawn at 1292 x 860, tools/ui: thirty names of 8 px, some over the faces) Which
-- names are written on the big map, and on which side of their dot (pure): the things to
-- do, the great places, then the others while there is room; none over another nor over
-- a face, the faces need none. `names`: {x, y, east, kind, tier, face, chars}; `size` the
-- letters' height; `most` the last rank written (3 all, 2 the great places); `wide` the
-- drawing's width, which a name does not leave.
function Map.written(names,size:number,most:number,wide:number?)
	local order={}
	for i,n in names do table.insert(order,{i=i,rank=if n.kind=="todo" then 1 elseif n.tier==1 then 2 else 3}) end
	table.sort(order,function(a,b) if a.rank~=b.rank then return a.rank<b.rank end return a.i<b.i end)
	local boxes={}
	for _,n in names do table.insert(boxes,if n.face then {n.x-22,n.y-22,n.x+22,n.y+22,n} else {n.x-9,n.y-9,n.x+9,n.y+9,n}) end
	local out={}
	for _,o in order do
		local n=names[o.i]
		out[o.i]=false
		if n.face or o.rank>most then continue end
		local w=n.chars*size*.62+4
		for _,east in {n.east==true,n.east~=true} do
			local x0=if east then n.x-14-w else n.x+14
			local box={x0,n.y-size*.55,x0+w,n.y+size*.55,n}
			local free=box[1]>=2 and (wide==nil or box[3]<=wide-2)
			for _,b in boxes do
				if b[5]~=n and box[1]<b[3] and box[3]>b[1] and box[2]<b[4] and box[4]>b[2] then free=false break end
			end
			if free then out[o.i]=if east then "east" else "west";table.insert(boxes,box) break end
		end
	end
	return out
end
-- The big map's page: a window's, or a phone's (23/12, seen at 844 x 390: a map
-- of 230 px under names of 5) the map as tall as the screen, the eight by their
-- faces, only the great places named, the things to do beside it.
function Map:buildBig(phone)
	if self.bigCard and self.phone==phone then return end
	self.phone=phone
	if self.bigCard then self.bigCard:Destroy() end
	local kit,root=self.kit,self.root
	local M=kit.MANGA
	local STRONG=kit.STRONG_FONT or kit.BODY_FONT
	local w,h=Map.extent(Map.BIG)
	local W,H=if phone then w+376 else w+330,if phone then h+24 else h+110
	self.W,self.H=W,H
	local card=kit.frame(root,UDim2.fromScale(.5,.5),UDim2.fromOffset(W,H),M.paper,0)
	self.bigCard=card
	card.AnchorPoint=Vector2.new(.5,.5)
	kit.create("UIStroke",card,{Color=M.ink,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.bigScale=kit.create("UIScale",card,{Scale=1})
	if not phone then
		kit.text(card,"KONOHA",UDim2.fromOffset(28,10),UDim2.fromOffset(400,64),60,M.ink,kit.TITLE_FONT)
		kit.frame(card,UDim2.fromOffset(28,70),UDim2.fromOffset(180,6),M.red,0)
	end
	self.closeBig=kit.button(card,"X",if phone then UDim2.new(1,-108,0,8) else UDim2.new(1,-88,0,14),if phone then UDim2.fromOffset(100,100) else UDim2.fromOffset(68,68),function() self:closeBigMap() end,M.ink)
	self.closeBig.TextColor3=M.cream;self.closeBig.TextSize=34;self.closeBig.ZIndex=5
	local frame=kit.frame(card,if phone then UDim2.fromOffset(12,12) else UDim2.fromOffset(28,90),UDim2.fromOffset(w,h),M.back or M.paper,0)
	frame.ClipsDescendants=true
	kit.create("UIStroke",frame,{Color=M.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	local village,seals,_,names=drawVillage(kit,frame,Map.BIG,3,true)
	self.bigVillage,self.bigSeals=village,seals
	self.seekRing=nil
	if self.soughtId then self:seek(self.soughtId) end
	if self.wantPaint then self.painted=nil;task.defer(function() self:paint() end) end
	self.you=arrow(kit,self.bigVillage,if phone then 40 else 26)
	do
		-- the faces say whose home it is; the other names as large as there is room
		local size=if phone then 24 else 20
		local ask={}
		for i,n in names do ask[i]={x=n.x,y=n.y,east=n.east,kind=n.kind,tier=n.poi.tier,face=n.face,chars=utf8.len(n.label.Text) or #n.label.Text} end
		local said=Map.written(ask,size,if phone then 2 else 3,w)
		for i,n in names do
			local side=said[i]
			n.label.Visible=side~=false
			-- (a dot nobody names says nothing)
			if side==false and not n.face then self.bigSeals[n.poi.id].Visible=n.kind=="todo" end
			n.label.TextSize=size;n.label.Size=UDim2.fromOffset(300,size+5)
			n.label.TextXAlignment=if side=="east" then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
			n.label.Position=UDim2.fromOffset(if side=="east" then n.x-314 else n.x+14,n.y-math.floor((size+5)/2))
			if n.face then self.bigSeals[n.poi.id].Size=UDim2.fromOffset(if phone then 50 else 44,if phone then 50 else 44) end
		end
	end
	-- the things to do alone
	local list=kit.frame(card,if phone then UDim2.fromOffset(w+24,12) else UDim2.fromOffset(w+48,90),UDim2.fromOffset(if phone then W-w-36 else W-w-72,h),M.ink,0)
	local big=if phone then 1.55 else 1
	local function px(n) return math.floor(n*big+.5) end
	kit.text(list,"ALONE? GO DO",UDim2.fromOffset(16,if phone then 22 else 10),UDim2.new(1,if phone then -110 else -32,0,if phone then 48 else 36),if phone then 40 else 32,M.cream,kit.TITLE_FONT)
	local top,step=if phone then 104 else 58,if phone then 122 else 106
	for i,t in Map.todoList() do
		local y=top+(i-1)*step
		local star=kit.frame(list,UDim2.fromOffset(26,y+px(14)-4),UDim2.fromOffset(18,18),M.gold or Color3.fromRGB(232,178,48),0);star.Rotation=45
		kit.text(list,t.title,UDim2.fromOffset(58,y),UDim2.new(1,-66,0,px(28)),if phone then 34 else 24,M.cream,kit.TITLE_FONT)
		kit.text(list,t.line,UDim2.fromOffset(58,y+px(27)),UDim2.new(1,-62,0,px(22)),if phone then 25 else 20,M.cream,kit.BODY_FONT)
		if not phone then
			-- (23/12, seen in Studio in a small window: « THE CROSSROADS », its « ROOFS » on
			-- a second line nobody saw) room for the two lines
			local place=kit.text(list,t.place,UDim2.fromOffset(58,y+50),UDim2.new(1,-68,0,44),20,M.redSoft or M.red,STRONG)
			place.TextYAlignment=Enum.TextYAlignment.Top
			place.TextScaled=true;kit.create("UITextSizeConstraint",place,{MaxTextSize=20,MinTextSize=9})
		end
	end
	-- the two marks, one line each
	local ls,lh=if phone then 25 else 20,if phone then 34 else 27
	kit.text(list,"FACES: THE EIGHT, AT HOME",UDim2.new(0,16,1,-lh*2-10),UDim2.new(1,-24,0,lh),ls,M.cream,STRONG)
	local mark=kit.frame(list,UDim2.new(0,20,1,-lh-10+math.floor(lh/2)-6),UDim2.fromOffset(12,12),M.gold or Color3.fromRGB(232,178,48),0);mark.Rotation=45
	kit.text(list,"SOMETHING TO DO",UDim2.new(0,44,1,-lh-10),UDim2.new(1,-52,0,lh),ls,M.cream,STRONG)
	if require(script.Parent.PageKit).enabled() then self:inkBig(card,frame,list) end
end
-- (DESIGN 26/12, V7, behind the switch) The same page in the menu's language: night, no frame, the page's
-- name in the cut letters, everything read in the reading letters. Nothing moves, nothing is added.
function Map:inkBig(card,frame,list)
	local I=require(script.Parent.Ink)
	local Menu=require(script.Parent.PageMenu)
	card.BackgroundColor3=I.C.night;frame.BackgroundColor3=I.C.night;list.BackgroundTransparency=1
	for _,f in {card,frame,list} do for _,d in f:GetChildren() do if d:IsA("UIStroke") then d.Enabled=false end end end
	for _,d in card:GetChildren() do
		if d:IsA("TextLabel") then d.Visible=false elseif d:IsA("Frame") and d.Size.Y.Offset==6 then d.Visible=false end
	end
	if not self.phone then
		local w=I.word(card,46,I.C.ivory,{Position=UDim2.fromOffset(28,22),ZIndex=6});w.set("KONOHA")
	end
	for _,d in card:GetDescendants() do
		if d:IsA("TextLabel") and d.Visible and d.Text~="" then
			local title=d.TextSize>=(if self.phone then 30 else 23)
			d.FontFace=if title then I.FONT.strong else I.FONT.half
			local there=d:IsDescendantOf(list)
			d.Text=if there then (string.gsub(Menu.line(d.Text),"%f[%a][Aa]i%f[%A]","AI"):gsub("%? go","? Go")) else Menu.words(d.Text)
			if there then d.TextColor3=if title then I.C.ivory else I.C.haze;d.TextSize=math.floor(d.TextSize*.84) end
		end
	end
	-- the way out: a pebble, as everywhere
	local x=self.closeBig
	x.BackgroundTransparency=1;x.TextTransparency=1
	for _,d in x:GetChildren() do if d:IsA("UIStroke") then d.Enabled=false end end
	local w=x.Size.X.Offset
	local at=x.Position+UDim2.fromOffset(w/2,w/2)
	I.draw(card,"disc",I.C.ivory,{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(w*.86,w*.86),Position=at,ZIndex=6})
	I.sign(card,"close",w*.44,I.C.ink,{AnchorPoint=Vector2.new(.5,.5),Position=at,ZIndex=7})
	-- (Client/InkSkin turns every dark ink to cream on the older pages: these colours are already right)
	card:SetAttribute("OwnColors",true)
	for _,d in card:GetDescendants() do if d:IsA("GuiObject") then d:SetAttribute("OwnColors",true) end end
end

function Map:shown() return self.root.Visible end
-- (what comes or goes keeps the press that did it: Client/PageKit)
local function turned(self,on) pcall(function() require(script.Parent.PageKit).turned(self,on) end) end
-- `self.may()`: (27/12) not while a thief bars his way (Client/HubClient)
function Map:openBig() if self.may and not self.may() then return end;self.root.Visible=true;turned(self,true);if self.onChange then self.onChange() end end
function Map:closeBigMap() self.root.Visible=false;turned(self,false);if self.onChange then self.onChange() end end
-- (DESIGN 26/12, V6) The village painted (Client/InkArt « village », tools/design/atelier_v6/mapill.py:
-- its own plan, roof by roof, in wash and ink) in place of the plan of shapes, on the round map and on
-- the big one. The marks, the faces and the names stay over it.
Map.OUTSIDE=Color3.fromRGB(118,139,96)
Map.PAINTED=900 -- half of the picture's side, in studs, round the village's middle
function Map.paintedAt(origin,zoom)
	local x0,z0=Map.toBase(Vector3.new(-Map.PAINTED,0,-2898-Map.PAINTED))
	local x,y=Map.toPixels(x0,z0,zoom)
	return x,y,2*Map.PAINTED/(Layout.Scale or 1)*zoom
end
function Map:paint()
	if not Layout.Round or self.painted then return end
	self.painted,self.wantPaint=true,true
	task.spawn(function()
		local content=require(script.Parent.Ink).art("village")
		if not content then self.painted=nil;return end
		-- (out of the picture, south of the gate: the woods, not a blank sheet)
		pcall(function() for _,f in {self.window,self.mini:FindFirstChild("Round",true)} do f.BackgroundColor3=Map.OUTSIDE end end)
		for _,v in {{self.village,Map.ZOOM},{self.bigVillage,Map.BIG}} do
			local village,zoom=v[1],v[2]
			if village and village.Parent and not village:FindFirstChild("Painted") then
				local x,y,size=Map.paintedAt(nil,zoom)
				local img=Instance.new("ImageLabel")
				img.Name="Painted";img.BackgroundTransparency=1;img.BorderSizePixel=0;img.ImageContent=content
				img.Position=UDim2.fromOffset(x,y);img.Size=UDim2.fromOffset(size,size);img.ZIndex=8;img.Parent=village
				for _,f in village:GetChildren() do if f:IsA("Frame") and f.Name=="Tile" then f:Destroy() end end
				for _,f in village:GetChildren() do if f:IsA("Frame") and f.Name~="Tile" and f.ZIndex<8 then f.Visible=false end end
			end
		end
		self.tiles=nil
		pcall(self.marks,self)
	end)
end
-- (26/12, review of V6: « lisibilité de la minimap ») Over the painted village: him, an arrowhead of ivory
-- ringed with ink; what is asked of him, the one red pin. Out of the round, the pin waits on its rim, on
-- the side where it is.
Map.HERE=36
Map.PIN=27
function Map:marks()
	local I=require(script.Parent.Ink)
	for _,q in {{self.arrow,Map.HERE},{self.you,Map.HERE*1.2}} do
		local holder,size=q[1],q[2]
		if holder and not holder:FindFirstChild("here") then
			for _,d in holder:GetChildren() do if d:IsA("Frame") then d.Visible=false end end
			I.sign(holder,"here",size,I.C.night,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),ZIndex=30})
			I.sign(holder,"here",size*.66,I.C.ivory,{Name="In",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,.5,math.floor(size*.02)),ZIndex=31})
		end
	end
	if not self.pin then
		local pin=Instance.new("Frame")
		pin.Name="Pin";pin.BackgroundTransparency=1;pin.Size=UDim2.fromOffset(Map.PIN,Map.PIN);pin.AnchorPoint=Vector2.new(.5,.5);pin.ZIndex=28;pin.Visible=false
		I.sign(pin,"pin",Map.PIN*1.22,I.C.night,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),ZIndex=28})
		I.sign(pin,"pin",Map.PIN,I.C.red,{Name="In",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),ZIndex=29})
		pin.Parent=self.window
		self.pin=pin
	end
	-- the same two on the big map: him over the names, the pin on the place he is sent to
	if self.you then self.you.ZIndex=40;for _,d in self.you:GetChildren() do d:SetAttribute("OwnColors",true) end end
	if self.bigVillage and not (self.bigPin and self.bigPin.Parent==self.bigVillage) then
		local pin=self.pin:Clone()
		pin.ZIndex=39;pin.Visible=false;pin.Parent=self.bigVillage
		-- (a copy's pictures ask for their drawing again)
		for _,d in pin:GetChildren() do if d:IsA("ImageLabel") then d.Size=UDim2.fromOffset(if d.Name=="In" then 40 else 49,if d.Name=="In" then 40 else 49);d:SetAttribute("OwnColors",true);I.show(d,"signs") end end
		self.bigPin=pin
	end
end
-- (pure) Where a mark is seen in a round window of radius `half` (px): `dx`,`dy` from its middle; out of
-- it, on its rim, `keep` px inside. The third: whether it was held back.
function Map.held(dx:number,dy:number,half:number,keep:number):(number,number,boolean)
	local far=math.sqrt(dx*dx+dy*dy)
	local most=half-keep
	if far<=most then return dx,dy,false end
	return dx/far*most,dy/far*most,true
end
function Map:pinned(x,y,half)
	local pin=self.pin
	if not pin then return end
	local poi
	if self.goalId then for _,p in Layout.Pois do if p.id==self.goalId then poi=p end end end
	pin.Visible=poi~=nil and self.inked==true
	local far,seal=self.bigPin,poi and self.bigSeals and self.bigSeals[poi.id]
	if far then far.Visible=seal~=nil;if seal then far.Position=seal.Position-UDim2.fromOffset(0,17) end end
	if not poi then return end
	if self.goalRing then self.goalRing.Visible=false end
	local gx,gy=Map.toPixels(poi.at.X,poi.at.Y,Map.ZOOM)
	local dx,dy,out=Map.held(gx-x,gy-y,half,Map.PIN*.62)
	-- (its point is on the place; on the rim it is its middle)
	pin.Position=UDim2.fromOffset(half+dx,half+dy-(if out then 0 else Map.PIN*.42))
end
-- Where the minimap sits (window px) and its scale (Client/HubLayout's).
function Map:place(x,y,scale)
	self.mini.Position=UDim2.fromOffset(math.floor(x+.5),math.floor(y+.5))
	self.miniScale.Scale=scale or 1
end
function Map:setVisible(on) self.mini.Visible=on end
-- (DESIGN 18/12, version 2) The ink HUD's round map: the drawn village in a
-- circle (a CanvasGroup with a round corner clips it), no paper box, no name
-- or key under it (Client/InkHud rings it and writes the place), the arrow
-- in his chakra. `ring` {x,y,w} is the ink ring's square (window px).
function Map:inkStyle(on,chakra)
	if on and not self.round then
		local round=Instance.new("CanvasGroup")
		round.Name="Round";round.BackgroundColor3=self.window.BackgroundColor3;round.BorderSizePixel=0
		-- (24/12, Studio: a street board's words read through the map) nothing shows through it
		round.Position=self.window.Position;round.Size=self.window.Size;round.ZIndex=self.window.ZIndex
		local c=Instance.new("UICorner");c.CornerRadius=UDim.new(.5,0);c.Parent=round
		round.Parent=self.mini
		self.window.Parent=round;self.window.Position=UDim2.new();self.window.BackgroundTransparency=1
		self.round=round
	end
	if self.round then
		self.inked=on==true
		self.window.Parent=if on then self.round else self.mini
		self.window.Position=if on then UDim2.new() else UDim2.fromOffset(6,6)
		self.window.BackgroundTransparency=if on then 1 else 0
		self.round.Visible=on==true
	end
	self.mini.BackgroundTransparency=if on then 1 else 0
	local stroke=self.mini:FindFirstChildOfClass("UIStroke")
	if stroke then stroke.Enabled=not on end
	self.placeLabel.Visible=not on;self.mKey.Visible=not on
	if on and chakra then pcall(self.inkSeals,self,chakra) end
	if not on and self.inkGlyphs then
		for _,seal in self.miniSeals or {} do seal.Visible=true end
		for _,g in self.inkGlyphs do g.frame:Destroy() end
		self.inkGlyphs=nil
		if self.goalRing then self.goalRing.Visible=false end
	end
	if chakra and self.arrow then
		for _,d in self.arrow:GetDescendants() do
			if d:IsA("Frame") and d.Rotation==45 then d.BackgroundColor3=chakra end
		end
		for _,d in self.you:GetDescendants() do
			if d:IsA("Frame") and d.Rotation==45 then d.BackgroundColor3=chakra end
		end
	end
end
-- (DESIGN 19/12, passe commune 5) The round map's places, illustrated: the
-- masters by their drawn faces (Client/InkLogic.FACES), the things to do by
-- a seal of his chakra on an ink disc, the plain places left out (the drawn
-- map names them); the place his goal points at ringed with his chakra,
-- breathing (Map:setGoal). The big map keeps its seals and their names.
Map.FACE_PX=22         -- a master's face on the round map (px at its zoom)
Map.TODO_PX=13         -- a thing to do
function Map:inkSeals(chakra)
	if self.inkGlyphs then
		self.inkChakra=chakra
		for _,g in self.inkGlyphs do if g.dot then g.dot.BackgroundColor3=chakra end end
		if self.goalRing then self:setGoal(self.goalId) end
		return
	end
	self.inkGlyphs={}
	local okL,Logic=pcall(function() return require(script.Parent.InkLogic) end)
	if not okL then return end
	for poiId,seal in self.miniSeals or {} do
		local poi
		for _,p in Layout.Pois do if p.id==poiId then poi=p end end
		local kind=poi and Map.kind(poi)
		seal.Visible=false
		if kind=="master" then
			local size=Map.FACE_PX
			local g=Instance.new("Frame");g.Name="Face_"..poiId;g.BackgroundColor3=Logic.INK;g.BorderSizePixel=0
			g.AnchorPoint=Vector2.new(.5,.5);g.Position=seal.Position;g.Size=UDim2.fromOffset(size,size);g.ZIndex=24
			local c=Instance.new("UICorner");c.CornerRadius=UDim.new(.5,0);c.Parent=g
			local st=Instance.new("UIStroke");st.Color=Logic.CREAM;st.Thickness=1.5;st.Transparency=.15;st.Parent=g
			local face=okA and UIAssets.id and UIAssets.id(Logic.FACES[poi.master] or "") or nil
			if face then
				local img=Instance.new("ImageLabel");img.BackgroundTransparency=1;img.Image=face;img.ScaleType=Enum.ScaleType.Crop
				img.Size=UDim2.fromScale(1,1);img.ZIndex=25;img.Parent=g
				local ic=Instance.new("UICorner");ic.CornerRadius=UDim.new(.5,0);ic.Parent=img
			end
			g.Parent=seal.Parent
			self.inkGlyphs[poiId]={frame=g}
		elseif kind=="todo" then
			local size=Map.TODO_PX
			local g=Instance.new("Frame");g.Name="Todo_"..poiId;g.BackgroundColor3=Logic.INK;g.BackgroundTransparency=.1;g.BorderSizePixel=0
			g.AnchorPoint=Vector2.new(.5,.5);g.Position=seal.Position;g.Size=UDim2.fromOffset(size,size);g.ZIndex=24
			local c=Instance.new("UICorner");c.CornerRadius=UDim.new(.5,0);c.Parent=g
			local dot=Instance.new("Frame");dot.BackgroundColor3=chakra;dot.BorderSizePixel=0;dot.AnchorPoint=Vector2.new(.5,.5)
			dot.Position=UDim2.fromScale(.5,.5);dot.Size=UDim2.fromScale(.46,.46);dot.Rotation=45;dot.ZIndex=25;dot.Parent=g
			g.Parent=seal.Parent
			self.inkGlyphs[poiId]={frame=g,dot=dot}
		end
	end
	self.inkChakra=chakra
end
-- (pure) The place the goal points at (a Pois id), from his kits
-- (Progression.view, as Shared/MastersView.goal reads them), or nil.
function Map.goalSpot(kits)
	if type(kits)~="table" or kits.state~="ready" then return nil end
	local function home(master)
		for _,p in Layout.Pois do if p.master==master then return p.id end end
		return nil
	end
	if kits.needStarter then return "Gate" end
	-- (19/12, Server/Thieves) the place nearest to where the one who robbed him hides
	local hunt=type(kits.hunt)=="table" and kits.hunt or nil
	if hunt and type(hunt.at)=="table" and not hunt.fighting then
		local s=Layout.Scale or 1
		local near=Map.nearest((tonumber(hunt.at[1]) or 0)/s,(tonumber(hunt.at[2]) or 0)/s,400)
		if near then return near.id end
	end
	local okV,MastersView=pcall(function() return require(Shared.MastersView) end)
	local first=okV and MastersView.firstDuel and MastersView.firstDuel(kits) or nil
	if first then return home(first) end
	local story=type(kits.story)=="table" and kits.story or nil
	local kind=story and story.next and story.next.kind
	-- (21/12) in the plan's village the final is fought in the arena
	if kind=="final" and Layout.Plan then return "Arena" end
	if kind=="final" then return "Hall" end
	local okM,Masters=pcall(function() return require(Shared.Masters) end)
	for _,id in (okM and Masters.Kits) or {} do
		local m=kits.masters and kits.masters[id]
		if m and m.ready and not (kits.owned and kits.owned[id]) then return home(id) end
	end
	-- (24/12, DEC-070) the next one on his ladder: he may stand anywhere (his dot,
	-- Client/RivalTags); the tournament is entered at the proctor's, or from the menu
	local goalKind=okV and MastersView.nextRival and MastersView.nextRival(kits)
	if goalKind and (kind~="cup" or ((kits.ranked and kits.ranked.games or 0)<MastersView.CUP_AFTER)) then return nil end
	return "Hall"
end
-- (pure) Where one of the eight lives (a Pois id), or the gate.
function Map.homeOf(master:string):string?
	if master=="Gate" then return "Gate" end
	for _,p in Layout.Pois do if p.master==master then return p.id end end
	return nil
end
-- (31/12, « Show me where he is ») The place he looks for, ringed on the big map while it is open (nil: none).
function Map:seek(poiId:string?)
	self.soughtId=poiId
	local seal=poiId and self.bigSeals and self.bigSeals[poiId]
	if not seal then if self.seekRing then self.seekRing.Visible=false end return end
	if self.seekRing and self.seekRing.Parent~=seal.Parent then self.seekRing:Destroy();self.seekRing=nil end
	if not self.seekRing then
		local r=Instance.new("Frame");r.Name="SeekRing";r.BackgroundTransparency=1;r.AnchorPoint=Vector2.new(.5,.5);r.ZIndex=23
		local c=Instance.new("UICorner");c.CornerRadius=UDim.new(.5,0);c.Parent=r
		local st=Instance.new("UIStroke");st.Thickness=4;st.Parent=r
		r.Parent=seal.Parent
		self.seekRing=r
	end
	local r=self.seekRing
	r.Position=seal.Position;r.Visible=true;seal.Visible=true
	r:FindFirstChildOfClass("UIStroke").Color=self.inkChakra or Color3.new(1,1,1)
end
-- His goal's place ringed with his chakra on the round map (nil: none).
function Map:setGoal(poiId)
	self.goalId=poiId
	local seal=poiId and self.miniSeals and self.miniSeals[poiId]
	if not seal then
		if self.goalRing then self.goalRing.Visible=false end
		return
	end
	if not self.goalRing then
		local r=Instance.new("Frame");r.Name="GoalRing";r.BackgroundTransparency=1;r.AnchorPoint=Vector2.new(.5,.5);r.ZIndex=23
		local c=Instance.new("UICorner");c.CornerRadius=UDim.new(.5,0);c.Parent=r
		local st=Instance.new("UIStroke");st.Thickness=2.5;st.Parent=r
		self.goalRing=r
	end
	local r=self.goalRing
	r.Parent=seal.Parent;r.Position=seal.Position;r.Visible=self.inked==true
	r:FindFirstChildOfClass("UIStroke").Color=self.inkChakra or Color3.new(1,1,1)
end
-- (24/12, DEC-070) The rivals standing in the streets (Client/RivalTags, four times a
-- second): a gold dot each on the round map; the next one on his ladder in his chakra,
-- larger, a ring that breathes round it.
Map.RIVAL_PX=9
Map.NEXT_PX=13
function Map:people(list,chakra)
	self.dots=self.dots or {}
	local next_=nil
	for i,p in list do
		local d=self.dots[i]
		if not d then
			d=Instance.new("Frame");d.Name="Rival";d.BorderSizePixel=0;d.AnchorPoint=Vector2.new(.5,.5);d.ZIndex=26
			local c=Instance.new("UICorner");c.CornerRadius=UDim.new(.5,0);c.Parent=d
			local st=Instance.new("UIStroke");st.Color=Color3.fromRGB(22,17,16);st.Thickness=1.5;st.Parent=d
			d.Parent=self.village
			self.dots[i]=d
		end
		local x,z=Map.toBase(p.position)
		local px,py=Map.toPixels(x,z,Map.ZOOM)
		local size=if p.next then Map.NEXT_PX else Map.RIVAL_PX
		d.Position=UDim2.fromOffset(px,py);d.Size=UDim2.fromOffset(size,size)
		d.BackgroundColor3=if p.next then chakra or Color3.new(1,1,1) else Color3.fromRGB(230,184,86)
		d.Visible=self.inked==true
		if p.next then next_=d end
	end
	for i=#list+1,#self.dots do self.dots[i].Visible=false end
	if next_ and not self.nextRing then
		local r=Instance.new("Frame");r.Name="NextRing";r.BackgroundTransparency=1;r.AnchorPoint=Vector2.new(.5,.5);r.ZIndex=25
		local c=Instance.new("UICorner");c.CornerRadius=UDim.new(.5,0);c.Parent=r
		local st=Instance.new("UIStroke");st.Thickness=2;st.Parent=r
		r.Parent=self.village
		self.nextRing=r
	end
	if self.nextRing then
		self.nextRing.Visible=next_~=nil and self.inked==true
		if next_ then self.nextRing.Position=next_.Position;self.nextRing:FindFirstChildOfClass("UIStroke").Color=chakra or Color3.new(1,1,1) end
	end
end
-- (every frame) the goal's ring breathes
function Map:breathe(now)
	local n=self.nextRing
	if n and n.Visible then
		local k=(now*1.4)%1
		local size=Map.NEXT_PX+4+k*16
		n.Size=UDim2.fromOffset(size,size);n:FindFirstChildOfClass("UIStroke").Transparency=.1+.85*k
	end
	local s=self.seekRing
	if s and s.Visible and self.root.Visible then
		local k=(now*1.1)%1
		local size=(if self.phone then 54 else 48)+k*30
		s.Size=UDim2.fromOffset(size,size);s:FindFirstChildOfClass("UIStroke").Transparency=.05+.85*k
	end
	local r=self.goalRing
	if not r or not r.Visible then return end
	local k=(now*1.4)%1
	local size=(Map.FACE_PX+8)+k*14
	r.Size=UDim2.fromOffset(size,size)
	r:FindFirstChildOfClass("UIStroke").Transparency=.1+.85*k
end
-- Where the round map sits so its circle fills the ink ring's middle.
function Map:placeRound(ring)
	local inner=ring.w*.84
	local s=inner/(Map.SIZE-12)
	self.mini.Position=UDim2.fromOffset(math.floor(ring.x+(ring.w-inner)/2-6*s+.5),math.floor(ring.y+(ring.w-inner)/2-6*s+.5))
	self.miniScale.Scale=s
end
-- Every frame: the village slides under the arrow; the arrow turns with the
-- camera; the place under him is written.
function Map:update(position:Vector3?,look:Vector3?)
	if not position then return end
	local x,z=Map.toBase(position)
	local px,py=Map.toPixels(x,z,Map.ZOOM)
	local half=(Map.SIZE-12)/2
	self.village.Position=UDim2.fromOffset(math.floor(half-px+.5),math.floor(half-py+.5))
	-- (the tiles that come in, the ones that go: read again every 20 studs)
	if self.tiles then
		local step=math.floor(x/20)..","..math.floor(z/20)
		if step~=self.tileStep then
			self.tileStep=step
			for _,t in self.tiles do
				local seen=Map.tileSeen(t,x*(Layout.Scale or 1),z*(Layout.Scale or 1),half,Map.ZOOM)
				if t.frame.Visible~=seen then t.frame.Visible=seen end
			end
		end
	end
	local heading=0
	if look and (look.X~=0 or look.Z~=0) then heading=math.deg(math.atan2(look.X,-look.Z)) end
	self.arrow.Rotation=heading
	pcall(self.breathe,self,os.clock())
	if self.pin then self:pinned(px,py,half) end
	local bx,by=Map.toPixels(x,z,Map.BIG)
	self.you.Position=UDim2.fromOffset(bx,by);self.you.Rotation=heading
	local near=Map.nearest(x,z,70)
	local district=Layout.districtAt(x,z)
	self.placeLabel.Text=(near and near.name) or (district and district.name) or "KONOHA"
end

return Map
