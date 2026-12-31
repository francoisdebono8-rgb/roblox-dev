-- DUELS, the page of the fights (23/12, DEV; the playtest F83 to F88, F177: a
-- black screen for a second, « YOU » a kit he does not have, another's body,
-- buttons one over another, tiny lines of jargon; and it is the menu's first
-- row). One decision a page: against whom?
--   RANKED      (24/12, DEC-070; François: « l'envie de faire plus de matchs, de
--               jouer en ranked ») the page it opens on: his rank and what is
--               missing to the next one, the ladder around him (Shared/Rivals),
--               who is next, what the fight moves, FIGHT.
--   THE 8       his own ninja on the left, in his clothes and his kit's guard;
--               the eight in the middle; the picked one on the right, how
--               strong, what a win gives, FIGHT. His rank does not move here.
--   PLAYERS     whoever is looking, whoever is here, a friend by his code.
--   TOURNAMENT  the week's tournament: the bracket of the eight, then its host.
--   TABLES      the best of every player (Client/Leaderboard reads them).
-- In the ink identity of Konoha's menu (Client/InkHud: its colours, faces,
-- fonts), painted here (Client/InkSkin leaves it). A page over the village like
-- the tree and the shop. Two layouts: a window, and a phone on its side
-- (Board.layout: larger words and buttons for its size).
-- It only sends what the roster sent (Start, First, Tutorial, SelectKit, Queue,
-- Host, Join, CupStart): the server decides.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
-- the identity's colours and rules (pure); what draws them (Client/InkHud) comes
-- with the page (Board.new)
local Ink=require(script.Parent.InkLogic)
local Text=require(Shared.Text)
local Fighters=require(Shared.Fighters)
local KitTexts=require(Shared.KitTexts)
local Masters=require(Shared.Masters)
local MastersView=require(Shared.MastersView)
local FirstMinute=require(Shared.FirstMinute)
local Roster=require(Shared.BetaRoster)
local Shop=require(Shared.Shop)
local Protocol=require(Shared.OnlineProtocol)
local Ranked=require(Shared.Ranked)
local Ladder=require(Shared.Rivals)
local Tables=require(script.Parent.Leaderboard)
local okP,MovePreview=pcall(function() return require(script.Parent.MovePreview) end)
if not okP then MovePreview=nil end

local Board={}
Board.__index=Board
Board.PAGE=Color3.fromRGB(20,16,17)
Board.BOX=Color3.fromRGB(38,32,31)
Board.SOFT=Color3.fromRGB(188,180,170)

-- ------------------------------------------------------------------- pure
-- The two layouts: every place in the page's own pixels. `viewport`: the window.
Board.WIDE={compact=false,W=1500,H=800,
	title={x=36,y=12,size=62},sub={x=38,y=88,size=18},
	tabs={x=554,y=24,w=144,h=58,gap=10,size=18},close={x=1332,y=24,w=132,h=58,word="CLOSE"},
	ladder={head=118,row=78,gap=6,n=6,emblem=46,big=96,name=23,small=16,rating=27},
	you={x=36,y=130,w=322,h=634},mid={x=382,y=130,w=678,h=634},him={x=1084,y=130,w=380,h=634},
	cell={gap=12,h=222,face=126,name=17},level={y=512,h=62,label=22},
	name=32,line=18,fight={h=84,size=36},second={h=54,size=20},kit={h=56,size=19}}
Board.COMPACT={compact=true,W=1100,H=500,
	title={x=146,y=10,size=36},sub=nil,
	tabs={x=250,y=6,w=144,h=62,gap=8,size=17},close={x=1020,y=6,w=66,h=62,word="X"},
	ladder={head=72,row=62,gap=5,n=5,emblem=38,big=62,name=20,small=15,rating=23},
	you={x=18,y=78,w=214,h=408},mid={x=246,y=78,w=534,h=408},him={x=794,y=78,w=290,h=408},
	cell={gap=8,h=138,face=78,name=15},level={y=314,h=60,label=0},
	name=23,line=16,fight={h=70,size=32},second={h=61,size=18},kit={h=61,size=18}}
function Board.layout(viewport)
	local L=table.clone(if viewport.Y<560 or viewport.X<900 then Board.COMPACT else Board.WIDE)
	L.scale=math.min(viewport.X/(L.W+16),viewport.Y/(L.H+16),1.25)
	return L
end
-- The eight cells: {x, y, w, h} in the middle column, two rows of four.
function Board.cells(L,n)
	local out={}
	local g=L.cell.gap
	local w=math.floor((L.mid.w-3*g)/4)
	for i=1,n do
		local col,row=(i-1)%4,math.floor((i-1)/4)
		out[i]={x=col*(w+g),y=row*(L.cell.h+g),w=w,h=L.cell.h}
	end
	return out
end
Board.TABS={{id="ladder",name="RANKED"},{id="rivals",name="THE 8"},{id="players",name="PLAYERS"},{id="cup",name="TOURNAMENT"},{id="ranks",name="TABLES"}}
Board.LEVELS={"easy","normal","hard"}
Board.LEVEL_WORD={easy="EASY",normal="NORMAL",hard="HARD"}
Board.LEVEL_LINE={easy="He takes his time. Good to learn.",normal="He blocks and hits back.",hard="He punishes every mistake."}
Board.SEAL="For THE 8, beat him in the street."
-- His kit for a duel: the one he picked, else one he has.
function Board.kitOf(kits)
	if type(kits)~="table" or kits.needStarter then return nil end
	local owned=kits.owned or {}
	if kits.selected and owned[kits.selected] then return kits.selected end
	for _,id in Masters.Kits do if owned[id] then return id end end
	return nil
end
function Board.owned(kits)
	local list={}
	for _,id in Masters.Kits do if kits and kits.owned and kits.owned[id] then table.insert(list,id) end end
	return list
end
-- The rival the page opens on: his first duel's, the one the story points at,
-- else the first of the eight he has not beaten.
function Board.rivalOf(kits)
	local kit=Board.kitOf(kits)
	if MastersView.firstDuel(kits) then return FirstMinute.rival(kit) or Roster[1] end
	local states=Ink.eightStates(kits and kits.challenges8,Roster)
	for _,want in {"target","unmet"} do for _,id in Roster do if states[id]==want and id~=kit then return id end end end
	return FirstMinute.rival(kit) or Roster[1]
end
-- What the two buttons do: {label, send={action, payload}} or {label, off=why}.
function Board.actions(kits,rival,level)
	local kit=Board.kitOf(kits)
	if not kit then
		return {main={label="CHOOSE YOUR INSPIRATION FIRST",off=true,note="Three of them wait just inside the gate."}}
	end
	local first=MastersView.firstDuel(kits)
	local out={}
	if first and FirstMinute.rival(first)==rival then out.main={label="YOUR FIRST DUEL",send={"First",{player=first}}}
	else out.main={label="FIGHT",send={"Start",{player=kit,bot=rival,level=level}}} end
	if kits.owned and kits.owned[rival] then out.second={label="TRAIN WITH YOUR KIT",send={"Tutorial",{player=kit,bot=rival}}}
	else out.second={label="TRY HIS KIT",send={"Tutorial",{player=rival,bot=FirstMinute.rival(rival) or kit}}} end
	return out
end
-- (pure, 24/12, DEC-070) The ladder's rows for a page with room for `n`: the
-- server's (Shared/Rivals.view), the ones furthest from him left out first; never
-- himself nor who is next for him.
function Board.ladderRows(ladder,n)
	local rows=table.clone(type(ladder)=="table" and ladder.rows or {})
	local function kept(r) return r.me==true or (r.id~=nil and r.id==ladder.next) end
	while #rows>n do
		local at=1
		for i,r in rows do if r.me then at=i end end
		local out=if at-1>#rows-at then 1 else #rows
		if kept(rows[out]) then out=if out==1 then #rows else 1 end
		if kept(rows[out]) then out=2 end
		table.remove(rows,out)
	end
	return rows
end
-- (pure) Who is picked: `want` when he is on the rows and can be fought, else who is
-- next for him, else anyone he can fight.
function Board.pickOf(ladder,want)
	local rows=type(ladder)=="table" and ladder.rows or {}
	local any=nil
	for _,r in rows do
		if r.id and r.id==want then return r end
	end
	for _,r in rows do
		if r.id and r.id==ladder.next then return r end
		if r.id and r.can and not any then any=r end
	end
	return any
