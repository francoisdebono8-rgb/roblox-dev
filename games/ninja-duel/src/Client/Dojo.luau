-- (DESIGN 25/12, audit UI, screen 21) The kit's techniques, in the scroll room (Client/PageKit).
-- François: « ca fait fake le dojo ... ce st plus des parchemins ». A room modelled in Blender in
-- the village's own materials (Client/UiSets, tools/design/ui_sets/salle.py): mats, doors open on
-- a garden, a wall of pigeonholes full of rolls. Nothing is laid over it (Client/Things): on the
-- low table at the front, a roll a technique, one branch at a time, in the order they are
-- learned: pale and open when it is his, dark and tied with a cord when it is not; our own
-- drawing of the technique on its label, its name on the table's edge. The page opens on the
-- next one, never on a whole tree.
--   A roll chosen: he plays it on the post, once, and holds; at the right it is unrolled: what it
--   does, how the other stops it, and at its foot the price and what is missing; the sign under
--   it is the action. For what he throws, BEFORE and AFTER show the blades on the same post.
--   The knot: one tail on the roll he looks at, both tied once the game says it is on.
-- The server decides (LearnNode, SetNode, as Client/TreePanel); the words and the states are
-- Shared/TreeView's. The ninja's own tree is still Client/TreePanel's page (« Ninja arts »).
-- On a phone the scroll is a wide one, unrolled once a board is chosen. Presentation only.
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
local Players=game:GetService("Players")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local TreeView=require(Shared.TreeView)
local KitTexts=require(Shared.KitTexts)
local Masters=require(Shared.Masters)
local K=require(script.Parent.PageKit)
local C=K.C
local Actor=require(script.Parent.PageActor)
local Sets=require(script.Parent.UiSets)
local Move=require(script.Parent.MovePreview)
local Preview=require(script.Parent.StylePreview)
local Menu=require(script.Parent.PageMenu)
local Things=require(script.Parent.Things)
local D={}
D.__index=D
D.ORIGIN=Vector3.new(0,5200,1800)
D.FOV=34
D.HIM=Vector3.new(8.7,0,3.8)      -- where he stands in the set (screen left)
D.TARGET=Vector3.new(1.9,0,4.4)  -- the post he strikes
D.PATIENCE=4
D.WALL=9.2                        -- how far in the open scroll hangs, before the pigeonholes
D.NAIL=.145                       -- where its nail is, down the picture
D.TABLE={y=1.1,z=-1.85,lip=-3.2,at=.57,x0=12.7,x1=-4.9} -- the table: its top, where a roll lies, its edge

-- ------------------------------------------------------------------ pure
-- The branch as a way: its nodes by tier, then as the tree lists them.
function D.way(branch)
	local out=table.clone(branch and branch.nodes or {})
	local at={}
	for i,n in out do at[n]=i end
	table.sort(out,function(a,b) if a.tier~=b.tier then return a.tier<b.tier end return at[a]<at[b] end)
	return out
