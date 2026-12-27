-- The skill tree of a learned kit (DEC-038, user 13/11: « vraiment les arbres
-- de compétences, vraiment comment ça va marcher »). (DESIGN 27/11, fourth
-- pass) One branch at a time, as in Assassin's Creed Shadows: the branches
-- listed on the left (how far each one is), the picked one drawn as a tree
-- in the middle (tier I at the foot, III at the top, each seal named with
-- its state or price), the picked seal told on the right with its button.
-- The NINJA tab: the chakra natures first, then its three branches. The
-- server decides (Matches: LearnNode, SetNode); the panel draws
-- Shared/TreeView over the server's Progression view. Opened from the
-- roster (SKILL TREE), a master's card and the result.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Masters=require(Shared.Masters)
-- (26/11) capitals by Text.upper: string.upper follows the player's locale and broke « • » and « — »
local Text=require(Shared.Text)
local TreeView=require(Shared.TreeView)
-- (21/11, DEC-045, step 2 DESIGN) two tabs: the kit's tree and the ninja's
-- tree (Shared/NinjaTree, the same for every kit). The KIT tab opens with the
-- kit's card (what he starts with, what the tree adds, his signature: the
-- CM's « why this kit »); a node that unlocks a technique shows it big. The
-- NINJA tab opens with the five chakra natures, one card each in its colour.
local Fighters=require(Shared.Fighters)
local KitTexts=require(Shared.KitTexts)
local NinjaTree=require(Shared.NinjaTree)
-- (passe commune 4) the move of each node, played by his avatar
local okP,MovePreview=pcall(function() return require(script.Parent.MovePreview) end)
if not okP then MovePreview=nil end
local okA,UIAssets=pcall(function() return require(Shared.UIAssets) end)
if not okA then UIAssets=nil end
local InkLogic=require(script.Parent.InkLogic)
local Panel={}
Panel.__index=Panel

-- (fourth pass) the branches' list on the left, the picked branch's tree beside it
-- (23/12, seen at 844 x 390: the whole page shrunk to .46, its words 6 px tall)
-- two layouts, a window's and a phone's (Panel.use): larger words and seals for
-- the page, without the legend and what is said twice.
local W,H,GRID_X,GRID_Y,GRID_W,GRID_H,DETAIL_X,BAR_W,BAR_X,TREE_X,TREE_W,PHONE
function Panel.use(phone)
	PHONE=phone==true
	if PHONE then
		W,H=1060,500
		GRID_X,GRID_Y,GRID_W,GRID_H=12,68,722,424
		DETAIL_X=744;BAR_W=180
		Panel.CLOSE={X=W-74,Y=4,W=68,H=59}
		Panel.TAB={W=150,H=59,Y=4,X=352}
	else
		W,H=1500,800
		GRID_X,GRID_Y,GRID_W,GRID_H=24,140,1036,592
		DETAIL_X=1084;BAR_W=232
		Panel.CLOSE={X=W-156,Y=22,W=132,H=58}
		Panel.TAB={W=170,H=46,Y=88,X=716}
	end
	BAR_X=GRID_X
	TREE_X=GRID_X+BAR_W+(if PHONE then 12 else 16)
	TREE_W=GRID_X+GRID_W-TREE_X
	Panel.TREE=if PHONE then {BAR_W=BAR_W,ROW=78,PAD=46,OFF=96,WORD=116,SEAL=58,BIG=68,CROWN=138,FOOT=22,TRUNK=12,GAP=66,BRANCH=60,NAME=18,STATE=15,NAMEH=21,TAG=16}
		-- (23/12, drawn at 1292 x 860, tools/ui: words of 10 px in a page half empty)
		-- the seals nearer to the trunk, their words larger beside them
		else {BAR_W=BAR_W,ROW=84,PAD=56,OFF=152,WORD=184,SEAL=66,BIG=76,CROWN=150,FOOT=26,TRUNK=14,GAP=62,NAME=22,STATE=16,NAMEH=26,TAG=20}
	Panel.TREE_W=TREE_W
end
Panel.use(false)
-- (pure) A phone on its side, or a window as small.
function Panel.isPhone(viewport):boolean return viewport.Y<560 and viewport.X>viewport.Y end

-- ------------------------------------------------------------------ pure
local function techName(def,id)
	for _,t in def and def.Techniques or {} do if t.Id==id then return Text.upper(t.Name) end end
	return Text.upper(id)
end
Panel.techName=techName
-- The kit's card: what he starts with, what his tree adds, the change at its
-- top, his signature. Nodes with Unlock (a technique, or "Awakening") and
-- objects (Item) are what the tree adds; a technique no node unlocks is his
-- from the start.
function Panel.kitCard(kitId)
	local def=Fighters[kitId]
	if not def then return nil end
	local unlocked,adds,transform={},{},nil
	for _,node in TreeView.tree(kitId) do
		-- (23/12, the playtest: « you start with » named techniques the tree
		-- sells) a node that keeps a technique locked until it is learned
		for _,w in node.Without or {} do
			local id=string.match(tostring(w[1]),"^tech%.(%w+)%.Locked$")
			if id then unlocked[id]=true end
		end
		if node.Unlock then
			unlocked[node.Unlock]=true
			table.insert(adds,if node.Unlock=="Awakening" then Text.upper(node.Name) else techName(def,node.Unlock))
		elseif node.Item then table.insert(adds,Text.upper(node.Name)) end
		if node.Transform then transform=Text.upper(node.Name) end
	end
	local starts={}
	for _,t in def.Techniques or {} do if not unlocked[t.Id] then table.insert(starts,Text.upper(t.Name)) end end
	local lines=KitTexts.of(kitId)
	-- (23/11, step 4) the CM's sheet when written (start, grows, top), for all 8
	return {name=KitTexts.name(kitId),starts=starts,adds=adds,transform=transform,signature=lines and lines.why or "",
		topLine=lines and lines.top or nil,startLine=lines and lines.start or nil}
end