end
-- (pure) Why he is the one: said under his name.
function Board.whyLine(ladder,row)
	if not row then return "" end
	if row.can==false then return "Too far on the ladder: climb closer." end
	if ladder.next==row.id and ladder.why=="revenge" then return "You lost last time. Take it back." end
	local me=nil
	for _,r in ladder.rows do if r.me then me=r end end
	local gap=me and row.rating-me.rating or 0
	if gap>0 then return string.format("%d points above you.",gap) elseif gap<0 then return string.format("%d points below you.",-gap) end
	return "Same points as you."
end
-- (pure) What the fight moves: « WIN +24    LOSE -12 ».
function Board.stakes(row)
	if not row or not row.win then return "" end
	return string.format("WIN +%d    LOSE %d",row.win,row.loss)
end
-- (pure) What they did to each other: nil when they never met.
function Board.score(row)
	if not row or (row.won or 0)+(row.lost or 0)==0 then return nil end
	return string.format("WON %d, LOST %d",row.won or 0,row.lost or 0)
end
-- What a win gives, before he fights: « A WIN GIVES +30 XP • +50 RYŌ ».
function Board.reward(level)
	return string.format("A win: +%d XP  and  +%d Ryō",Masters.duelGain({won=true,techniques=0,level=level}),Shop.duelRyo({won=true}))
end

-- The tables (Server/Leaderboards): `line` what it counts, `none` when nobody is
-- on it yet. « kit »: the one of the kit he plays.
Board.TABLES={
	{id="Rating",name="RANKED",line="The highest ranks of every player.",none="Win a ranked duel: your name opens the table."},
	{id="WeekWins",name="THIS WEEK",line="Ranked duels won since Monday.",none="Nobody has won a ranked duel this week."},
	{id="kit",name="YOUR KIT",line="The most XP with your kit.",none="Fight with your kit: every duel gives it XP."},
	{id="Rooftops",name="ROOFTOPS",line="The race over the roofs. The fastest first.",none="The race starts at the gate."},
	{id="Merit",name="MERIT",line="1 point for a duel won, 3 against a player.",none="Win a duel: it counts here."},
	{id="Exam",name="THE WEEK",line="The week's tournament: its best, Friday to Sunday.",none="Its best are picked from Friday evening."},
}
-- His rank (Ranked.view in the profile's view): the way to the next one, 0 to 1.
function Board.rank(kits)
	local v=(kits and type(kits.ranked)=="table" and kits.ranked.rank) and kits.ranked or Ranked.view(nil)
	local after=Ranked.Ranks[v.rank.index+1]
	local out={id=v.rank.id,name=v.rank.name,index=v.rank.index,rating=v.rating or 0,games=v.games or 0,wins=v.wins or 0}
	if after then
		out.next=after.name;out.need=math.max(1,after.from-out.rating)
		out.share=math.clamp((out.rating-v.rank.from)/(after.from-v.rank.from),0,1)
	else out.share=1 end
	return out
end
-- The title the next rank gives (Shared/CatalogStyle, earned="rank<n>").
function Board.rankGift(index)
	local name=nil
	pcall(function() for _,item in require(Shared.CatalogStyle).Items do if item.earned=="rank"..index then name=item.name end end end)
	return name
end

-- What the tournament's winner takes, and whoever beats its host.
function Board.prize() return string.format("Win it: +%d Ryō and +%d XP.   Beat him: +%d Ryō and the title GOD PUNCHER.",Shop.Ryo.Champion,Masters.Gain.Champion,Shop.Ryo.Host) end
-- (pure) A time to come, in the words of a week: « 3 days 4 h », « 5 h 20 min », « 12 min ».
function Board.span(seconds)
	local m=math.max(0,math.floor((tonumber(seconds) or 0)/60))
	local d,h=math.floor(m/1440),math.floor(m%1440/60)
	if d>0 then return string.format("%d day%s %d h",d,if d>1 then "s" else "",h) end
	if h>0 then return string.format("%d h %02d min",h,m%60) end
	return string.format("%d min",math.max(1,m))
end
-- (pure, 24/12) The week's tournament for him: {name, kind ("cup" to win, "final" its
-- host waits, "free" beaten), won, beaten, line, when, button}.
function Board.cup(kits)
	local kind=MastersView.week(kits) or "cup"
	local story=type(kits)=="table" and type(kits.story)=="table" and kits.story or {}
	local exam=type(kits)=="table" and type(kits.exam)=="table" and kits.exam or {}
	local out={name=exam.name or "THE TOURNAMENT",kind=kind,won=story.cup==true,beaten=story.beaten==true}
	local left=Board.span(exam["in"])
	if kind=="final" then
		out.line="You won it. Its host comes down to face you: two rounds."
		out.button="FACE THE ŌTSUTSUKI"
	elseif kind=="free" then
		out.line="You beat them all, and him too. He will be back, stronger."
		out.button="ENTER AGAIN"
	else
		out.line="Three duels in a row, each against a stronger one. Then its host. Lose one: you start over."
		out.button="ENTER THE TOURNAMENT"
	end
	out.when=if exam.enabled==false then "A new one every week."
		elseif exam.open then "The three best of the week go up on the cliff. "..left.." left."
		else "A new one every Sunday evening. The week's three best are picked from Friday: in "..left.."."
	return out
end

-- ------------------------------------------------------------------- build
local Draw,create,TITLE,BODY,STRONG
local function draws()
	if Draw then return end
	Draw=require(script.Parent.InkHud)
	create,TITLE,BODY,STRONG=Draw.create,Draw.TITLE_FONT,Draw.BODY_FONT,Draw.STRONG_FONT
end
local function box(parent,x,y,w,h,color,alpha,radius,class)
	local f=create(class or "Frame",parent,{BackgroundColor3=color or Board.BOX,BackgroundTransparency=alpha or 0,BorderSizePixel=0,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h)})
	if radius then create("UICorner",f,{CornerRadius=UDim.new(0,radius)}) end
	return f
end
local function line(parent,color,thick,alpha)
	return create("UIStroke",parent,{Color=color,Thickness=thick,Transparency=alpha or 0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function words(parent,text,x,y,w,h,size,color,font,align,props)
	local t=create("TextLabel",parent,{BackgroundTransparency=1,Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),TextSize=size,TextColor3=color or Ink.CREAM,
		FontFace=font or BODY,TextXAlignment=align or Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true})
	for k,v in props or {} do t[k]=v end
	return t
end
local function tween(o,time,goal,style)
	pcall(function() game:GetService("TweenService"):Create(o,TweenInfo.new(time,style or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),goal):Play() end)
end
Board.box=box

function Board.new(kit,gui,send,ui)
	draws()
	local self=setmetatable({kit=kit,send=send,ui=ui,tab="ladder",level="easy",rival=nil,pick=nil,faces={},drawn={}},Board)
	-- (every click stops here: none reaches the village behind)
	local root=create("TextButton",gui,{Name="DuelBoard",Text="",AutoButtonColor=false,BackgroundColor3=Color3.new(),BackgroundTransparency=.45,BorderSizePixel=0,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=74,Selectable=false})
	self.root=root
	local page=create("Frame",root,{Name="Page",BackgroundColor3=Board.PAGE,BackgroundTransparency=.03,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(10,10),ZIndex=75})
	create("UICorner",page,{CornerRadius=UDim.new(0,12)});line(page,Ink.CREAM,1.5,.82)
	self.page=page
	self.scale=create("UIScale",page,{})
	self:build()
	pcall(function() workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() self:build();if self:shown() then self:draw() end end) end)
	pcall(function()
		game:GetService("UserInputService").InputBegan:Connect(function(input)
			if input.KeyCode~=Enum.KeyCode.ButtonB or not self:shown() then return end
			local page=if self.path and self.path:shown() then self.path elseif self.leaf and self.leaf:shown() then self.leaf else nil
			if not kit.free or kit.free(page) then self:back() end
		end)
		game:GetService("RunService").RenderStepped:Connect(function(dt) if self:shown() then self:step(dt) end end)
	end)
	return self
