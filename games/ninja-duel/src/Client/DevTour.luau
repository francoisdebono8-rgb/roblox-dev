-- (26/12, passe commune 6) THE TOUR of the DESIGN's screens, where he stands in the village and on his own body. A rank won, a
-- duel one is dared to, a defeat: they do not all come in the half hour he has to judge them. Shift+U (or F6's panel): the
-- first; a click, a touch, Shift+U: the next; Backspace, or after the last: the village back. U alone shows the same one
-- as it was before. (F3 for U: the same, Client/DevPages says why not on a Mac.) Its number stays beside Roblox's own
-- buttons, on a computer: « the 12 is too full » is said from a phone, afterwards.
-- Nothing is sent, nothing is kept. The screens are given a made-up fight, the one tools/ui draws them with (Tour.plate,
-- Tour.duel); what the server says meanwhile waits, and a real duel ends the tour.
-- Studio and the debug places only (build.py leaves every Dev* source out of the release).
local Players=game:GetService("Players")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Fighters=require(Shared.Fighters)
local Ranked=require(Shared.Ranked)
local Text=require(Shared.Text)
local PlayTexts=require(Shared.PlayTexts)
local Tour={}
Tour.TICK=.1 -- s between two states, the server's own pace
-- What the bandit's fight teaches: its id, its key, a pad's, how many are counted.
do
	local Controls=require(Shared.Controls)
	local K,P=Controls.KeyLabel,Controls.PadLabel
	Tour.LESSON={{"move","WASD","L stick"},{"strike",K.Light.." x3",P.Light.." x3",3},{"guard","Hold "..K.Guard,"Hold "..P.Guard},{"grab",K.Grab,P.Grab},{"escape",K.Dodge.." as his blow lands",P.Dodge.." as his blow lands"}}
end

-- ------------------------------------------------------------------ the made-up fight (pure)
-- What the server says of a fighter who stands there, whole.
function Tour.plate(id:string,extra:any?):any
	local def=Fighters[id]
	local techniques={}
	for _,spec in def.Techniques do table.insert(techniques,{id=spec.Id,name=spec.Name,card=spec.CardName,cost=spec.Cost,remaining=0,condition=true}) end
	local d={id=id,fighterId=id,health=def.Health,maxHealth=def.Health,chakra=def.Chakra*.8,maxChakra=def.Chakra,stamina=100,state="Neutral",subCharges=2,subRegen=0,cue="",dodge=0,pursuit=0,counter=0,seals={},techniques=techniques,tenketsuPoints={},chakraRegen=1,sealed=0,awaken=0,ultimate=57,ultimateReady=false}
	for k,v in extra or {} do d[k]=v end
	return d
end
function Tour.duel(h:any,b:any,extra:any?):any
	local d={phase="Duel",epoch=1,intro=0,round=1,roundsToWin=2,wins={human=1,bot=0},human=h,bot=b}
	for k,v in extra or {} do (d::any)[k]=v end
	return d
end
-- The exchange of the tour's fight, `t` seconds after BEGIN: each takes one in turn, more and more, the ultimate comes.
function Tour.blows(h,b,t:number)
	local n=math.floor(t/1.4)
	local his,mine=0,0
	for i=1,n do if i%3==0 then mine+=1 else his+=1 end end
	h.health=h.maxHealth*math.max(.18,1-.11*mine);b.health=b.maxHealth*math.max(.12,1-.09*his)
	local since=t-n*1.4
	b.comboHits=if n>0 and n%3~=0 and since<1 then 2+n%6 else 0
	h.comboHits=if n>0 and n%3==0 and since<1 then 3 else 0
	h.chakra=h.maxChakra*(.35+.6*math.abs(math.sin(t*.35)));b.chakra=b.maxChakra*(.4+.5*math.abs(math.cos(t*.3)))
	for i,q in h.techniques do local long=5+i*2;local at=(t+i*2.6)%(long+3);q.remaining=math.max(0,long-at) end
	h.subCharges=if n%4<2 then 2 else 1
	h.ultimate=math.min(100,t*9);h.ultimateReady=h.ultimate>=100
	return h,b
end
local function won(epoch,h,b,progress)
	b.health=0
	return {phase="Result",epoch=epoch,intro=0,round=3,roundsToWin=2,wins={human=2,bot=1},human=h,bot=b,winner=h.id,progress=progress}
end
local function gains(fighter,extra) local p={fighter=fighter,gained=true,amount=110,mastery=520,need=300,ryo=180,ahead={}};for k,v in extra do (p::any)[k]=v end;return p end
local function rung(id) for i,r in Ranked.Ranks do if r.id==id then return {id=r.id,name=r.name,from=r.from,index=i,emblem=r.emblem} end end return nil end

-- What his duels' pages read, at so many points (nil: his own), with that record against the village's rivals.
function Tour.onLadder(T,points:number?,record)
	local kits=table.clone(T.kits or {})
	kits.owned=if next(kits.owned or {}) then kits.owned else {[T.kit]=true};kits.selected=kits.selected or T.kit
	-- (the page he opens the duels on, not the first duel's)
	kits.story={intro=true,first=true}
	if points then
		local r=Ranked.new();r.rating=points;r.peak=points;r.games=40;r.wins=26
		kits.ranked=Ranked.view(r);kits.ladder=require(Shared.Rivals).view(1,record,r,T.name)
	end
	return kits
end
-- The screens, in the order of a duel. `at(t,T)`: the state `t` seconds in (T: who he is, the epoch, the clock).
-- `open`/`shut`: a page of the village instead.
Tour.SCREENS={
	-- (27/12, V8) two players have agreed on a duel, each says with whom: the other one is made up, and nobody fights
	{name="combattants",say="Avec qui tu te bats, avant un duel entre deux joueurs (flèches ; Entrée : c'est lui)",at=function(t,T) return T:choosing(t) end,shut=function(T) T:chose() end},
	{name="affiche",say="L'affiche, quand on te défie",at=function(_,T)
		return Tour.duel(T.me(),T.other({whoSub="WANTS YOUR HEADBAND"}),{intro=2,wins={human=0,bot=0},site={place="The great bridge"},
			dare={kit="Mirage",who="THE WANDERER",line="Give me that.",lineFor=.2,vsFor=600,at=T.began-.2}})
	end},
	{name="combat",say="La manche, puis le combat",at=function(t,T)
		local h,b=T.me(),T.other({})
		if t>2.6 then Tour.blows(h,b,t-2.6) end
		return Tour.duel(h,b,{round=2,intro=math.max(0,2.6-t)})
	end},
	-- (26/12, « premier-combat ») one thing at a time; the lines Server/Coach would send, a new one every 3.6 s
	{name="premier-combat",say="Ton premier combat : une consigne à la fois",at=function(t,T)
		local h,b=T.me(),T.other({whoSub="THE ROAD'S THUG"})
		h.techniques={} -- (bare hands)
		local n=math.floor(t/3.6);local i=n%#Tour.LESSON+1;local since=t-n*3.6
		local id,key,pad,of=table.unpack(Tour.LESSON[i])
		local done=since>2.6
		return Tour.duel(h,b,{first="duel",bare=true,roundsToWin=1,wins={human=0,bot=0},lesson={math.min(i-1+(if done then 1 else 0),#Tour.LESSON),#Tour.LESSON},
			tutorial=if since<3.2 then {index=i,total=#Tour.LESSON,id=id,title=PlayTexts.coachTitle(id),key=key,pad=pad,touch=PlayTexts.Coach[id].touch,first=true,coach=true,done=done or nil,
				got=if of then math.min(of,math.floor(since/.7)) else nil,of=of} else nil})
	end},
	{name="victoire",say="La victoire",before=true,at=function(_,T)
		return won(T.epoch,T.me(),T.other({}),gains(T.kit,{ranked={before=1124,after=1146,delta=22,rank=rung("Genin")},
			rival={name="SUMI",won=true,place=20,from=22,of=33,passed={"SUMI","PAPER YUKI"},next={id="jun",name="JUN THE ECHO",rating=1180},say={who="SUMI",line="Good. You watched me this time."}}}))
	end},
	{name="rang",say="Un rang gagné : la carte, puis sa page",before=true,at=function(_,T)
		return won(T.epoch,T.me(),T.other({}),gains(T.kit,{ranked={before=1438,after=1462,delta=24,rankUp=true,purse=700,rank=rung("Jonin")}}))
	end},
	{name="defaite",say="La défaite",before=true,at=function(_,T)
		local h,b=T.me(),T.other({})
		h.health=0;b.health=b.maxHealth*.12
		return {phase="Result",epoch=T.epoch,intro=0,round=3,roundsToWin=2,wins={human=1,bot=2},human=h,bot=b,winner=b.id,progress=gains(T.kit,{amount=60,ryo=40})}
	end},
	{name="chemin",say="Ton chemin, de rang en rang",open=function(T)
		local kits=T.kits and T.kits.ladder and T.kits.ladder.next and Tour.onLadder(T,nil) or Tour.onLadder(T,1390)
		local board=T.ui.duelBoard
		if not board then return end
		local path=board.pathOf and board:pathOf()
		if path then path:show(kits) else board:show(kits,"ladder") end
	end,shut=function(T) if T.ui.duelBoard then T.ui.duelBoard:hide() end end},
	-- (26/12, V8) the names on the wall, as they hung before a win over the one just above him, then as they hang after it
	{name="duels",say="Les duels classés : tu reviens d'une victoire",open=function(T)
		local board=T.ui.duelBoard
		if not board then return end
		local Rivals=require(Shared.Rivals)
		local was=Tour.onLadder(T,1240)
		local above=nil
		for i,r in was.ladder.rows do if r.me then above=was.ladder.rows[i-1] end end
		board:show(was,"ladder")
		if not above then return end
		local record=Rivals.new();Rivals.record(record,1,above.id,true,above.win)
		board:hide();board:show(Tour.onLadder(T,1240+above.win,record),"ladder")
	end,shut=function(T) if T.ui.duelBoard then T.ui.duelBoard:hide() end end},
	-- (27/12, V8) who is online: some of the village's rivals stand for players; what he asks is answered here
	{name="joueurs",say="Les joueurs en ligne (flèches ; Entrée : demander un duel, ou le reprendre ; {Q} : la suite)",open=function(T) T:meets() end,shut=function(T) T:met() end},
	-- (27/12, V8) who is first: the village's rivals stand for the best of every player
	{name="classement",say="Les classements (flèches : un autre tableau ; {Q} : cette semaine)",open=function(T) T:counts() end,shut=function(T) T:counted() end},
	-- (27/12, V8) what he takes into the tournament: nothing begins when he enters here
	{name="inscription",say="Ton entrée au tournoi (flèches ; Espace : prendre, laisser, entrer ; {E} : la suite ; {X}, {Y})",open=function(T) T:enters() end,shut=function(T) T:entered() end},
	-- (27/12, V8) between two of its duels: he comes back from his first win; what he plays there is won, for nothing
	{name="tournoi",say="Le tournoi, entre deux combats (Entrée : le suivant, gagné d'avance ; {B} : partir)",open=function(T) T:climbs() end,shut=function(T) T:climbed() end},
	-- (26/12, V8) what the village tells him as he walks: his purse and a piece of news, then a level
	-- (27/12) the market, for made-up Ryō: what he buys there is his until he leaves it
	{name="marche",say="Le marché (flèches ; {Q} : un autre mur ; Entrée : acheter, pour de faux)",open=function(T) T:buys() end,shut=function(T) T:bought() end},
	-- (27/12) the shop as if everything were on sale, without a price: Roblox is asked nothing, nothing is paid
	{name="boutique",say="La boutique en Robux, comme si tout était en vente (flèches ; {Q} : un code)",open=function(T) T:trades() end,shut=function(T) T:traded() end},
	{name="nouvelle",say="Ce que tu gagnes, et ce que ça t'ouvre",open=function(T) T:tell(function(g,now)
		local was=table.clone(now);was.ryo-=40;was.mastery=math.max(0,was.mastery-22);was.level=now.level
		g:showPurse({was=was,now=now})
		-- (a real one of his tree: one of those that are drawn, if there is one)
		local drawn=require(script.Parent.GainInk).drawn
		local pick=nil
		for _,node in (require(Shared.SkillTrees)[T.kit] or {Nodes={}}).Nodes do if not pick or (not drawn(pick.Name,T.kit) and drawn(node.Name,T.kit)) then pick=node end end
		if pick then g:showNews({kind="learn",id="tour",name=pick.Name,cost=pick.Cost,more=0}) end
	end) end,shut=function(T) T:told() end},
	{name="niveau",say="Un niveau de plus",open=function(T) T:tell(function(g,now) g:showMoment({kind="level",kit=T.kit,level=now.level,points=3}) end) end,shut=function(T) T:told() end},
	-- (what it tells him, in its one form: one after the other, and round again)
	{name="annonces",say="Ce que le village te dit",open=function(T) T:announce() end,shut=function(T) T:hushed() end},
	{name="defi",say="Quelqu'un te défie dans la rue",open=function(T) T:dared() end,shut=function(T) T:hushed() end},
	{name="question",say="Quand on te demande si tu es sûr",open=function(T) T:asked() end,shut=function(T) T:hushed() end},
	-- (27/12, V8) what he sets there is heard there, and put back as it was when he goes on
	{name="reglages",say="Les réglages (flèches ; Entrée ; {X} : les touches, Tab pour revenir)",open=function(T) T:tunes() end,shut=function(T) T:tuned() end},
	-- (27/12, V8) what each key does, for what he has in hand
	{name="commandes",say="Les touches ({Q} : un autre ninja ; {E} : d'autres enchaînements)",open=function(T) T.saying=function() if not T.ui:controlsShown() then T.ui:toggleControls() end end;T.saying() end,
		shut=function(T) T.saying=nil;if T.ui:controlsShown() then T.ui:toggleControls() end end},
	-- (27/12, V8) his scrolls, with points to spend: what he learns there is answered there, and forgotten
	{name="techniques",say="Tes techniques (flèches ; Entrée : apprendre ; {Q} : un autre ninja ; {N} : tes arts)",open=function(T) T:trains() end,shut=function(T) T:trained() end},
	-- (26/12) his very first minutes
	{name="chargement",say="Le chargement, quand il arrive",open=function(T) T:loading() end,shut=function(T) T:loaded() end},
	-- (27/12, V8) who he is, at the gate: what he chooses here stays here
	{name="creation",say="Qui es-tu ? À la porte (flèches ; {Q}, {E} : un autre mot ; {X} : au hasard)",open=function(T)
		local panel=T.ui.creator
		if not panel then return end
		T.sends=T.sends or panel.send
		panel.send=function() end
		panel:show()
	end,shut=function(T)
		local panel=T.ui.creator
		if panel then panel:hide();panel.send=T.sends or panel.send;T.sends=nil end
	end},
	{name="dialogue",say="Quelqu'un te parle, dans la rue ({E} : la suite)",open=function(T) T:talks() end,shut=function(T) T:talked() end},
	-- (27/12) a thief, as he stops people in the streets; nothing is paid
	{name="voyou",say="Un voleur te barre la route (1, 2, 3)",open=function(T) T:robbed() end,shut=function(T) T:spared() end},
	-- (27/12) the three at the gate, wherever they are now; nothing is chosen for good
	{name="modele",say="À qui veux-tu ressembler ? ({A}, {D} : le suivant ; {E} : c'est lui)",open=function(T) T:admires() end,shut=function(T) T:admired() end},
}
Tour.LINES={{"strike","Clumsy Riku hit you. Hit back to fight",{long=5}},{"players","Sumi said no"},{"shop","Not enough Ryō",{words="See what pays",act=function() end}},{"close","Nothing is being saved right now. You can play"}}
function Tour:announce()
	local hub=self.hub()
	if not hub then return end
	hub.anyPanel=nil;hub:apply()
	local Say=require(script.Parent.Say)
	Say.clear()
	-- (as it was before: each has its own way, this is the brown pill's)
	if not Say.on() then if hub.say then hub:say("NOT ENOUGH RYŌ") end;return end
	local i=0
	self.saying=function()
		if Say.now or #Say.list>0 then return end
		i=i%#Tour.LINES+1
		local q=Tour.LINES[i]
		Say.say(q[1],q[2],if q[3] then table.clone(q[3]) else nil)
	end
	self.saying()
end
-- Players online, with nobody else there: {who, what they do, in this village, a friend, rating, wins in a row}.
Tour.ONLINE={{"mimi","free",true,true,1150,7},{"pogo","free",true,false,980,1},{"hana","queue",false,true,1320,2},{"goro","duel",true,false,1702,0},{"nao","free",true,false,1688,4},{"nobu","dnd",false,false,1010,0},{"jun","training",true,false,1180,3}}
function Tour:meets()
	local board,lobby=self.ui.duelBoard,self.ui.lobbyPanel
	if not (board and lobby) then return end
	local Rivals,Cast,Menu=require(Shared.Rivals),require(script.Parent.PageCast),require(script.Parent.PageMenu)
	self.online=self.online or {players=lobby.players,dnd=lobby.dnd}
	Cast.actors={}
	local list={}
	for i,q in Tour.ONLINE do
		local r=Rivals.of(q[1])
		Cast.actors[-i]=r.id
		list[i]={id=-i,name=Menu.words(r.name),fighter=r.kit,state=if q[2]=="dnd" then "free" else q[2],dnd=q[2]=="dnd",here=q[3],friend=q[4],rating=q[5],run=q[6]}
	end
	-- (nothing is sent: he waits for an answer, then it is no)
	lobby.players=list
	lobby.send=function(_,q)
		if q.op=="dnd" then lobby.dnd=q.on elseif q.op=="challenge" or q.op=="cancel" then
			for _,e in list do e.pending=q.op=="challenge" and e.id==q.to end
			lobby.sentId=if q.op=="challenge" then "tour" else nil
			if lobby.sentId then
				local who=q.to
				task.delay(6,function()
					for _,e in list do if e.id==who and e.pending and lobby.players==list then e.pending=false;lobby.sentId=nil;lobby:tell("said",e.name.." said no");lobby:tell("list") end end
				end)
			end
		else return end
		lobby:tell("list")
	end
	board:show(Tour.onLadder(self,nil),"players");lobby:tell("list")
end
function Tour:met()
	local board,lobby=self.ui.duelBoard,self.ui.lobbyPanel
	if board then board:hide() end
	if lobby and self.online then lobby.players,lobby.dnd,lobby.sentId=self.online.players,self.online.dnd,nil;lobby.send=nil;self.online=nil end
	pcall(function() require(script.Parent.PageCast).actors=nil end)
end
-- Two players choose. The other one looks at three of them, then he is ready; fifteen seconds, and it begins again. What he takes
-- himself is answered here: the server is told nothing.
Tour.OTHER={"Mirage","Copycat","Sand"}
Tour.CHOICE=15 -- s (Shared/OnlineProtocol, PickTime)
function Tour:choosing(t:number):any
	local ui=self.ui
	local m=self.mine
	if not m then
		-- (the first three are lent to him there, whatever he has)
		local kits=table.clone(ui.kits or {})
		kits.state="ready";kits.owned=table.clone(kits.owned or {})
		for _,id in require(Shared.Masters).Starters do kits.owned[id]=true end
		m={send=ui.send,player=ui.player,kits=ui.kits,lobby=ui.lastLobby,me=self.kit}
		self.mine=m;ui.kits=kits
		ui.send=function(action,q)
			if action=="Pick" then m.me=q.player elseif action=="Confirm" then m.ready=true elseif action=="Cancel" then self.t0=os.clock();self.next=0;m.ready=nil end
		end
	end
	local turn,s=t//Tour.CHOICE,t%Tour.CHOICE
	if m.turn~=turn then m.turn=turn;m.ready=nil end
	return {phase="Pick",online={mode="challenge",me=m.me,them=Tour.OTHER[if s<4 then 1 elseif s<7 then 2 else 3],opponent="PaperFox",ready=m.ready==true,theirReady=s>9,remaining=Tour.CHOICE-s}}
end
function Tour:chose()
	local m,ui=self.mine,self.ui
	self.mine=nil
	-- (the village's own state is the last one the screens go back to: not this choice)
	if m then ui.send=m.send;ui.player=m.player;ui.kits=m.kits;ui.lastLobby=m.lobby end
	if ui.chooser then ui.chooser:hide() end
end
-- The ten first of every table, with nobody else there: {who, how many points}; what the other tables count follows from it.
Tour.FIRST={{"sumi",2044},{"yuki",1912},{"riku",1870},{"jun",1801},{"mimi",1766},{"goro",1702},{"nao",1688},{"pogo",1650},{"hana",1612},{"nobu",1590}}
Tour.COUNTS={Wins=.04,Run=.007,Merit=.3,Exam=1.7}
function Tour:counts()
	local board=self.ui.duelBoard
	if not board then return end
	local Rivals,Cast,Menu,Solo=require(Shared.Rivals),require(script.Parent.PageCast),require(script.Parent.PageMenu),require(Shared.Solo)
	Cast.actors={}
	for i,q in Tour.FIRST do Cast.actors[-20-i]=q[1] end
	local me=0
	pcall(function() me=Players.LocalPlayer.UserId end)
	-- (made as they are asked for: a table by its name)
	require(script.Parent.DuelTables).sample=setmetatable({},{__index=function(_,id)
		local week=string.sub(id,1,4)=="Week"
		local what=if week then string.sub(id,5) else id
		local race=what=="Rooftops"
		local rows={}
		for i,q in Tour.FIRST do
			local v=if race then 3900+i*61 elseif what=="Rating" then q[2] else math.floor(q[2]*(Tour.COUNTS[what] or 2.4)*(if week then .3 else 1))
			rows[i]={rank=i,id=-20-i,name=Menu.words(Rivals.of(q[1]).name),value=v,text=if race then Solo.clock(v) else nil}
		end
		return {id=id,rows=rows,places=if what=="Rating" then {[tostring(me)]={13,1390}} else nil}
	end})
	board:show(Tour.onLadder(self,1390),"ranks")
end
function Tour:counted()
	if self.ui.duelBoard then self.ui.duelBoard:hide() end
	pcall(function() require(script.Parent.DuelTables).sample=nil;require(script.Parent.PageCast).actors=nil end)
end
-- The tournament's entry: his own points, his own choice; what he took the last time is given back when he goes on.
function Tour:enters()
	local entry=self.ui.cupEntry
	if not entry then return end
	local Entry=require(script.Parent.CupEntry)
	self.entry=self.entry or {send=entry.send,last=Entry.last}
	Entry.last=table.clone(self.entry.last)
	entry.send=function() end
	local trees=self.kits and self.kits.trees
	self.saying=function() if not entry:shown() then entry:show(self.kit,trees and trees[self.kit]) end end
	self.saying()
end
function Tour:entered()
	self.saying=nil
	local entry,was=self.ui.cupEntry,self.entry
	self.entry=nil
	if not (entry and was) then return end
	if entry:shown() then entry:hide() end
	entry.send=was.send;require(script.Parent.CupEntry).last=was.last
end
-- (pure) What the server would say of the tour's tournament: his seat, who has won so far.
function Tour.bracket(me:number,won:any):any
	local Hill=require(script.Parent.CupHill)
	local own=nil
	for m=1,7 do if not own and not won[m] then
		local a,b=Hill.pair(won,m)
		if a==me or b==me then own={match=m,foe=if a==me then b else a,line="You took your time."} end
	end end
	local over=won[7]~=nil
	return {seats=table.clone(Hill.SEATS),me=me,winners=table.clone(won),own=own,over=over,champion=won[7],host=over or nil,reward=if over then {amount=150,ryo=300} else nil}
end
-- The tournament: he has just won his first match there. He goes on: he wins the next one; he leaves, or enters again: it begins again.
function Tour:climbs()
	local screen=self.ui.cupScreen
	if not screen then return end
	local Hill,Cup=require(script.Parent.CupHill),require(script.Parent.CupScreen)
	local me=table.find(Hill.SEATS,self.kit) or 1
	local mine=(me+1)//2
	local won={}
	local function say() Cup.render(screen,{phase=if won[7] then "Champion" else "Bracket",cup=Tour.bracket(me,won)}) end
	-- (the others' matches of the rounds he is through with: the first of the two wins)
	local function others()
		for m=1,7 do
			local a,b=Hill.pair(won,m)
			local through=false;for k=1,7 do if won[k]==me and Hill.round(k)==Hill.round(m) then through=true end end
			if through and not won[m] and a and b then won[m]=a end
		end
	end
	self.climb={screen=screen,send=screen.send}
	screen.render=function() end
	local busy=false
	screen.send=function(action,q)
		local rest=action=="CupOthers"
		busy=busy or not rest
		task.delay(if rest then .2 else .7,function()
			if not self.climb or (rest and busy) then return end
			busy=false
			if rest then others()
			elseif action=="CupFight" then
				-- (his own is won, one he watches is the first's)
				local a,b=Hill.pair(won,q.match)
				won[q.match]=if a==me or b==me then me else a
			else won={[mine]=me} end
			say()
		end)
	end
	won={[mine]=me};say()
end
function Tour:climbed()
	local q=self.climb
	self.climb=nil
	if not q then return end
	q.screen.send=q.send;q.screen.render=nil
	q.screen:render({phase="Selection"})
end
-- Someone asks him for a duel, with his own head: nobody else is there.
function Tour:dared()
	local hub=self.hub()
	if not hub then return end
	hub.anyPanel=nil;hub:apply()
	local Invite=require(script.Parent.InviteInk)
	local n=0
	self.saying=function()
		local q=Invite.q
		if q and os.clock()<q.until_ then return end
		n+=1
		local me=Players.LocalPlayer
		Invite.tell({id="tour"..n,from="Sumi",fromId=me and me.UserId,fighter="Leaf",until_=os.clock()+20,length=20},{})
	end
	self.saying()
end
function Tour:asked()
	local hub=self.hub()
	if not hub then return end
	hub.anyPanel=nil;hub:apply()
	local Ask=require(script.Parent.PageAsk)
	self.saying=function()
		if Ask.q then return end
		Ask.show({word="GIVE UP?",lines={"You leave the tournament and lose your place","You can enter again whenever you like"},yes="Stay",no="Leave",brush="duels",him=true},{})
	end
	self.saying()
end
-- The settings: his own, moved for real while he is there. Nobody is told that he wants to be left alone, no line leaves.
function Tour:tunes()
	local panel=self.ui.settings
	if not panel then return end
	local me=Players.LocalPlayer
	local was={send=panel.send,lobby=panel.lobby,calm=panel:calmed(),values={}}
	for kind,name in require(script.Parent.SettingsPanel).ATTRIBUTE do was.values[kind]={me:GetAttribute(name)} end
	self.tuning=was
	local alone={dnd=false}
	function alone:send(q) if q.op=="dnd" then self.dnd=q.on end end
	panel.send=function() end
	panel.lobby=function() return alone end
	self.saying=function() if not panel:shown() and not self.ui:controlsShown() then panel:show("KONOHA") end end
	self.saying()
end
function Tour:tuned()
	self.saying=nil
	local panel,was=self.ui.settings,self.tuning
	self.tuning=nil
	if not (panel and was) then return end
	if self.ui:controlsShown() then self.ui:toggleControls() end
	if panel:shown() then panel:hide() end
	panel.send,panel.lobby=was.send,was.lobby
	if panel:calmed()~=was.calm then panel:calm(was.calm) end
	local me=Players.LocalPlayer
	for kind,name in require(script.Parent.SettingsPanel).ATTRIBUTE do
		local v=was.values[kind][1]
		if me:GetAttribute(name)~=v then panel:put(kind,v or 1);me:SetAttribute(name,v) end
	end
end
-- A thief before him: one of those of the streets, with an offer of his own. Answered, or once his stroke is burnt, he comes back.
Tour.THIEF={name="SLY TANUKI",ask=80,win=60,lose=120,ryo=1240,seconds=8}
function Tour:robbed()
	local hub=self.hub()
	local panel=hub and hub.racketPanel
	if not panel then return end
	self.robs=self.robs or panel.send
	panel.send=function() end
	local r=table.clone(Tour.THIEF)
	pcall(function() for _,e in require(script.Parent.KonohaRogueFX).live do r.id=e.key end end)
	self.saying=function()
		local page=panel.leaf
		if not panel:shown() and not (page and page:holds()) then panel:show(r) end
	end
	self.saying()
end
function Tour:spared()
	self.saying=nil
	local hub=self.hub()
	local panel=hub and hub.racketPanel
	if panel then panel:hide();panel.send=self.robs or panel.send;self.robs=nil end
end
-- The first choice, as a new player has it: the village's own masters, where they stand; the server's yes is said here.
function Tour:admires()
	local hub=self.hub()
	if not hub then return end
	hub.anyPanel=nil;hub:apply()
	local Map,View,Masters=require(Shared.HubMap),require(Shared.MastersView),require(Shared.Masters)
	local order={}
	for id in Map.Welcome do table.insert(order,id) end
	table.sort(order,function(a,b) return Map.Welcome[a].at.X<Map.Welcome[b].at.X end)
	local function new() return {state="ready",needStarter=true,owned={},mastery={},trees={}} end
	local theirs=new()
	local page=require(script.Parent.ModelInk).new({
		order=function() return order end,
		model=function(id) return require(script.Parent.PageCast).master(id) end,
		card=function(id) return View.card(theirs,id) end,
		act=function(id)
			if not theirs.needStarter then return end
			task.delay(.6,function() theirs={state="ready",needStarter=false,starter=id,selected=id,owned={[id]=true},mastery={[id]=0},trees={[id]={points=0,free=0,unlocked={},active={}}}} end)
		end,
		wants=function() return theirs.needStarter end,free=function() return true end,
		place=function(id) return Map.Masters[id] and Map.Masters[id].place end,
		later=#Masters.Kits-#Masters.Starters,changed=function() end,
	})
	self.admire=page
	self.saying=function() if not page:holds() then theirs=new();page:show(order[1]) end end
	self.saying()
end
function Tour:admired()
	self.saying=nil
	if self.admire then self.admire:hide(true);self.admire.gui:Destroy();self.admire=nil end
end
-- (pure) What the game would answer to one of the techniques' page's asks: his fighters after it.
function Tour.taught(kits:any,action:string,q:any):any
	local out=table.clone(kits)
	local function without(list,id) local i=table.find(list,id);if i then table.remove(list,i) end end
	if action=="NinjaLearn" or action=="NinjaSet" then
		local Ninja=require(Shared.NinjaTree)
		local r={learned=table.clone(kits.arts.learned),active=table.clone(kits.arts.active)}
		pcall(function() if action=="NinjaLearn" then Ninja.learn(r,q.node,Tour.ARTS) else Ninja.set(r,q.node,q.on) end end)
		out.arts=r;out.ninja=Ninja.view(r,Tour.ARTS)
		return out
	end
	local Trees=require(Shared.SkillTrees)
	local tree=table.clone(kits.trees[q.player])
	tree.unlocked,tree.active=table.clone(tree.unlocked),table.clone(tree.active)
	local node=nil;for _,n in Trees[q.player].Nodes do if n.Id==q.node then node=n end end
	if not node then return out end
	if action=="LearnNode" and not table.find(tree.unlocked,node.Id) and tree.free>=node.Cost then table.insert(tree.unlocked,node.Id);tree.free-=node.Cost end
	without(tree.active,node.Id)
	if action=="LearnNode" or q.on then
		for _,n in Trees[q.player].Nodes do if node.Exclusive and n.Exclusive==node.Exclusive then without(tree.active,n.Id) end end
		table.insert(tree.active,node.Id)
	end
	out.trees=table.clone(kits.trees);out.trees[q.player]=tree
	return out
end
-- (pure) The server's answer to what he buys or puts on at the tour's market: a new view of his profile.
function Tour.sold(kits,action:string,id:string):any
	local item=require(Shared.Shop).item(id)
	local out=table.clone(kits)
	local style={owned=table.clone(kits.style.owned),equipped=table.clone(kits.style.equipped)}
	out.style=style
	if not item then return out end
	if action=="BuyItem" and item.ryo and not style.owned[id] and out.ryo>=item.ryo then style.owned[id]=true;out.ryo-=item.ryo
	elseif action=="EquipItem" and (item.base or style.owned[id]) then style.equipped[item.slot]=id end
	return out
end
Tour.PURSE=2400 -- his Ryō there
function Tour:buys()
	local panel=self.ui.shopPanel
	if not panel then return end
	local function new() return {state="ready",ryo=Tour.PURSE,style={owned={},equipped={}}} end
	local kits=new()
	self.sells={send=panel.send}
	panel.send=function(action,q) task.delay(.4,function() kits=Tour.sold(kits,action,q.item);if self.sells and panel:shown() then panel:refresh(kits) end end) end
	-- (he leaves it: it opens again, with all of his Ryō)
	self.saying=function() if not panel:shown() then kits=new();panel:show(kits,"OUTFIT","market","TopHaori") end end
	self.saying()
end
function Tour:bought()
	self.saying=nil
	local q,panel=self.sells,self.ui.shopPanel
	self.sells=nil
	if panel and q then panel:hide();panel.send=q.send end
end
-- (pure) The server's answer to what he asks for at the tour's shop. `ids`: {[product]={"ryo",n} or {"item",id} or {"kit",id}}.
function Tour.given(kits:any,action:string,q:any,ids:any):any
	local out=table.clone(kits)
	local what=if action=="BuyRobux" then ids[q.product] elseif action=="BuyKit" then {"kit",q.player} elseif action=="BuyPass" then {"pass",q.pass} else nil
	if what and what[1]=="ryo" then out.ryo+=what[2]
	elseif what and what[1]=="kit" then out.owned=table.clone(kits.owned);out.owned[what[2]]=true
	elseif what and what[1]=="pass" then if what[2]=="VIP" then out.vip=true else out.boost=true end
	elseif what or action=="EquipItem" then
		out.style={owned=table.clone(kits.style.owned),equipped=table.clone(kits.style.equipped)}
		if what then out.style.owned[what[2]]=true else out.style.equipped[require(Shared.Shop).item(q.item).slot]=q.item end
	end
	return out
end
function Tour:trades()
	local panel=self.ui.shopPanel
	if not panel then return end
	local Config,Price,Masters=require(Shared.Config),require(script.Parent.RobuxPrice),require(Shared.Masters)
	local S,G=Config.Shop,Config.Progression
	self.trade={send=panel.send,tree=panel.onTree,words=Price.words,shop={Products=S.Products,RyoPacks=S.RyoPacks,Passes=S.Passes},kits=G.Products,pass=G.MasteryPass}
	local ids,n={},0
	local function put(what) n+=1;ids[n]=what;return n end
	S.Products={};for k in self.trade.shop.Products do S.Products[k]=put({"item",k}) end
	for _,item in require(Shared.Shop).Items do if item.robux and ids[S.Products[item.robux] or 0] then ids[S.Products[item.robux]]={"item",item.id} end end
	S.RyoPacks={};for i,p in self.trade.shop.RyoPacks do S.RyoPacks[i]={amount=p.amount,product=put({"ryo",p.amount})} end
	S.Passes={VIP=put({"pass","VIP"})};G.MasteryPass=put({"pass","MasteryPass"});G.Products={};for _,id in Masters.Kits do G.Products[id]=put({"kit",id}) end
	Price.words=function() return "000 Robux" end
	local function new() return {state="ready",ryo=1240,owned={[self.kit]=true},mastery={[self.kit]=560},masters={},trees={},style={owned={},equipped={}}} end
	local kits=new()
	panel.onTree=function() end
	panel.send=function(action,q) task.delay(.5,function()
		if not self.trade or not panel:shown() then return end
		if action=="RedeemCode" then panel.codeNotice={text="CODE NOT FOUND",ok=false};panel:heard() return end
		kits=Tour.given(kits,action,q,ids);panel:refresh(kits)
	end) end
	self.saying=function() if not panel:shown() then kits=new();panel:show(kits,"RYŌ","shop") end end
	self.saying()
end
function Tour:traded()
	self.saying=nil
	local q,panel=self.trade,self.ui.shopPanel
	self.trade=nil
	if not (panel and q) then return end
	local Config=require(Shared.Config)
	panel:hide();panel.send,panel.onTree=q.send,q.tree
	for k,v in q.shop do Config.Shop[k]=v end
	Config.Progression.Products,Config.Progression.MasteryPass=q.kits,q.pass
	require(script.Parent.RobuxPrice).words=q.words
end
Tour.ARTS=44 -- his ninja points there
function Tour:trains()
	local hub=self.hub()
	if not hub then return end
	local ui=self.ui
	local Trees,Ninja=require(Shared.SkillTrees),require(Shared.NinjaTree)
	if not ui.dojo then ui.dojo=require(script.Parent.DojoInk).new(ui.gui,hub.send,{}) end
	local page=ui.dojo
	local function new()
		local kits={state="ready",owned={},trees={},mastery={},arts={learned={"NatureLightning","WallRunner"},active={"NatureLightning","WallRunner"}}}
		-- (his, half way: his first techniques, one improvement in three)
		for _,id in {self.kit,if self.kit=="Copycat" then "Legion" else "Copycat"} do
			local mine={}
			for i,n in Trees[id].Nodes do if (n.Item and (n.Tier or 1)<3) or (not n.Item and (n.Tier or 1)<2 and i%3==0) then table.insert(mine,n.Id) end end
			kits.owned[id]=true;kits.trees[id]={points=60,free=24,mastery=820,unlocked=mine,active=table.clone(mine)}
		end
		kits.ninja=Ninja.view(kits.arts,Tour.ARTS)
		return kits
	end
	local kits=new()
	self.trainsWith={send=page.send,hide=page.onHide}
	page.onHide=nil
	page.send=function(action,q) task.delay(.35,function() kits=Tour.taught(kits,action,q);page:refresh(kits) end) end
	self.saying=function() if not page:shown() and not page.leaving then kits=new();page:openAt(self.kit,kits) end end
	self.saying()
end
function Tour:trained()
	self.saying=nil
	local q,page=self.trainsWith,self.ui.dojo
	self.trainsWith=nil
	if page and q then page.onHide=nil;page:close();page.send,page.onHide=q.send,q.hide end
end
-- The first screen as he comes in: the village built again in LOAD seconds, then it lifts; and once more.
Tour.LOAD=7
function Tour:loading()
	local pages=Players.LocalPlayer:WaitForChild("PlayerGui")
	-- (it is over everything, the click for the next one too)
	self.cover.DisplayOrder=1001
	local o,t0,gone=nil,0,nil
	self.saying=function()
		local t=os.clock()-t0
		if o and pages:FindFirstChild("NinjaDuelCurtain") then
			o.progress=math.min(1,t/Tour.LOAD);if t>=Tour.LOAD then o.loading=false end
			gone=nil;return
		end
		gone=gone or os.clock()
		if o and os.clock()-gone<1 then return end
		o={loading=true,progress=0};t0=os.clock();gone=nil
		require(script.Parent.Curtain).start(pages,o)
	end
	self.saying()
end
function Tour:loaded()
	self.saying=nil;self.cover.DisplayOrder=111
	local pages=Players.LocalPlayer:WaitForChild("PlayerGui")
	for _,name in {"NinjaDuelCurtain","NinjaDuelCurtainGlass"} do local g=pages:FindFirstChild(name);if g then g:Destroy() end end
end
-- The word at the gate, which he hears once: again and again here, and nobody is told that he heard it.
function Tour:talks()
	local hub=self.hub()
	local s=hub and hub.story
	if not s then return end
	hub.anyPanel=nil;hub:apply()
	self.story={s=s,send=s.send,done=s.done,hide=s.onHide}
	s.send=function() end;s.onHide=function() hub:apply() end
	local free=-1
	self.saying=function()
		local now=os.clock()
		if s:shown() or s:holds() then free=now return end
		if now-free<.7 then return end
		free=now
		s:play("invitation");hub:apply()
	end
	self.saying()
end
function Tour:talked()
	self.saying=nil
	local q,hub=self.story,self.hub()
	self.story=nil
	if q then
		q.s.onHide=nil
		q.s:close();q.s.root.Visible=false
		q.s.send,q.s.done,q.s.onHide,q.s.id=q.send,q.done,q.hide,nil
	end
	if hub then hub.anyPanel=function() return true end;hub:apply() end
end
function Tour:hushed()
	self.saying=nil
	pcall(function() require(script.Parent.PageAsk).close() end)
	pcall(function() require(script.Parent.InviteInk).tell(nil) end)
	pcall(function() require(script.Parent.Say).clear() end)
	local hub=self.hub()
	if hub then hub.anyPanel=function() return true end;hub:apply() end
end
-- The village's own screen while he walks, and what it tells (Client/GainFX), held until he goes on.
function Tour:tell(show)
	local hub=self.hub()
	local g=hub and hub.gains
	if not g then return end
	hub.anyPanel=nil;hub:apply()
	self.gains={g=g,queue=g.queue,picture=g.picture}
	g.queue={}
	local now=table.clone(g.picture or {});now.kit=self.kit;now.free=math.max(now.free or 0,20);now.ryo=math.max(now.ryo or 0,1280);now.mastery=math.max(now.mastery or 0,560);now.level=math.max(now.level or 0,7)
	g.picture=now
	show(g,now)
	-- (nothing of his own meanwhile, and what is there does not leave by itself)
	g.newsToken=nil;g.busyUntil=math.huge
end
function Tour:hold()
	local d=self.gains and self.gains.g.drawn
	if not d then return end
	local from=os.clock()-2
	if d.p then d.p.t0=math.max(d.p.t0,from) end
	if d.strip.Visible and d.t1 then d.t1=math.max(d.t1,from) end
	if d.level then d.level.t0=math.max(d.level.t0,from) end
end
function Tour:told()
	local q,hub=self.gains,self.hub()
	self.gains=nil
	if q then
		q.g.queue=q.queue;q.g.picture=q.picture;q.g.busyUntil=0;q.g.momentUntil=nil;q.g.showing=nil
		if q.g.drawn then q.g.drawn:hush() end
	end
	if hub then hub.anyPanel=function() return true end;hub:apply() end
end

-- ------------------------------------------------------------------ on, off
-- Someone of the village to stand for the other: the nearest whole body that is nobody's.
function Tour.someone():Model?
	local me=Players.LocalPlayer and Players.LocalPlayer.Character
	local here=me and me:FindFirstChild("HumanoidRootPart")
	local best,far=nil,math.huge
	for _,h in workspace:GetDescendants() do
		local m=h:IsA("Humanoid") and h.Parent or nil
		if m and m~=me and m:IsA("Model") and m:FindFirstChild("Head") and m:FindFirstChild("UpperTorso") and not Players:GetPlayerFromCharacter(m) then
			local r=m:FindFirstChild("HumanoidRootPart")
			local d=if r and here then (r.Position-here.Position).Magnitude else 1e6
			if d<far then best,far=m,d end
		end
	end
	return best
end
function Tour:on():boolean return self.at~=nil end
-- The screen `i`, from its first instant.
function Tour:play(i:number)
	self:shut()
	local s=Tour.SCREENS[i]
	if not s then self:stop() return end
	self.at=i
	self.epoch=(self.epoch or 9000)+1;self.began=self.now();self.t0=os.clock();self.next=0
	if s.open then
		-- (nothing of a fight behind it)
		self.UI.render(self.ui,self.lobby())
		s.open(self)
	elseif s.before then
		-- (an end comes after a fight: its last state first)
		local h,b=self.me(),self.other({});b.health=b.maxHealth*.1
		self.UI.render(self.ui,Tour.duel(h,b,{epoch=self.epoch,round=3,wins={human=1,bot=1}}))
	end
	self.say(string.format("%d/%d   %s   ·   clic : la suite   ·   Retour arrière : le village",i,#Tour.SCREENS,Tour.keyed(s.say)))
	self:number()
end
-- (pure) « {Q} »: the key the game calls Q, by the letter his keyboard prints on it (an A, on a French one).
function Tour.keyed(text:string):string return (string.gsub(text,"{(%u)}",require(Shared.Controls).cap)) end
-- Which one it is, as long as it is there: in the row of Roblox's own buttons, where the pages leave nothing.
function Tour:number()
	local n=self.cover:FindFirstChild("Number")
	if not n then return end
	local view=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
	n.Visible=view~=nil and view.Y>=560
	n.Text=string.format("%d / %d",self.at,#Tour.SCREENS)
	n.Position=UDim2.fromOffset(require(script.Parent.PageKit).bar()+12,14)
end
function Tour:shut()
	local s=self.at and Tour.SCREENS[self.at]
	if s and s.shut then pcall(s.shut,self) end
end
-- A frame of it: the state at the server's pace, the two bodies every frame.
function Tour:step()
	local s=self.at and Tour.SCREENS[self.at]
	if self.gains then self:hold() end
	if self.saying then self.saying() end
	if not s or not s.at then return end
	local t=os.clock()-self.t0
	if t>=self.next then
		self.next=t+Tour.TICK
		self.data=s.at(t,self);self.data.epoch=self.epoch;self.data.touch=self.touch()
		self.UI.render(self.ui,self.data)
	end
	self.UI.faceCams(self.ui,self.data,Players.LocalPlayer.Character,self.foe)
end
function Tour:start()
	if self.at then return end
	local hub=self.hub()
	if not hub or not hub.active then self.say("La visite des écrans se fait dans le village");return end
	local ui=self.ui
	self.kits=hub.kits
	self.kit=(hub.kits and hub.kits.selected) or "Lion"
	self.name=Players.LocalPlayer.DisplayName
	self.foe=Tour.someone()
	-- (what the server says waits; a real duel ends the tour)
	self.missed=nil
	ui.render=function(u,data)
		if data.phase=="Duel" or data.phase=="Result" then self:stop();u:render(data) else self.missed=data end
	end
	ui.faceCams=function() end
	-- the village waits as it does behind a page
	hub.anyPanel=function() return true end
	pcall(hub.closePanels,hub);pcall(hub.hideCard,hub);pcall(hub.toggleMenu,hub,false);hub:apply()
	for _,make in {"fightScreen","endScreen","openScreen"} do pcall(ui[make],ui) end
	-- (« I know how to fight » : said here, the server is told nothing)
	local lesson=ui.fight and ui.fight.lesson
	self.lesson=lesson and {of=lesson,send=lesson.send};if lesson then lesson.send=nil end
	self.cover.Enabled=true
	self:play(1)
end
function Tour:stop()
	if not self.at then return end
	self:shut();self.at=nil
	local ui,hub=self.ui,self.hub()
	ui.render=nil;ui.faceCams=nil
	if self.lesson then self.lesson.of.send=self.lesson.send;self.lesson=nil end
	self.cover.Enabled=false
	self.UI.render(ui,self.missed or self.lobby())
	if hub then hub.anyPanel=nil;hub:apply() end
	self.say("Le village")
end
function Tour:press() if self.at then self:play(self.at+1) else self:start() end end

-- `ctx`: Client/DevClient's. `say(text)`: Client/DevPages's line.
function Tour.install(ctx,say)
	local self=setmetatable({ui=ctx.ui,hub=function() return ctx.hub and ctx.hub() or nil end,say=say},{__index=Tour})
	self.UI=require(script.Parent.UI)
	self.now=function() return self.UI.serverNow() end
	self.touch=function() return ctx.input~=nil and ctx.input.touch==true end
	self.lobby=function() return self.ui.lastLobby or {phase="Selection",epoch=0} end
	self.me=function() return Tour.plate(self.kit,{id="PlayerFighter",who=Text.upper(self.name)}) end
	self.other=function(extra) local d=Tour.plate("Mirage",{id="AIFighter",who="THE WANDERER"});for k,v in extra or {} do d[k]=v end;return d end
	local UIS=game:GetService("UserInputService")
	local cover=Instance.new("ScreenGui");cover.Name="NinjaDuelDevTour";cover.ResetOnSpawn=false;cover.DisplayOrder=111;cover.IgnoreGuiInset=true;cover.Enabled=false
	cover:SetAttribute("CleanKeep",true)
	local b=Instance.new("TextButton");b.Name="Next";b.Text="";b.BackgroundTransparency=1;b.AutoButtonColor=false;b.Modal=true;b.Size=UDim2.fromScale(1,1);b.Parent=cover
	b.Activated:Connect(function() self:press() end)
	local n=Instance.new("TextLabel");n.Name="Number";n.ZIndex=2;n.Size=UDim2.fromOffset(64,24);n.BackgroundColor3=Color3.fromRGB(20,24,30);n.BackgroundTransparency=.15;n.BorderSizePixel=0
	n.TextColor3=Color3.new(1,1,1);n.TextSize=14;n.Font=Enum.Font.GothamBold;n.Parent=cover
	cover.Parent=Players.LocalPlayer:WaitForChild("PlayerGui")
	self.cover=cover
	-- (Studio: tools/studio/probes/screens.luau goes through them by itself and measures each)
	self.count=#Tour.SCREENS
	self.name_=function(i) return Tour.SCREENS[i] and Tour.SCREENS[i].name end
	pcall(function() shared.NdTour=self end)
	UIS.InputBegan:Connect(function(key,processed)
		local shift=UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift)
		local ours=key.KeyCode==Enum.KeyCode.F3 or (key.KeyCode==Enum.KeyCode.U and not processed)
		if ours and shift then self:press()
		-- (the same screen again, once the switch has turned: Client/DevPages)
		elseif ours and self.at then local i=self.at;task.delay(.1,function() if self.at==i then self:play(i) end end)
		-- (not while he writes: a code, a line to us)
		elseif key.KeyCode==Enum.KeyCode.Backspace and self.at and not processed then self:stop() end
	end)
	game:GetService("RunService").RenderStepped:Connect(function() if self.at then local ok,err=pcall(self.step,self);if not ok then warn("[DevTour] "..tostring(err));self:stop() end end end)
	return self
end
return Tour