-- The natures' colours (the element seen on the blade and the kunai).
Panel.NATURE_COLOR={Fire={226,84,36},Wind={118,196,150},Lightning={246,206,58},Earth={150,108,66},Water={54,128,206}}
Panel.NATURE_DARK={Fire=true,Earth=true,Water=true} -- cream words on these
-- The ninja tree's node state as a tile's (the KIT tab's words).
function Panel.ninjaStatus(node)
	if node.state=="active" then return "active" elseif node.state=="learned" then return "off" elseif node.state=="open" then return "learn" end
	local why=node.why or ""
	if why:find("^Tier") then return "tier" elseif why:find("^Not enough") then return "short" end
	return "locked"
end
-- The NINJA tab: the five natures, then the other branches as the KIT tab's
-- grid (tiers as rows: I from the start, II and III at NinjaTree.TierNeed).
function Panel.ninjaLayout(view)
	view=view or NinjaTree.view(nil,0)
	local out={natures={},branches={},tiers={},points=view.points,free=view.free,nature=view.nature}
	local byName={}
	for _,node in view.nodes do
		local def=NinjaTree.ById[node.id]
		local item={id=node.id,name=node.name,cost=node.cost,kind=node.branch,kindLabel=Text.upper(node.branch),tier=node.tier,
			status=Panel.ninjaStatus(node),why=node.why,shows=node.shows,nature=node.nature,major=node.tier==3,requires=def and def.Requires}
		if node.nature then table.insert(out.natures,item)
		else
			local branch=byName[node.branch]
			if not branch then branch={name=Text.upper(node.branch),nodes={}};byName[node.branch]=branch;table.insert(out.branches,branch) end
			table.insert(branch.nodes,item)
		end
	end
	for t,need in NinjaTree.TierNeed do
		local row={index=t,name=NinjaTree.TierNames[t],need=need,open=(view.points or 0)>=need,cells={}}
		for b,branch in out.branches do
			row.cells[b]={}
			for _,node in branch.nodes do if node.tier==t then table.insert(row.cells[b],node) end end
		end
		table.insert(out.tiers,row)
	end
	for _,row in out.tiers do if not row.open then out.nextTier=row break end end
	out.progress=if out.nextTier then math.clamp((view.points or 0)/out.nextTier.need,0,1) else 1
	return out
end
-- The detail strip of a ninja node.
function Panel.ninjaDetail(view,id)
	for _,node in (view or {nodes={}}).nodes do
		if node.id==id then
			local status=Panel.ninjaStatus(node)
			local action=nil
			if status=="learn" then action={kind="learn",label="LEARN  •  "..node.cost.." POINTS"}
			elseif status=="off" then action={kind="on",label=if node.nature then "CHOOSE "..Text.upper(node.nature) else "TURN ON"}
			elseif status=="active" and not node.nature then action={kind="off",label="TURN OFF"} end
			local answer=node.nature and NinjaTree.Infusion[node.nature] and NinjaTree.Infusion[node.nature].Answer
			local note=if node.why then Text.upper(node.why) else nil
			if status=="active" and node.nature then note="YOUR NATURE: YOUR INFUSED KUNAI AND BLADE CARRY IT. CHANGE IT BETWEEN DUELS." end
			return {id=id,head=node.name.."  •  "..node.cost.." POINTS  •  TIER "..NinjaTree.TierNames[node.tier].."  •  "..Text.upper(node.branch),
				shows=node.shows,plain=if node.nature then "YOUR CHAKRA'S NATURE" else nil,
				-- (23/12, F112: « NEEDS A NATURE » on the sheet of a player who has Fire)
				counter=if answer then "HOW TO STOP IT: "..answer
					elseif node.nature==nil and node.branch=="Infusion" then (if view.nature then "IT CARRIES YOUR NATURE: "..Text.upper(view.nature) else "CHOOSE A NATURE FIRST: IT CARRIES IT") else "",
				note=note,status=status,action=action}
		end
	end
	return nil
end
-- A node's pictogram: the technique it unlocks, its object, its element.
function Panel.icon(node)
	if not UIAssets then return nil end
	if node.Unlock and node.Unlock~="Awakening" then return UIAssets.id(UIAssets.iconName(node.Unlock)) end
	if node.Item then return UIAssets.item(node.Item) or UIAssets.id("icon_weights") end
	if node.id=="InfusedKunai" or node.id=="InfusedBlade" or node.id=="ExplosiveTag" then return UIAssets.id("icon_kunai") end
	if node.id=="SmokeBomb" then return UIAssets.id("icon_clone") end
	return nil
end

function Panel.new(kit,gui,send)
	local self=setmetatable({kit=kit,send=send,tiles={},drawn={},scales={},thumbs={}},Panel)
	local P,create,frame=kit.palette,kit.create,kit.frame
	self.P=P
	-- (DA v3, DESIGN validated 14/11; François 15/11: « c'était toujours les
	-- cadres IA ») the tree is a page of the manga, as the shop: paper, ink,
	-- one red for what can be learned.
	local M=Panel.colors(kit)
	self.M=M
	self.ring=function(gui2,thick) return create("UIStroke",gui2,{Color=M.ink,Thickness=thick or 3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
	self.root=frame(gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),M.ink,.35)
	-- (OUTILLEUR 27/11, robot humain) the page swallows clicks: none reach the screen behind
	self.root.Active=true
	self.root.ZIndex=74;self.root.Visible=false;self.root.Active=true
	-- (14/11, a reader's report on PR #84) the card fits any window: no floor
	-- that pushes CLOSE off a narrow or portrait one (Panel.fit); small, a
	-- close mark anchored in the window's corner, and the pad's B closes.
	self.corner=kit.cornerClose(self.root,function() self:hide() end)
	local function fit()
		local v=workspace.CurrentCamera.ViewportSize
		local phone=Panel.isPhone(v)
		if self.phone~=phone then
			self.phone=phone
			Panel.use(phone)
			self:build()
			if self.root.Visible then self:draw() end
		end
		self.scale.Scale=Panel.fit(v,kit)
		if phone then
			-- (23/12, drawn: the tree's name under Roblox's own buttons) beside them
			local s=self.scale.Scale
			local x=if kit.clearBar then kit.clearBar((v.X-W*s)/2,(v.Y-H*s)/2,s,18,6) else 18
			self.title.Position=UDim2.fromOffset(x,6);self.title.Size=UDim2.fromOffset(Panel.TAB.X-10-x,42)
			self.brush.Position=UDim2.fromOffset(x+2,51)
		elseif kit.underBar then
			local s,down=kit.underBar(v,W,H,self.scale.Scale)
			self.scale.Scale=s;self.card.Position=UDim2.new(.5,0,.5,math.floor(down+.5))
		end
		-- (a phone's page has its own large mark)
		self.corner.Visible=not phone and self.scale.Scale<kit.SMALL
	end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit);fit()
	pcall(function()
		game:GetService("UserInputService").InputBegan:Connect(function(input)
			if input.KeyCode==Enum.KeyCode.ButtonB and self.root.Visible and (not self.kit.free or self.kit.free()) then self:hide() end
		end)
	end)
	-- the loop runs only while the page is open and a move is shown
	pcall(function()
		game:GetService("RunService").RenderStepped:Connect(function(dt)
			local L=self.loop
			if not L or not self.root.Visible or not MovePreview then return end
			L.t+=dt
			local clip,t=MovePreview.at(L.clips,MovePreview.Authored.length,L.t)
			MovePreview.pose(L.frame,clip,t)
		end)
	end)
	return self
end
-- The page for the layout in use (Panel.use): built once, and again when the
-- window goes from one to the other.
function Panel:build()
	local kit,M,ring=self.kit,self.M,self.ring
	local create,frame,text,button,corner=kit.create,kit.frame,kit.text,kit.button,kit.corner
	local STRONG=kit.STRONG_FONT or kit.BODY_FONT
	if self.card then self.card:Destroy() end
	self.drawn={};self.tiles={};self.scales={};self.thumbs={};self.loop=nil;self.enteredFor=nil;self.scrolledFor=nil
	local card=frame(self.root,UDim2.fromScale(.5,.5),UDim2.fromOffset(W,H),M.back,0)
	corner(card,6);ring(card,4)
	card.AnchorPoint=Vector2.new(.5,.5);card.ZIndex=75
	self.card=card
	self.scale=create("UIScale",card,{Scale=1})
	local function fitText(t,most,least) t.TextScaled=true;create("UITextSizeConstraint",t,{MaxTextSize=most,MinTextSize=least});return t end
	self.title=text(card,"",if PHONE then UDim2.fromOffset(18,6) else UDim2.fromOffset(32,12),if PHONE then UDim2.fromOffset(322,42) else UDim2.fromOffset(700,62),if PHONE then 36 else 58,M.ink,kit.TITLE_FONT)
	if PHONE then fitText(self.title,36,12) end
	local brush=frame(card,if PHONE then UDim2.fromOffset(20,50) else UDim2.fromOffset(34,72),if PHONE then UDim2.fromOffset(120,5) else UDim2.fromOffset(200,7),M.red,0);corner(brush,4);brush.Rotation=-1;self.brush=brush
	self.subtitle=text(card,"",UDim2.fromOffset(34,84),UDim2.fromOffset(760,24),20,M.brown,STRONG);self.subtitle.Visible=not PHONE
	-- Mastery towards the next tier, and the points.
	local tx,tw=if PHONE then 680 else W-640,if PHONE then 190 else 330
	self.tierLabel=text(card,"",UDim2.fromOffset(tx,if PHONE then 6 else 26),UDim2.fromOffset(tw,22),if PHONE then 16 else 20,M.ink,STRONG)
	self.tierNext=text(card,"",UDim2.fromOffset(tx,if PHONE then 42 else 26),UDim2.fromOffset(tw,22),if PHONE then 15 else 18,M.brown,STRONG,if PHONE then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right)
	local track=frame(card,UDim2.fromOffset(tx,if PHONE then 28 else 56),UDim2.fromOffset(tw,12),M.paper,0);corner(track,6);ring(track,2);track.Name="Track"
	self.tierFill=frame(track,UDim2.fromOffset(0,0),UDim2.new(0,0,1,0),M.red,0);corner(self.tierFill,6)
	local cw,ch=if PHONE then 96 else 120,if PHONE then 52 else 66
	local chip=frame(card,if PHONE then UDim2.fromOffset(880,8) else UDim2.fromOffset(W-290,20),UDim2.fromOffset(cw,ch),M.paper,0);chip.Rotation=if PHONE then 0 else 2;ring(chip,3)
	self.free=text(chip,"",UDim2.fromOffset(0,if PHONE then 1 else 4),UDim2.fromOffset(cw,if PHONE then 32 else 36),if PHONE then 30 else 36,M.ink,STRONG,Enum.TextXAlignment.Center)
	-- (23/12, drawn at a phone's size: « POINTS TO SPEND » 9 px high) « 22 TO SPEND » there
	self.earned=text(chip,"",UDim2.fromOffset(3,if PHONE then 31 else 42),UDim2.fromOffset(cw-6,if PHONE then 19 else 18),if PHONE then 16 else 15,M.brown,STRONG,Enum.TextXAlignment.Center)
	fitText(self.earned,if PHONE then 16 else 15,8)
	-- (step 2) the two tabs
	self.tab=self.tab or "kit";self.tabs={}
	for i,t in {{id="kit",name="KIT TREE"},{id="ninja",name="NINJA TREE"}} do
		local b=button(card,t.name,UDim2.fromOffset(Panel.TAB.X+(i-1)*(Panel.TAB.W+10),Panel.TAB.Y),UDim2.fromOffset(Panel.TAB.W,Panel.TAB.H),function()
			if self.tab~=t.id then self.tab=t.id;self.selected=nil;self.branch=nil;self:draw() end
		end,M.paper)
		b.Font=STRONG;b.TextSize=20;ring(b,3)
		self.tabs[t.id]=b
	end
	-- (23/12) the open tab's mark, as under the titles
	self.tabMark=frame(card,UDim2.fromOffset(Panel.TAB.X+12,Panel.TAB.Y+Panel.TAB.H-9),UDim2.fromOffset(Panel.TAB.W-24,4),M.red,0);corner(self.tabMark,2);self.tabMark.ZIndex=79
	self.close=button(card,if PHONE then "X" else "CLOSE",UDim2.fromOffset(Panel.CLOSE.X,Panel.CLOSE.Y),UDim2.fromOffset(Panel.CLOSE.W,Panel.CLOSE.H),function() self:hide() end,M.paper)
	self.close.TextColor3=M.ink;self.close.Font=STRONG;self.close.TextSize=24;ring(self.close,3)
	-- The grid (scrolls when a tree is tall).
	self.grid=create("ScrollingFrame",card,{Position=UDim2.fromOffset(GRID_X,GRID_Y),Size=UDim2.fromOffset(GRID_W,GRID_H),BackgroundTransparency=1,BorderSizePixel=0,
		ScrollBarThickness=5,CanvasSize=UDim2.fromOffset(GRID_W,GRID_H),ScrollingDirection=Enum.ScrollingDirection.Y,ZIndex=76})
	-- The picked node.
	local detail=frame(card,UDim2.fromOffset(DETAIL_X,GRID_Y),UDim2.fromOffset(W-DETAIL_X-(if PHONE then 12 else 24),GRID_H),M.paper,0)
	corner(detail,4);ring(detail,3)
	local DW=W-DETAIL_X-(if PHONE then 12 else 24)
	-- (where each piece of the detail stands: y, height, size)
	local D=if PHONE then {pad=14,kicker={8,18,15},head={26,42,32},stage={72,112},shows={190,70,20},counter={262,46,16},note={308,40,17},act={70,62}}
		else {pad=20,kicker={16,20,17},head={38,58,42},stage={102,176},shows={288,102,22},counter={394,50,18},note={448,58,18},act={78,60}}
	local inner=DW-D.pad*2
	self.kicker=text(detail,"",UDim2.fromOffset(D.pad,D.kicker[1]),UDim2.fromOffset(inner,D.kicker[2]),D.kicker[3],M.red,STRONG)
	self.head=text(detail,"",UDim2.fromOffset(D.pad,D.head[1]),UDim2.fromOffset(inner,D.head[2]),D.head[3],M.ink,kit.TITLE_FONT)
	self.head.TextYAlignment=Enum.TextYAlignment.Top;self.head.TextScaled=true
	create("UITextSizeConstraint",self.head,{MaxTextSize=D.head[3],MinTextSize=18})
	-- (DESIGN 27/11, passe commune 4) the move, played by his avatar in a
	-- loop on a band of ink (Client/MovePreview); the technique's name on it
	-- (27/11, « peu lisible ») a light stage ringed in ink: the dark outfits read on it
	self.stage=frame(detail,UDim2.fromOffset(D.pad,D.stage[1]),UDim2.fromOffset(inner,D.stage[2]),M.back,0);corner(self.stage,4);ring(self.stage,3)
	self.stage.ClipsDescendants=true
	self.stageNone=text(self.stage,"",UDim2.fromOffset(0,math.floor(D.stage[2]/2)-20),UDim2.new(1,0,0,40),16,M.brown,STRONG,Enum.TextXAlignment.Center)
	-- (step 2) the technique a node unlocks: its name over the stage's foot
	self.unlock=frame(self.stage,UDim2.new(0,0,1,-46),UDim2.new(1,0,0,46),M.ink,.15)
	self.unlock.Visible=false;self.unlock.ZIndex=84
	self.unlockIcon=create("ImageLabel",self.unlock,{Position=UDim2.fromOffset(8,5),Size=UDim2.fromOffset(36,36),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,ZIndex=85})
	local unlockWord=text(self.unlock,"UNLOCKS",UDim2.fromOffset(52,4),UDim2.new(1,-60,0,14),12,M.red,STRONG);unlockWord.ZIndex=85
	self.unlockName=text(self.unlock,"",UDim2.fromOffset(52,17),UDim2.new(1,-60,0,26),24,M.cream,kit.TITLE_FONT)
	self.unlockName.TextScaled=true;self.unlockName.ZIndex=85
	local function para(at,color,font,least)
		local t=text(detail,"",UDim2.fromOffset(D.pad,at[1]),UDim2.fromOffset(inner,at[2]),at[3],color,font)
		t.TextYAlignment=Enum.TextYAlignment.Top
		return fitText(t,at[3],least)
	end
	self.shows=para(D.shows,M.mid,kit.BODY_FONT,11)
	self.counter=para(D.counter,M.brown,kit.BODY_FONT,10)
	self.note=para(D.note,M.red,STRONG,10)
	self.action=button(detail,"",UDim2.new(0,D.pad,1,-D.act[1]),UDim2.new(1,-D.pad*2,0,D.act[2]),function() self:press() end,M.red)
	self.action.TextSize=26;self.action.Font=STRONG;self.action.Visible=false
	self.actionRing=ring(self.action,3);self.actionRing.Enabled=false
	-- The legend under the tree: the seals themselves, small, and what they mean.
	local legend=frame(card,UDim2.fromOffset(GRID_X,H-58),UDim2.fromOffset(GRID_W,22),M.back,1)
	self.legend=legend
	-- (27/11) as the seals now look: the avatar on a light disc, the ring says it
	local samples={{fill=M.cream,stroke=M.ink,thick=4,word="YOURS"},{fill=M.cream,stroke=InkLogic.chakraOf(nil),thick=4,word="ON"},{fill=M.cream,stroke=M.ink,dot=true,word="YOU CAN LEARN IT"},
		{fill=M.paper,stroke=M.off,word="NOT YET"}}
	local lx=0
	for _,s in samples do
		local c=frame(legend,UDim2.fromOffset(lx,2),UDim2.fromOffset(18,18),s.fill,0);corner(c,9)
		create("UIStroke",c,{Color=s.stroke,Thickness=s.thick or 2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		if s.dot then local d=frame(c,UDim2.new(1,-6,0,-3),UDim2.fromOffset(9,9),InkLogic.GOLD,0);corner(d,5) end
		text(legend,s.word,UDim2.fromOffset(lx+26,1),UDim2.fromOffset(#s.word*11,20),17,M.mid,STRONG)
		lx+=26+#s.word*11+22
	end
	text(legend,"POINT AT A SEAL TO READ IT",UDim2.fromOffset(lx,2),UDim2.fromOffset(340,20),17,M.red,STRONG)
	self.footer=text(card,"Switch nodes between duels. In ranked, everyone has the full kit.",
		UDim2.fromOffset(GRID_X,H-32),UDim2.fromOffset(W-48,20),16,M.brown,kit.BODY_FONT)
	legend.Visible=not PHONE;self.footer.Visible=not PHONE
	-- (DESIGN 27/11, François: « un travail d'ombre ») the page and its boxes
	-- sit on the image: a soft ink shadow under each (UI.kit.shadow)
	if kit.shadow then
		kit.shadow(card,2.2)
		for _,g in {detail,chip,self.close,self.tabs.kit,self.tabs.ninja} do kit.shadow(g,.8) end
	end
end

-- (DA v3) the page's colours (UI.kit.MANGA), and what a tile of each state wears.
function Panel.colors(kit)
	local M=kit.MANGA or {}
	return {paper=M.paper or Color3.fromRGB(255,253,248),back=M.back or Color3.fromRGB(242,235,221),ink=M.ink or Color3.fromRGB(20,16,17),
		red=M.red or Color3.fromRGB(195,18,29),cream=M.cream or Color3.fromRGB(246,238,222),brown=M.brown or Color3.fromRGB(94,79,67),
		mid=M.mid or Color3.fromRGB(58,47,40),off=M.off or Color3.fromRGB(138,124,112)}
end
-- The card's scale in a window of `viewport` pixels (it always fits).
function Panel.fit(viewport,kit) return kit.fitScale(viewport,W+(if PHONE then 16 else 60),H+(if PHONE then 14 else 40),1.2) end
-- Where CLOSE sits in the window, for the suites: {x, y, w, h} in pixels.
function Panel.closeRect(viewport,kit)
	local s=Panel.fit(viewport,kit)
	local left,top=viewport.X/2-W*s/2,viewport.Y/2-H*s/2
	return {x=left+Panel.CLOSE.X*s,y=top+Panel.CLOSE.Y*s,w=Panel.CLOSE.W*s,h=Panel.CLOSE.H*s,scale=s}
end
function Panel:shown() return self.root.Visible end
-- (14/11) The pad's focus: on the picked node when the tree opens, given back
-- when it closes (the same as Client/ShopPanel).
function Panel:hide()
	self.root.Visible=false
	self.enteredFor=nil -- (27/11) reopened, the tree rises again
	pcall(function()
		local GuiService=game:GetService("GuiService")
		local selected=GuiService.SelectedObject
		if selected and selected:IsDescendantOf(self.root) then GuiService.SelectedObject=nil end
	end)
end

function Panel:show(kitId,kits)
	if self.kitId~=kitId then self.selected=nil;self.branch=nil end
	self.kitId=kitId;self.kits=kits
	if self.selected and not TreeView.node(kitId,self.selected) then self.selected=nil end
	self:draw()
	self.root.Visible=true
	local target=self.tiles[self.selected] or self.close
	pcall(function()
		if game:GetService("UserInputService"):GetLastInputType().Name:sub(1,7)~="Gamepad" then return end
		task.defer(function() pcall(function() game:GetService("GuiService").SelectedObject=target end) end)
	end)
end
-- (23/12) opened on one of its two trees (« YOUR NINJA CAN LEARN… »)
function Panel:setTab(id)
	if self.tab==id or not (id=="kit" or id=="ninja") then return end
	self.tab=id;self.selected=nil;self.branch=nil
	if self.root.Visible then self:draw() end
end
-- (24/12) The other tree: a pad's L1 or R1 (Client/PadFocus).
function Panel:turn() self:setTab(if self.tab=="kit" then "ninja" else "kit") end
function Panel:refresh(kits)
	self.kits=kits
	if self.root.Visible then self:draw() end
end

-- (DA v3) on: a band of ink, its words cream (as a picked row of YOUR
-- NINJA); learned and off: paper ringed in ink; to learn: the red; not enough
-- points, a closed tier, waiting for a node: grey words on the page.
local STYLE={
	active={bg="ink",text="cream",alpha=0,stroke=nil,tag="ON"},
	off={bg="paper",text="ink",alpha=0,stroke="ink",tag="OFF"},
	learn={bg="red",text="cream",alpha=0,stroke=nil},
	short={bg="paper",text="off",alpha=0,stroke="off"},
	tier={bg="back",text="off",alpha=0,stroke="off"},
	locked={bg="back",text="off",alpha=0,stroke="off"},
}
Panel.STYLE=STYLE

function Panel:state() return self.kits and self.kits.trees and self.kits.trees[self.kitId] end

function Panel:draw()
	local K,P=self.kit,self.P
	for id,b in self.tabs do
		b.BackgroundColor3=if id==self.tab then self.M.ink else self.M.paper
		b.TextColor3=if id==self.tab then self.M.cream else self.M.ink
	end
	self.tabMark.Position=UDim2.fromOffset(Panel.TAB.X+12+(if self.tab=="ninja" then Panel.TAB.W+10 else 0),Panel.TAB.Y+Panel.TAB.H-9)
	-- (passe commune 4) the seals' stills are kept: taken out before the redraw
	for _,f in self.thumbs do pcall(function() f.vp.Parent=nil end) end
	for _,item in self.drawn do item:Destroy() end
	self.drawn={};self.tiles={};self.scales={}
	-- (fourth pass) the tree beside the branches' list
	self.grid.Position=UDim2.fromOffset(TREE_X,GRID_Y);self.grid.Size=UDim2.fromOffset(TREE_W,GRID_H)
	if self.tab=="ninja" then return self:drawNinja() end
	local layout=TreeView.layout(self.kitId,self:state())
	if not layout then self.title.Text="NO TREE";return end
	self.title.Text=layout.title
	self.subtitle.Text=layout.subtitle
	self.free.Text=tostring(layout.free)
	self.earned.Text=if PHONE then "TO SPEND" elseif layout.free==1 then "POINT TO SPEND" else "POINTS TO SPEND"
	self.tierLabel.Text="LEVEL "..Masters.level(layout.mastery)
	self.tierNext.Text=if layout.nextTier then "TIER "..layout.nextTier.name.." AT LEVEL "..Masters.levelFor(layout.nextTier.need) else "EVERY TIER OPEN"
	self.tierFill.Size=UDim2.new(layout.progress,0,1,0)
	self:drawKit(layout)
end

-- ------------------------------------------------------------------ the tree
-- (DESIGN 27/11, fourth pass. François: « on n'y comprend rien, repars de
-- l'arbre et adapte l'interface à ce que tu as vu, sois méticuleux ».)
-- What the menus of real games do, and what this page takes from each:
-- * Assassin's Creed Shadows (Masteries): ONE tree at a time, picked in a
--   list on the left that says how far each one is; the tiers are rows
--   numbered in the margin with what opens them; the nodes hang on one line,
--   each with its name; the last one, big, at the end of the line.
-- * Ghost of Tsushima (Techniques): a quiet page, the picked skill told in
--   a fixed panel (name, what it does, price, the button), never over the
--   tree; small round seals, all alike.
-- * Sekiro: a skill that needs another sits after it on the same line.
-- So: on the left the branches (name, learned out of all, a red dot when
-- one can be learned); in the middle the picked branch as a tree, its
-- trunk going up from tier I at the foot to tier III and the crown, each
-- seal on a twig, left and right of the trunk, its name and its price or
-- state written beside it; a closed tier under a veil that says what opens
-- it; on the right, the panel. The ink, the paper and the red of the shop.
-- (23/12, the playtest F49: a dark brown trunk on a dark page) the wood is seen;
-- what he learned lights it with his chakra, from the foot up (Panel:drawBranch)
local BARK=Color3.fromRGB(126,104,84)
local KIND_ICON={jutsu="scroll",property="weights",stat="fist",route="flash",airwall="wind",counter="palm",substitution="clone",awakening="fire",tool="kunai"}
local WORD_ICON={{"rasengan","spiral"},{"clone","clone"},{"kunai","kunai"},{"shuriken","shuriken"},{"chidori","bolt"},{"lightning","bolt"},
	{"sand","sand"},{"water","water"},{"fire","fire"},{"wind","wind"},{"eye","eye"},{"sharingan","eye"},{"byakugan","eye"},{"palm","palm"},
	{"wire","wire"},{"hound","hound"},{"dog","hound"},{"fist","fist"},{"lotus","fist"},{"mark","mark"},{"chakra","whirl"},{"tails","fire"}}
-- The pictogram of a node: its item's, else a word of its name, else its kind.
function Panel.sealIcon(node,def)
	if not UIAssets then return nil end
	local own=Panel.icon(def or {id=node.id})
	if own and own~="" then return own end
	local low=string.lower(node.name or "")
	for _,pair in WORD_ICON do
		if string.find(low,pair[1],1,true) then return UIAssets.id("icon_"..pair[2]) end
	end
	return UIAssets.id("icon_"..(KIND_ICON[node.kind or ""] or "scroll"))
end
-- What a seal says beside its name (pure): its state, or its price.
function Panel.sealState(node,tierNeed)
	local st=node.status
	if st=="active" then return "ON"
	elseif st=="off" then return "LEARNED  •  OFF"
	elseif st=="learn" then return "LEARN  •  "..tostring(node.cost).." PTS"
	elseif st=="short" then return tostring(node.cost).." PTS  •  NOT ENOUGH"
	elseif st=="tier" then return if tierNeed then "AT "..tierNeed else "TIER CLOSED"
	end
	return "NEEDS ANOTHER FIRST"
end
-- (pure) The branch the page opens on: the first where something can be
-- learned, else the one with the nearest price in an open tier (23/12: a new
-- player's page opened on a branch whose two seals are closed), else the first.
function Panel.firstBranch(layout)
	local best,cost=1,math.huge
	for b,branch in layout.branches do
		local _,_,can=Panel.branchCount(branch)
		if can>0 then return b end
		for _,node in branch.nodes do if node.status=="short" and (node.cost or 0)<cost then best,cost=b,node.cost or 0 end end
	end
	return best
end
-- How far a branch is (pure): learned, all, how many he can learn now.
function Panel.branchCount(branch)
	local mine,can=0,0
	for _,node in branch.nodes do
		if node.status=="active" or node.status=="off" then mine+=1 end
		if node.status=="learn" then can+=1 end
	end
	return mine,#branch.nodes,can
end
-- One branch as a tree (pure). Tier I at the foot, III at the top, the
-- transformation (or the branch's big node of tier III) as the crown; in a
-- tier, the seals two by two, left and right of the trunk, upwards.
function Panel.branchLayout(layout,b,width,minHeight)
	local T=Panel.TREE
	local trunkX=width/2
	local crown=nil
	local bands={}
	local total=T.FOOT
	for t,row in layout.tiers do
		local cells={}
		for _,node in row.cells[b] or {} do
			if node.transform and not crown then crown=node else table.insert(cells,node) end
		end
		local rows=math.max(1,math.ceil(#cells/2))
		bands[t]={cells=cells,h=T.PAD+rows*T.ROW,open=row.open,name=row.name,need=row.need,index=t}
		total+=bands[t].h
	end
	total+=if crown then T.CROWN else 20
	-- (23/12) a short branch takes the whole page: its tiers breathe
	local spare=math.max(0,(minHeight or 0)-total)/math.max(1,#bands)
	for _,band in bands do band.h+=spare end
	total+=spare*#bands
	local height=math.max(total,minHeight or 0)
	local at={}
	local y=height-T.FOOT
	-- (23/12, drawn: every lone seal on the left, half the page empty) the tree climbs
	-- from one side to the other: a tier that ends on one side, the next starts on the other
	local start=-1
	for t,band in bands do
		band.bottom=y;band.top=y-band.h
		for i,node in band.cells do
			local row=math.ceil(i/2)
			local side=if i%2==1 then start else -start
			at[node.id]={x=trunkX+side*T.OFF,y=band.bottom-(T.PAD+spare)*.5-(row-.5)*T.ROW+8,side=side,t=t,node=node}
		end
		if #band.cells%2==1 then start=-start end
		y=band.top
	end
	local crownAt=nil
	if crown then
		crownAt={x=trunkX,y=y-T.CROWN+44,side=0,t=#bands,node=crown,crown=true}
		at[crown.id]=crownAt
	end
	return {at=at,bands=bands,trunkX=trunkX,height=height,top=if crown then crownAt.y else y,foot=height-T.FOOT,crown=crownAt}
end
-- A tween that cannot break a draw (TweenService missing in the tests).
function Panel.tween(object,time,goal,style,repeats,reverses,delay)
	pcall(function()
		local TS=game:GetService("TweenService")
		TS:Create(object,TweenInfo.new(time,style or Enum.EasingStyle.Quad,Enum.EasingDirection.Out,repeats or 0,reverses or false,delay or 0),goal):Play()
	end)
end
local function rect(self,parent,x,y,w,h,color,alpha,z)
	local f=self.kit.frame(parent,UDim2.fromOffset(x,y),UDim2.fromOffset(w,h),color,alpha or 0)
	f.BorderSizePixel=0;f.ZIndex=z or 77
	table.insert(self.drawn,f)
	return f
end
-- The branches on the left: one button each, how far it is, a red dot when
-- something can be learned in it. `extra`: a first entry (the natures).
function Panel:drawBranches(branches,extra)
	local K,M=self.kit,self.M
	local T=Panel.TREE
	local STRONG=K.STRONG_FONT or K.BODY_FONT
	local first=if PHONE then 0 else 22
	if not PHONE then
		local head=K.text(self.card,"BRANCHES",UDim2.fromOffset(BAR_X,GRID_Y-3),UDim2.fromOffset(T.BAR_W,20),17,M.red,STRONG)
		head.ZIndex=77;table.insert(self.drawn,head)
	end
	local list={}
	if extra then table.insert(list,extra) end
	for b,branch in branches do
		local mine,all,can=Panel.branchCount(branch)
		table.insert(list,{key=b,name=branch.name,line=string.format("%d / %d LEARNED",mine,all),can=can,fill=if all>0 then mine/all else 0})
	end
	self.branchButtons={}
	for i,item in list do
		local y=GRID_Y+first+(i-1)*T.GAP
		local on=item.key==self.branch
		local b=K.create("TextButton",self.card,{Text="",Position=UDim2.fromOffset(BAR_X,y),Size=UDim2.fromOffset(T.BAR_W,T.BRANCH or 54),
			BackgroundColor3=if on then M.ink else M.paper,BorderSizePixel=0,AutoButtonColor=false,ZIndex=77})
		b.Name="Branch_"..tostring(item.key)
		table.insert(self.drawn,b);K.corner(b,4)
		K.create("UIStroke",b,{Color=M.ink,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		if K.shadow then K.shadow(b,.7) end
		local name=K.text(b,item.name,UDim2.fromOffset(12,3),UDim2.new(1,-40,0,26),24,if on then M.cream else M.ink,K.TITLE_FONT)
		name.ZIndex=78;name.TextScaled=true;K.create("UITextSizeConstraint",name,{MaxTextSize=24,MinTextSize=12})
		local line=K.text(b,item.line,UDim2.fromOffset(12,if PHONE then 31 else 29),UDim2.new(1,-24,0,if PHONE then 14 else 17),T.STATE,if on then M.cream else M.brown,STRONG)
		line.ZIndex=78
		if item.fill then
			local track=K.frame(b,UDim2.new(0,12,1,-7),UDim2.new(1,-24,0,3),if on then M.mid else M.back,0);track.ZIndex=78;track.Name="Track"
			local fill=K.frame(track,UDim2.fromOffset(0,0),UDim2.fromScale(item.fill,1),M.red,0);fill.ZIndex=79
		end
		if (item.can or 0)>0 then
			local dot=K.frame(b,UDim2.new(1,-22,0,10),UDim2.fromOffset(12,12),InkLogic.GOLD,0);dot.ZIndex=79;K.corner(dot,6)
		end
		b.Activated:Connect(function()
			if self.branch~=item.key then self.branch=item.key;self.selected=nil;self:draw() end
		end)
		pcall(function()
			b.MouseEnter:Connect(function() if self.branch~=item.key then b.BackgroundColor3=M.back end end)
			b.MouseLeave:Connect(function() if self.branch~=item.key then b.BackgroundColor3=M.paper end end)
		end)
		self.branchButtons[item.key]=b
	end
	return GRID_Y+first+#list*T.GAP
end
-- The kit in three lines under the branches: what it starts with, its crown.
function Panel:drawKitNote(card,y)
	if not card then return end
	local K,M=self.kit,self.M
	local STRONG=K.STRONG_FONT or K.BODY_FONT
	local T=Panel.TREE
	local h=GRID_Y+GRID_H-y-4
	if h<60 or PHONE then return end
	-- (23/12) as tall as its words; under them what the tree adds, if it fits
	local LINE=21
	local tall=32+#card.starts*LINE
	local adds=tall+30+#card.adds*LINE<=h and #card.adds>0
	local box=rect(self,self.card,BAR_X,y+6,T.BAR_W,math.min(h,if adds then tall+30+#card.adds*LINE else tall+4),M.paper,0,77);K.corner(box,4)
	K.create("UIStroke",box,{Color=M.off,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	local function list(title,names,at)
		local t=K.text(box,title,UDim2.fromOffset(12,at),UDim2.new(1,-20,0,17),15,M.red,STRONG);t.ZIndex=78
		local s=K.text(box,table.concat(names,"\n"),UDim2.fromOffset(12,at+19),UDim2.new(1,-20,0,#names*LINE+4),17,M.ink,STRONG)
		s.LineHeight=LINE/17;s.TextWrapped=true;s.TextYAlignment=Enum.TextYAlignment.Top;s.ZIndex=78
	end
	list("YOU START WITH",card.starts,8)
	if adds then list("THIS TREE ADDS",card.adds,tall+2) end
end
-- The picked branch as a tree.
function Panel:drawBranch(layout,b)
	local K,M=self.kit,self.M
	local T=Panel.TREE
	local STRONG=K.STRONG_FONT or K.BODY_FONT
	local L=Panel.branchLayout(layout,b,TREE_W-12,GRID_H)
	local g=self.grid
	-- the trunk, from the foot to the crown, a little wider at the foot
	local trunkTop=L.top
	local trunk=rect(self,g,L.trunkX-T.TRUNK/2,trunkTop,T.TRUNK,L.foot-trunkTop+10,BARK,0,76);K.corner(trunk,6)
	local foot=rect(self,g,L.trunkX-T.TRUNK,L.foot-30,T.TRUNK*2,40,BARK,0,76);K.corner(foot,8)
	local ground=rect(self,g,L.trunkX-130,L.foot+8,260,3,BARK,.3,76);K.corner(ground,2)
	-- his chakra runs up to the highest seal he has here
	local chakra=InkLogic.chakraOf(self:nature())
	local lit=nil
	for _,p in L.at do
		if p.node.status=="active" or p.node.status=="off" then lit=math.min(lit or p.y,p.y) end
	end
	if lit then
		local sap=rect(self,g,L.trunkX-3,lit-2,6,L.foot-lit+6,chakra,0,77);K.corner(sap,3);sap.Name="Sap"
	end
	-- the tiers: a rule and its numeral in the margin, what opens it
	for t,band in L.bands do
		-- (23/12) the kit's tiers open with its level (Masters.level), the ninja's
		-- own with the points he has earned
		local asks=self:asks(band.need)
		local rule=rect(self,g,0,band.top,TREE_W-12,1,M.ink,.82,75)
		-- its name on the rule, at the left: TIER II • OPEN
		-- (23/12, seen: said twice, and the seals to come hardly read under the
		-- veil: what waits for him must make him want it)
		local word=if band.need==0 then "FROM THE START" elseif band.open then "OPEN" else "OPENS AT "..asks
		local tag=K.text(g,"TIER "..band.name.."  •  "..word,UDim2.fromOffset(0,band.top+4),UDim2.fromOffset(340,24),T.TAG,if band.open then M.red else M.ink,K.TITLE_FONT)
		tag.ZIndex=86;table.insert(self.drawn,tag)
		if not band.open then rect(self,g,0,band.top+1,TREE_W-12,band.h-1,M.back,.55,85) end
	end
	-- the twigs and the seals
	for id,p in L.at do
		local def=if self.tab=="ninja" then nil else TreeView.node(self.kitId,id)
		if not p.crown then
			local x0=math.min(L.trunkX,p.x);local w=math.abs(p.x-L.trunkX)
			local mine=p.node.status=="active" or p.node.status=="off"
			rect(self,g,x0,p.y-(if mine then 3 else 2),w,if mine then 6 else 4,if mine then chakra else BARK,0,77).Name=if mine then "Sap" else "Twig"
		end
		self:seal(p,def,L.bands[p.t] and self:asks(L.bands[p.t].need))
	end
	g.CanvasSize=UDim2.fromOffset(TREE_W-12,L.height)
	local key=tostring(self.kitId)..tostring(self.tab)..tostring(b)
	if self.scrolledFor~=key then
		self.scrolledFor=key
		-- the tree is read from its foot: tier I first
		pcall(function() g.CanvasPosition=Vector2.new(0,math.max(0,L.height-GRID_H)) end)
	end
	if not self.selected then
		for _,band in L.bands do for _,node in band.cells do if not self.selected and node.status=="learn" then self.selected=node.id end end end
		if not self.selected then for _,band in L.bands do for _,node in band.cells do self.selected=self.selected or node.id end end end
		self.selected=self.selected or (L.crown and L.crown.node.id)
	end
	return L
end
-- What opens a tier: the kit's level, or the ninja's own points.
function Panel:asks(need) return if self.tab=="ninja" then need.." POINTS" else "LEVEL "..Masters.levelFor(need) end
-- A seal on its twig, its name and its state beside it.
function Panel:seal(p,def,tierNeed)
	local K,M=self.kit,self.M
	local T=Panel.TREE
	local STRONG=K.STRONG_FONT or K.BODY_FONT
	local node=p.node
	local r=(if p.crown or node.major then T.BIG else T.SEAL)/2
	local st=node.status
	local mine=st=="active" or st=="off"
	local faded=st=="locked" or st=="tier" or st=="short"
	local x,y=p.x,p.y
	local fill=if p.crown and not mine then M.red elseif mine then M.ink else M.paper
	-- (the crown out of reach stays red, but faded like any seal out of reach)
	local b=K.create("TextButton",self.grid,{Text="",Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(r*2,r*2),AnchorPoint=Vector2.new(.5,.5),
		BackgroundColor3=fill,BackgroundTransparency=if p.crown and faded then .55 else 0,BorderSizePixel=0,AutoButtonColor=false,ZIndex=80})
	b.Name="Seal_"..tostring(node.id)
	table.insert(self.drawn,b);K.corner(b,r)
	if K.shadow and not faded then K.shadow(b,.7) end
	K.create("UIStroke",b,{Color=if st=="active" then InkLogic.chakraOf(self:nature()) elseif mine or st=="learn" or p.crown then M.ink else M.off,
		Thickness=if st=="active" then 4 else 3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	local icon=Panel.sealIcon(node,def)
	local light=mine or (p.crown and not mine)
	-- (DESIGN 27/11, passe commune 4) the seal shows the move: his avatar at
	-- its key frame (Client/MovePreview); the pictogram moves to a small badge
	local thumb=self:thumb(b,node.id,r)
	if thumb then
		thumb.ImageTransparency=if faded then .35 else 0
		thumb.BackgroundTransparency=if faded then .62 else 0
		-- his own seal: a thick ink ring (his chakra when on)
		local ring=b:FindFirstChildOfClass("UIStroke")
		if ring and mine then ring.Thickness=5 end
		if icon and icon~="" then
			local badge=K.frame(b,UDim2.new(1,-14,1,-14),UDim2.fromOffset(20,20),if light then M.ink else M.paper,0);badge.ZIndex=83;K.corner(badge,10)
			K.create("UIStroke",badge,{Color=M.ink,Thickness=1.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
			K.create("ImageLabel",badge,{Image=icon,Size=UDim2.fromScale(.7,.7),Position=UDim2.fromScale(.15,.15),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,
				ImageColor3=if light then M.cream else M.ink,ZIndex=84})
		end
	elseif icon and icon~="" then
		K.create("ImageLabel",b,{Image=icon,Size=UDim2.fromScale(.56,.56),Position=UDim2.fromScale(.22,.22),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,
			ImageColor3=if light then M.cream else M.ink,ImageTransparency=if faded then .55 else 0,ZIndex=81})
	end
	if st=="learn" then
		-- (gold: what waits for him, as the dot on the menu's scroll)
		local dot=K.frame(b,UDim2.new(1,-10,0,-2),UDim2.fromOffset(15,15),InkLogic.GOLD,0);dot.ZIndex=82;K.corner(dot,8)
		K.create("UIStroke",dot,{Color=M.paper,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	end
	if self.selected==node.id then
		local sel=K.frame(b,UDim2.fromScale(.5,.5),UDim2.new(1,14,1,14),M.ink,1);sel.AnchorPoint=Vector2.new(.5,.5);sel.ZIndex=79;K.corner(sel,r+7)
		K.create("UIStroke",sel,{Color=M.red,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	end
	-- its name and its state, outside the trunk (under the crown)
	local LW=T.WORD or (T.OFF-r-24)
	local nameX,align
	if p.crown then nameX,align=x-150,Enum.TextXAlignment.Center
	elseif p.side<0 then nameX,align=x-r-12-LW,Enum.TextXAlignment.Right
	else nameX,align=x+r+12,Enum.TextXAlignment.Left end
	local nameY=if p.crown then y+r+4 else y-T.NAMEH
	local nameW=if p.crown then 300 else LW
	if p.crown then
		-- the crown's words sit on a strip of the page, over the trunk
		local strip=K.frame(self.grid,UDim2.fromOffset(nameX-6,nameY-2),UDim2.fromOffset(nameW+12,T.NAMEH*2),M.back,0);strip.ZIndex=80;K.corner(strip,4)
		table.insert(self.drawn,strip)
	end
	local name=K.text(self.grid,(if p.crown then "THE CROWN  •  " else "")..Text.upper(node.name),UDim2.fromOffset(nameX,nameY),UDim2.fromOffset(nameW,T.NAMEH),T.NAME,if faded then M.off else M.ink,K.TITLE_FONT,align)
	name.ZIndex=81;name.TextScaled=true;K.create("UITextSizeConstraint",name,{MaxTextSize=T.NAME,MinTextSize=10});table.insert(self.drawn,name)
	local state=K.text(self.grid,Panel.sealState(node,tierNeed),UDim2.fromOffset(nameX,nameY+T.NAMEH),UDim2.fromOffset(nameW,T.STATE+3),T.STATE,
		if st=="learn" or st=="active" then M.red elseif faded then M.off else M.brown,STRONG,align)
	state.ZIndex=81;table.insert(self.drawn,state)
	-- under the pointer it grows a little and the panel tells it
	local scale=K.create("UIScale",b,{Scale=1})
	pcall(function()
		b.MouseEnter:Connect(function() Panel.tween(scale,.1,{Scale=1.1});self:detail(node.id) end)
		b.MouseLeave:Connect(function() Panel.tween(scale,.1,{Scale=1});self:detail() end)
	end)
	b.Activated:Connect(function() self.pressed=node.id;self.selected=node.id;self:draw() end)
	self.tiles[node.id]=b
	self.scales[node.id]=scale
	return b
end
-- Movements only when he acts: a branch opened, its seals come up from the
-- foot; a seal pressed gives under the finger; a seal just learned rings.
function Panel:animateTree(L,key)
	local status={}
	for id,p in L.at do status[id]=p.node.status end
	local before=if self.statusFor==key then self.lastStatus else nil
	self.statusFor=key;self.lastStatus=status
	if self.enteredFor~=key then
		self.enteredFor=key
		for id,p in L.at do
			local s=self.scales[id]
			if s then s.Scale=.5;Panel.tween(s,.22,{Scale=1},Enum.EasingStyle.Back,0,false,math.clamp((L.foot-p.y)/math.max(1,L.height),0,1)*.3) end
		end
	end
	local pressed=self.pressed;self.pressed=nil
	if pressed and self.scales[pressed] then
		local s=self.scales[pressed];s.Scale=.88;Panel.tween(s,.2,{Scale=1},Enum.EasingStyle.Back)
	end
	for id,st in status do
		local was=before and before[id]
		if was and was~=st and (st=="active" or st=="off") and was~="active" and was~="off" then
			local p=L.at[id]
			if p then
				local f=self.kit.frame(self.grid,UDim2.fromOffset(p.x,p.y),UDim2.fromOffset(60,60),self.M.red,1)
				f.AnchorPoint=Vector2.new(.5,.5);f.ZIndex=83;self.kit.corner(f,80);table.insert(self.drawn,f)
				local ring=self.kit.create("UIStroke",f,{Color=self.M.red,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
				Panel.tween(f,.5,{Size=UDim2.fromOffset(130,130)});Panel.tween(ring,.5,{Transparency=1})
			end
		end
	end
end
-- The kit's tab: the branches, the picked one as a tree, the kit's note.
function Panel:drawKit(layout)
	if self.branch==nil or type(self.branch)~="number" or not layout.branches[self.branch] then
		self.branch=Panel.firstBranch(layout)
	end
	local bottom=self:drawBranches(layout.branches,nil)
	self:drawKitNote(Panel.kitCard(self.kitId),bottom)
	local L=self:drawBranch(layout,self.branch)
	self:animateTree(L,tostring(self.kitId).."kit"..tostring(self.branch))
	self:detail()
end
function Panel:ninjaView() return self.kits and self.kits.ninja end
function Panel:nature() local v=self:ninjaView();return v and v.nature or nil end
-- The ninja's tab: the natures first, then his three branches.
function Panel:drawNinja()
	local K,M=self.kit,self.M
	local STRONG=K.STRONG_FONT or K.BODY_FONT
	local view=self:ninjaView()
	local layout=Panel.ninjaLayout(view)
	self.title.Text="YOUR NINJA'S TREE"
	self.subtitle.Text=string.format("1 POINT EVERY %d XP, WITH ANY KIT",NinjaTree.PointEvery)
	self.free.Text=tostring(layout.free or 0)
	self.earned.Text=if PHONE then "TO SPEND" elseif layout.free==1 then "POINT TO SPEND" else "POINTS TO SPEND"
	self.tierLabel.Text="POINTS EARNED "..(layout.points or 0)
	self.tierNext.Text=if layout.nextTier then "TIER "..layout.nextTier.name.." AT "..layout.nextTier.need.." POINTS" else "EVERY TIER OPEN"
	self.tierFill.Size=UDim2.new(layout.progress,0,1,0)
	if self.branch~="nature" and not (type(self.branch)=="number" and layout.branches[self.branch]) then self.branch="nature" end
	local chosen=layout.nature
	local natureLine=if chosen then "YOURS: "..Text.upper(chosen) else "CHOOSE ONE"
	self:drawBranches(layout.branches,{key="nature",name="CHAKRA NATURE",line=natureLine,can=(function()
		for _,n in layout.natures do if n.status=="learn" then return 1 end end
		return 0
	end)()})
	if self.branch~="nature" then
		local L=self:drawBranch(layout,self.branch)
		self:animateTree(L,"ninja"..tostring(self.branch))
		self:detail()
		return
	end
	-- the natures: one card each, in the element's colour; the chosen one inked
	local function add(item) table.insert(self.drawn,item);return item end
	local g=self.grid
	add(K.text(g,"CHAKRA NATURE  •  ONE AT A TIME",UDim2.fromOffset(0,0),UDim2.fromOffset(TREE_W-12,26),24,M.ink,K.TITLE_FONT))
	if not PHONE then add(K.text(g,"Your nature runs through your infused kunai and blade. Change it between duels.",UDim2.fromOffset(0,30),UDim2.fromOffset(TREE_W-12,22),18,M.brown,K.BODY_FONT)) end
	local cols=if PHONE then 1 else 2
	local cw=if PHONE then TREE_W-12 else math.floor((TREE_W-12-12)/2)
	-- (23/12, drawn at 1292 x 860: what an element does in words of 10 px over an empty
	-- third of the page)
	local ch,step,top=if PHONE then 70 else 144,if PHONE then 78 else 158,if PHONE then 32 else 66
	for i,node in layout.natures do
		local rgb=Panel.NATURE_COLOR[node.nature] or {200,200,200}
		local color=Color3.fromRGB(rgb[1],rgb[2],rgb[3])
		local dim=node.status=="locked" or node.status=="tier" or node.status=="short"
		-- (dimmed, every element is dark: cream words on it)
		local ink=if dim or Panel.NATURE_DARK[node.nature] then M.cream else M.ink
		local isChosen=node.status=="active"
		local col=(i-1)%cols;local row=math.floor((i-1)/cols)
		local card=K.create("TextButton",g,{Text="",Position=UDim2.fromOffset(col*(cw+12),top+row*step),Size=UDim2.fromOffset(cw,ch),
			BackgroundColor3=color,BackgroundTransparency=if dim then .62 else 0,BorderSizePixel=0,AutoButtonColor=true,ZIndex=77})
		add(card);K.corner(card,4)
		K.create("UIStroke",card,{Color=if self.selected==node.id then M.red else M.ink,Thickness=if isChosen or self.selected==node.id then 5 else 2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		card.Name="Nature"..node.nature
		K.text(card,Text.upper(node.nature),UDim2.fromOffset(14,if PHONE then 2 else 8),UDim2.new(1,-28,0,if PHONE then 30 else 38),if PHONE then 26 else 36,ink,K.TITLE_FONT).ZIndex=78
		local line=K.text(card,node.shows or "",UDim2.fromOffset(14,if PHONE then 32 else 48),UDim2.new(1,if PHONE then -160 else -28,0,if PHONE then 36 else 62),if PHONE then 15 else 19,ink,K.BODY_FONT)
		line.TextWrapped=true;line.TextYAlignment=Enum.TextYAlignment.Top;line.ZIndex=78
		local tag=if isChosen then "YOUR NATURE" elseif node.status=="off" then "LEARNED  •  CHOOSE IT" elseif node.status=="learn" then "LEARN  •  "..node.cost.." PTS" elseif node.status=="short" then node.cost.." PTS" else "LOCKED"
		local band=K.frame(card,if PHONE then UDim2.new(1,-136,0,0) else UDim2.new(0,0,1,-32),if PHONE then UDim2.new(0,136,1,0) else UDim2.new(1,0,0,32),if isChosen then M.ink else M.paper,0);band.ZIndex=78
		-- (23/12: cream in a small window, ink in a large one, as the skin counts its height)
		band:SetAttribute("OwnColors",true)
		local word=K.text(band,tag,UDim2.fromOffset(if PHONE then 6 else 0,0),UDim2.new(1,if PHONE then -12 else 0,1,0),if PHONE then 15 else 18,if isChosen then M.cream else M.ink,STRONG,Enum.TextXAlignment.Center);word.ZIndex=79;word.TextWrapped=true
		word:SetAttribute("OwnColors",true)
		card.Activated:Connect(function() self.selected=node.id;self:draw() end)
		pcall(function()
			card.MouseEnter:Connect(function() self:detail(node.id) end)
			card.MouseLeave:Connect(function() self:detail() end)
		end)
		self.tiles[node.id]=card
	end
	g.CanvasSize=UDim2.fromOffset(TREE_W-12,top+math.ceil(#layout.natures/cols)*step)
	pcall(function() g.CanvasPosition=Vector2.new(0,0) end)
	if not self.selected then
		for _,node in layout.natures do if not self.selected and (node.status=="learn" or node.status=="off") then self.selected=node.id end end
		self.selected=self.selected or (layout.natures[1] and layout.natures[1].id)
	end
	self:detail()
end

-- The still of a seal (kept across redraws), or nil: the icon stays.
function Panel:thumb(b,id,r)
	if not MovePreview then return nil end
	local kitId=self:moveKit()
	local key=self.tab..":"..tostring(kitId)..":"..tostring(id)
	local f=self.thumbs[key]
	if f==nil then
		local node=self:moveNode(id)
		f=node and MovePreview.thumb(nil,kitId,node) or false
		self.thumbs[key]=f
	end
	if not f then return nil end
	local vp=f.vp
	vp.Size=UDim2.fromScale(1,1);vp.Position=UDim2.fromScale(0,0);vp.ZIndex=81
	-- (27/11, François: « peu lisible ») the avatar on a light disc, never on
	-- the ink: the seal's state is its ring and its badge
	vp.BackgroundTransparency=0;vp.BackgroundColor3=self.M.cream
	if not vp:FindFirstChildOfClass("UICorner") then local c=Instance.new("UICorner");c.CornerRadius=UDim.new(.5,0);c.Parent=vp end
	vp.Parent=b
	return vp
end
-- The kit whose body plays: the page's kit; on the NINJA tab, his kit.
function Panel:moveKit()
	if self.tab=="ninja" then return self.kits and self.kits.selected or self.kitId end
	return self.kitId
end
function Panel:moveNode(id)
	if self.tab=="ninja" then
		for _,n in NinjaTree.Nodes do if n.Id==id then return n end end
		return nil
	end
	return TreeView.node(self.kitId,id)
end
-- The stage: the picked (or pointed) node's move in a loop.
function Panel:stageFor(id)
	if not MovePreview or not MovePreview.Authored then self.stageNone.Text="";return end
	local kitId=self:moveKit()
	local node=id and self:moveNode(id)
	local clips=node and MovePreview.clips(kitId,node,MovePreview.Authored.has) or {}
	local key=tostring(kitId)..":"..table.concat(clips,",")
	if self.loop and self.loop.key==key then return end
	if self.loop and self.loop.frame then self.loop.frame.vp:Destroy() end
	self.loop=nil
	self.stageNone.Text=if not node then "" elseif #clips==0 then "NO MOVE TO SEE: A NUMBER CHANGES" else ""
	if #clips==0 then return end
	local f=MovePreview.frame(self.stage,true)
	if not f then self.stageNone.Text="";return end
	f.vp.Size=UDim2.fromScale(1,1);f.vp.ZIndex=83
	self.loop={key=key,clips=clips,frame=f,t=0}
	MovePreview.pose(f,clips[1],0)
end
-- `shown`: a seal under the pointer (told, not picked); else the picked one.
function Panel:detail(shown)
	local ninja=self.tab=="ninja"
	local id=shown or self.selected
	local d=id and (if ninja then Panel.ninjaDetail(self:ninjaView() or NinjaTree.view(nil,0),id) else TreeView.detail(self.kitId,self:state(),id))
	-- (step 2) the technique it unlocks, big
	local node=if not ninja and id then TreeView.node(self.kitId,id) else nil
	self:stageFor(id)
	self.unlock.Visible=node~=nil and node.Unlock~=nil
	if self.unlock.Visible then
		self.unlockName.Text=if node.Unlock=="Awakening" then Text.upper(node.Name) else techName(Fighters[self.kitId],node.Unlock)
		self.unlockIcon.Image=Panel.icon(node) or ""
	end
	self.stage.Visible=id~=nil
	if not d then self.kicker.Text="";self.head.Text="";self.shows.Text="";self.counter.Text="";self.note.Text="";self.action.Visible=false;return end
	local pieces={}
	-- (one plain sign for the dot: between brackets it is three bytes, and « ’ » shares two of them)
	for piece in string.gmatch((string.gsub(d.head,"•","\1")),"[^\1]+") do table.insert(pieces,(string.gsub(piece,"^%s*(.-)%s*$","%1"))) end
	self.head.Text=pieces[1] or ""
	table.remove(pieces,1)
	self.kicker.Text=if d.plain and d.plain~="" then d.plain else table.concat(pieces,"  •  ")
	self.shows.Text=d.shows
	-- What this node opens next in the tree.
	local opens={}
	for _,other in (if ninja then NinjaTree.Nodes else TreeView.tree(self.kitId)) do
		for _,need in other.Requires or {} do if need==id then table.insert(opens,Text.upper(other.Name)) end end
	end
	self.note.Text=d.note or ""
	-- (what comes after is said quietly: the red line is for what is missing)
	self.counter.Text=(d.counter or "")..(if #opens>0 then (if (d.counter or "")~="" then "\n" else "").."THEN: "..table.concat(opens,", ") else "")
	-- the button acts on the picked seal: a seal only pointed at shows none
	if shown and shown~=self.selected then self.action.Visible=false;return end
	self.pending=d.action
	self.action.Visible=d.action~=nil
	if d.action then
		self.action.Text=d.action.label
		-- (DA v3) learn in red, turn on in ink, turn off on paper ringed in ink
		self.action.BackgroundColor3=if d.action.kind=="learn" then self.M.red elseif d.action.kind=="on" then self.M.ink else self.M.paper
		self.action.TextColor3=if d.action.kind=="learn" or d.action.kind=="on" then self.M.cream else self.M.ink
		self.actionRing.Enabled=d.action.kind~="learn" and d.action.kind~="on"
	end
end

function Panel:press()
	local act=self.pending
	if not act or not self.kitId or not self.selected then return end
	if self.tab=="ninja" then
		if act.kind=="learn" then self.send("NinjaLearn",{node=self.selected})
		else self.send("NinjaSet",{node=self.selected,on=act.kind=="on"}) end
		return
	end
	if act.kind=="learn" then self.send("LearnNode",{player=self.kitId,node=self.selected})
	else self.send("SetNode",{player=self.kitId,node=self.selected,on=act.kind=="on"}) end
end

return Panel