end
function Board:chakra() local n=self.kits and self.kits.ninja;return Ink.chakraOf(n and n.nature) end
-- The page's fixed parts for the window's layout (built again when it changes).
function Board:build()
	local view=workspace.CurrentCamera.ViewportSize
	local L=Board.layout(view)
	-- (23/12, drawn with Roblox's own buttons, tools/ui) the page under them on a
	-- desktop, its name beside them on a phone
	local kit=self.kit
	local down=0
	if not L.compact and kit and kit.underBar then L.scale,down=kit.underBar(view,L.W,L.H,L.scale) end
	self.scale.Scale=L.scale
	self.page.Position=UDim2.new(.5,0,.5,math.floor(down+.5))
	local titleX=if L.compact and kit and kit.clearBar then kit.clearBar((view.X-L.W*L.scale)/2,(view.Y-L.H*L.scale)/2,L.scale,18,L.title.y) else L.title.x
	if self.L and self.L.compact==L.compact then
		self.L=L
		if self.titleWord then self.titleWord.Position=UDim2.fromOffset(titleX,L.title.y);self.titleBrush.Position=UDim2.fromOffset(titleX+2,L.title.y+L.title.size+6) end
		return
	end
	self.L=L
	self:clearBodies()
	self.stage=nil
	for _,c in self.page:GetChildren() do if c:IsA("GuiObject") then c:Destroy() end end
	self.page.Size=UDim2.fromOffset(L.W,L.H)
	local page=self.page
	local title=words(page,"DUELS",titleX,L.title.y,360,L.title.size+8,L.title.size,Ink.CREAM,TITLE)
	title.TextWrapped=false;self.titleWord=title
	local brush=box(page,titleX+2,L.title.y+L.title.size+6,if L.compact then 90 else 150,if L.compact then 5 else 7,Ink.SEAL,0,4);brush.Rotation=-1;self.titleBrush=brush
	if L.sub then self.sub=words(page,"",L.sub.x,L.sub.y,660,26,L.sub.size,Board.SOFT) else self.sub=nil end
	-- the tabs
	self.tabs={}
	for i,t in Board.TABS do
		local b=self:button(page,t.name,L.tabs.x+(i-1)*(L.tabs.w+L.tabs.gap),L.tabs.y,L.tabs.w,L.tabs.h,L.tabs.size,function() self:goTo(t.id) end)
		local mark=box(b,16,L.tabs.h-9,L.tabs.w-32,4,Ink.CREAM,0,2);mark.Name="Mark"
		self.tabs[t.id]={button=b,mark=mark}
	end
	self.close=self:button(page,L.close.word,L.close.x,L.close.y,L.close.w,L.close.h,24,function() self:hide() end)
	self.view=create("Frame",page,{Name="View",BackgroundTransparency=1,Size=UDim2.fromScale(1,1)})
	self.note=words(page,"",L.mid.x,L.H-34,L.mid.w,26,if L.compact then 15 else 17,Ink.GOLD,STRONG,Enum.TextXAlignment.Center)
	self.note.ZIndex=5
end
-- A button of the page: ink, a thin line; `main`: his chakra, ink letters.
function Board:button(parent,text,x,y,w,h,size,act,main)
	local b=create("TextButton",parent,{Text=text,AutoButtonColor=false,BackgroundColor3=if main then self:chakra() else Board.BOX,BorderSizePixel=0,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
		TextSize=size,TextColor3=if main then Ink.INK else Ink.CREAM,FontFace=STRONG,TextWrapped=true})
	create("UICorner",b,{CornerRadius=UDim.new(0,8)})
	local ring=line(b,Ink.CREAM,1.5,if main then 1 else .72)
	local s=create("UIScale",b,{})
	pcall(function()
		b.MouseEnter:Connect(function() tween(s,.1,{Scale=1.03});ring.Transparency=.2 end)
		b.MouseLeave:Connect(function() tween(s,.12,{Scale=1});ring.Transparency=if main then 1 else .72 end)
		b.MouseButton1Down:Connect(function() tween(s,.06,{Scale=.96}) end)
		b.MouseButton1Up:Connect(function() tween(s,.12,{Scale=1},Enum.EasingStyle.Back) end)
	end)
	b.Activated:Connect(function() if act then act() end end)
	return b
end

-- ------------------------------------------------------------------- bodies
-- His own ninja and the rival, each in his kit's guard, turned to each other.
function Board:clearBodies()
	for _,k in {"mine","his"} do
		local b=self[k]
		if b then pcall(function() b.frame.vp:Destroy() end);self[k]=nil end
	end
end
Board.TURN={mine=54,his=0} -- degrees: the lens is a quarter to his right
local function idleClip(id)
	local A=MovePreview and MovePreview.Authored
	if not A or not id then return nil end
	for _,n in {id..".Idle",id..".Guard"} do if A.has(n) then return n end end
	return nil
end
function Board:body(side,parent,source,id)
	local was=self[side]
	if was and was.id==id and was.source==source and was.frame.vp.Parent==parent then return end
	if was then pcall(function() was.frame.vp:Destroy() end);self[side]=nil end
	if not MovePreview then return end
	local f
	if side=="mine" then f=MovePreview.frame(parent,true) elseif source then f=MovePreview.frameOf(parent,source) end
	if not f then return end
	f.home=f.home*CFrame.Angles(0,math.rad(Board.TURN[side] or 0),0)
	f.vp.Size=UDim2.fromScale(1,1);f.vp.ZIndex=2
	self[side]={id=id,source=source,frame=f,clip=idleClip(id),t=0}
	self:pose(self[side],0)
	pcall(MovePreview.fit,f,parent.Size.X.Offset/math.max(1,parent.Size.Y.Offset),1.04)
	-- he steps in from his side
	f.vp.ImageTransparency=1;f.vp.Position=UDim2.fromOffset(if side=="mine" then -36 else 36,0)
	tween(f.vp,.24,{ImageTransparency=0,Position=UDim2.fromOffset(0,0)},Enum.EasingStyle.Quart)
	self:pose(self[side],0)
end
function Board:pose(b,dt)
	if not b or not b.clip then return end
	b.t+=dt
	local len=math.max(MovePreview.Authored.length(b.clip),.1)
	pcall(MovePreview.pose,b.frame,b.clip,b.t%len)
end
-- (24/12, Studio: across from his ninja on guard, the rival stood like a post) The
-- picked rival takes his kit's guard, as he does in the street. His clothes come
-- after him, piece by piece: his joints are read again when they do.
Board.HIS_TURN=18
function Board:rivalGuard(dt)
	local s=self.stage
	local model=s and s.preview and s.preview.model
	if not model or not MovePreview or not s.kit then return end
	if s.held~=model then
		s.held=model;s.pieces=nil
		for _,c in s.watch or {} do c:Disconnect() end
		s.watch={}
		pcall(function()
			s.watch={model.DescendantAdded:Connect(function() s.pieces=nil end),model.DescendantRemoving:Connect(function() s.pieces=nil end)}
		end)
	end
	if s.pieces==nil and os.clock()>=(s.readAt or 0) then
		s.pieces=true;s.readAt=os.clock()+.2
		local f=MovePreview.hold(s.preview.view,s.preview.lens,model)
		if not f then return end
		f.home=CFrame.Angles(0,math.rad(Board.HIS_TURN),0)
		s.his={frame=f,clip=idleClip(s.kit),t=s.his and s.his.t or 0}
		self:pose(s.his,0)
		local size=s.preview.view.AbsoluteSize
		pcall(MovePreview.fit,f,size.X/math.max(1,size.Y),1.04)
	end
	self:pose(s.his,dt)
end
function Board:step(dt)
	if self.tab=="ladder" then self:pose(self.mine,dt);self:rivalGuard(dt) end
	if self.tab~="rivals" then return end
	self:pose(self.mine,dt);self:pose(self.his,dt)
	-- the portraits come a few seconds after the server starts
	if not self.his and self.rival and self.hisHolder and os.clock()>(self.lookAgain or 0) then
		self.lookAgain=os.clock()+.5
		self:body("his",self.hisHolder,self:portrait(self.rival),self.rival)
	end
end
function Board:portrait(id)
	local folder=game:GetService("ReplicatedStorage"):FindFirstChild("NinjaDuelPortraits")
	local model=folder and folder:FindFirstChild(id)
	if model and #model:GetDescendants()>=(model:GetAttribute("Descendants") or 0) then return model end
	return nil
end
-- The light under a body: a breath of `color` from the ground.
local function glow(parent,w,h,color)
	local g=box(parent,0,math.floor(h*.42),w,math.ceil(h*.58),color,.62,10)
	create("UIGradient",g,{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,0)})})
	return g
