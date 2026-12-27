-- (DEV 26/12, after the DESIGN's V7: docs/design/systeme/maquettes/a-integrer/combat*.svg and mesures.json) The
-- fight's screen in the menu's language, behind the same switch (PageKit.enabled("fight")):
--   above    his head, live, one of our faces on it (calm, focus, hurt…), his name, his life in one stroke of the
--            brush, his chakra, his two substitutions; the same for the other, turned to him; the score between them
--   below    a seal of ink for each technique: full when it is ready, it fills again from the foot, the seconds left
--            over it and nowhere else; its price goes out when he cannot pay it. The ultimate, whose ink turns once
--            it is ready; it says why it does not go.
--            On a phone they are the buttons themselves, in the arc of the mock-up: Client/FightTouch, with these seals.
-- Every place, size and colour is the mock-up's (a computer 1600 x 900, a phone 844 x 390). What the game has and the
-- mock-up has not, or the other way, is written where it is done, and in the DESIGN's box (SINCE_LAST_CLAUDE, 26/12).
-- Client/UI goes on drawing the screen before it, unseen (`attic`): its rules stay the rules, this reads what they
-- decided (which card shows, on a phone, in a lesson, bare-handed, in a match he watches). F3 brings it back.
-- Presentation only.
local RunService=game:GetService("RunService")
local Players=game:GetService("Players")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Controls=require(Shared.Controls)
local Text=require(Shared.Text)
local Style=require(Shared.CatalogStyle)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local C=I.C
local F={}
F.__index=F

-- ------------------------------------------------------------------ the mock-up's places
-- A side, from its own edge of the screen: x, y, width, height; a line of words: x, its baseline, its size.
F.SIDE={wash={96,20,560,112},disc={8,6,178,178},face={97,14,178,166},name={196,49,24},life={188,58,430,30},chakra={190,94,270,13},subs={478,90,26,32},under={196,130,15.5}}
F.MID={z=92,top=14,score=40,round=17,roundAt=128,phone=11/.52} -- (phone: the round's words are not cut as much as the rest)
F.SEAL={z=104,step=130,edge=38,up=158,name=16.5}
-- The mock-up gives the size of a letter (its em); a TextSize is the height of a line. Inter's line is 1.21 em, its
-- baseline .969 em under the line's top (read in the font's own tables).
F.EM,F.BASE=1.21,.969
F.ULT={z=138,gap=180,up=184}
-- (on a phone the mock-up's own « hits » goes under the techniques' arc: there it stands on his side, free of buttons)
F.HITS={x=.72,y=.30,phone=.155,cap=120,edge=8,word=44,wordAt=104,turn=-6,from=3}
F.AROUND=8 -- the night line around the combo's number: the number again, that many times round it
F.PHONE=.52 -- a phone's side is the computer's, this much smaller (at 844 x 390)
F.GOOD,F.LOW,F.LOST=Color3.fromHex("#5BC07A"),Color3.fromHex("#F0A63C"),C.ivory
F.CHAKRA,F.DROP,F.PRICE,F.OFF=Color3.fromHex("#6FB1F5"),Color3.fromHex("#8FC1F7"),Color3.fromHex("#BFDCFB"),Color3.fromHex("#8C99C8")
F.WELL,F.BACK,F.DIM=Color3.fromHex("#0C1020"),Color3.fromHex("#3B549F"),Color3.fromHex("#B9C3E4")
F.RIVAL=Color3.fromHex("#5A2B3A")
F.LOWLIFE=.35
F.STRUCK=.35 -- s his face says the blow
F.FACES={"calm","focus","hurt","tired","smug","rage","wow","shut","joy"}
F.RIM=6 -- px of the drawing: how far the frame he bought for his face stands out of his disc
F.DRAWN={"disc","stroke","duel_life","duel_life_r","signs","sp_shop"}

-- ------------------------------------------------------------------ pure
-- The mock-up's pixels on this screen, and whether it is a phone's.
function F.scale(x:number,y:number):(number,boolean)
	if y<560 and x>y then return F.PHONE*math.min(x/844,y/390),true end
	return math.clamp(math.min(x/1600,y/900),.5,2.4),false
end
-- Where the plates end, from the top of the screen (px).
function F.foot(x:number,y:number):number return (F.SIDE.disc[2]+F.SIDE.disc[4])*(F.scale(x,y)) end
-- How much each side gives up for Roblox's own buttons (`left`, in the mock-up's pixels: there are none on the
-- mock-up), the score staying in the middle of the screen: nothing when there is room.
function F.cut(width:number,left:number):number
	local far=F.SIDE.wash[1]+F.SIDE.wash[3]
	return math.clamp(far-(width/2-left-F.MID.z/2-12),0,230)
end
-- Where the seals stand, from the right edge of the screen (their left side): the techniques, then the ultimate.
function F.row(n:number):({number},number)
	local out={}
	for i=1,n do out[i]=F.SEAL.edge+F.SEAL.z+(n-i)*F.SEAL.step end
	return out,(if n>0 then out[1] else F.SEAL.edge+F.SEAL.z-F.SEAL.step)+F.ULT.gap