end
function D.own(status) return status=="active" or status=="off" end
-- The one the page opens on: what he can learn now, else the next he does not have, else the last.
function D.next(way)
	for _,n in way do if n.status=="learn" then return n.id end end
	for _,n in way do if not D.own(n.status) then return n.id end end
	return way[#way] and way[#way].id
end
-- The branch the page opens on: where something can be learned, else the first not finished.
function D.first(layout)
	for i,b in layout.branches do for _,n in b.nodes do if n.status=="learn" then return i end end end
	for i,b in layout.branches do for _,n in b.nodes do if not D.own(n.status) then return i end end end
	return 1
end
-- What stands under a plaque's name.
function D.state(node)
	if node.status=="active" then return "On" elseif node.status=="off" then return "Learned" end
	return node.cost..(if node.cost==1 then " point" else " points")
end
-- How many blades a throw sends, before and after the node: read in its own words
-- (« three shuriken in a fan instead of two »); nil when it is not about that.
local COUNT={one=1,two=2,three=3,four=4,five=5,six=6}
function D.blades(shows)
	local low=string.lower(shows or "")
	if not (string.find(low,"shuriken") or string.find(low,"kunai")) then return nil end
	local after,before=string.match(low,"(%a+) %a+ in a fan instead of (%a+)")
	if not after then after,before=string.match(low,"(%a+) shuriken.-instead of (%a+)") end
	if COUNT[after or ""] and COUNT[before or ""] then return COUNT[before],COUNT[after] end
	return nil
end

-- The pictogram of what a node teaches or touches (Client/TreePanel's), nil when it has none.
function D.icon(kitId,node)
	local ok,id=pcall(function()
		local Panel=require(script.Parent.TreePanel)
		return Panel.sealIcon({id=node.id,kind=node.kind,name=node.name})
	end)
	return ok and id~="" and id or nil
end

-- ------------------------------------------------------------------ the page
function D.new(gui,send,actions)
	local self=setmetatable({send=send,actions=actions or {},open=false,boards={},flying={}},D)
	local root=K.make("Frame",gui,{Name="Dojo4",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=60})
	self.root=root
	self.cover=K.make("Frame",gui,{Name="DojoCover",BackgroundColor3=C.ink3,BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=90})
	-- where the boards and the sign are pressed: over them, unseen
	self.press_=K.make("Frame",root,{Name="Touch",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=61})
	local page=K.make("Frame",root,{Name="Page",BackgroundTransparency=1,ZIndex=60})
	self.page=page;self.scale=K.scaled(page)
	-- the shade under the ceiling: the words up there read on the bright windows
	local shade=K.make("Frame",K.glassOf(gui),{Name="Dojo4",BackgroundColor3=C.ink3,BorderSizePixel=0,Size=UDim2.new(1,0,0,216),Visible=false})
	K.make("UIGradient",shade,{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.06),NumberSequenceKeypoint.new(.6,.3),NumberSequenceKeypoint.new(1,1)})})
	self.shade=shade
	self.title=K.text(page,"","title",C.rice,{Position=UDim2.fromOffset(40,22),Size=UDim2.fromOffset(620,50),ZIndex=62})
	self.points=K.text(page,"","strong",C.gain,{Position=UDim2.fromOffset(40,70),Size=UDim2.fromOffset(620,26),TextSize=19,ZIndex=62})
	local _,bw=K.word(page,"Back",function() self:close() end,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-40,0,26),Size=UDim2.fromOffset(70,44),ZIndex=64});bw.TextXAlignment=Enum.TextXAlignment.Right
	self.arts=K.word(page,"Ninja arts",function() if self.actions.ninja then self.actions.ninja() end end,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-138,0,26),Size=UDim2.fromOffset(120,44),ZIndex=64})
	-- the branches: words in a row, the belt's end under the one he reads
	local tabs=K.make("ScrollingFrame",page,{Name="Branches",ScrollBarImageTransparency=1,BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=0,ScrollingDirection=Enum.ScrollingDirection.X,AutomaticCanvasSize=Enum.AutomaticSize.X,CanvasSize=UDim2.new(),Position=UDim2.fromOffset(28,100),Size=UDim2.new(1,-64,0,56),ZIndex=62})
	self.tabs=tabs
	self.tabRow=K.make("Frame",tabs,{BackgroundTransparency=1,Size=UDim2.new(0,10,0,44),AutomaticSize=Enum.AutomaticSize.X,ZIndex=62})
	K.make("UIListLayout",self.tabRow,{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
	self.belt=K.marker(tabs,{ZIndex=61},"x")
	self.again=K.word(page,"Play it again",function() self:play() end,{AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-40,1,-20),Size=UDim2.fromOffset(150,44),ZIndex=64})
	self.again:FindFirstChildOfClass("TextLabel").TextXAlignment=Enum.TextXAlignment.Right
	self.actTouch=self:touch(function() self:press() end)
	self.sides={}
	for _,w in {"Before","After"} do self.sides[w]={touch=self:touch(function() self.side=w;self:play() end)} end
	UIS.InputBegan:Connect(function(input,processed)
		if not self.open then return end
		local kc=input.KeyCode
		if kc==Enum.KeyCode.Escape or kc==Enum.KeyCode.ButtonB then self:back();return end
		if processed then return end
		if kc==Enum.KeyCode.Right then self:move(1) elseif kc==Enum.KeyCode.Left then self:move(-1)
		elseif kc==Enum.KeyCode.Q or kc==Enum.KeyCode.ButtonL1 then self:turn(-1)
		elseif kc==Enum.KeyCode.E or kc==Enum.KeyCode.ButtonR1 then self:turn(1)
		elseif kc==Enum.KeyCode.Return or kc==Enum.KeyCode.ButtonX then self:press()
		elseif kc==Enum.KeyCode.ButtonY then self:play() end
	end)
	pcall(function() workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() if self.open then self:layout();self:draw() end end) end)
	return self
end
-- A place to press, unseen, laid over a thing (D:over).
function D:touch(act)
	local b=K.make("TextButton",self.press_,{AutoButtonColor=false,Text="",BackgroundTransparency=1,Selectable=false,Visible=false,ZIndex=61})
	b.Activated:Connect(act)
	return b
end
function D:over(button,thing)
	local cam=workspace.CurrentCamera
	local a,b=thing:rect(cam)
	button.Position=UDim2.fromOffset(a.X,a.Y);button.Size=UDim2.fromOffset(b.X-a.X,b.Y-a.Y)