end

-- ------------------------------------------------------------------- draw
function Board:shown()
	return self.root.Visible or (self.path~=nil and self.path~=false and self.path:shown()) or (self.leaf~=nil and self.leaf~=false and self.leaf:shown())
end
-- (26/12, V7) With the DESIGN's screens on, the page the duels open on: his path from rank to rank (Client/RankPath),
-- held here so that whoever opens, closes or refreshes the duels speaks to both. This one is a word away from it.
function Board:pathOf()
	local on=false
	pcall(function() on=require(script.Parent.PageKit).enabled() end)
	if on and self.path==nil then
		local ok,made=pcall(function()
			return require(script.Parent.RankPath).new(self.root.Parent,require(script.Parent.Glass).of(self.root.Parent),{
				close=function() self:hide() end,others=function() self.path:hide();self:show(self.kits,"ladder","path") end,
				fight=function(id) self:press({send={"Rival",{id=id}}}) end})
		end)
		if not ok then warn("[RankPath] "..tostring(made)) end
		self.path=ok and made or false
	end
	return if on and self.path then self.path else nil
end
-- (26/12, V8) The DESIGN's page of the duels (Client/DuelPage), held here the same way: it answers the words it has
-- (`NEW`: ranked), this one the others, and each hands over to the other.
function Board:leafOf()
	local on=false
	pcall(function() on=require(script.Parent.PageKit).enabled() end)
	if on and self.leaf==nil then
		local ok,made=pcall(function()
			return require(script.Parent.DuelPage).new(self.root.Parent,require(script.Parent.Glass).of(self.root.Parent),{
				back=function() self:back() end,before=function(tab) self:goTo(tab) end,send=function(sent) self:press({send=sent}) end,
				-- (27/12, « Players ») who is online, a duel that begins
				-- (31/12, « The eight ») where one of them stands: the village's map says it
				where=function(id) self:hide();if self.ui and self.ui.showWhere then self.ui.showWhere(id) end end,
				lobby=function() return self.ui and self.ui.lobbyPanel end,gone=function() self:hide() end})
		end)
		if not ok then warn("[DuelPage] "..tostring(made)) end
		self.leaf=ok and made or false
	end
	return if on and self.leaf then self.leaf else nil
end
-- (31/12, the DESIGN: « Tournament ouvre inscription ») With his screens on, the tournament has its own page: what he takes into it
-- (Client/CupEntry); the week he has won it, its host waits for him (Client/ModelInk); with no kit yet, the three who wait at the
-- gate. true: it is one of those.
function Board:enter():boolean
	local leaf=self:leafOf()
	if not leaf then return false end
	local kits=self.kits
	local kit=Board.kitOf(kits)
	if not kit then
		if leaf:shown() then leaf:turnTo("rivals") else leaf:show(kits,"rivals") end
		leaf:notice("Choose your inspiration first, at the gate")
		return true
	end
	self:hide()
	if MastersView.week(kits)=="final" and self.ui and self.ui.talkTo then self.ui.talkTo("Host") return true end
	if self.ui and self.ui.cupEntry then self.ui.cupEntry:show(kit,kits.trees and kits.trees[kit]) end
	return true
end
-- One word of the page to another, whichever of the two pages has it.
function Board:goTo(tab)
	if tab=="cup" and self:enter() then return end
	local leaf=self:leafOf()
	if leaf and leaf.NEW[tab] then
		if self.root.Visible then self.root.Visible=false;self:clearBodies() end
		if leaf:shown() then leaf:turnTo(tab) else leaf:show(self.kits,tab) end
		return
	end
	if leaf and leaf:shown() then leaf:hide();self:show(self.kits,tab,self.from) return end
	self.tab=tab
	self:draw();self:focus()
