-- Players online and challenges, the client's half (Server/Lobby, user 04/11:
-- see who is connected, challenge one, the other gets a notification and
-- accepts or declines). Three pieces, all in the house ink card:
--  * PLAYERS ONLINE on the roster, with the count, opens the list: each
--    player's name, fighter and state, a CHALLENGE button; friends first;
--    do not disturb at the bottom.
--  * The invitation: a card at the top of the screen on every screen (the
--    roster, a duel against the AI, the result), ACCEPT / DECLINE and the time
--    left. Keyboard: Enter accepts, Backspace declines.
--  * The status line under it: challenge sent (cancel), declined, no answer,
--    leaving for the duel.
-- The client sends ids and booleans only; players the user blocked on Roblox
-- are hidden and their invitations declined unseen.
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
-- (QA 12/11) capitals that keep the long vowels and accents.
local Text=require(Shared.Text)
local Fighters=require(Shared.Fighters)
-- (DEC-043, CM) a prodigy is shown by the CM's title (Shared/KitTexts); Fighters[id].Name stays the key
local KitTexts=require(Shared.KitTexts)
local Panel={};Panel.__index=Panel

-- (23/12: « ON THE ROSTER », « SEARCHING » named screens of ours) where he is
local STATE={arriving="JUST ARRIVING",training="FIGHTING THE AI",queue="LOOKING FOR A DUEL",duel="IN A DUEL",cup="IN THE TOURNAMENT"}
local okInk,InkLogic=pcall(function() return require(script.Parent.InkLogic) end)
local okAssets,UIAssets=pcall(function() return require(Shared.UIAssets) end)
local function faceOf(id) return okInk and okAssets and InkLogic.FACES[id or ""] and UIAssets.id and UIAssets.id(InkLogic.FACES[id]) or nil end
local function blocked()
	local set={}
	pcall(function()
		for _,id in game:GetService("StarterGui"):GetCore("GetBlockedUserIds") or {} do set[id]=true end
	end)
	return set
end