end
function D:layout()
	local cam=workspace.CurrentCamera
	local view=cam and cam.ViewportSize or K.REF
	local k=K.scaleFor(view)
	self.phone=K.isPhone(view)
	self.scale.Scale=k
	self.page.Size=UDim2.fromOffset(view.X/k,view.Y/k)
	local short=view.Y/k<620
	if short~=self.short then self.short=short;self:dropPaper() end
	self.tabs.Position=UDim2.fromOffset(28,if short then 62 else 100)
	self.title.Position=UDim2.fromOffset(40,if short then 6 else 22);self.title.TextSize=if short then 30 else 40
	self.points.Position=UDim2.fromOffset(40,if short then 42 else 70);self.points.TextSize=if short then 17 else 19
	self.shade.Size=UDim2.new(1,0,0,math.floor((if short then 150 else 216)*k+.5))
	self.again.Visible=not short
	self:lens()
	-- (a phone: the wide scroll comes in front of him, over the table)
	self.depth=(if short then D.WALL-9.6 else D.WALL)-(cam.CFrame.Position.Z-D.ORIGIN.Z)
end

-- ------------------------------------------------------------------ what hangs on the wall
local BACK=CFrame.new() -- (the things' reader side is -z, where the lens stands)
function D:hang(fx,fy) return CFrame.new(Things.put(workspace.CurrentCamera,fx,fy,self.depth))*BACK end
-- The scroll and its sign: built once a shape (a tall one; a wide one on a phone).
function D:dropPaper()
	if self.paper then self.paper:gone();self.paper=nil end
	if self.signBoard then self.signBoard:gone();self.signBoard=nil end
end
function D:unroll()
	if self.paper then return end
	local wide=self.short
	local paper=Things.new(if wide then "UiMakimono" else "UiScroll",self.set)
	local board=Things.new("UiSign",self.set)
	if not (paper and board) then return end
	self.paper=paper;self.signBoard=board
	local f
	if wide then f=paper:face("Paper",8.1,3.3,Vector3.new(0,-1.95,-.12)) else f=paper:face("Paper",4.3,4.62,Vector3.new(0,-3.1,-.24)) end
	local w=if wide then 810 else 430
	local t=if wide then {kind=31,name=54,body=35} else {kind=23,name=46,body=25}
	self.type=t;self.paperW=w;self.paperH=if wide then 330 else 462
	self.kind=K.text(f,"","strong",C.belt,{Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,0,t.kind+6),TextSize=t.kind})
	self.name=K.text(f,"","title",C.ink,{Position=UDim2.fromOffset(0,t.kind+6),TextSize=t.name,LineHeight=.92,TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top})
	self.shows=K.text(f,"","body",C.ink,{TextSize=t.body,LineHeight=1.06,TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top})
	self.compare=K.make("Frame",f,{BackgroundTransparency=1,Size=UDim2.new(1,0,0,46),Visible=false})
	for i,word in {"Before","After"} do
		local x=K.text(self.compare,word,"action",C.ink,{Position=UDim2.fromOffset((i-1)*150,0),Size=UDim2.fromOffset(130,36),TextSize=27})
		local line=K.make("Frame",self.compare,{BackgroundColor3=C.belt,BorderSizePixel=0,Position=UDim2.fromOffset((i-1)*150,38),Size=UDim2.fromOffset(if i==1 then 84 else 66,5),Rotation=-.8})
		self.sides[word].text=x;self.sides[word].line=line
	end
	self.stopHead=K.text(f,"How it is stopped","strong",C.jade,{TextSize=t.kind,Size=UDim2.new(1,0,0,t.kind+6)})
	self.stop=K.text(f,"","body",C.ink,{TextSize=t.body,LineHeight=1.06,TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top})
	self.price=K.text(f,"","action",C.ink,{AnchorPoint=Vector2.new(0,1),TextSize=t.body+5,Size=UDim2.new(1,0,0,t.body+10)})
	self.missing=K.text(f,"","strong",C.belt,{AnchorPoint=Vector2.new(0,1),TextSize=t.body-2,TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Bottom,Size=UDim2.new(1,0,0,(t.body)*2)})
	local s=board:face("Action",3.3,.8,Vector3.new(0,-.96,-.2))
	self.actWords=K.text(s,"","title",C.rice,{Size=UDim2.fromScale(1,1),TextSize=44,TextXAlignment=Enum.TextXAlignment.Center})
	-- where they hang
	local cam=workspace.CurrentCamera
	local v=cam.ViewportSize
	local px=Things.stud(cam,self.depth)
	if wide then
		local size=math.min(.56*v.X/(10.2*px),.57*v.Y/(5.9*px))
		local fx=1-(5.35*size*px)/v.X
		paper:at(self:hang(fx,.20),size);board:at(self:hang(fx,.20)*CFrame.new(-2.2*size,-4.0*size,-.2),size*.92)
	else
		local size=math.min(.655*v.Y/(8.9*px),.33*v.X/(6.2*px))
		local fx=1-(3.35*size*px)/v.X-.012
		local nail=D.NAIL
		size=math.min((.795-nail)*v.Y/(8.9*px),size)
		paper:at(self:hang(fx,nail),size);board:at(self:hang(fx,nail)*CFrame.new(0,-6.46*size,-.25),size)
		self.freeTo=fx-(3.3*size*px)/v.X
	end
	if wide then self.freeTo=.97 end
	paper:step(os.clock());board:step(os.clock())
	self:over(self.actTouch,board)