end
-- Back: to his path when he came from it, else to the village.
function Board:back()
	-- (a friend's code he was typing: that first)
	local part=self.leaf and self.leaf:shown() and self.leaf.part
	if part and part.back and part:back() then return end
	local path=self.from=="path" and self.path
	local there=path and not path:shown()
	self:hide()
	if there then path:show(self.kits) end
end
function Board:show(kits,tab,from)
	self.kits=kits or self.kits
	self.from=from
	if tab=="cup" and self:enter() then return end
	if tab==nil and not MastersView.firstDuel(self.kits) and Board.kitOf(self.kits) then
		local path=self:pathOf()
		if path then path:show(self.kits) return end
	end
	-- (24/12) his first duel is against one of the eight; then the page opens on the
	-- ladder, on who is next for him
	self.tab=tab or (if MastersView.firstDuel(self.kits) or not Board.kitOf(self.kits) then "rivals" else "ladder")
	local leaf=self:leafOf()
	if leaf and leaf.NEW[self.tab] then leaf:show(self.kits,self.tab) return end
	self.pick=nil
	if self.rival==nil or MastersView.firstDuel(self.kits) then self.rival=Board.rivalOf(self.kits) end
	self:build()
	self.note.Text=""
	self.root.Visible=true
	self:draw()
	self.page.Position=UDim2.new(.5,0,.5,18);self.root.BackgroundTransparency=1
	tween(self.page,.22,{Position=UDim2.fromScale(.5,.5)},Enum.EasingStyle.Quart);tween(self.root,.2,{BackgroundTransparency=.45})
	self:focus()
end
function Board:hide()
	if self.path then self.path:hide() end
	if self.leaf then self.leaf:hide() end
	self.from=nil
	self.root.Visible=false
	self:clearBodies()
	pcall(function() local GS=game:GetService("GuiService");if GS.SelectedObject and GS.SelectedObject:IsDescendantOf(self.root) then GS.SelectedObject=nil end end)
end
function Board:refresh(kits)
	self.kits=kits
	if self.path and self.path:shown() then self.path:refresh(kits) elseif self.leaf and self.leaf:shown() then self.leaf:refresh(kits) elseif self:shown() then self:draw() end
end
function Board:notice(text)
	if not text then return end
	if self.path and self.path:shown() then self.path:notice(text) elseif self.leaf and self.leaf:shown() then self.leaf:notice(text) elseif self:shown() then self.note.Text=Text.upper(text) end
end
function Board:focus()
	pcall(function()
		if game:GetService("UserInputService"):GetLastInputType().Name:sub(1,7)~="Gamepad" then return end
		task.defer(function() pcall(function() game:GetService("GuiService").SelectedObject=self.mainButton or self.close end) end)
	end)
end
-- (24/12) The next tab, or the one before: a pad's R1 and L1 (Client/PadFocus).
function Board:turn(step)
	if self.path and self.path:shown() then self.path:others() return end
	if self.leaf and self.leaf:shown() then self.leaf:turn(step) return end
	local at=1
	for i,t in Board.TABS do if t.id==self.tab then at=i end end
	self:goTo(Board.TABS[(at-1+step)%#Board.TABS+1].id)
end
-- What a button sends; a fight closes the page, a refusal is said in the village.
function Board:press(item)
	if not item or not item.send then return end
	self.send(item.send[1],item.send[2])
	if not Board.STAYS[item.send[1]] then self:hide() end
end
-- (what is answered on the page itself; a code that is right begins a duel, and that closes everything: Client/HubClient)
Board.STAYS={SelectKit=true,Join=true}
Board.SUB={ladder="Ninja of the village, played by the computer. Beat them and climb.",rivals="Pick one of the eight. Your rank does not move here.",players="Real players, in this village or another. Your rank moves too.",cup="Eight ninja, one winner.",ranks="Where you stand among the players."}
function Board:draw()
	local L=self.L
	local ck=self:chakra()
	for id,t in self.tabs do
		local on=id==self.tab
		t.mark.Visible=on;t.mark.BackgroundColor3=ck
		t.button.TextColor3=if on then Ink.CREAM else Board.SOFT
	end
	if self.sub then self.sub.Text=Board.SUB[self.tab] or "" end
	self:clearBodies()
	self.view:ClearAllChildren()
	self.faces={};self.mainButton=nil;self.hisHolder=nil
	if self.stage then self.stage.holder.Visible=self.tab=="ladder" end
	if self.tab=="ladder" then self:drawLadder(L,ck) elseif self.tab=="players" then self:drawPlayers(L,ck) elseif self.tab=="cup" then self:drawCup(L,ck) elseif self.tab=="ranks" then self:drawRanks(L,ck) else self:drawRivals(L,ck) end
end
function Board:panel(at)
	return create("Frame",self.view,{BackgroundTransparency=1,Position=UDim2.fromOffset(at.x,at.y),Size=UDim2.fromOffset(at.w,at.h)})
end

local function fit(t,min) t.TextScaled=true;create("UITextSizeConstraint",t,{MaxTextSize=t.TextSize,MinTextSize=min or 10});return t end
local CENTRE,RIGHT=Enum.TextXAlignment.Center,Enum.TextXAlignment.Right
-- RANKED (24/12, DEC-070)
-- The picked rival on his stage: dressed from the wardrobe on a body of his skin
-- (ReplicatedStorage.NinjaDuel.RivalBodies, Server/Rivals), kept while the page is open.
function Board:rivalStage(at,w,h,r)
	local s=self.stage
	if not s then
		local holder=create("Frame",self.page,{Name="Stage",BackgroundTransparency=1,ZIndex=2})
		s={holder=holder};self.stage=s
		pcall(function() s.preview=require(script.Parent.StylePreview).new(holder,UDim2.new(),UDim2.fromScale(1,1)) end)
	end
	s.holder.Position=UDim2.fromOffset(at.x,at.y);s.holder.Size=UDim2.fromOffset(w,h);s.holder.Visible=true
	if not s.preview or not r then return end
	if s.id==r.id then return end
	local body=nil
	pcall(function()
		local shelf=(Shared::any):FindFirstChild("RivalBodies")
		body=shelf and (shelf:FindFirstChild("Skin"..r.skin) or shelf:GetChildren()[1])
	end)
	if not body then return end
	local paint=nil
	pcall(function() local c=Shop.item(r.look.hairColor).colors.Hair;paint=Color3.fromRGB(c[1],c[2],c[3]) end)
	local ok,shown=pcall(function() return s.preview:show(table.concat(Ladder.items(r.id),","),body,paint,true) end)
	if ok and shown then s.id=r.id;s.kit=r.kit end
end
function Board:drawLadder(L,ck)
	local kits=self.kits
	local kit=Board.kitOf(kits)
	local ladder=kits and type(kits.ladder)=="table" and kits.ladder or nil
	local G=L.ladder
	local c=L.compact
	if not ladder or #ladder.rows==0 then
		words(self.view,"LOADING THE LADDER…",L.mid.x,L.mid.y+L.mid.h*.4,L.mid.w,40,L.name,Board.SOFT,TITLE,CENTRE)
		return
	end
	-- his ninja, on the left
	local you=self:panel(L.you)
	local owned=Board.owned(kits)
	local footH=(if c then 58 else 76)+(if #owned>1 then L.kit.h+14 else 0)
	glow(you,L.you.w,L.you.h-footH,ck)
	local mineAt=create("Frame",you,{BackgroundTransparency=1,Size=UDim2.fromOffset(L.you.w,L.you.h-footH)})
	self:body("mine",mineAt,nil,kit)
	local y=L.you.h-footH+(if c then 4 else 8)
	local me=game:GetService("Players").LocalPlayer
	fit(words(you,Text.upper(me and me.DisplayName or "YOU"),0,y,L.you.w,L.name+6,L.name,Ink.CREAM,TITLE,CENTRE));y+=L.name+8
	local level=kit and Masters.level(kits.mastery and kits.mastery[kit] or 0)
	fit(words(you,if kit then KitTexts.name(kit).."  •  LEVEL "..level else "NO KIT YET",0,y,L.you.w,L.line+6,L.line,ck,STRONG,CENTRE))
	if #owned>1 then
		self:button(you,"CHANGE KIT",0,L.you.h-L.kit.h,L.you.w,L.kit.h,L.kit.size,function()
			local i=table.find(owned,kit) or 0
			self:press({send={"SelectKit",{player=owned[i%#owned+1]}}})
		end)
	end
	-- his rank, over the ladder: the emblem, the points, the way to the next one
	local mid=self:panel(L.mid)
	local mine=Board.rank(kits)
	local head=box(mid,0,0,L.mid.w,G.head,Board.BOX,.35,10);line(head,Ink.CREAM,1.5,.82)
	local pad=if c then 8 else 12
	self:emblem(head,mine.id,G.big,pad+2,math.floor((G.head-G.big)/2))
	local tx=pad+G.big+(if c then 12 else 20)
	local tw=L.mid.w-tx-pad-6
	local ny=if c then 6 else 14
	words(head,mine.name,tx,ny,tw*.6,L.name+8,L.name+(if c then 2 else 6),Ink.CREAM,TITLE)
	words(head,string.format("%d",mine.rating),tx+tw*.5,ny,tw*.5,L.name+8,L.name+(if c then 2 else 6),ck,TITLE,RIGHT)
	local by=ny+L.name+(if c then 9 else 17)
	local bar=box(head,tx,by,tw,if c then 8 else 12,Color3.fromRGB(62,54,50),0,6)
	local full=box(bar,0,0,0,0,ck,0,6);full.Size=UDim2.fromScale(0,1)
	tween(full,.5,{Size=UDim2.fromScale(math.max(.03,mine.share),1)},Enum.EasingStyle.Quart)
	by+=if c then 9 else 17
	words(head,if mine.next then string.format("%d more to %s",mine.need,mine.next) else "The highest rank there is.",tx,by,tw*.62,L.line+6,L.line,Ink.CREAM,STRONG)
	words(head,string.format("#%d OF %d",ladder.place,ladder.of),tx+tw*.6,by,tw*.4,L.line+6,L.line,Board.SOFT,STRONG,RIGHT)
	-- the ladder
	local picked=Board.pickOf(ladder,self.pick)
	self.pick=picked and picked.id or nil
	local top=G.head+(if c then 8 else 12)
	for i,row in Board.ladderRows(ladder,G.n) do
		local on=row.id~=nil and row.id==self.pick
		local far=row.id~=nil and row.can==false
		local ry=top+(i-1)*(G.row+G.gap)
		local b=create("TextButton",mid,{Name=if row.me then "Me" else "Row_"..row.id,Text="",AutoButtonColor=false,Active=not row.me,Selectable=not row.me,
			BackgroundColor3=if row.me or on then ck else Board.BOX,BackgroundTransparency=if row.me then .55 elseif on then .78 else .35,BorderSizePixel=0,
			Position=UDim2.fromOffset(0,ry),Size=UDim2.fromOffset(L.mid.w,G.row)})
		create("UICorner",b,{CornerRadius=UDim.new(0,10)})
		local ring=line(b,if on or row.me then ck else Ink.CREAM,if on then 3 else 1.5,if on then 0 elseif row.me then .4 else .84)
		local dim=if far then .5 else 0
		words(b,"#"..row.place,if c then 8 else 14,0,if c then 50 else 60,G.row,G.name,Board.SOFT,TITLE,CENTRE,{TextTransparency=dim})
		local ex=if c then 62 else 82
		self:emblem(b,row.rank,G.emblem,ex,math.floor((G.row-G.emblem)/2),dim)
		local nx=ex+G.emblem+(if c then 10 else 16)
		local nw=L.mid.w-nx-(if c then 96 else 130)
		local name=words(b,if row.me then "YOU" else row.name,nx,if c then 6 else 11,nw,G.name+6,G.name,Ink.CREAM,TITLE,nil,{TextTransparency=dim,TextWrapped=false,TextTruncate=Enum.TextTruncate.AtEnd})
		name.Name="Name"
		local score=Board.score(row)
		words(b,if row.me then mine.name elseif ladder.next==row.id then (if ladder.why=="revenge" then "REVENGE" else "NEXT")..(if score then "  •  "..score else "") else KitTexts.name(row.kit)..(if score then "  •  "..score else ""),
			nx,G.row-G.small-(if c then 12 else 17),nw,G.small+6,G.small,if ladder.next==row.id then Ink.GOLD elseif row.me then Ink.CREAM else Board.SOFT,STRONG,nil,{TextTransparency=dim,TextWrapped=false,TextTruncate=Enum.TextTruncate.AtEnd})
		words(b,tostring(row.rating),L.mid.w-(if c then 92 else 126),0,if c then 82 else 110,G.row,G.rating,Ink.CREAM,TITLE,RIGHT,{TextTransparency=dim})
		if row.id then
			pcall(function()
				b.MouseEnter:Connect(function() if self.pick~=row.id then ring.Transparency=.35 end end)
				b.MouseLeave:Connect(function() if self.pick~=row.id then ring.Transparency=.84 end end)
			end)
			b.Activated:Connect(function() if self.pick~=row.id then self.pick=row.id;self:draw() end end)
			self.faces[row.id]=b
		end
	end
	-- the picked one, on the right
	local him=self:panel(L.him)
	local h=L.him.h
	local r=picked and Ladder.of(picked.id)
	local fightY=h-L.fight.h
	local lines=L.name+8+(L.line+7)*3
	local bodyH=fightY-lines-(if c then 6 else 18)
	local def=r and Fighters[r.kit]
	glow(him,L.him.w,bodyH,def and def.Color and Color3.fromRGB(table.unpack(def.Color)) or Ink.SEAL)
	self:rivalStage({x=L.him.x,y=L.him.y},L.him.w,bodyH,r)
	local ty=bodyH+(if c then 2 else 6)
	if r then
		fit(words(him,r.name,0,ty,L.him.w,L.name+6,L.name,Ink.CREAM,TITLE,CENTRE));ty+=L.name+8
		fit(words(him,"FROM "..KitTexts.name(r.kit),0,ty,L.him.w,L.line+5,L.line,Board.SOFT,STRONG,CENTRE));ty+=L.line+7
		fit(words(him,Board.whyLine(ladder,picked),0,ty,L.him.w,L.line+5,L.line,Ink.CREAM,BODY,CENTRE));ty+=L.line+7
		fit(words(him,Board.stakes(picked),0,ty,L.him.w,L.line+5,L.line,Ink.GOLD,STRONG,CENTRE))
	end
	local can=kit~=nil and picked~=nil and picked.can~=false
	local fight=self:button(him,if not kit then "NO KIT YET" elseif can then "FIGHT" else "TOO FAR",0,fightY,L.him.w,L.fight.h,L.fight.size,function()
		if can then self:press({send={"Rival",{id=picked.id}}}) end
	end,can)
	fight.Name="Fight";fight.FontFace=TITLE
	if not can then fight.TextColor3=Board.SOFT end
	self.mainButton=fight
end

-- THE 8
function Board:drawRivals(L,ck)
	local kits=self.kits
	local kit=Board.kitOf(kits)
	-- him, on the left
	local you=self:panel(L.you)
	local owned=Board.owned(kits)
	local footH=(if L.compact then 58 else 76)+(if #owned>1 then L.kit.h+14 else 0)
	glow(you,L.you.w,L.you.h-footH,ck)
	local mine=create("Frame",you,{BackgroundTransparency=1,Size=UDim2.fromOffset(L.you.w,L.you.h-footH)})
	self:body("mine",mine,nil,kit)
	local me=game:GetService("Players").LocalPlayer
	local y=L.you.h-footH+(if L.compact then 4 else 8)
	fit(words(you,Text.upper(me and me.DisplayName or "YOU"),0,y,L.you.w,L.name+6,L.name,Ink.CREAM,TITLE,Enum.TextXAlignment.Center))
	y+=L.name+8
	local level=kit and Masters.level(kits.mastery and kits.mastery[kit] or 0)
	fit(words(you,if kit then KitTexts.name(kit).."  •  LEVEL "..level else "NO KIT YET",0,y,L.you.w,L.line+6,L.line,ck,STRONG,Enum.TextXAlignment.Center))
	if #owned>1 then
		self:button(you,"CHANGE KIT",0,L.you.h-L.kit.h,L.you.w,L.kit.h,L.kit.size,function()
			local i=table.find(owned,kit) or 0
			self:press({send={"SelectKit",{player=owned[i%#owned+1]}}})
		end)
	end
	-- the eight, in the middle
	local mid=self:panel(L.mid)
	local states=Ink.eightStates(kits and kits.challenges8,Roster)
	for i,c in Board.cells(L,#Roster) do
		local id=Roster[i]
		local on=id==self.rival
		local b=create("TextButton",mid,{Name="Rival_"..id,Text="",AutoButtonColor=false,BackgroundColor3=if on then ck else Board.BOX,BackgroundTransparency=if on then .72 else .35,BorderSizePixel=0,
			Position=UDim2.fromOffset(c.x,c.y),Size=UDim2.fromOffset(c.w,c.h)})
		create("UICorner",b,{CornerRadius=UDim.new(0,10)})
		local ring=line(b,if on then ck else Ink.CREAM,if on then 3 else 1.5,if on then 0 else .8)
		local s=create("UIScale",b,{})
		local face=Draw.face(b,id,L.cell.face,if states[id]=="unmet" then "open" else states[id] or "open",ck)
		face.AnchorPoint=Vector2.new(.5,0);face.Position=UDim2.new(.5,0,0,if L.compact then 8 else 16)
		local top=L.cell.face+(if L.compact then 10 else 24)
		local n=words(b,KitTexts.name(id),6,top,c.w-12,c.h-top-4,L.cell.name,if on then Ink.CREAM else Board.SOFT,STRONG,Enum.TextXAlignment.Center)
		n.TextScaled=true;create("UITextSizeConstraint",n,{MaxTextSize=L.cell.name,MinTextSize=10})
		pcall(function()
			b.MouseEnter:Connect(function() tween(s,.1,{Scale=1.04});if self.rival~=id then ring.Transparency=.3 end end)
			b.MouseLeave:Connect(function() tween(s,.12,{Scale=1});if self.rival~=id then ring.Transparency=.8 end end)
		end)
		b.Activated:Connect(function() if self.rival~=id then self.rival=id;self:draw() end end)
		self.faces[id]=b
	end
	-- how strong he fights
	local ly=L.level.y
	if L.level.label>0 then words(mid,"HOW STRONG?",0,ly-34,L.mid.w,26,L.level.label,Ink.CREAM,TITLE) end
	local lw=math.floor((L.mid.w-2*L.cell.gap)/3)
	for i,id in Board.LEVELS do
		local on=self.level==id
		local b=self:button(mid,Board.LEVEL_WORD[id],(i-1)*(lw+L.cell.gap),ly,lw,L.level.h,22,function() self.level=id;self:draw() end)
		b.Name="Level_"..id
		if on then b.BackgroundColor3=ck;b.BackgroundTransparency=.72;b:FindFirstChildOfClass("UIStroke").Color=ck;b:FindFirstChildOfClass("UIStroke").Transparency=0;b:FindFirstChildOfClass("UIStroke").Thickness=2.5
		else b.TextColor3=Board.SOFT end
	end
	-- (23/12, F78: a win here and « 0 / 8 » still) his seal is won elsewhere
	local taken=states[self.rival]=="beaten"
	local tell=words(mid,Board.LEVEL_LINE[self.level]..(if taken then "" else '  <font color="#E6B856">'..Board.SEAL..'</font>'),0,ly+L.level.h+6,L.mid.w,24,L.line,Board.SOFT,nil,Enum.TextXAlignment.Center)
	tell.RichText=true;tell.TextScaled=true;create("UITextSizeConstraint",tell,{MaxTextSize=L.line,MinTextSize=11})
	-- the rival, on the right
	local him=self:panel(L.him)
	local rival=self.rival
	local def=Fighters[rival]
	local acts=Board.actions(kits,rival,self.level)
	local h=L.him.h
	local fightY=h-L.second.h-10-L.fight.h
	local textH=L.name+L.line*2+26
	local bodyH=fightY-textH-6
	local tone=def and def.Color and Color3.fromRGB(table.unpack(def.Color)) or Ink.SEAL
	glow(him,L.him.w,bodyH,tone)
	local holder=create("Frame",him,{BackgroundTransparency=1,Size=UDim2.fromOffset(L.him.w,bodyH)})
	self.hisHolder=holder
	self:body("his",holder,self:portrait(rival),rival)
	local ty=bodyH+4
	fit(words(him,KitTexts.name(rival),0,ty,L.him.w,L.name+6,L.name,Ink.CREAM,TITLE,Enum.TextXAlignment.Center));ty+=L.name+7
	fit(words(him,KitTexts.tag(rival) or "",0,ty,L.him.w,L.line+5,L.line,Board.SOFT,STRONG,Enum.TextXAlignment.Center));ty+=L.line+8
	fit(words(him,if acts.main.off then acts.main.note or "" else Board.reward(self.level),0,ty,L.him.w,L.line+5,L.line,Ink.GOLD,STRONG,Enum.TextXAlignment.Center))
	local fight=self:button(him,acts.main.label,0,fightY,L.him.w,L.fight.h,L.fight.size,function() self:press(acts.main) end,not acts.main.off)
	fight.Name="Fight";fight.FontFace=TITLE;fight.TextScaled=true;create("UITextSizeConstraint",fight,{MaxTextSize=L.fight.size,MinTextSize=14});create("UIPadding",fight,{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12),PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8)})
	if acts.main.off then fight.TextColor3=Board.SOFT end
	self.mainButton=fight
	if acts.second then
		local second=self:button(him,acts.second.label,0,h-L.second.h,L.him.w,L.second.h,L.second.size,function() self:press(acts.second) end)
		second.Name="Second"
	end
end

-- PLAYERS: three ways to a real player.
function Board:drawPlayers(L,ck)
	local kit=Board.kitOf(self.kits)
	local top=L.mid.y
	local gap=if L.compact then 14 else 24
	local left=L.you.x
	local w=math.floor((L.W-left*2-gap*2)/3)
	-- (as tall as what it says, in the page's middle)
	local room=L.H-top-(if L.compact then 14 else 36)
	local h=math.min(room,if L.compact then room else 500)
	top+=math.floor((room-h)*.42)
	local pad=if L.compact then 18 else 32
	local list=self.ui and self.ui.lobbyPanel
	local here=0
	if list then for _,p in list.players or {} do if p.id~=(game:GetService("Players").LocalPlayer or {}).UserId then here+=1 end end end
	local cards={
		{icon="duels",title="WHOEVER IS LOOKING",body="The first player who looks for a duel, wherever he is. With your own kit.",label="FIND A DUEL",act=function() self:press({send={"Queue",{player=kit}}}) end,off=kit==nil},
		{icon="huit",title="WHO IS HERE",body=if here>0 then (here==1 and "One other player online. Challenge him: he can say no." or here.." other players online. Challenge one: he can say no.") else "Nobody else right now. Fight a rival while you wait.",label="SEE THE PLAYERS",
			act=function() if list then self:hide();list:toggle(true) end end,off=list==nil},
		{icon="missions",title="A FRIEND",body="Get a code and send it to him, or type his.",label="GET A CODE",act=function() self:press({send={"Host",{player=kit}}}) end,off=kit==nil,code=true},
	}
	for i,c in cards do
		local card=box(self.view,left+(i-1)*(w+gap),top,w,h,Board.BOX,.35,12);line(card,Ink.CREAM,1.5,.82)
		local iconS=if L.compact then 44 else 104
		local icon=Draw.icon(card,c.icon,iconS,Ink.CREAM,ck);icon.Position=UDim2.fromOffset(pad,pad)
		local y=pad+iconS+(if L.compact then 8 else 18)
		local t=words(card,c.title,pad,y,w-pad*2,L.name+8,L.name,Ink.CREAM,TITLE);t.TextScaled=true;create("UITextSizeConstraint",t,{MaxTextSize=L.name,MinTextSize=14})
		y+=L.name+12
		local b=words(card,c.body,pad,y,w-pad*2,if L.compact then 84 else 120,L.line+1,Board.SOFT);b.TextYAlignment=Enum.TextYAlignment.Top
		local by=h-pad-L.fight.h
		local act=self:button(card,c.label,pad,by,w-pad*2,L.fight.h,L.second.size+4,function() if not c.off then c.act() end end,i==1 and not c.off)
		if c.off then act.TextColor3=Board.SOFT end
		if i==1 then self.mainButton=act end
		if c.code then
			local jw=math.floor((w-pad*2)*.36)
			local cy=by-L.second.h-12
			local input=create("TextBox",card,{Text=self.typed or "",PlaceholderText="HIS CODE",TextSize=L.second.size,FontFace=STRONG,TextColor3=Ink.INK,PlaceholderColor3=Color3.fromRGB(120,112,100),BackgroundColor3=Ink.CREAM,BorderSizePixel=0,
				ClearTextOnFocus=false,Position=UDim2.fromOffset(pad,cy),Size=UDim2.fromOffset(w-pad*2-jw-10,L.second.h)})
			create("UICorner",input,{CornerRadius=UDim.new(0,8)})
			input:GetPropertyChangedSignal("Text"):Connect(function()
				local clean=string.sub((string.gsub(Text.upper(input.Text),"[^A-Z0-9]","")),1,Protocol.CodeLength)
				self.typed=clean
				if clean~=input.Text then input.Text=clean end
			end)
			self:button(card,"JOIN",w-pad-jw,cy,jw,L.second.h,L.second.size,function() if kit and (self.typed or "")~="" then self:press({send={"Join",{player=kit,code=self.typed}}}) end end)
		end
	end
end

-- TOURNAMENT (24/12, DEC-070; François: « des tournois toutes les semaines, et c'est ça
-- qui doit faire le buzz »): this week's, drawn as the way to its title: three duels in a
-- row, then its host. What is won is lit; what is next is his to press.
function Board:drawCup(L,ck)
	local kits=self.kits
	local kit=Board.kitOf(kits)
	local state=Board.cup(kits)
	local c=L.compact
	local centre=Enum.TextXAlignment.Center
	local x=L.you.x+(if c then 0 else 20)
	local w=L.W-x*2
	local y=L.mid.y+(if c then 0 else 6)
	local size=if c then 44 else 66
	words(self.view,Text.upper(state.name),x,y,w,size+10,size,Ink.CREAM,TITLE,centre)
	y+=size+(if c then 8 else 14)
	words(self.view,state.line,x,y,w,L.line+12,L.line+3,Board.SOFT,nil,centre)
	y+=L.line+(if c then 14 else 34)
	-- the way: three fights, then him
	local node=if c then 92 else 128
	local steps={{"1","QUARTER-FINAL"},{"2","SEMI-FINAL"},{"3","FINAL"},{"","THE ŌTSUTSUKI"}}
	local gap=if c then 120 else 150
	local way=4*node+3*gap
	local x0=L.W/2-way/2
	for i,step in steps do
		local lit=if i<4 then state.won else state.beaten
		local now=if i<4 then not state.won else state.kind=="final"
		local at=x0+(i-1)*(node+gap)
		if i>1 then
			local on=if i<4 then state.won else state.won
			box(self.view,at-gap+10,y+node/2-2,gap-20,if on then 5 else 3,if on then Ink.GOLD else Ink.CREAM,if on then 0 else .78,3)
		end
		local disc=box(self.view,at,y,node,node,if lit then Ink.GOLD else Board.BOX,if lit then .1 else .05,math.floor(node/2))
		line(disc,if lit then Ink.GOLD elseif now then ck else Ink.CREAM,if now or lit then 3 else 2,if now or lit then 0 else .72)
		if i==4 then
			local s=math.floor(node*.62)
			Draw.emblem(disc,s,if lit then Ink.INK else Ink.SEAL,if lit then Ink.INK else Ink.CREAM,{Position=UDim2.fromOffset((node-s)/2,(node-s)/2)})
		else
			words(disc,step[1],0,0,node,node,if c then 38 else 62,if lit then Ink.INK else Ink.CREAM,TITLE,centre)
		end
		local under=words(self.view,step[2],at-gap/2+4,y+node+(if c then 5 else 10),node+gap-8,L.line+8,if c then 18 else 19,if now then ck elseif lit then Ink.GOLD else Board.SOFT,STRONG,centre)
		under.TextWrapped=false
	end
	y+=node+L.line+(if c then 24 else 46)
	words(self.view,Board.prize(),x,y,w,L.line+12,L.line+(if c then 4 else 2),Ink.GOLD,STRONG,centre)
	y+=L.line+(if c then 12 else 16)
	words(self.view,state.when,x,y,w,L.line+12,L.line+(if c then 3 else 1),Board.SOFT,nil,centre)
	y+=L.line+(if c then 10 else 34)
	-- who is in it (a window has the room)
	if not c then
		local n=#Roster
		local fs,g=74,20
		local fx=L.W/2-(n*fs+(n-1)*g)/2
		for i,id in Roster do
			local f=Draw.face(self.view,id,fs,if id==kit then "target" else "open",ck)
			f.Position=UDim2.fromOffset(fx+(i-1)*(fs+g),y)
		end
	end
	local bw=if c then 420 else 560
	local by=L.H-(if c then 16 else 40)-L.fight.h
	local two=kit and state.kind~="final" and self.ui and self.ui.cupEntry
	local bx=if two then L.W/2-bw-8 else L.W/2-bw/2
	local enter=self:button(self.view,if kit then state.button else "CHOOSE YOUR INSPIRATION FIRST",bx,by,bw,L.fight.h,L.fight.size-(if c then 6 else 4),function()
		if kit then self:press({send=if state.kind=="final" then {"StoryFinal",{page=true}} else {"CupStart",{player=kit}}}) end
	end,kit~=nil)
	enter.FontFace=TITLE;enter.Name="Enter";self.mainButton=enter
	if two then
		self:button(self.view,"CHOOSE YOUR TECHNIQUES FIRST",L.W/2+8,by,bw,L.fight.h,L.second.size,function()
			self:hide();self.ui.cupEntry:show(kit,kits.trees and kits.trees[kit])
		end)
	end
end

-- RANKING: where he stands, how far the next rank is; the tables.
function Board:emblem(parent,id,size,x,y,alpha)
	local holder=self.kit.rankBadge(parent,id,size,UDim2.fromOffset(x,y))
	if (alpha or 0)>0 then for _,o in holder:GetDescendants() do if o:IsA("ImageLabel") then o.ImageTransparency=alpha elseif o:IsA("TextLabel") then o.TextTransparency=alpha end end end
	return holder
end
-- (pure) How many rows a table has room for.
function Board.rowsIn(L) local R=if L.compact then {h=38,gap=4,top=100} else {h=44,gap=5,top=112} return math.min(10,math.floor((L.mid.h-R.top)/(R.h+R.gap))-1),R end
function Board:drawRanks(L,ck)
	local kits=self.kits
	local kit=Board.kitOf(kits)
	local mine=Board.rank(kits)
	local c=L.compact
	-- his rank, on the left
	local x0,y0,w,h=L.you.x,L.mid.y,if c then 268 else 404,L.mid.h
	local card=box(self.view,x0,y0,w,h,Board.BOX,.35,12);line(card,Ink.CREAM,1.5,.82)
	local centre=Enum.TextXAlignment.Center
	local big=if c then 112 else 210
	local y=if c then 12 else 28
	self:emblem(card,mine.id,big,w/2-big/2,y)
	y+=big+(if c then 0 else 6)
	words(card,mine.name,10,y,w-20,L.name+12,L.name+(if c then 4 else 12),Ink.CREAM,TITLE,centre);y+=L.name+(if c then 12 else 18)
	words(card,string.format("%d points",mine.rating),10,y,w-20,L.line+6,L.line+2,Board.SOFT,STRONG,centre);y+=L.line+(if c then 12 else 18)
	local bx=if c then 24 else 40
	local bar=box(card,bx,y,w-bx*2,if c then 10 else 14,Color3.fromRGB(62,54,50),0,7)
	local full=box(bar,0,0,0,0,ck,0,7);full.Size=UDim2.fromScale(0,1)
	tween(full,.5,{Size=UDim2.fromScale(math.max(.03,mine.share),1)},Enum.EasingStyle.Quart)
	y+=if c then 14 else 22
	words(card,if mine.next then string.format("%d more to %s",mine.need,mine.next) else "The highest rank there is.",10,y,w-20,L.line+8,L.line+2,ck,STRONG,centre);y+=L.line+8
	local gift=mine.next and Board.rankGift(mine.index+1)
	if gift then words(card,"It gives the title "..gift,10,y,w-20,L.line+6,L.line,Ink.GOLD,nil,centre) end
	-- the six ranks, his own lit (a window has the room)
	local fightH=if c then L.second.h else L.fight.h
	if not c then
		local n=#Ranked.Ranks
		local s,g=48,8
		local sx=(w-(n*s+(n-1)*g))/2
		for i,r in Ranked.Ranks do self:emblem(card,r.id,s,sx+(i-1)*(s+g),h-fightH-22-s-18,if i==mine.index then 0 elseif i<mine.index then .35 else .72) end
	end
	local find=self:button(card,if kit then "FIND A DUEL" else "NO KIT YET",20,h-fightH-(if c then 12 else 22),w-40,fightH,if c then L.second.size else L.second.size+6,function()
		if kit then self:press({send={"Queue",{player=kit}}}) end
	end,kit~=nil)
	find.Name="Find";self.mainButton=find
	-- the tables, on the right
	local x=x0+w+(if c then 14 else 28)
	local rw=L.W-L.you.x-x
	local n=#Board.TABLES
	local g=if c then 5 else 8
	local tw=math.floor((rw-(n-1)*g)/n)
	local th=if c then 54 else 50
	local want=self.table or "Rating"
	local shown=Board.TABLES[1]
	for i,t in Board.TABLES do
		local on=t.id==want
		if on then shown=t end
		local b=self:button(self.view,t.name,x+(i-1)*(tw+g),y0,tw,th,if c then 15 else 17,function() self.table=t.id;self:draw() end)
		b.Name="Table_"..t.id
		local ring=b:FindFirstChildOfClass("UIStroke")
		if on then b.BackgroundColor3=ck;b.BackgroundTransparency=.72;ring.Color=ck;ring.Transparency=0;ring.Thickness=2.5 else b.TextColor3=Board.SOFT end
	end
	words(self.view,shown.line,x,y0+th+(if c then 6 else 12),rw,L.line+8,L.line,Board.SOFT)
	local boards=self.boards or Tables.read()
	local board=boards[if shown.id=="kit" then "Kit_"..tostring(kit) else shown.id]
	local me=nil
	pcall(function() me=game:GetService("Players").LocalPlayer.UserId end)
	local most,R=Board.rowsIn(L)
	local rows=Tables.rows(board and board.rows,me,most)
	local top=y0+R.top
	if #rows==0 then
		local at=top+(L.mid.h-R.top)*.34
		words(self.view,"Nobody yet.",x,at,rw,L.name+10,L.name,Ink.CREAM,TITLE,centre)
		words(self.view,shown.none,x,at+L.name+12,rw,L.line+10,L.line+1,Board.SOFT,nil,centre)
	end
	for i,row in rows do
		local you=row.you==true
		local ry=top+(i-1)*(R.h+R.gap)+(if i>most then 8 else 0)
		local band=box(self.view,x,ry,rw,R.h,if you then ck else Board.BOX,if you then .74 else (if i%2==1 then .35 else .7),8)
		if you then line(band,ck,2) end
		local rank=tonumber(row.rank) or i
		local s=R.h-8
		if rank<=3 then box(band,10,4,s,s,Ink.SEAL,0,math.floor(s/2)) end
		words(band,tostring(rank),10,4,s,s,L.line+3,Ink.CREAM,TITLE,centre)
		local nx=s+24
		if shown.id=="Rating" and tonumber(row.value) then self:emblem(band,Ranked.rank(tonumber(row.value)).id,R.h-6,nx,3);nx+=R.h+4 end
		local name=words(band,(row.name or "?")..(if you then "  (you)" else ""),nx,0,rw-nx-170,R.h,L.line+2,Ink.CREAM,STRONG);name.TextTruncate=Enum.TextTruncate.AtEnd;name.TextWrapped=false
		words(band,Tables.value(row),rw-166,0,150,R.h,L.line+5,Ink.CREAM,TITLE,Enum.TextXAlignment.Right)
	end
end
return Board