-- (23/12, drawn, tools/ui: half the screen, words of 10 px, of 6 on a phone, an
-- invitation's buttons 21 px tall under a finger) two layouts, a window's and a
-- phone's; {x, y, w, h, letters}.
Panel.LAYOUT={
	wide={W=920,H=680,title={28,12,640,64,58},line={28,74,240,6},sub={30,86,640,26,19},close={832,14,68,68,34},dnd={28,602,400,56,22},
		list={28,126,864,462},row=80,face=62,name=28,info=19,button={214,54,24},top=1},
	phone={W=1060,H=500,title={18,6,330,42,36},line={18,51,150,5},sub={360,18,250,26,18},close={986,3,68,60,28},dnd={650,3,328,60,20},
		list={16,72,1028,414},row=78,face=60,name=27,info=18,button={226,60,24},top=.85},
}
function Panel.isPhone(v):boolean return v.Y<560 and v.X>v.Y end
function Panel.layout(v) return if Panel.isPhone(v) then Panel.LAYOUT.phone else Panel.LAYOUT.wide end
-- The list's largest scale that fits a window of `viewport` pixels.
function Panel.fit(viewport,kit)
	local L=Panel.layout(viewport)
	if L==Panel.LAYOUT.phone then return kit.fitScale(viewport,L.W+14,L.H+14,1.1) end
	return kit.fitScale(viewport,L.W+24,L.H+82,1.1)
end
function Panel.closeRect(viewport,kit)
	local L=Panel.layout(viewport)
	local s=Panel.fit(viewport,kit)
	local left,top=viewport.X/2-L.W*s/2,viewport.Y/2-L.H*s/2
	return {x=left+L.close[1]*s,y=top+L.close[2]*s,w=L.close[3]*s,h=L.close[4]*s,scale=s}
end
-- The invitation's scale: its buttons a finger tall on a phone.
function Panel.topFit(v,kit)
	if Panel.isPhone(v) then return kit.fitScale(v,860,190,.85) end
	return math.min(math.clamp(math.min(v.X/1400,v.Y/860),.6,1.2),kit.fitScale(v,660,190,1.2))
end
function Panel.new(ui,remote,kit)
	local K=kit
	local P=K.palette
	local self=setmetatable({ui=ui,remote=remote,kit=K,players={},invites={},rows={},sentId=nil,dnd=false,blocked=blocked(),
		lastFighter=nil,open=false,phase="Selection"},Panel)
	-- PLAYERS ONLINE, on the roster above ENTER THE STAGE.
	self.button=K.button(ui.shell,"PLAYERS ONLINE",UDim2.fromOffset((ui.ROW or {}).players or 1140,712),UDim2.fromOffset((ui.ROW or {}).w or 400,52),function() self:toggle(true) end)
	self.button.TextSize=26
	self:build()
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() self:build() end)
	-- The invitation and the status line, above every screen.
	local top=K.frame(ui.gui,UDim2.new(.5,0,0,8),UDim2.fromOffset(620,180),P.ink,1)
	top.AnchorPoint=Vector2.new(.5,0);top.ZIndex=80
	local topScale=K.create("UIScale",top,{Scale=1})
	local function fitTop()
		topScale.Scale=Panel.topFit(workspace.CurrentCamera.ViewportSize,K)
	end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitTop);fitTop()
	local invite=K.inkCard(K.frame(top,UDim2.fromOffset(0,0),UDim2.fromOffset(620,136),K.CARD,0),10)
	invite.ZIndex=81;invite.Visible=false
	self.inviteCard=invite
	self.inviteText=K.inkTitle(K.text(invite,"",UDim2.fromOffset(18,10),UDim2.fromOffset(584,34),30,P.paper,K.TITLE_FONT,Enum.TextXAlignment.Center))
	self.inviteText.ZIndex=82
	self.inviteSub=K.text(invite,"",UDim2.fromOffset(18,45),UDim2.fromOffset(584,22),17,P.muted,K.BODY_FONT,Enum.TextXAlignment.Center)
	self.inviteSub.ZIndex=82
	self.acceptButton=K.button(invite,"ACCEPT",UDim2.fromOffset(18,74),UDim2.fromOffset(284,52),function() self:answer(true) end,P.red)
	self.acceptButton.ZIndex=82
	self.declineButton=K.button(invite,"DECLINE",UDim2.fromOffset(318,74),UDim2.fromOffset(284,52),function() self:answer(false) end)
	self.declineButton.ZIndex=82
	self.timer=K.frame(invite,UDim2.new(0,0,1,-4),UDim2.new(1,0,0,4),P.gold,0);self.timer.ZIndex=83
	local status=K.frame(top,UDim2.fromOffset(20,142),UDim2.fromOffset(580,38),K.CARD,.1)
	K.corner(status,6);status.ZIndex=81;status.Visible=false
	self.statusBox=status
	self.statusText=K.text(status,"",UDim2.fromOffset(12,0),UDim2.fromOffset(440,38),17,P.paper,K.BODY_FONT,Enum.TextXAlignment.Center)
	self.statusText.ZIndex=82
	self.cancelButton=K.button(status,"CANCEL",UDim2.fromOffset(462,3),UDim2.fromOffset(114,32),function()
		if self.sentId then self:send({op="cancel",id=self.sentId}) end
	end)
	self.statusText.TextScaled=true;K.create("UITextSizeConstraint",self.statusText,{MaxTextSize=17,MinTextSize=11})
	self.cancelButton.TextSize=18;self.cancelButton.ZIndex=82
	-- Keyboard answers (the cursor may be held by the duel camera).
	-- (Audit 04/11) and the pad's: off a duel the gamepad selection sits on
	-- ACCEPT (A) and B declines; in a duel (A, B are the jump and the dodge)
	-- SELECT accepts and the invitation runs out on its own.
	UIS.InputBegan:Connect(function(input,processed) self:key(input,processed) end)
	game:GetService("RunService").RenderStepped:Connect(function() if self.invite and self:pageOpen() then self.overAt=os.clock() end end)
	remote.OnClientEvent:Connect(function(data) self:receive(data) end)
	-- The fighter picked on the roster is what the others see next to the name.
	task.spawn(function()
		while true do
			task.wait(1)
			local id=ui.player
			if id and id~=self.lastFighter and Fighters[id] then self.lastFighter=id;self:send({op="fighter",fighter=id}) end
			self:tickTimer()
			-- (B1 lot 2) not on the first, simple roster (ALL MODES shows it).
			self.button.Visible=self.phase=="Selection" and not ui.simple
			if self.open or self.listener then self:send({op="open"}) end
		end
	end)
	return self
