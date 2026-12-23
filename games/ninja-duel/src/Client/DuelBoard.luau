-- DUELS, the page of the fights (23/12, DEV; the playtest F83 to F88, F177: a
-- black screen for a second, « YOU » a kit he does not have, another's body,
-- buttons one over another, tiny lines of jargon; and it is the menu's first
-- row). One decision a page: against whom?
--   RIVALS      his own ninja on the left, in his clothes and his kit's guard;
--               the eight in the middle; the picked one on the right, how
--               strong, what a win gives, FIGHT.
--   PLAYERS     whoever is looking, whoever is here, a friend by his code.
--   TOURNAMENT  the bracket of the eight (the story's exam when it asks for it).
--   RANKING     his rank's emblem, what is missing to the next one and what it
--               gives; the tables (Client/Leaderboard reads them).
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
	tabs={x=554,y=24,w=182,h=58,gap=10,size=21},close={x=1332,y=24,w=132,h=58,word="CLOSE"},
	you={x=36,y=130,w=322,h=634},mid={x=382,y=130,w=678,h=634},him={x=1084,y=130,w=380,h=634},
	cell={gap=12,h=222,face=126,name=17},level={y=512,h=62,label=22},
	name=32,line=18,fight={h=84,size=36},second={h=54,size=20},kit={h=56,size=19}}