end
function D:clearBoards()
	for _,b in self.boards do b.thing:gone();b.words:gone();if b.knot then b.knot:gone() end;b.touch:Destroy() end
	self.boards={}
end
function D:draw()
	local state=self.kits and self.kits.trees and self.kits.trees[self.kitId]
	local layout=TreeView.layout(self.kitId,state)
	if not layout then return end
	self.layoutNow=layout
	-- (seen on film: drawn by the game's answer, between two frames, through another view: the first roll out of the picture)
	self:lens()
	self.title.Text=Menu.words(KitTexts.name(self.kitId))
	self.points.Text=string.format("Level %d   ·   %d %s to spend",Masters.level(layout.mastery),layout.free,if layout.free==1 then "point" else "points")
	if not self.branch or not layout.branches[self.branch] then self.branch=D.first(layout) end
	for _,c in self.tabRow:GetChildren() do if c:IsA("GuiObject") then c:Destroy() end end
	self.tabOf={}
	for i,b in layout.branches do
		local got=0
		for _,n in b.nodes do if D.own(n.status) then got+=1 end end
		local t=K.make("TextButton",self.tabRow,{AutoButtonColor=false,BackgroundTransparency=1,Text="",Selectable=true,Size=UDim2.fromOffset(10,44),AutomaticSize=Enum.AutomaticSize.X,LayoutOrder=i,ZIndex=62})
		K.pad(t,12,0)
		local words=K.text(t,Menu.words(b.name).."  "..got.."/"..#b.nodes,"action",C.rice,{Size=UDim2.fromOffset(10,40),AutomaticSize=Enum.AutomaticSize.X,TextSize=20,ZIndex=63})
		K.make("UIStroke",words,{Color=C.ink3,Thickness=2.5,Transparency=if i==self.branch then .1 else .35})
		K.press(t);t.Activated:Connect(function() self:pickBranch(i) end)
		self.tabOf[i]=t
	end
	local way=D.way(layout.branches[self.branch])
	self.nodes=way
	local ids={}
	for _,n in way do ids[n.id]=true end
	if not (self.selected and ids[self.selected]) then self.selected=D.next(way) end
	self:unroll()
	self:clearBoards()
	-- the rolls on the table, across what the open scroll leaves
	local cam=workspace.CurrentCamera
	local v=cam.ViewportSize
	local O=D.ORIGIN
	local z=D.TABLE.z
	local function across(fx) return Things.put(cam,fx,.9,(O.Z+z)-cam.CFrame.Position.Z).X-O.X end
	local x0=math.min(across(.03),D.TABLE.x0-.2)
	local x1=math.max(across((self.freeTo or .66)-.01),D.TABLE.x1+.2)
	local pitch=math.min((x0-x1)/math.max(#way,1),3.3)
	local size=math.min(pitch/3.95,.80)
	local lipPx=Things.stud(cam,(O.Z+D.TABLE.lip)-cam.CFrame.Position.Z)
	for i,node in way do
		local own=D.own(node.status)
		local thing=Things.new(if own then "UiRoll" else "UiRollShut",self.set)
		if not thing then continue end
		if not own then thing:add("UiTie") end
		thing.rise=.42
		local x=x0-pitch*(i-.5)
		-- (laid by hand: no two quite straight)
		local home=CFrame.new(O+Vector3.new(x,D.TABLE.y+.64*size,z))*CFrame.Angles(0,math.rad(({-5,4,-2,6,-4})[(i-1)%5+1]),0)
		thing:at(home,size)
		local label=thing:face(node.id,1.6,1.1,Vector3.new(0,.02,-.68))
		local pic=D.icon(self.kitId,node)
		if pic then
			K.make("ImageLabel",label,{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(124,124),Image=pic,ImageTransparency=if own then 0 else .15})
		end
		-- its name and its state, on the table's edge
		local words=Things.new(nil,self.set)
		words:at(CFrame.new(O+Vector3.new(x,D.TABLE.at,D.TABLE.lip)),1)
		local wide=pitch*.94
		local f=words:face(node.id.."Name",wide,.56,Vector3.zero)
		local big=math.clamp(math.floor(19*(v.Y/900)*Things.PX/lipPx+.5),17,30)
		if self.short then big=50 end -- (a phone: the name alone, as tall as the edge; the scroll says the rest)
		local name=K.text(f,Menu.words(node.name),"action",C.rice,{Size=UDim2.new(1,0,0,if self.short then 56 else 30),TextXAlignment=Enum.TextXAlignment.Center,TextScaled=true})
		K.make("UITextSizeConstraint",name,{MaxTextSize=big,MinTextSize=12})
		if not self.short then K.text(f,if node.status=="tier" then "Level "..Masters.levelFor(self:needOf(node)) else D.state(node),"strong",if own then C.riceDim elseif node.status=="learn" then C.gain else C.riceDim,{Position=UDim2.fromOffset(0,29),Size=UDim2.new(1,0,0,26),TextSize=big-4,TextXAlignment=Enum.TextXAlignment.Center}) end
		local touch=self:touch(function() self:select(node.id) end)
		touch.Visible=true;touch.Selectable=true
		touch.MouseEnter:Connect(function() if node.id~=self.selected then thing:lean(true) end end)
		touch.MouseLeave:Connect(function() if node.id~=self.selected then thing:lean(false) end end)
		thing:step(0);words:step(0)
		self:over(touch,thing)
		touch.Size+=UDim2.fromOffset(0,.62*lipPx)
		self.boards[node.id]={thing=thing,words=words,touch=touch,node=node,home=home,size=size}
	end
	self:mark(true)
	task.defer(function() if self.tabOf[self.branch] then self.belt:to(self.tabOf[self.branch],self.scale.Scale) end end)
	self:detail()
end
function D:needOf(node)
	for _,row in self.layoutNow.tiers do if row.index==node.tier then return row.need end end
	return 0
end
-- The belt's knot on the boards: tied on the ones that are on, one tail out on the one he reads.
function D:mark(instant)
	for id,b in self.boards do
		local want=if b.node.status=="active" then "UiKnotTied" elseif id==self.selected then "UiKnotPoint" else nil
		b.thing:lean(id==self.selected)
		if b.knotSet~=want then
			b.knotSet=want
			if b.knot then b.knot:gone();b.knot=nil end
			if want then
				b.knot=Things.new(want,self.set)
				if b.knot then b.knot.rise=b.thing.rise;b.knot:at(b.home*CFrame.new(-1.22*b.size,.04*b.size,-.74*b.size),b.size*.72);if not instant then b.knot:swing(9) end end
			end
		end
		if b.knot then b.knot:lean(id==self.selected) end
	end
end
function D:pickBranch(i)
	if i==self.branch or not self.layoutNow.branches[i] then return end
	self.branch=i;self.selected=nil
	self:draw();self:play()
end
function D:turn(step) local n=#self.layoutNow.branches;self:pickBranch((self.branch-1+step)%n+1) end
function D:move(step)
	for i,n in self.nodes or {} do if n.id==self.selected then local t=self.nodes[i+step];if t then self:select(t.id) end return end end
end
function D:select(id)
	self.selected=id;self.side="After"
	self:mark();self:detail();self:play()
	if self.boards[id] then self.boards[id].thing:swing(5) end
	if self.short then self:showPaper(true) end
	if self.paper then self.paper:swing(1.2);self.signBoard:swing(3) end
end
-- (a phone) the wide scroll, unrolled or put away.
function D:showPaper(on)
	self.paperOn=on
	if not self.paper then return end
	self.paper.folder.Parent=if on then self.set else nil
	self:showSign()
end
function D:showSign()
	local on=self.pendingAct~=nil and self.paperOn~=false
	if self.signBoard then self.signBoard.folder.Parent=if on then self.set else nil end
	self.actTouch.Visible=on
end
local TextService=game:GetService("TextService")
local function tall(t,w)
	local ok,b=pcall(function()
		local q=Instance.new("GetTextBoundsParams");q.Text=t.Text;q.Font=t.FontFace;q.Size=t.TextSize;q.Width=w
		return TextService:GetTextBoundsAsync(q).Y
	end)
	return if ok then math.ceil(b*math.max(t.LineHeight,1)) else math.ceil(t.TextSize*2.4)
end
function D:detail()
	local state=self.kits and self.kits.trees and self.kits.trees[self.kitId]
	local d=self.selected and TreeView.detail(self.kitId,state,self.selected)
	local node=self.selected and TreeView.node(self.kitId,self.selected)
	if not d or not node or not self.paper then return end
	local plain=d.plain or ""
	self.kind.Text=string.sub(plain,1,1)..string.lower(string.sub(plain,2))
	self.name.Text=Menu.words(node.Name)
	self.shows.Text=d.shows or ""
	self.stop.Text=(string.gsub(d.counter or "","^HOW TO STOP IT:%s*",""))
	self.before,self.after=D.blades(d.shows)
	self.compare.Visible=self.before~=nil and not self.short
	self.side=self.side or "After"
	local own=D.own(d.status)
	self.price.Text=if own then (if d.status=="active" then "On in your duels" else "Learned, not on") else node.Cost..(if node.Cost==1 then " point" else " points")
	local note=d.note
	self.missing.Text=if note then string.sub(note,1,1)..string.lower(string.sub(note,2)) else ""
	-- each part right under the one before; the price at the foot of the paper, over the sign
	local w,t=self.paperW,self.type
	local y=t.kind+6
	local h=tall(self.name,w);self.name.Size=UDim2.fromOffset(w,h);y+=h+14
	h=tall(self.shows,w);self.shows.Position=UDim2.fromOffset(0,y);self.shows.Size=UDim2.fromOffset(w,h+4);y+=h+(if self.short then 10 else 20)
	if self.compare.Visible then self.compare.Position=UDim2.fromOffset(0,y);y+=62 end
	self.stopHead.Position=UDim2.fromOffset(0,y);y+=t.kind+8
	h=tall(self.stop,w);self.stop.Position=UDim2.fromOffset(0,y);self.stop.Size=UDim2.fromOffset(w,h+4)
	self.price.Position=UDim2.fromOffset(0,self.paperH)
	self.missing.Position=UDim2.fromOffset(0,self.paperH-t.body-12)
	-- (wide: the price at the right of the kind, the text has the height)
	if self.short then
		self.price.AnchorPoint=Vector2.new(1,0);self.price.Position=UDim2.fromOffset(w,0);self.price.TextXAlignment=Enum.TextXAlignment.Right;self.price.Size=UDim2.fromOffset(300,t.body+10)
		self.missing.AnchorPoint=Vector2.new(1,0);self.missing.Position=UDim2.fromOffset(w,t.body+12);self.missing.TextXAlignment=Enum.TextXAlignment.Right;self.missing.Size=UDim2.fromOffset(380,60);self.missing.TextYAlignment=Enum.TextYAlignment.Top
	end
	self.pendingAct=d.action
	if d.action then self.actWords.Text=if d.action.kind=="learn" then "Learn it" elseif d.action.kind=="on" then "Turn it on" else "Turn it off" end
	self:showSign()
	for word,s in self.sides do
		s.touch.Visible=self.compare.Visible
		if self.compare.Visible then
			-- (over the words on the paper: the compare row's place, in the thing's own studs)
			local f=self.paper.faces[1]
			local cam=workspace.CurrentCamera
			local function at(x,yy) local q=f.part.CFrame*CFrame.new((f.w/2-x/Things.PX)*self.paper.scale,(f.h/2-yy/Things.PX)*self.paper.scale,0);return cam:WorldToViewportPoint(q.Position) end
			local x0=if word=="Before" then 0 else 150
			local a,b=at(x0-10,self.compare.Position.Y.Offset-8),at(x0+130,self.compare.Position.Y.Offset+50)
			s.touch.Position=UDim2.fromOffset(math.min(a.X,b.X),math.min(a.Y,b.Y));s.touch.Size=UDim2.fromOffset(math.abs(b.X-a.X),math.abs(b.Y-a.Y))
		end
	end
end
-- The game decides; the knot ties when it has (D:refresh).
function D:press()
	local a=self.pendingAct
	if not a or self.asked then return end
	if a.kind=="learn" then self.send("LearnNode",{player=self.kitId,node=self.selected}) else self.send("SetNode",{player=self.kitId,node=self.selected,on=a.kind=="on"}) end
	local mine={id=self.selected,kind=a.kind,was=self.boards[self.selected] and self.boards[self.selected].node.status}
	self.asked=mine
	self.actWords.Text="…"
	task.delay(D.PATIENCE,function()
		if self.asked==mine then self.asked=nil;self:detail();self.missing.Text="Nothing changed: the game did not answer. Try again." end
	end)
end
function D:refresh(kits)
	if kits then self.kits=kits end
	if not self.open then return end
	local asked=self.asked
	self:draw()
	local p=asked and self.boards[asked.id]
	if p and p.node.status~=asked.was then
		self.asked=nil;self:detail()
		if p.node.status=="active" then K.tieSound();p.thing:swing(6);if p.knot then p.knot:swing(12) end end
	end
end

-- ------------------------------------------------------------------ the gesture on the target
function D:play()
	if not self.actor then return end
	local node=self.selected and TreeView.node(self.kitId,self.selected)
	for _,b in self.flying do b.folder:Destroy() end
	self.flying={}
	self:paintSides()
	if not node then self.actor:still();return end
	local clips=Move.clips(self.kitId,node,Move.Authored and Move.Authored.has)
	local n=if self.before then (if self.side=="Before" then self.before else self.after) else nil
	if n then
		for _,c in {self.kitId..".Throw.Shuriken",self.kitId..".Throw.Kunai"} do if Move.Authored and Move.Authored.has(c) then clips={c} break end end
	end
	self.actor:play(clips)
	-- when the blow lands: the clips' own contact
	local at=0
	for i,c in clips do
		local ok,clip=pcall(Move.Authored.clip,c)
		local contact=ok and clip and clip.markers and clip.markers.contact
		if contact then at+=contact break end
		if i==#clips or string.sub(c,-8)==".Release" then at+=(Move.Authored.length(c) or .4)*.35 break end
		at+=Move.Authored.length(c) or 0
	end
	self.hitAt=os.clock()+at+(if n then .22 else 0);self.hit=false
	if n and Sets.ready("UiShuriken") then
		local from=D.ORIGIN+D.HIM+Vector3.new(-1.4,4.2,0)
		for i=1,n do
			local f=Sets.stand("UiShuriken",self.set,CFrame.new(from))
			local part=f and f:FindFirstChildWhichIsA("BasePart")
			if part then
				local spread=(i-(n+1)/2)
				table.insert(self.flying,{part=part,folder=f,at=os.clock()+at,from=from,to=D.ORIGIN+D.TARGET+Vector3.new(.95,3.1-spread*.75,-.5*math.abs(spread)),n=i})
				part.Transparency=1
			end
		end
	end
end
function D:paintSides()
	for w,s in self.sides do
		if s.text then s.text.TextTransparency=if w==self.side then 0 else .45;s.line.Visible=w==self.side end
	end
end
function D:step()
	self.actor:step()
	local now=os.clock()
	for _,b in self.boards do b.thing:step(now);if b.knot then b.knot:step(now) end end
	if self.paper then self.paper:step(now);self.signBoard:step(now) end
	for _,b in self.flying do
		local u=math.clamp((now-b.at)/.22,0,1)
		b.part.Transparency=if now<b.at then 1 else 0
		b.part.CFrame=CFrame.new(b.from:Lerp(b.to,u))*CFrame.Angles(0,math.rad(28),0)*CFrame.Angles(0,0,-(if u<1 then now*26 else b.n*.9))
	end
	-- the straw takes it: a lean, and back without overshoot
	if self.straw then
		local s=self.hitAt and now-self.hitAt or -1
		local lean=if s<0 or s>.6 then 0 elseif s<.06 then s/.06*13 else 13*(1-(s-.06)/.54)^2
		if lean~=self.leaned then
			self.leaned=lean
			local base=CFrame.new(D.ORIGIN+D.TARGET)*CFrame.Angles(0,0,math.rad(lean))
			for _,p in self.straw do p.part.CFrame=base*p.off end
		end
	end
end

-- ------------------------------------------------------------------ the set, the lens
function D:buildSet()
	if not self.set then
		local folder=Instance.new("Folder");folder.Name="NinjaDuelDojo";folder.Parent=workspace
		self.set=folder
		self.actor=Actor.new(folder,CFrame.new(D.ORIGIN+D.HIM))
	end
	if not self.stood then
		self.stood=Sets.stand("UiSalle",self.set,CFrame.new(D.ORIGIN))
		local straw=Sets.stand("UiPost",self.set,CFrame.new(D.ORIGIN+D.TARGET))
		if straw then
			self.straw={}
			local base=CFrame.new(D.ORIGIN+D.TARGET)
			for _,p in straw:GetChildren() do table.insert(self.straw,{part=p,off=base:ToObjectSpace(p.CFrame)}) end
		end
		-- a paper lantern over the mats, its light; a low one by the reader, so his face reads
		Sets.stand("UiLamp",self.set,CFrame.new(D.ORIGIN+Vector3.new(-.4,10.2,5.2)))
		local function light(at,k,range,color,shadows)
			local p=Instance.new("Part");p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false;p.Transparency=1;p.Size=Vector3.one*.2
			p.CFrame=CFrame.new(D.ORIGIN+at);p.Parent=self.set
			local l=Instance.new("PointLight");l.Brightness=k;l.Range=range;l.Color=color;l.Shadows=shadows;l.Parent=p
		end
		light(Vector3.new(-.4,7.2,4.4),.6,30,Color3.fromRGB(255,206,140),true)
		light(Vector3.new(5,7,-10),.3,34,Color3.fromRGB(255,226,190),false)
		light(Vector3.new(7,6,17),.7,26,Color3.fromRGB(255,214,150),false)
	end
end
function D:lens()
	local cam=workspace.CurrentCamera
	if not cam then return end
	local view=cam.ViewportSize
	local aspect=if view.Y>0 then view.X/view.Y else 1.6
	-- him and the post in what the scroll leaves; the table at their feet
	local share=if self.short then .36 else .37
	local mid=(D.HIM+D.TARGET)/2
	local dist=if self.short then 24 else math.max(24,24*1.5/math.max(aspect,.8))
	local hw=dist*math.tan(math.rad(D.FOV)/2)*aspect
	local at=D.ORIGIN+Vector3.new(mid.X-share*hw,if self.short then 3.95 else 4.4,mid.Z)
	if cam.CameraType~=Enum.CameraType.Scriptable then self.camType=self.camType or cam.CameraType;self.camWas=self.camWas or {cam.CFrame,cam.Focus};cam.CameraType=Enum.CameraType.Scriptable end
	cam.CFrame=CFrame.lookAt(at+Vector3.new(0,2.0*dist/24,-dist),at)
	cam.FieldOfView=D.FOV
end
function D:cut(between)
	local t=K.T.scene/2
	if K.reduced() then between();return end
	self.cover.Visible=true
	local tw=K.tween(self.cover,t,{BackgroundTransparency=0},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
	-- (once: a cut taken over by another one ends too)
	local done=false
	local function mid()
		if done then return end
		done=true
		between()
		local tw2=K.tween(self.cover,t,{BackgroundTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
		local function gone() if self.cover.BackgroundTransparency>=.99 then self.cover.Visible=false end end
		if tw2 then tw2.Completed:Connect(gone) else gone() end
	end
	if tw then tw.Completed:Connect(mid) else mid() end
end
local NEEDS={"UiSalle","UiPost","UiLamp","UiRoll","UiRollShut","UiTie","UiShuriken","UiScroll","UiMakimono","UiSign","UiKnotTied","UiKnotPoint"}
local function whole() for _,n in NEEDS do if not Sets.ready(n) then return false end end return true end
function D:openAt(kitId,kits)
	if self.open or self.coming then return end
	if self.kitId~=kitId then self.branch=nil;self.selected=nil end
	self.kitId=kitId;self.kits=kits
	if not whole() then
		self.coming=true
		task.spawn(function() pcall(Sets.prepare,NEEDS);self.coming=nil;if whole() then self:openAt(kitId,self.kits) end end)
		return
	end
	self:buildSet()
	self.actor.angle=62 -- (his face to the target, screen right)
	local worn,paint=Preview.worn(Players.LocalPlayer.Character)
	self.actor:dress(worn,paint)
	self.asked=nil;self.side="After"
	self.open=true
	self:cut(function()
		self.root.Visible=true;self.shade.Visible=true
		self:layout();self:draw()
		pcall(function() RunService:UnbindFromRenderStep("NinjaDojoLens") end)
		RunService:BindToRenderStep("NinjaDojoLens",Enum.RenderPriority.Camera.Value+5,function() pcall(self.lens,self);pcall(self.step,self) end)
		self:showPaper(not self.short)
		if self.onShow then pcall(self.onShow) end
		task.delay(.45,function() if self.open then self:play() end end)
		pcall(function() if UIS:GetLastInputType().Name:sub(1,7)=="Gamepad" and self.boards[self.selected] then GuiService.SelectedObject=self.boards[self.selected].touch end end)
	end)
end
-- Back: the paper first where it lies over the way (a phone), then the page.
function D:back() if self.short and self.paperOn then self:showPaper(false) else self:close() end end
function D:close()
	if not self.open then return end
	self.open=false
	self:cut(function()
		pcall(function() RunService:UnbindFromRenderStep("NinjaDojoLens") end)
		self.root.Visible=false;self.shade.Visible=false
		self.actor:gone()
		for _,b in self.flying do b.folder:Destroy() end
		self.flying={}
		self:clearBoards();self:dropPaper()
		local cam=workspace.CurrentCamera
		if cam then cam.FieldOfView=70;if self.camType then cam.CFrame=self.camWas[1];cam.Focus=self.camWas[2];cam.CameraType=self.camType;self.camType=nil;self.camWas=nil end end
		if self.onHide then pcall(self.onHide) end
	end)
end
function D:shown() return self.open end
function D:hide() self:close() end
return D