end
-- The list for the window's layout: built once, and again when the window goes from
-- one to the other.
function Panel:build()
	local K,ui=self.kit,self.ui
	local M,P=K.MANGA,K.palette
	local v=workspace.CurrentCamera.ViewportSize
	local L=Panel.layout(v)
	local s=Panel.fit(v,K)
	if self.L~=L then
		self.L=L
		if self.overlay then self.overlay:Destroy();table.clear(self.rows);self.listSignature=nil end
		local STRONG=K.STRONG_FONT or K.BODY_FONT
		local function at(r) return UDim2.fromOffset(r[1],r[2]),UDim2.fromOffset(r[3],r[4]) end
		local overlay=K.frame(ui.gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),M.ink,.35)
		overlay.ZIndex=70;overlay.Visible=self.open==true;overlay.Active=true;overlay.Name="PlayersOnline"
		self.overlay=overlay
		local card=K.frame(overlay,UDim2.fromScale(.5,.5),UDim2.fromOffset(L.W,L.H),M.paper,0)
		card.AnchorPoint=Vector2.new(.5,.5);card.ZIndex=71
		K.create("UIStroke",card,{Color=M.ink,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		self.scale=K.create("UIScale",card,{Scale=1})
		local p,z=at(L.title);self.title=K.text(card,"PLAYERS ONLINE",p,z,L.title[5],M.ink,K.TITLE_FONT);self.title.ZIndex=72
		p,z=at(L.line);self.titleLine=K.frame(card,p,z,M.red,0);self.titleLine.ZIndex=72
		p,z=at(L.sub);self.subtitle=K.text(card,"",p,z,L.sub[5],M.brown or M.ink,STRONG);self.subtitle.ZIndex=72
		p,z=at(L.list)
		local list=K.create("ScrollingFrame",card,{Position=p,Size=z,BackgroundTransparency=1,BorderSizePixel=0,
			ScrollBarThickness=6,ScrollBarImageColor3=P.paper,CanvasSize=UDim2.fromOffset(0,0),ZIndex=72})
		self.list=list
		self.empty=K.text(list,"Nobody online. Duel the AI while you wait.",UDim2.fromOffset(20,L.list[4]/2-40),UDim2.fromOffset(L.list[3]-40,60),24,M.brown or M.ink,K.BODY_FONT,Enum.TextXAlignment.Center)
		self.empty.ZIndex=73
		p,z=at(L.dnd)
		self.dndButton=K.button(card,"DO NOT DISTURB: OFF",p,z,function() self:send({op="dnd",on=not self.dnd}) end,M.ink)
		self.dndButton.ZIndex=72;self.dndButton.TextColor3=M.cream;self.dndButton.TextSize=L.dnd[5]
		p,z=at(L.close)
		local close=K.button(card,"X",p,z,function() self:toggle(false) end,M.ink)
		close.ZIndex=72;close.TextColor3=M.cream;close.TextSize=L.close[5]
		self.closeButton=close
		if #self.players>0 then self:drawList() end
	end
	self.scale.Scale=s
	-- (clear of Roblox's own buttons, on a phone)
	if K.clearBar then
		local x=K.clearBar((v.X-L.W*s)/2,(v.Y-L.H*s)/2,s,L.title[1],L.title[2])
		self.title.Position=UDim2.fromOffset(x,L.title[2]);self.titleLine.Position=UDim2.fromOffset(x,L.line[2])
		if L==Panel.LAYOUT.phone then
			local after=math.max(L.sub[1],x+232)
			self.subtitle.Position=UDim2.fromOffset(after,L.sub[2]);self.subtitle.Size=UDim2.fromOffset(L.dnd[1]-10-after,L.sub[4])
		end
	end
end
function Panel:key(input,processed)
	if not self.invite then return end
	local code=input.KeyCode
	if code==Enum.KeyCode.ButtonSelect then self:answer(true);return end
	-- (27/12) with the DESIGN's screens on, the challenge has the keys it writes (Client/InviteInk on its linen, Client/Say at the
	-- foot of a page or of a fight), and these two in the street alone. Enter in the menu opened nothing and took the challenge;
	-- on the card of a duel's end it asked for another one and took it too
	if self.inked and (code==Enum.KeyCode.ButtonB or require(script.Parent.Say).claim~="invite" or not require(script.Parent.InviteInk).keys()) then return end
	-- (OUTILLEUR 27/11) over the shop or another page, the keys belong to
	-- the page: the challenge is answered with its own buttons
	-- (27/12: this same press may have just closed it: a pad's B left the settings, and refused the duel)
	if self:pageOpen() or os.clock()-(self.overAt or -9)<.15 then return end
	if code==Enum.KeyCode.ButtonB and self.phase~="Duel" then self:answer(false);return end
	if processed then return end
	if code==Enum.KeyCode.Return then self.ui.keyAnsweredAt=os.clock();self:answer(true)
	elseif code==Enum.KeyCode.Backspace then self:answer(false) end
end
function Panel:send(payload) pcall(function() self.remote:FireServer(payload) end) end
-- (27/12, the DESIGN's page: Client/DuelPeople) Who is online, told to it as it comes. `fn(kind,text)`: "list" (someone came, left
-- or began something), "sent", "closed", "going" (the duel begins), "said" (what the server answers, as a phrase); nil: it closes.
function Panel:listen(fn)
	local was=self.listener
	self.listener=fn
	if (fn~=nil)~=(was~=nil) and not self.open then self:send({op=if fn then "open" else "close"}) end
	-- (the page said that he waits for an answer: out of it, the village says it)
	if was and not fn and self.sentId then self:waits() end
end
function Panel:waits() self:status("CHALLENGE SENT TO "..Text.upper(tostring(self.sentTo)).."  •  WAITING…","info",true,true) end
function Panel:tell(kind:string,text:string?) if self.listener then local ok,err=pcall(self.listener,kind,text);if not ok then warn("[LobbyPanel] "..tostring(err)) end end end
function Panel:shown() return self.overlay.Visible end
function Panel:toggle(open)
	self.open=open
	self.overlay.Visible=open
	self:send({op=if open then "open" else "close"})
	pcall(function() game:GetService("GuiService").SelectedObject=if open then self.closeButton else nil end)
end
-- (26/12, the DESIGN's V8) The lobby's lines in the village's one form (Client/Say). (pure) {sign, phrase}, or nil when it has
-- nothing to say. `names`: people as they write themselves ({[in capitals]=name}): the server shouts them.
Panel.SAID={
	{"^(.+) DECLINED$","players","%s said no"},{"^(.+) IS JUST ARRIVING$","players","%s is just arriving"},{"^NO ANSWER FROM (.+)$","players","%s did not answer"},{"^(.+) IS BUSY$","players","%s is busy"},
	{"^(.+) DOES NOT WANT TO BE DISTURBED$","players","%s does not want to be disturbed"},{"^(.+) LEFT$","players","%s left"},
	{"^ACCEPTED  •  WAITING FOR (.+)$","duels","Accepted. Waiting for %s"},{"^(.+) ACCEPTED  •  LEAVING FOR THE DUEL","duels","%s accepted. The duel begins"},
	{"^(.+) ACCEPTED$","duels","%s accepted"},{"^LEAVING FOR THE DUEL AGAINST (.+)…$","duels","Leaving for the duel against %s"},
	{"^LEAVING FOR THE DUEL","duels","Leaving for the duel"},{"^CHALLENGE CANCELLED$","players","The duel is called off"},
	{"^THE DUEL COULD NOT START","close","The duel could not start. Try again"},{"^FINISH THIS DUEL FIRST$","close","Finish this duel first"},
	{"^BACK TO THE VILLAGE","pin","Back to the village"},{"^YOUR OPPONENT DID NOT ARRIVE$","players","The other one never came. Back to the village"},
	{"^WAIT A MOMENT","close","Wait a moment before asking again"},{"^TOO MANY CHALLENGES","close","Too many are waiting for your answer already"},
	{"^FINISH YOUR DUEL FIRST$","close","Finish your duel first"},{"^THIS PLAYER IS NO LONGER ONLINE$","players","This player is gone"},{"^THIS CHALLENGE HAS EXPIRED$","players","Too late, this duel is off"},
}
function Panel.read(text:string?,names:any?):any
	if type(text)~="string" or text=="" then return nil end
	for _,q in Panel.SAID do
		local who=string.match(text,q[1])
		if who then
			who=if string.find(q[3],"%s",1,true) then (names and names[who]) or require(script.Parent.PageMenu).words(who) else nil
			return {sign=q[2],phrase=if who then string.format(q[3],who) else q[3]}
		end
	end
	return {sign="players",phrase=require(script.Parent.FightHud).plain(text,names)}
end
function Panel:names():any
	local out={}
	for _,e in self.players do if type(e.name)=="string" then out[Text.upper(e.name)]=e.name end end
	if self.sentTo then out[Text.upper(self.sentTo)]=self.sentTo end
	if self.invitedBy then out[Text.upper(self.invitedBy)]=self.invitedBy end
	return out
end
-- `read`: (27/12) the page of who is online says it too, under their name: said once.
function Panel:status(text,tone,cancellable,read)
	local ok,told=pcall(function()
		local Say=require(script.Parent.Say)
		if not Say.on() then return false end
		if read and self.listener then Say.clear("lobby") return true end
		if cancellable and self.sentTo then
			-- (it waits for the other's answer: it stays, and can be taken back)
			Say.say("duels","Asked "..self.sentTo.." for a duel. Waiting",{key="lobby",hold=true,words="Take it back",act=function() if self.sentId then self:send({op="cancel",id=self.sentId}) end end})
		else
			local q=Panel.read(text,self:names())
			if q then Say.say(q.sign,q.phrase,{key="lobby"}) else Say.clear("lobby") end
		end
		return true
	end)
	if ok and told then self.statusBox.Visible=false;return end
	self.statusText.Text=text or ""
	self.statusText.TextColor3=if tone=="bad" then self.kit.palette.gold else self.kit.palette.paper
	self.statusBox.Visible=text~=nil and text~=""
	self.cancelButton.Visible=cancellable==true
	self.statusSerial=(self.statusSerial or 0)+1
	local serial=self.statusSerial
	if not cancellable then
		task.delay(6,function() if self.statusSerial==serial then self.statusBox.Visible=false end end)
	end
end
function Panel:receive(data)
	if type(data)~="table" then return end
	if data.kind=="list" then
		self.players=data.players or {}
		self.dnd=data.dnd==true
		self:drawList();self:tell("list")
	elseif data.kind=="dnd" then
		self.dnd=data.on==true
		self:drawList();self:tell("list")
	elseif data.kind=="invite" then
		if self.blocked[data.fromId] then self:send({op="answer",id=data.id,accept=false});return end
		self.invitedBy=tostring(data.from)
		self.invite={id=data.id,from=data.from,fromId=data.fromId,fighter=data.fighter,until_=os.clock()+(data.remaining or 20),length=data.remaining or 20}
		self:drawInvite();self:nears()
	elseif data.kind=="closed" then
		if self.invite and self.invite.id==data.id then self.invite=nil;self:drawInvite() end
		if self.sentId==data.id then
			self.sentId=nil
			-- (nothing is waited for any more, whether or not there is a word for it)
			if not data.text then pcall(function() require(script.Parent.Say).clear("lobby") end) end
		end
		if data.text then self:status(data.text,"bad") end
		self:tell("closed",data.text)
	elseif data.kind=="sent" then
		self.sentId=data.id;self.sentTo=tostring(data.to)
		self:waits();self:tell("sent");self:nears()
	elseif data.kind=="status" then
		if self.sentId and data.tone=="bad" then self.sentId=nil end
		local going=string.find(tostring(data.text),"LEAVING FOR THE DUEL",1,true)~=nil or string.find(tostring(data.text),"ACCEPTED",1,true)~=nil
		self:status(data.text,data.tone,false,not going)
		if going then
			self.sentId=nil;self:toggle(false);self:tell("going")
		else local q=Panel.read(data.text,self:names());self:tell("said",q and q.phrase) end
	end
end
-- (27/12) A duel between two is near: the page where each says with whom is made meanwhile (Client/PickInk).
function Panel:nears() task.delay(.4,function() pcall(function() self.ui:choicePage() end) end) end
function Panel:answer(accept)
	local invite=self.invite
	if not invite then return end
	self.invite=nil
	self:drawInvite()
	self:send({op="answer",id=invite.id,accept=accept,fighter=self.ui.player})
end
-- A full page (shop, tree, outfit, settings…) is open over the roster.
function Panel:pageOpen()
	local ui=self.ui
	-- (27/12) the end of a duel, a tournament's table; the menu and every page over the street (Client/HubClient)
	if self.phase~="Selection" and self.phase~="Queue" and self.phase~="Duel" then return true end
	if ui.pageOver and ui.pageOver() then return true end
	for _,p in {ui.shopPanel,ui.treePanel,ui.outfitPanel,ui.wardrobe,ui.settingsPanel,ui.creatorPanel,ui.duelBoard} do
		if type(p)=="table" and p.shown then
			local ok,on=pcall(p.shown,p)
			if ok and on then return true end
		end
	end
	return false
end
function Panel:drawInvite()
	local invite=self.invite
	-- (26/12, the DESIGN's V8) on its linen in the village, in one line anywhere else (Client/InviteInk)
	local ok,told=pcall(function()
		return require(script.Parent.InviteInk).tell(if invite then {id=invite.id,from=tostring(invite.from),fromId=invite.fromId,fighter=invite.fighter,until_=invite.until_,length=invite.length} else nil,
			{yes=function() self.ui.keyAnsweredAt=os.clock();self:answer(true) end,no=function() self:answer(false) end})
	end)
	self.inked=ok and told==true and invite~=nil
	self.inviteCard.Visible=invite~=nil and not self.inked
	if not invite or self.inked then return end
	local def=Fighters[invite.fighter or ""]
	self.inviteText.Text=Text.upper(invite.from).." CHALLENGES YOU"
	local pad=false
	pcall(function() pad=UIS:GetLastInputType().Name:match("^Gamepad")~=nil end)
	local finger=false
	pcall(function() finger=UIS.TouchEnabled and not UIS.KeyboardEnabled end)
	-- (23/12, drawn: a phone was told « ENTER ACCEPTS »)
	local keys=if finger and not pad then "" elseif not pad and self:pageOpen() then "ACCEPT OR DECLINE BELOW" elseif not pad then "ENTER ACCEPTS  •  BACKSPACE DECLINES" elseif self.phase=="Duel" then "SELECT ACCEPTS" else "A ACCEPTS  •  B DECLINES"
	self.inviteSub.Text=(if def then "WITH "..KitTexts.name(invite.fighter)..(if keys~="" then "  •  " else "") else "")..keys
	if pad and self.phase~="Duel" then
		pcall(function() game:GetService("GuiService").SelectedObject=self.acceptButton end)
	end
	self:tickTimer()
end
function Panel:tickTimer()
	local invite=self.invite
	if not invite then return end
	local left=invite.until_-os.clock()
	if left<=0 then self.invite=nil;self:drawInvite();return end
	self.timer.Size=UDim2.new(math.clamp(left/invite.length,0,1),0,0,4)
end
function Panel:drawList()
	local K,P=self.kit,self.kit.palette
	local M,L=K.MANGA,self.L
	-- (Audit 04/11) the list refreshes every second: rebuilt only when it
	-- changed, else the pad's selected CHALLENGE button was destroyed under it.
	local parts={tostring(self.dnd)}
	for _,e in self.players do
		table.insert(parts,table.concat({tostring(e.id),tostring(e.name),tostring(e.state),tostring(e.fighter),tostring(e.dnd),tostring(e.pending),tostring(e.friend),tostring(e.here),tostring(self.blocked[e.id])},"|"))
	end
	local signature=table.concat(parts,";")
	if signature==self.listSignature and #self.rows>0 then return end
	self.listSignature=signature
	local GuiService=game:GetService("GuiService")
	local selectedIndex
	pcall(function()
		local selected=GuiService.SelectedObject
		for i,b in self.rowButtons or {} do if b==selected then selectedIndex=i end end
	end)
	for _,row in self.rows do row:Destroy() end
	table.clear(self.rows)
	self.rowButtons={}
	local shown=0
	local free=0
	for _,e in self.players do
		if self.blocked[e.id] then continue end
		shown+=1
		local available=(e.state=="free" or e.state=="training" or e.state=="queue" or e.state=="cup") and not e.dnd
		if available then free+=1 end
		local row=K.frame(self.list,UDim2.fromOffset(0,(shown-1)*L.row),UDim2.fromOffset(L.list[3]-12,L.row-8),M.paper,0)
		row.ZIndex=73
		K.create("UIStroke",row,{Color=M.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		local def=Fighters[e.fighter or ""]
		local accent=if def then Color3.fromRGB(table.unpack(def.Color)) else P.muted
		local bar=K.frame(row,UDim2.fromOffset(0,0),UDim2.new(0,6,1,0),accent,0);bar.ZIndex=74
		-- his kit's face, then his name and where he is
		local face=faceOf(e.fighter)
		local x=18
		if face then
			local im=K.create("ImageLabel",row,{Name="Face",Image=face,BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,Position=UDim2.new(0,14,.5,-L.face/2),Size=UDim2.fromOffset(L.face,L.face),ZIndex=74})
			im:SetAttribute("OwnColors",true);x=L.face+28
		end
		local room=L.list[3]-12-x-L.button[1]-30
		local name=K.text(row,Text.upper(e.name),UDim2.fromOffset(x,6),UDim2.fromOffset(room,L.name+8),L.name,M.ink,K.TITLE_FONT)
		name.ZIndex=74;name.TextScaled=true;K.create("UITextSizeConstraint",name,{MaxTextSize=L.name})
		-- (a friend first, said in words: the star was not in the font)
		local parts={}
		if e.friend then table.insert(parts,"FRIEND") end
		if def then table.insert(parts,KitTexts.name(e.fighter)) end
		if e.dnd then table.insert(parts,"DO NOT DISTURB") elseif e.state~="free" and STATE[e.state] then table.insert(parts,STATE[e.state]) end
		if e.here then table.insert(parts,"IN YOUR VILLAGE") elseif e.state=="free" and not e.dnd then table.insert(parts,"IN ANOTHER VILLAGE") end
		local sub=K.text(row,table.concat(parts,"  •  "),UDim2.fromOffset(x,L.name+13),UDim2.fromOffset(room,L.info+4),L.info,M.brown or M.ink,K.STRONG_FONT or K.BODY_FONT);sub.ZIndex=74
		sub.TextScaled=true;K.create("UITextSizeConstraint",sub,{MaxTextSize=L.info,MinTextSize=11})
		local go=available and not e.pending
		local label=if e.pending then "SENT…" elseif available then "CHALLENGE" else "BUSY"
		local b=K.button(row,label,UDim2.new(1,-L.button[1]-12,.5,-L.button[2]/2),UDim2.fromOffset(L.button[1],L.button[2]),function()
			if available and not e.pending then self:send({op="challenge",to=e.id,fighter=self.ui.player}) end
		end,if go then M.red else M.ink)
		b.ZIndex=74;b.AutoButtonColor=available;b.TextSize=L.button[3];b.TextColor3=if go then M.cream else M.off
		table.insert(self.rows,row)
		table.insert(self.rowButtons,b)
	end
	-- the pad's selection back on the same row (or the last one)
	if selectedIndex then
		local b=self.rowButtons[math.min(selectedIndex,#self.rowButtons)]
		pcall(function() GuiService.SelectedObject=b or self.closeButton end)
	end
	self.list.CanvasSize=UDim2.fromOffset(0,shown*L.row)
	self.empty.Visible=shown==0
	self.subtitle.Text=if shown==0 then "" else string.format("%d ONLINE  •  %d READY",shown,free)
	self.dndButton.Text="DO NOT DISTURB: "..(if self.dnd then "ON" else "OFF")
	self.dndButton.BackgroundColor3=if self.dnd then M.red else M.ink
	self.button.Text=if shown>0 then string.format("PLAYERS ONLINE  •  %d",shown) else "PLAYERS ONLINE"
end
-- Called with every game packet: the button lives on the roster only; the
-- list closes when a duel or a pick starts.
function Panel:render(data)
	self.phase=data.phase
	self.button.Visible=data.phase=="Selection" and not self.ui.simple
	if self.open and data.phase~="Selection" then self:toggle(false) end
end
return Panel