Board.COMPACT={compact=true,W=1100,H=500,
	title={x=146,y=10,size=36},sub=nil,
	tabs={x=250,y=6,w=182,h=62,gap=8,size=19},close={x=1020,y=6,w=66,h=62,word="X"},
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
Board.TABS={{id="rivals",name="RIVALS"},{id="players",name="PLAYERS"},{id="cup",name="TOURNAMENT"},{id="ranks",name="RANKING"}}
Board.LEVELS={"easy","normal","hard"}
Board.LEVEL_WORD={easy="EASY",normal="NORMAL",hard="HARD"}
Board.LEVEL_LINE={easy="He takes his time. Good to learn.",normal="He blocks and hits back.",hard="He punishes every mistake."}
Board.SEAL="His seal is won in the street."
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
-- What a win gives, before he fights: « A WIN GIVES +30 XP • +50 RYŌ ».
function Board.reward(level)
	return string.format("A win: +%d XP  and  +%d Ryō",Masters.duelGain({won=true,techniques=0,level=level}),Shop.duelRyo({won=true}))
end

-- The tables (Server/Leaderboards): `line` what it counts, `none` when nobody is
-- on it yet. « kit »: the one of the kit he plays.
Board.TABLES={
	{id="Rating",name="RANKED",line="Points won and lost in duels between players.",none="Win a duel against a player: your name opens the table."},
	{id="WeekWins",name="THIS WEEK",line="Duels won against players since Monday.",none="Nobody has won a duel against a player this week."},
	{id="kit",name="YOUR KIT",line="The most XP with your kit.",none="Fight with your kit: every duel gives it XP."},
	{id="Rooftops",name="ROOFTOPS",line="The race over the roofs. The fastest first.",none="The race starts at the gate."},
	{id="Merit",name="MERIT",line="1 point for a duel won, 3 against a player.",none="Win a duel: it counts here."},
	{id="Streak",name="DAYS",line="The most days in a row in Konoha.",none="Come back tomorrow: it counts here."},
	{id="Exam",name="EXAM",line="The week's exam, Friday to Sunday.",none="The exam opens on Friday evening."},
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

-- What the tournament's winner takes.
function Board.prize() return string.format("The winner takes +%d XP and +%d Ryō",Masters.Gain.Champion,Shop.Ryo.Champion) end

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
	local self=setmetatable({kit=kit,send=send,ui=ui,tab="rivals",level="easy",rival=nil,faces={},drawn={}},Board)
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
			if self:shown() and input.KeyCode==Enum.KeyCode.ButtonB then self:hide() end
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
		local b=self:button(page,t.name,L.tabs.x+(i-1)*(L.tabs.w+L.tabs.gap),L.tabs.y,L.tabs.w,L.tabs.h,L.tabs.size,function() self.tab=t.id;self:draw() end)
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
function Board:step(dt)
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
function Board:shown() return self.root.Visible end
function Board:show(kits,tab)
	self.kits=kits or self.kits
	self.tab=tab or (if MastersView.onExam(self.kits) and not self.opened then "cup" elseif self.tab=="ranks" then "rivals" else self.tab)
	self.opened=true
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
	self.root.Visible=false
	self:clearBodies()
	pcall(function() local GS=game:GetService("GuiService");if GS.SelectedObject and GS.SelectedObject:IsDescendantOf(self.root) then GS.SelectedObject=nil end end)
end
function Board:refresh(kits) self.kits=kits;if self:shown() then self:draw() end end
function Board:notice(text) if self:shown() and text then self.note.Text=Text.upper(text) end end
function Board:focus()
	pcall(function()
		if game:GetService("UserInputService"):GetLastInputType().Name:sub(1,7)~="Gamepad" then return end
		task.defer(function() pcall(function() game:GetService("GuiService").SelectedObject=self.mainButton or self.close end) end)
	end)
end
-- What a button sends; a fight closes the page, a refusal is said in the village.
function Board:press(item)
	if not item or not item.send then return end
	self.send(item.send[1],item.send[2])
	if item.send[1]~="SelectKit" then self:hide() end
end
Board.SUB={rivals="Pick a rival. You fight right here, in the street.",players="Real players, in this village or another.",cup="Eight ninja, one winner.",ranks="Where you stand among the players."}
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
	if self.tab=="players" then self:drawPlayers(L,ck) elseif self.tab=="cup" then self:drawCup(L,ck) elseif self.tab=="ranks" then self:drawRanks(L,ck) else self:drawRivals(L,ck) end
end
function Board:panel(at)
	return create("Frame",self.view,{BackgroundTransparency=1,Position=UDim2.fromOffset(at.x,at.y),Size=UDim2.fromOffset(at.w,at.h)})
end

-- RIVALS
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
	local function fit(t,min) t.TextScaled=true;create("UITextSizeConstraint",t,{MaxTextSize=t.TextSize,MinTextSize=min or 10});return t end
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

-- TOURNAMENT: the bracket of the eight, or the story's exam.
function Board:drawCup(L,ck)
	local kits=self.kits
	local kit=Board.kitOf(kits)
	local exam=MastersView.onExam(kits)
	local top=L.mid.y+(if L.compact then 0 else 10)
	local x=L.you.x+(if L.compact then 0 else 20)
	local w=L.W-x*2
	local size=if L.compact then 44 else 76
	words(self.view,if exam then "THE EXAM" else "THE PRODIGY TOURNAMENT",x,top,w,size+10,size,Ink.CREAM,TITLE,Enum.TextXAlignment.Center)
	local y=top+size+(if L.compact then 12 else 22)
	words(self.view,if exam then "Win three duels in a row and you pass. Then the Ōtsutsuki comes down to face you." else "Three duels in a row, each against a stronger one. Lose one and you are out.",x,y,w,L.line+12,L.line+3,Board.SOFT,nil,Enum.TextXAlignment.Center)
	y+=L.line+(if L.compact then 14 else 26)
	words(self.view,Board.prize(),x,y,w,L.line+12,L.line+3,Ink.GOLD,STRONG,Enum.TextXAlignment.Center)
	y+=L.line+(if L.compact then 20 else 44)
	-- the eight in a row
	local n=#Roster
	local gap=if L.compact then 14 else 26
	-- (23/12, seen at a phone's size: the names on two lines sat on ENTER)
	local fs=math.min(if L.compact then 84 else 132,math.floor((w-(n-1)*gap)/n))
	local x0=x+(w-(n*fs+(n-1)*gap))/2
	for i,id in Roster do
		local f=Draw.face(self.view,id,fs,if id==kit then "target" else "open",ck)
		f.Position=UDim2.fromOffset(x0+(i-1)*(fs+gap),y)
		words(self.view,if id==kit then "YOUR KIT" else KitTexts.name(id),x0+(i-1)*(fs+gap)-gap*.4,y+fs+(if L.compact then 14 else 20),fs+gap*.8,if L.compact then 38 else 46,if L.compact then 14 else 16,if id==kit then ck else Board.SOFT,STRONG,Enum.TextXAlignment.Center,{TextYAlignment=Enum.TextYAlignment.Top})
	end
	local bw=if L.compact then 380 else 520
	local by=L.H-(if L.compact then 20 else 60)-L.second.h-10-L.fight.h
	local enter=self:button(self.view,if not kit then "CHOOSE YOUR INSPIRATION FIRST" elseif exam then "TAKE THE EXAM" else "ENTER",L.W/2-bw/2,by,bw,L.fight.h,L.fight.size,function()
		if kit then self:press({send={"CupStart",{player=kit}}}) end
	end,kit~=nil)
	enter.FontFace=TITLE;enter.Name="Enter";self.mainButton=enter
	if kit and self.ui and self.ui.cupEntry then
		self:button(self.view,"CHOOSE YOUR TECHNIQUES FIRST",L.W/2-bw/2,by+L.fight.h+10,bw,L.second.h,L.second.size,function()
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