end
-- What a technique is, in our signs (the mock-up's rule: its nature, else what it does).
F.SIGNS={
	PhoenixFlower="fire",Chidori="lightning",WireTrap="kunai",FireBloom="fire",Soshuha="kunai",WindmillBlades="kunai",SharinganCounter="guard",SharinganCopy="eye",
	ShadowClone="clone",CloneRasengan="wind",MassShadowClone="clone",NarutoRendan="strike",CloneAmbush="clone",HiddenFuma="kunai",SummonGamakichi="heavy",CloneThrow="dash",
	SandShuriken="kunai",SandCoffin="sand",DesertWave="sand",SandArmor="guard",ShukakuArm="strike",SandSpikes="earth",Quicksand="sand",ThirdEye="eye",SandClone="clone",
	LeafGreatWhirlwind="wind",PrimaryLotus="heavy",RemoveWeights="run",DynamicEntry="dash",Nunchaku="strike",DancingLeafShadow="jump",DrunkenFist="strike",GorikiSenpu="heavy",
	VacuumPalm="wind",SixtyFourPalms="strike",Rotation="guard",ByakuganSight="eye",Hasangeki="heavy",LegPoints="strike",GentleCounter="guard",TrigramField="lock",
	NeedleFan="kunai",MirageCast="eye",Read="guard",CrowGenjutsu="wind",ExplodingClone="clone",SharinganParalysis="eye",PhoenixSageFire="fire",
	WaterDragon="water",LightningBlade="lightning",TrackingFang="run",LightningCut="lightning",EarthWall="earth",EarthHeadhunter="earth",EarthDragon="earth",WhiteChakraSabre="kunai",
	MarkedBlade="kunai",LightningStrike="lightning",Flashstep="dash",WindCut="wind",BurstStrike="wind",SealingTrap="pin",SpaceTimeBarrier="guard",FlyingThunderTwo="dash",
	GreatGust="wind",Kamaitachi="wind",Cyclone="wind",ProtectiveTrigrams="guard",TwinLionFists="strike",
}
F.ULTIMATE={Lion="lightning",Legion="wind",Sand="sand",Leaf="heavy",GentleFist="strike",Mirage="fire",Copycat="lightning",Flashstep="wind"}
F.CHAKRA_SIGNS={light="strike",heavy="heavy",leap="jump",dash="dash",tool="kunai"}
function F.sign(id:string?):string return F.SIGNS[id or ""] or "techniques" end
-- The face his moment calls for (the DESIGN's list, INDEX § 4; the K.O., the win and the broken guard are added).
function F.mood(a,outcome:string?,struck:boolean?):string
	if type(a)~="table" then return "calm" end
	if outcome=="won" then return "joy" end
	if (a.health or 1)<=0 or outcome=="lost" then return "shut" end
	if a.ultClip and a.state~="Neutral" and not a.reaction then return "rage" end
	if struck then return "hurt" end
	if a.state=="Stunned" or a.guardBroken then return "wow" end
	if a.state=="Guarding" then return "focus" end
	if (a.health or 1)<=(a.maxHealth or 1)*.25 then return "tired" end
	if a.ultimateReady then return "smug" end
	if (a.awaken or 0)>0 then return "rage" end
	return "calm"
end
-- How full a seal is (1: ready); `whole`: the longest wait seen for it.
function F.full(left:number,whole:number?):number
	if left<=0 then return 1 end
	return 1-math.clamp(left/math.max(whole or left,left,.1),0,1)
end
-- Small letters, ours alone (string.lower follows the player's locale: Shared/Text).
local LONG={["Ā"]="ā",["Ē"]="ē",["Ī"]="ī",["Ō"]="ō",["Ū"]="ū"}
local function low(t)
	return (string.gsub(string.gsub(t,"[A-Z]",function(c) return string.char(string.byte(c)+32) end),utf8.charpattern,LONG))
end
-- (27/12, the DESIGN's run: « “again! Right now! ») its first letter, past the quote or the bracket that opens it
local OPENS={["“"]=true,["”"]=true,["‘"]=true,["’"]=true,["«"]=true,["("]=true,['"']=true,["'"]=true}
local function up(w)
	local at=1
	while at<=#w do
		local n=utf8.offset(w,2,at) or #w+1
		if not OPENS[string.sub(w,at,n-1)] then return string.sub(w,1,at-1)..Text.upper(string.sub(w,at,n-1))..string.sub(w,n) end
		at=n
	end
	return w
end
-- A line of the fight in sentence case, its keys left as they are written on them.
local KEYS={LMB=true,RMB=true,MMB=true,SPACE=true,SHIFT=true,CTRL=true,TAB=true,ALT=true,ESC=true,["D-PAD"]=true,OPTIONS=true,TOUCHPAD=true,["K.O."]=true}
function F.line(t:string?):string
	if type(t)~="string" or t=="" then return "" end
	-- (what stands alone before a dash is the key, or the phone's button: as it is written on it)
	local key,rest=string.match(t,"^(%S+) — (.+)$")
	if key then return if key==rest then F.line(rest) else key.." — "..F.line(rest) end
	local first=true
	return (string.gsub(t,"[^%s]+",function(w)
		if w=="•" or w=="—" or w=="–" or w==":" then first=true;return w end
		local bare=string.gsub(w,"[%p]+$","")
		-- (a key: one letter or sign, a named one, R1 L2, a sign of a pad; « A » before a word is a word)
		if KEYS[w] or KEYS[bare] or string.find(w,"^[LR]%d") or string.find(bare,"^%d+$") or (utf8.len(w)==1 and w~="A") then first=false;return w end
		local out=if Text.upper(w)==w then low(w) else w
		if first then out=up(out) end
		first=string.find(w,"[%.!%?:]$")~=nil
		return out
	end))
end
-- The screens before these shout; what is a name keeps its capitals. (« THE FATED GENIUS », « RYŌ », « FASTER LOTUS »)
function F.named(t:string?):string return require(script.Parent.PageMenu).words(t) end
-- (27/12) (pure) A real player's name as he writes it himself (the bars' are in capitals): his own (`me`), or the one he
-- fights; nil: one of the village's.
function F.written(actor,data,me:string?):string?
	local who=actor and actor.who
	if type(who)~="string" then return nil end
	for _,name in {me or false,data and data.online and data.online.opponent or false} do if type(name)=="string" and Text.upper(name)==who then return name end end
	return nil
end
local words=F.named
local proper
local function names()
	if proper then return proper end
	proper={}
	local function add(name) if type(name)=="string" and #name>2 then local cap=Text.upper(name);if cap~=name then proper[cap]=name end end end
	pcall(function()
		local Kit=require(Shared.KitTexts)
		for _,id in require(Shared.BetaRoster) do add(words(Kit.name(id))) end
	end)
	-- (27/12: « Naruto uzumaki rendan ») a technique is a name too
	pcall(function()
		local Fighters=require(Shared.Fighters)
		for _,id in require(Shared.BetaRoster) do
			for _,list in {Fighters[id].Techniques or {},Fighters[id].SealJutsu or {}} do for _,t in list do add(t.Name);add(t.CardName) end end
		end
		add("Naruto Rendan") -- (as its cue says it: Server/Legion)
	end)
	pcall(function() for _,list in require(Shared.Ranked).Ranks do local n=list.name;proper[n]=string.sub(n,1,1)..string.lower(string.sub(n,2)) end end)
	proper["RYŌ"]="Ryō";proper["KONOHA"]="Konoha"
	-- (27/12, his last word after the final: « The ōtsutsuki: »)
	proper["THE ŌTSUTSUKI"]="The Ōtsutsuki";proper["ŌTSUTSUKI"]="Ōtsutsuki"
	-- (as his plate says it in the fight)
	proper["FOREST BANDIT"]="Forest Bandit";proper["ROGUE NINJA"]="Rogue Ninja"
	return proper
end
local said,saidMany={},0
-- `more`: names this line may hold ({[in capitals]=as written}).
function F.plain(t:string?,more):string
	if type(t)~="string" or t=="" then return "" end
	if said[t] then return said[t] end
	local s=string.gsub(t,"<[^>]+>","")
	local out=F.line(s)
	-- each name back in its own letters (the longest first: « THE » alone is no name)
	local list={}
	for _,from in {names(),more or {}} do for cap,name in from do
		-- (some names are written in capitals everywhere: « PUSH-UPS »)
		if #cap>2 and string.find(s,cap,1,true) then table.insert(list,{cap,if name==cap then words(cap) else name}) end
	end end
	table.sort(list,function(a,b) return #a[1]>#b[1] end)
	for _,p in list do
		local from=1
		while true do
			local a,b=string.find(s,p[1],from,true)
			if not a then break end
			-- (F.line keeps each letter's length: the same place in both; « Learned from the Loudmouth »: a name's own
			-- THE follows its place in the sentence)
			local name=if string.sub(p[2],1,4)=="The " then string.sub(out,a,a)..string.sub(p[2],2) else p[2]
			out=string.sub(out,1,a-1)..name..string.sub(out,b+1)
			from=b+1
		end
	end
	out=string.gsub(out,"  •  ",", ")
	-- (a line that counts seconds is never the same twice)
	saidMany+=1;if saidMany>400 then said={};saidMany=1 end
	said[t]=out
	return out
end
-- The rounds: his, then the other's; nil when one is enough (nothing to count).
function F.score(wins,toWin:number?):string?
	if (toWin or 1)<=1 then return nil end
	return string.format("%d–%d",wins and wins.human or 0,wins and wins.bot or 0)
end
-- What is written under his chakra: only what changes the fight. -> the words, whether they are his awakening's.
function F.under(a,awakening:string?,clones:number?):(string,boolean)
	local out={}
	if awakening and awakening~="" then
		-- (« BYAKUGAN FULL FIELD  7.2s »: one space, and one before the seconds)
		local words=string.gsub(string.gsub(F.line(awakening),"%s%s+"," "),"(%d)s$","%1 s")
		table.insert(out,words)
	end
	if (a.sealed or 0)>0 then table.insert(out,string.format("Jutsu sealed %.1f s",a.sealed))
	elseif (a.chakraRegen or 1)<1 then table.insert(out,if a.tenketsuSevere then "Chakra almost sealed" else "Chakra slowed") end
	if (clones or 0)>0 then table.insert(out,(if clones==1 then "1 clone" else clones.." clones")) end
	return table.concat(out,", "),awakening~=nil and awakening~=""
end
-- What the ultimate says under it, and whether it is ready to go: {word, on}. `say`: Server/Ultimates.said.
function F.ready(level:number,ready:boolean?,say):(string,boolean)
	if ready and type(say)=="string" then return F.line(say),false end
	if ready then return "Ready",true end
	return math.floor(math.clamp(level,0,100)).."%",false
end
-- What a technique's seal shows. `t`: the server's view of it; `h`: his.
function F.tech(t,h,whole:number?)
	local sealed=(h.sealed or 0)>0
	local left=if sealed then math.max(h.sealed,t.remaining or 0) else (t.remaining or 0)
	local poor=(h.chakra or 0)<(t.cost or 0)
	local shut=t.locked==true
	local barred=t.condition==false
	-- (26/12, Server/LastJutsu) the round of one jutsu: the others are closed until it ends, his own once it is out
	local closed=t.closed==true
	return {left=left,part=F.full(left,whole),ready=left<=0 and not poor and not shut and not barred and not closed,poor=poor,shut=shut,closed=closed,
		why=if shut or closed or left>0 then nil elseif barred then (if t.requires=="Anchor" then "Needs a seal" elseif t.requires=="Target" then "Out of range" else "Not now") else nil}
end

-- ------------------------------------------------------------------ making
local function halo(label,thick,color)
	return K.make("UIStroke",label,{Color=color or C.night,Thickness=math.max(1,thick),LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
end
local HEAVY=Font.new("rbxassetid://12187365364",Enum.FontWeight.ExtraBold) -- (the mock-up's names and numbers: Inter 800)
local function line(parent,size,weight,color,props)
	local t=I.text(parent,"",size,if weight=="heavy" then "strong" else weight,color,props)
	if weight=="heavy" then t.FontFace=HEAVY end
	return t
end
local function resign(g,key)
	if g.Name==key then return end
	local S=require(script.Parent.InkArt).signs
	local at=S[key] or S.pin
	g.Name=key;g.ImageRectOffset=Vector2.new(at[1],at[2])
end
-- A drawing turned the other way: its own picture read from right to left.
local function mirror(g,w,h) g.ImageRectOffset=Vector2.new(w,0);g.ImageRectSize=Vector2.new(-w,h) end
-- A life's stroke cut at `part` of its length, from his own edge (the picture is 720 x 60).
local function cutLife(g,x,y,w,h,part,right)
	part=math.clamp(part,0,1)
	g.Visible=part>.001
	g.Size=UDim2.fromOffset(w*part,h)
	g.Position=if right then UDim2.new(1,-(x+w*part),0,y) else UDim2.fromOffset(x,y)
	g.ImageRectSize=Vector2.new(720*part,60)
	g.ImageRectOffset=Vector2.new(if right then 720*(1-part) else 0,0)
end

-- Its pictures made ahead, one a frame (it yields): none is looked for in the frame a duel begins, nor in the middle of
-- a blow. Client/UI asks for it while he walks.
function F.prepare()
	pcall(I.ready)
	for _,name in F.DRAWN do pcall(I.art,name);task.wait() end
	for _,mood in F.FACES do pcall(I.picture,"face_"..mood);task.wait() end
end
function F.new(ui)
	local self=setmetatable({ui=ui,on=false,seals={},struck={},clock=0},F)
	local root=K.make("Frame",ui.hud,{Name="FightHud",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false})
	self.root=root
	self.attic=K.make("Frame",ui.hud,{Name="Before",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false})
	self.mine=self:side(false);self.his=self:side(true)
	-- the score of the rounds in the middle (the mock-up has a clock there: a round has none in this game)
	local mid=K.make("Frame",root,{Name="Score",BackgroundTransparency=1,ZIndex=4})
	I.draw(mid,"disc",C.night,{Size=UDim2.fromScale(1,1),ImageTransparency=.08,ZIndex=1})
	self.tally=line(mid,40,"heavy",C.ivory,{AutomaticSize=Enum.AutomaticSize.None,Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=2})
	self.round=line(root,17,"strong",C.ivory,{Name="Round",AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0),ZIndex=4})
	self.roundHalo=halo(self.round,2.5)
	self.mid=mid
	for i=1,5 do self.seals[i]=F.seal(root,i) end
	self.ult=F.ultimate(root)
	-- the pad's second key, before the row
	self.chord=line(root,17,"strong",C.ivory,{Name="Chord",AnchorPoint=Vector2.new(0,1),ZIndex=6});halo(self.chord,2.5)
	-- where the keys are told, while he needs it (the mock-up has nothing there)
	self.help={key=F.key(root,C.ivory,C.ink),word=line(root,16.5,"strong",C.ivory,{Name="Help",Text="Controls",AnchorPoint=Vector2.new(0,.5),Visible=false,ZIndex=6})};self.help.key.cap.Visible=false
	self.help.halo=halo(self.help.word,2.5)
	-- his combo on the other
	local hits=K.make("Frame",root,{Name="Hits",BackgroundTransparency=1,Rotation=F.HITS.turn,Visible=false,ZIndex=5})
	self.hits={box=hits,shown=0,pop={x=0,v=0},night={}} -- (its numbers are cut to the window: F:place)
	self.hits.word=line(hits,F.HITS.word,"heavy",C.ivory,{ZIndex=2,Text="hits"});self.hits.halo=halo(self.hits.word,5)
	-- what he is asked to do now, in his first fight and in a training
	self.lesson=require(script.Parent.CoachInk).new(root,ui.send)
	self.conn=RunService.RenderStepped:Connect(function(dt) if self.on and ui.hud.Visible then pcall(self.step,self,math.min(dt,.05)) end end)
	task.spawn(F.prepare)
	return self
end
-- One fighter's side of the top.
function F:side(right:boolean)
	local r=self.root
	local s={right=right,lag={x=1},life=1,moodAt=0}
	s.wash=I.draw(r,"stroke",C.night,{ImageTransparency=.2,ZIndex=1});if right then mirror(s.wash,720,132) end
	-- (27/12, DEV) the frame he bought for his face: a ring of its colour round the disc (Shared/CatalogStyle.frame)
	s.frame=I.draw(r,"disc",C.ivory,{Name="Frame",Visible=false,ZIndex=1})
	s.disc=I.draw(r,"disc",if right then F.RIVAL else C.indigo,{ImageTransparency=.05,ZIndex=2})
	s.face=K.make("Frame",r,{Name="Face",BackgroundTransparency=1,ZIndex=3})
	s.name=line(r,24,"heavy",C.ivory,{Name="Name",ZIndex=3,TextXAlignment=if right then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left,AnchorPoint=Vector2.new(if right then 1 else 0,0)})
	local pic=if right then "duel_life_r" else "duel_life"
	local function bar(color,alpha,z) return I.draw(r,pic,color,{ImageTransparency=alpha,ZIndex=z}) end
	s.back,s.trail,s.fill=bar(F.WELL,.18,2),bar(F.LOST,0,3),bar(F.GOOD,0,4)
	s.chakraBack,s.chakra=bar(F.WELL,.18,2),bar(F.CHAKRA,0,3)
	s.subs={};for k=1,2 do s.subs[k]=I.sign(r,"sub",26,C.ivory,{ZIndex=3}) end
	-- under them, what changes the fight (the mock-up has nothing there): closed points, a state
	s.points={};for k=1,4 do s.points[k]=I.draw(r,"disc",C.haze,{Name="Point",ZIndex=3,Visible=false}) end
	s.under=line(r,17,"half",C.ivory,{Name="Under",ZIndex=3,TextXAlignment=s.name.TextXAlignment,AnchorPoint=s.name.AnchorPoint});s.underHalo=halo(s.under,2)
	return s
end
-- A technique: a seal of night ink, its blue ink in it. `bare`: a phone's, without a key nor a name.
function F.seal(parent,i:number,bare:boolean?)
	local b=K.make("Frame",parent,{Name="Seal"..i,BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Visible=false,ZIndex=5})
	local s={box=b,scale=K.make("UIScale",b,{Scale=1}),pop={x=0,v=0},key={}}
	I.draw(b,"disc",C.night,{Size=UDim2.fromScale(1,1),ImageTransparency=.05,ZIndex=1})
	s.full=I.draw(b,"disc",C.indigo,{Size=UDim2.fromScale(.9,.9),Position=UDim2.fromScale(.05,.05),ImageTransparency=.05,ZIndex=2})
	s.part=I.draw(b,"disc",F.BACK,{AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale(0,1),ImageTransparency=.05,ZIndex=2,Visible=false})
	s.sign=I.sign(b,"fire",10,C.ivory,{Position=UDim2.fromScale(.22,.20),ZIndex=3});s.sign.Size=UDim2.fromScale(.56,.56)
	s.lock=I.sign(b,"padlock",10,C.ivory,{Position=UDim2.fromScale(.30,.27),ZIndex=4,Visible=false});s.lock.Size=UDim2.fromScale(.40,.40)
	s.left=line(b,48,"strong",C.ivory,{Name="Left",AutomaticSize=Enum.AutomaticSize.None,Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=5});s.leftHalo=halo(s.left,3.6)
	if not bare then s.key=F.key(b,C.ivory,C.ink) end
	s.drop=I.icon(b,"chakra",10,F.DROP,{Position=UDim2.fromScale(.62,.72),ZIndex=5});s.drop.Size=UDim2.fromScale(.24,.24)
	s.price=line(b,20,"strong",F.PRICE,{Name="Price",AnchorPoint=Vector2.new(0,.5),Position=UDim2.fromScale(.90,.855),ZIndex=5});s.priceHalo=halo(s.price,2.6)
	s.name=line(b,16.5,"strong",C.ivory,{Name="Word",AutomaticSize=Enum.AutomaticSize.None,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,AnchorPoint=Vector2.new(.5,0),ZIndex=5});s.nameHalo=halo(s.name,2.5)
	return s
end
-- A key, as it is written on the keyboard.
function F.key(parent,ground,ink)
	local cap=K.make("Frame",parent,{Name="Key",BackgroundColor3=ground,BorderSizePixel=0,ZIndex=6})
	-- (wherever it hangs: over 30 px, Client/InkSkin takes an ivory square for a card of the pages before)
	cap:SetAttribute("OwnColors",true)
	local corner=K.corner(cap,4)
	local t=line(cap,17,"strong",ink,{AutomaticSize=Enum.AutomaticSize.None,Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=7})
	return {cap=cap,text=t,corner=corner}
end
-- The ultimate: larger, its ink turns once it is ready.
function F.ultimate(parent,bare:boolean?)
	local b=K.make("Frame",parent,{Name="Ultimate",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Visible=false,ZIndex=5})
	local s={box=b,scale=K.make("UIScale",b,{Scale=1}),pop={x=0,v=0}}
	s.ink=I.draw(b,"sp_shop",C.ivory,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(1.32,1.32),ImageTransparency=.05,ZIndex=1})
	s.disc=I.draw(b,"disc",C.night,{Size=UDim2.fromScale(1,1),ImageTransparency=.02,ZIndex=2})
	s.part=I.draw(b,"disc",C.indigo,{AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale(0,1),ImageTransparency=.05,ZIndex=3,Visible=false})
	s.sign=I.sign(b,"lightning",10,C.ivory,{Position=UDim2.fromScale(.23,.21),ZIndex=4});s.sign.Size=UDim2.fromScale(.54,.54)
	if not bare then s.key=F.key(b,C.ivory,C.ink) end
	s.band=I.draw(b,"stroke",C.night,{AnchorPoint=Vector2.new(.5,0),ZIndex=5})
	s.word=line(b,21,"strong",C.ivory,{Name="Word",AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,.5),ZIndex=6})
	return s
end

-- ------------------------------------------------------------------ on, off
-- What the screen before it draws, out of sight (it goes on deciding what shows).
function F:before()
	local ui=self.ui
	local out={ui.hp.box,ui.enemy.box,ui.round,ui.roundSub,ui.jutsuRope,ui.jutsuCaption,ui.ultimateScroll and ui.ultimateScroll.box,ui.comboMine.box,ui.comboTheirs.box}
	for _,b in ui.techniqueButtons do table.insert(out,b.box) end
	if ui.controlsChip then table.insert(out,ui.controlsChip) end
	if ui.coach then table.insert(out,ui.coach) end
	for _,l in ui.coachShadow or {} do table.insert(out,l.f) end -- (its shadow stands beside it, not in it)
	return out
end
-- The lines it keeps, in our reading letters: a cue, the key to press now, why a button did nothing.
function F:lines() return {self.ui.cue,self.ui.hint,self.ui.channel} end
function F:turn(on:boolean)
	if on==self.on then return end
	self.on=on
	self.root.Visible=on
	for _,g in self:before() do g.Parent=if on then self.attic else self.ui.hud end
	self.faces0=self.faces0 or {}
	for i,t in self:lines() do
		if on then
			self.faces0[i]={t.FontFace,t.TextColor3,t.TextSize}
			t.FontFace=I.FONT.strong;t.TextColor3=C.ivory;t:SetAttribute("OwnColors",true)
		elseif self.faces0[i] then t.FontFace,t.TextColor3=self.faces0[i][1],self.faces0[i][2];t:SetAttribute("OwnColors",nil) end
	end
	self.placed=nil
end

-- ------------------------------------------------------------------ places
-- Everything where the mock-up has it, on this window (units of the HUD, itself scaled: UI.hudFit).
function F:place(view:Vector2,n:number)
	local s=self.ui.hudK or 1
	local bar=K.bar()
	local key=table.concat({math.floor(view.X),math.floor(view.Y),math.floor(s*1000),math.floor(bar),n}," ")
	if key==self.placed then return end
	self.placed=key
	local u,phone=F.scale(view.X,view.Y)
	local k=u/s
	self.k,self.u,self.phone=k,u,phone
	local function px(v) return v*k end
	-- a letter's size to a TextSize; a word is never under what a phone, or a computer, can show
	local function size(v) return math.max(v*F.EM*u,if phone then 11 else 13)/s end
	-- where a line's top goes for its baseline to be there
	local function top(baseline,textSize) return px(baseline)-textSize*F.BASE/F.EM end
	local left=if bar>0 then (bar+8)/u else 0
	local cut=F.cut(view.X/u,left)
	self.cutBy=cut
	for _,q in {self.mine,self.his} do
		local right=q.right
		local from=if right then 0 else left
		local function box(g,b,less,whole)
			local w=math.max(20,b[3]-(less or 0))
			g.Size=UDim2.fromOffset(px(w),px(b[4]))
			g.Position=if right then UDim2.new(1,-px(b[1]+w),0,px(b[2])) else UDim2.fromOffset(px(from+b[1]),px(b[2]))
		end
		box(q.wash,F.SIDE.wash,cut);box(q.disc,F.SIDE.disc)
		local d,rim=F.SIDE.disc,F.RIM;box(q.frame,{d[1]-rim,d[2]-rim,d[3]+rim*2,d[4]+rim*2})
		local fc=F.SIDE.face
		box(q.face,{fc[1]-fc[3]/2,fc[2],fc[3],fc[4]})
		local function words(t,b)
			local z=size(b[3])
			t.TextSize=z;t.Size=UDim2.fromOffset(0,z)
			t.Position=if right then UDim2.new(1,-px(b[1]),0,top(b[2],z)) else UDim2.fromOffset(px(from+b[1]),top(b[2],z))
		end
		words(q.name,F.SIDE.name);words(q.under,F.SIDE.under)
		q.underHalo.Thickness=math.max(1,px(2))
		q.underAt=q.under.Position
		local L,H=F.SIDE.life,F.SIDE.chakra
		q.bar={px((if right then 0 else from)+L[1]),px(L[2]),px(L[3]-cut),px(L[4])}
		q.gauge={px((if right then 0 else from)+H[1]),px(H[2]),px(H[3]-cut*.72),px(H[4])}
		cutLife(q.back,q.bar[1],q.bar[2],q.bar[3],q.bar[4],1,right)
		cutLife(q.chakraBack,q.gauge[1],q.gauge[2],q.gauge[3],q.gauge[4],1,right)
		local B=F.SIDE.subs
		for i,g in q.subs do
			local x=B[1]-cut*.86+(i-1)*B[4]
			g.Size=UDim2.fromOffset(px(B[3]),px(B[3]))
			g.Position=if right then UDim2.new(1,-px(x+B[3]),0,px(B[2])) else UDim2.fromOffset(px(from+x),px(B[2]))
		end
		for i,g in q.points do
			local x,y=F.SIDE.under[1]+(i-1)*16,F.SIDE.under[2]-12
			g.Size=UDim2.fromOffset(px(13),px(13))
			g.Position=if right then UDim2.new(1,-px(x+13),0,px(y)) else UDim2.fromOffset(px(from+x),px(y))
		end
		q.pushed=px(4*16+8)
	end
	local M=F.MID
	self.mid.Size=UDim2.fromOffset(px(M.z),px(M.z));self.mid.Position=UDim2.new(.5,-px(M.z/2),0,px(M.top))
	self.tally.TextSize=size(M.score)
	local z=size(if phone then M.phone else M.round)
	self.round.TextSize=z;self.round.Size=UDim2.fromOffset(px(220),z);self.round.Position=UDim2.new(.5,0,0,top(M.roundAt,z))
	self.roundHalo.Thickness=math.max(1,px(2.5))
	-- below
	local at,far=F.row(n)
	z=F.SEAL.z
	for i,q in self.seals do
		local x=at[i]
		if x then
			q.box.Position=UDim2.new(1,-px(x-z/2),1,-px(F.SEAL.up-z/2))
			F.fitSeal(q,z,px,size)
			F.cap(q.key,px(z*.27),-px(z*.05),-px(z*.05))
			q.name.TextSize=size(F.SEAL.name);q.name.Size=UDim2.fromOffset(px(F.SEAL.step-4),px(48));q.name.Position=UDim2.new(.5,0,0,top(z+22,q.name.TextSize));q.nameHalo.Thickness=math.max(1,px(2.5))
		end
	end
	local Z=F.ULT.z
	local q=self.ult
	q.box.Position=UDim2.new(1,-px(far-Z/2),1,-px(F.ULT.up-Z/2))
	F.fitUltimate(q,Z,px,size)
	F.cap(q.key,px(Z*.23),-px(Z*.04),-px(Z*.02))
	self.chord.TextSize=size(17);self.chord.Position=UDim2.new(1,-px((at[1] or far)+4),1,-px(F.SEAL.up+12))
	local help=self.help
	help.key.z=px(27);help.key.for_=nil;help.key.cap.Position=UDim2.new(0,px(F.SEAL.edge),1,-px(F.SEAL.edge+27))
	help.word.TextSize=size(F.SEAL.name);help.word.Size=UDim2.fromOffset(0,help.word.TextSize);help.halo.Thickness=math.max(1,px(2.5))
	-- his combo
	local H=F.HITS
	local box=self.hits.box
	-- (the mock-up turns it round its corner, a Frame turns round its middle: put back by the difference)
	local w,tall,a=px(260),px(H.cap*1.3),math.rad(H.turn)
	box.Size=UDim2.fromOffset(w,tall)
	box.Position=UDim2.new(if phone then H.phone else H.x,(w*math.cos(a)-tall*math.sin(a)-w)/2,H.y,(w*math.sin(a)+tall*math.cos(a)-tall)/2)
	for _,w in self.hits.night do w.gui:Destroy() end
	if self.hits.number then self.hits.number.gui:Destroy() end
	for i=1,F.AROUND do self.hits.night[i]=I.word(box,px(H.cap),C.night,{ZIndex=1}) end
	self.hits.number=I.word(box,px(H.cap),C.ivory,{ZIndex=2})
	self.hits.word.TextSize=size(H.word);self.hits.wordTop=top(H.wordAt,self.hits.word.TextSize);self.hits.halo.Thickness=math.max(1,px(5.5))
	self.hits.shown=0
	self.lesson:place(view,k,u,phone)
end
F.halo,F.words,F.resign,F.mirror=halo,line,resign,mirror
-- `px`, `size`: the mock-up's pixels, a letter's size, in the units of what holds it.
function F.fitSeal(q,z:number,px,size)
	q.box.Size=UDim2.fromOffset(px(z),px(z))
	q.left.TextSize=size(z*.46);q.leftHalo.Thickness=math.max(1,px(z*.035))
	q.price.TextSize=size(z*.19);q.price.Size=UDim2.fromOffset(0,px(z*.26));q.priceHalo.Thickness=math.max(1,px(z*.025))
end
function F.fitUltimate(q,z:number,px,size)
	q.z=px(z)
	q.box.Size=UDim2.fromOffset(px(z),px(z))
	-- (the DESIGN's check of the 26th: 11 on a phone; nothing read is under K.LEAST)
	q.word.TextSize=math.max(K.LEAST.read,size(z*.155));q.word.Position=UDim2.fromScale(.5,1.018);q.word.Size=UDim2.fromOffset(px(z*1.6),px(z*.24))
	q.band.Position=UDim2.fromScale(.5,.86)
	q.bandFor=nil
end
function F.cap(key,z,x,y) key.z=z;key.cap.Position=UDim2.fromOffset(x,y);key.for_=nil end
function F.write(key,words:string)
	-- (its length can be known a frame late: laid again then)
	local long=if (utf8.len(words) or 1)<2 then 0 else math.floor(key.text.TextBounds.X)
	if key.for_==words and key.long==long then return end
	key.for_=words;key.long=long
	local z=key.z or 28
	-- (on a small window its letters stay readable: the key is smaller, not what is on it)
	key.text.Text=words;key.text.TextSize=math.max(z*(if utf8.len(words)==1 then .6 else .5)*F.EM,K.LEAST.read)
	if utf8.len(words)~=1 then long=math.floor(key.text.TextBounds.X);key.long=long end
	key.cap.Size=UDim2.fromOffset(if long==0 then z else math.max(z,key.text.TextBounds.X+z*.6),z)
end

-- ------------------------------------------------------------------ what is told
local function set(g,p,v) if g[p]~=v then g[p]=v end end
local function person(ui,a,data,mine)
	-- (the mock-up names people: him, as he writes his own name; the other)
	if not data.spectate then
		local me=Players.LocalPlayer
		local name=F.written(a,data,if mine then me and me.DisplayName else nil)
		if name then return name end
	end
	local Menu=require(script.Parent.PageMenu)
	return Menu.words(ui.fullName(a))
end
function F:draw(data,h,b,pad)
	if not self.on then return end
	local ui=self.ui
	-- (the page's size, not the camera's, which changes a frame too early: the DESIGN's INDEX)
	local view=ui.gui.AbsoluteSize
	if view.X<2 or view.Y<2 then view=workspace.CurrentCamera.ViewportSize end
	local cards=0
	for i,q in ui.techniqueButtons do if q.box.Visible then cards=i end end
	self:place(view,math.max(cards,1))
	self.data=data
	local now=os.clock()
	if now>(self.stillAt or 0) then self.stillAt=now+2;self.still=K.reduced() end
	for _,pair in {{self.mine,h,b},{self.his,b,h}} do
		local q,a,foe=pair[1],pair[2],pair[3]
		q.actor=a
		set(q.name,"Text",person(ui,a,data,a==h))
		local worn=a.looks and a.looks.frame or false
		if q.framed~=worn then
			q.framed=worn
			local c=Style.frame(a.looks)
			q.frame.Visible=c~=nil
			if c then q.frame.ImageColor3=c end
		end
		local ratio=math.clamp((a.health or 0)/math.max(a.maxHealth or 1,1),0,1)
		-- (another fight, another fighter, or the first sight of him: nothing has just been taken)
		if q.of~=a.id..tostring(data.epoch)..tostring(data.round) then q.of=a.id..tostring(data.epoch)..tostring(data.round);q.life=ratio;q.lag.x=ratio;self.struck[q]=nil end
		if ratio<q.life-.002 then self.struck[q]=now;q.waitAt=now elseif ratio>q.lag.x then q.lag.x=ratio end
		q.life=ratio
		set(q.fill,"ImageColor3",if ratio>F.LOWLIFE then F.GOOD else F.LOW)
		cutLife(q.fill,q.bar[1],q.bar[2],q.bar[3],q.bar[4],ratio,q.right)
		-- (his chakra slowed by closed points: greyer)
		local regen=math.clamp(a.chakraRegen or 1,0,1)
		set(q.chakra,"ImageColor3",if regen<1 then F.CHAKRA:Lerp(F.OFF,math.min(1,(1-regen)*1.4)) else F.CHAKRA)
		cutLife(q.chakra,q.gauge[1],q.gauge[2],q.gauge[3],q.gauge[4],(a.chakra or 0)/math.max(a.maxChakra or 1,1),q.right)
		for i,g in q.subs do
			set(g,"Visible",not data.bare)
			set(g,"ImageTransparency",if i<=(a.subCharges or 0) then 0 else .7)
		end
		-- the points the other's palms have closed on him
		local closed=#(a.tenketsuPoints or {});if closed==0 then closed=a.tenketsu or 0 end
		local shown=closed>0 or (foe~=nil and foe.fighterId=="GentleFist" and not data.bare)
		for i,g in q.points do set(g,"Visible",shown);set(g,"ImageColor3",if i<=closed then (if a.tenketsuSevere then C.ivory else C.far) else F.WELL) end
		local clones=0
		for _,body in data.bodies or {} do if body.owner==a.id and body.kind=="clone" and not body.ephemeral then clones+=1 end end
		local words=F.under(a,ui.awakening(a),clones)
		set(q.under,"Text",words)
		local push=if shown then q.pushed else 0
		set(q.under,"Position",q.underAt+UDim2.fromOffset(if q.right then -push else push,0))
	end
	-- the rounds
	local score=F.score(data.wins,data.roundsToWin)
	set(self.mid,"Visible",score~=nil);set(self.round,"Visible",score~=nil)
	if score then
		set(self.tally,"Text",score)
		set(self.round,"Text",if data.matchPoint and data.ko then "Match" else "Round "..(data.round or 1))
	end
	self:below(data,h,pad)
	-- (« I know how to fight » stands in the corner when nothing else does: else after « Controls »)
	local taken=self.ult.box.Visible;for _,q in self.seals do taken=taken or q.box.Visible end
	local help=self.help
	self.lesson:read(data,if data.touch then "touch" elseif pad then "pad" else "keys",
		if not taken then nil elseif help.word.Visible then help.word.Position.X.Offset+help.word.TextBounds.X*self.k/self.u+self.k*34 else self.k*F.SEAL.edge)
	-- his combo on the other: a string worth being told
	local hits=if data.spectate or data.ko then 0 else (b.comboHits or 0)
	if hits>=F.HITS.from then
		local H=self.hits
		if hits~=H.shown then
			H.shown=hits;H.pop.x=1;H.pop.v=0
			local n=tostring(hits)
			H.number.set(n,true)
			local o=(self.k or 1)*F.HITS.edge
			for i,w in H.night do local a=(i-1)/F.AROUND*2*math.pi;w.set(n,true);w.gui.Position=UDim2.fromOffset(math.cos(a)*o,math.sin(a)*o) end
			H.word.Position=UDim2.fromOffset(H.number.width+(self.k or 1)*12,H.wordTop)
		end
		H.last=now
		set(H.box,"Visible",true)
	elseif self.hits.box.Visible and now-(self.hits.last or 0)>.5 then self.hits.box.Visible=false;self.hits.shown=0 end
	-- the lines it keeps
	for _,t in self:lines() do if t.Text~="" then set(t,"Text",F.plain(t.Text)) end end
	-- (« TAB   CONTROLS »: its key, then the word)
	local chip,help=self.ui.controlsChip,self.help
	local told=chip~=nil and chip.Visible and data.ko~=true and string.match(chip.Text,"^(.-)%s%s+") or nil
	set(help.key.cap,"Visible",told~=nil);set(help.word,"Visible",told~=nil)
	if told then
		F.write(help.key,told)
		local cap=help.key.cap
		set(help.word,"Position",UDim2.new(0,cap.Position.X.Offset+cap.Size.X.Offset+(self.k or 1)*10,1,cap.Position.Y.Offset+cap.Size.Y.Offset/2))
	end
end
-- The techniques and the ultimate.
function F:below(data,h,pad)
	local ui=self.ui
	-- (27/12) the round is over: nothing is left to press, and K.O. is struck there (Client/FightPoster:fallen)
	if data.ko==true then
		for _,q in self.seals do set(q.box,"Visible",false);q.id=nil end
		set(self.chord,"Visible",false);set(self.ult.box,"Visible",false)
		return
	end
	local page=if data.sealPage and ui.sealTurned then "seals" elseif data.chakraPage and ui.techniqueButtons[1].box.Visible and not ui.techniqueButtons[1].icon.Visible then "chakra" else nil
	local Fighters=require(Shared.Fighters)
	local def=Fighters[h.fighterId or ""]
	-- (« on the thing itself ») the technique his lesson speaks of is lit
	local _,slot=require(Shared.FirstMinute).asked(data.tutorial,data.firstSlot)
	for i,q in self.seals do
		local old=ui.techniqueButtons[i]
		local shows=old.box.Visible
		set(q.box,"Visible",shows)
		if not shows then q.id=nil;continue end
		local id,name,cost,sign,view
		if page=="seals" then
			local spec=def and def.SealJutsu and def.SealJutsu[i]
			if not spec then q.box.Visible=false;continue end
			local st=h.sealReady and h.sealReady[i]
			id,name,cost,sign=spec.Id,spec.Name,spec.Cost,F.sign(spec.Id)
			view=F.tech({remaining=st and st.remaining or 0,cost=cost,condition=true},h,q.id==id and q.whole or nil)
		elseif page=="chakra" then
			local ChakraMoves=require(Shared.ChakraMoves)
			local slot=ChakraMoves.Slots[i]
			id,name,cost,sign="chakra"..i,F.line(ChakraMoves.name(h.fighterId,slot)),nil,F.CHAKRA_SIGNS[slot] or "techniques"
			view=F.tech({remaining=0,cost=0,condition=true},h)
		else
			local t=h.techniques and h.techniques[i]
			if not t then q.box.Visible=false;continue end
			id,name,cost,sign=t.id,t.card or t.name,t.cost,F.sign(t.id)
			view=F.tech(t,h,q.id==id and q.whole or nil)
		end
		-- (the row his pad's key opens is lit)
		F.fill(q,id,view,sign,cost,data.jutsuPage==true)
		F.light(q,page==nil and i==slot,false,view)
		F.write(q.key,old.key.Text)
		-- a closed one says what opens it; one he cannot use now, why
		local words=if view.shut then F.line(old.status.Text) else view.why or name
		if view.closed and h.last and h.last.slot==i then words="Spent" end
		if not page and not view.shut and not view.why then
			local t=h.techniques[i]
			if t.copied then words="Copied: "..words elseif t.id=="Flashstep" and #(h.seals or {})>0 then words=words.." ("..#h.seals..")" end
		end
		set(q.name,"Text",words)
		set(q.name,"TextColor3",if view.ready then C.ivory else F.DIM)
		if view.shut and h.lockedPress and h.lockedSlot==i and h.lockedPress~=q.shook then q.shook=h.lockedPress;q.shake=os.clock() end
	end
	-- the pad's chord, or the key held for the other page
	local caption=ui.jutsuCaption
	set(self.chord,"Visible",caption.Visible);set(self.chord,"Text",caption.Text)
	set(self.chord,"TextColor3",if data.jutsuPage or page then C.ivory else C.haze)
	local q=self.ult
	local shows=ui.ultimateScroll~=nil and ui.ultimateScroll.box.Visible
	set(q.box,"Visible",shows)
	if shows then
		local on=F.fillUltimate(q,h)
		set(q.key.cap,"BackgroundColor3",if on then C.ink else C.ivory);set(q.key.text,"TextColor3",if on then C.ivory else C.ink)
		F.write(q.key,if pad then Controls.PadLabel.Ultimate else Controls.KeyLabel.Ultimate)
	end
end
-- What a seal shows of a technique (`view`: F.tech). `lit`: his thumb is on its row.
function F.fill(q,id,view,sign:string,cost:number?,lit:boolean?)
	if q.id~=id then q.id=id;q.whole=nil;q.was=nil end
	if view.left<=0 then q.whole=nil else q.whole=math.max(q.whole or 0,view.left) end
	resign(q.sign,sign)
	local cooling=view.left>0 and not view.shut and not view.closed
	set(q.sign,"ImageTransparency",if view.shut then .8 elseif view.closed then .84 elseif cooling then .7 elseif view.ready then 0 else .55)
	set(q.lock,"Visible",view.shut)
	set(q.full,"Visible",not cooling and not view.shut and not view.closed)
	set(q.full,"ImageColor3",if lit and view.ready then C.blue else C.indigo)
	set(q.part,"Visible",cooling)
	if cooling then
		q.part.Size=UDim2.fromScale(1,view.part);q.part.ImageRectSize=Vector2.new(200,200*view.part);q.part.ImageRectOffset=Vector2.new(0,200*(1-view.part))
	end
	set(q.left,"Text",if cooling then tostring(math.ceil(view.left)) else "")
	local priced=cost~=nil and cost>0 and not view.shut and not view.closed
	set(q.drop,"Visible",priced);set(q.price,"Visible",priced)
	if priced then
		set(q.price,"Text",tostring(cost))
		set(q.price,"TextColor3",if view.poor then F.OFF else F.PRICE);set(q.drop,"ImageColor3",if view.poor then F.OFF else F.DROP)
	end
	-- gone, back: the seal gives, then steps forward
	if q.was~=nil and q.was~=view.ready then q.pop.x=if view.ready then .14 else -.10;q.pop.v=0 end
	q.was=view.ready
end
-- (DEV 26/12, « premier-combat ») A technique the lesson speaks of is lit as a key is, ivory and its sign in ink; the others
-- step back while it speaks (what is left of a seal, of its sign: the mock-up's).
function F.light(q,asked:boolean?,back:boolean?,view)
	if asked then
		set(q.full,"Visible",true);set(q.full,"ImageColor3",C.ivory);set(q.sign,"ImageColor3",C.ink)
	else set(q.sign,"ImageColor3",C.ivory) end
	set(q.full,"ImageTransparency",if back then .5 else .05)
	if back and view.ready then set(q.sign,"ImageTransparency",.62) end
end
function F.fillUltimate(q,h):boolean
	local level=h.ultimate or 0
	local word,on=F.ready(level,h.ultimateReady,h.ultimateSay)
	q.on=on
	resign(q.sign,F.ULTIMATE[h.fighterId or ""] or "lightning")
	set(q.disc,"ImageColor3",if on then C.ivory else C.night)
	set(q.ink,"ImageColor3",if on then C.ivory else F.OFF);set(q.ink,"ImageTransparency",if on then .05 else .6)
	set(q.sign,"ImageColor3",if on then C.ink else C.ivory);set(q.sign,"ImageTransparency",if on then 0 else .4)
	local part=if h.ultimateReady then 0 else math.clamp(level/100,0,1)
	set(q.part,"Visible",part>.01)
	if part>.01 then q.part.Size=UDim2.fromScale(1,part);q.part.ImageRectSize=Vector2.new(200,200*part);q.part.ImageRectOffset=Vector2.new(0,200*(1-part)) end
	set(q.word,"Text",word)
	set(q.word,"TextColor3",if on then Color3.new(1,1,1) else C.ivory)
	set(q.band,"ImageColor3",if on then C.red else C.night)
	if q.bandFor~=word and q.z then
		q.bandFor=word
		q.band.Size=UDim2.fromOffset(#word*q.z*.115+q.z*.32,q.z*.30)
	end
	-- his press waits to go, or shakes its head
	if h.ultimateSay~=q.said then
		q.said=h.ultimateSay
		if h.ultimateSay==true then q.pop.x=.12;q.pop.v=0 elseif h.ultimateSay then q.shake=os.clock() end
	end
	if q.was==false and h.ultimateReady then q.pop.x=.2;q.pop.v=0 end
	q.was=h.ultimateReady==true
	return on
end
-- The two heads, live (Client/Main, every drawn frame).
function F:faces(data,mine,theirs,FaceCam,now)
	for _,pair in {{self.mine,mine,-24},{self.his,theirs,24}} do
		local q,model=pair[1],pair[2]
		if q.cam==nil then
			local ok,cam=pcall(FaceCam.new,q.face,{turn=pair[3],sketch=function(mood) return I.picture("face_"..mood) end})
			q.cam=if ok then cam else false
			if ok then
				-- the bust goes out at its foot
				K.make("UIGradient",cam.view,{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.84,0),NumberSequenceKeypoint.new(1,1)})})
			end
		end
		local cam=q.cam
		if cam then
			cam:watch(model,now)
			local a=q.actor
			local outcome=if data.winner then (if (data.winner=="PlayerFighter")==(q==self.mine) then "won" else "lost") else nil
			local struck=self.struck[q]~=nil and now-self.struck[q]<F.STRUCK
			cam:express(if cam.sketched then F.mood(a,outcome,struck) else FaceCam.expression(a,outcome),now)
			cam:step(now)
			-- he shakes under the blow
			local shake=if struck and not self.still then (1-(now-self.struck[q])/F.STRUCK)*4*(self.k or 1) else 0
			if shake>0 or q.shaken then
				q.shaken=shake>0
				cam.view.Position=UDim2.fromOffset((math.random()*2-1)*shake,(math.random()*2-1)*shake)
				cam.overlay.Position=cam.view.Position
			end
		end
	end
end
-- A seal under his thumb, gone, come back, or that shakes its head.
function F.give(q,dt:number,now:number)
	local to=q.to or 0 -- (a phone's: held under his thumb)
	if q.pop.x~=to then K.spring(q.pop,to,if to~=0 then .09 else .18,dt);q.scale.Scale=1+q.pop.x end
	local s=q.shake and now-q.shake
	if s then
		if s>.4 then q.shake=nil;q.box.Rotation=0 else q.box.Rotation=math.sin(s*50)*9*(1-s/.4) end
	end
end
-- What moves by itself.
function F:step(dt)
	self.clock+=dt
	local now=os.clock()
	for _,q in {self.mine,self.his} do
		if q.bar then
			-- what a blow took stays a moment, then drains
			if q.lag.x>q.life and now-(q.waitAt or 0)>.25 then q.lag.x=math.max(q.life,q.lag.x-math.max(.25,(q.lag.x-q.life)*4)*dt) end
			if q.lag.x>q.life+.002 then
				cutLife(q.trail,q.bar[1],q.bar[2],q.bar[3],q.bar[4],q.lag.x,q.right)
			else set(q.trail,"Visible",false) end
		end
	end
	for _,q in self.seals do if q.box.Visible then F.give(q,dt,now) end end
	local u=self.ult
	if u.box.Visible then
		F.give(u,dt,now)
		if u.on and not self.still then u.ink.Rotation=(self.clock*20)%360 end
	end
	local H=self.hits
	if H.box.Visible and H.pop.x~=0 then K.spring(H.pop,0,.16,dt);H.box.Rotation=F.HITS.turn-4*H.pop.x end
	self.lesson:step(dt)
end
return F
