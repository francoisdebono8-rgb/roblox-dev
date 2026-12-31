-- (DEV 27/12, the DESIGN's V8) The tournament between two of its duels (Client/CupInk, CupHill, held by Client/CupScreen): made for
-- real on stand-in screen objects (tools/ui/gui), given the mock-ups' own eight and laid beside their measures (mesures.json: tournoi
-- and its phone); then a whole tournament with what the real server says (Server/Tournament), the way that is painted, who is out,
-- keys, pad, mouse, finger, every window, the page that holds it, and the page before it when the switch is off.
-- How it looks: tools/ui/dessine.py tournoi@1600x900, @844x390t (ND_UI_CAS, ND_UI_APRES), and Studio.
local H=require("./Harness")
local Gui=require("../tools/ui/gui")
local fs=require("@lune/fs")
local serde=require("@lune/serde")
local roblox=require("@lune/roblox")
Gui.metrics=serde.decode("json",fs.readFile("tools/ui/inter.json"))
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local env=H.envBase
local Enum=env.Enum
env.Instance={new=Gui.new}
for _,k in {"UDim2","UDim","Vector2","Font","ColorSequence","ColorSequenceKeypoint","NumberSequence","NumberSequenceKeypoint","NumberRange","Rect"} do env[k]=roblox[k] end
-- (Lune's own lookAt turns its back to what it looks at)
local function lookAt(eye,at)
	local back=(eye-at).Unit
	local right=roblox.Vector3.new(0,1,0):Cross(back).Unit
	return roblox.CFrame.fromMatrix(eye,right,back:Cross(right),back)
end
env.CFrame=setmetatable({lookAt=lookAt},{__index=roblox.CFrame})
local warned={}
env.warn=function(...) table.insert(warned,table.concat({...}," ")) end
local clock=100
env.os=setmetatable({clock=function() return clock end},{__index=env.os or os})
local frames,keys,moves,ends={},{},{},{}
local before=env.game
local screens=Gui.new("PlayerGui")
local focus={}
local lighting=Gui.new("Frame")
local bar=0
local store=setmetatable({FindFirstChild=function() return nil end},{__index=before:GetService("ReplicatedStorage")})
local last={Name="Keyboard"}
local lens=Gui.new("Camera");env.workspace.CurrentCamera=lens
local V3,CF=roblox.Vector3.new,roblox.CFrame
local function person()
	local m=Gui.new("Model");m.Name="ForgeStudio"
	local function part(name,size,at) local p=Gui.new("Part",m);p.Name=name;p.Size=V3(table.unpack(size));p.CFrame=CF.new(table.unpack(at)) return p end
	part("HumanoidRootPart",{2,2,1},{0,0,0});part("Head",{1.2,1.2,1.2},{0,1.6,0});part("LeftFoot",{1,.3,1},{-.5,-2.85,0});part("RightFoot",{1,.3,1},{.5,-2.85,0})
	return m
end
local me=person()
local attributes={}
local player={DisplayName="ForgeStudio",UserId=1,Character=me,WaitForChild=function() return screens end,FindFirstChildOfClass=function() return screens end,GetAttribute=function(_,k) return attributes[k] end,SetAttribute=function(_,k,v) attributes[k]=v end}
local function signal(list) return {Connect=function(_,fn) table.insert(list,fn);return {Disconnect=function() end} end} end
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer=player,GetPlayers=function() return {} end} end
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped=signal(frames)} end
	if name=="UserInputService" then return {GamepadEnabled=true,TouchEnabled=false,InputBegan=signal(keys),InputChanged=signal(moves),InputEnded=signal(ends),GetLastInputType=function() return last end} end
	if name=="Lighting" then return lighting end
	if name=="ReplicatedStorage" then return store end
	if name=="GuiService" then return setmetatable({TopbarInset=setmetatable({},{__index=function(_,k) return if k=="Min" then {X=bar,Y=0} else {X=1600,Y=58} end})},{__index=focus,__newindex=focus}) end
	if name=="AssetService" then return {CreateEditableImage=function(_,o) return {Size=o.Size,WritePixelsBuffer=function() end,Destroy=function() end} end} end
	if name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	return before:GetService(name)
end}
local Config=H.load("Shared/Config")
local K=H.load("Client/PageKit")
local P=H.load("Client/CupInk")
local Q=H.load("Client/CupHill")
local Screen=H.load("Client/CupScreen")
local Ask=H.load("Client/PageAsk")
local I=H.load("Client/Ink")
local F=H.load("Client/FightHud")
local Body=H.load("Client/FightBody")
local UI=H.load("Client/UI")
local Controls=H.load("Shared/Controls")
local Shop=H.load("Shared/Shop")
local Cup=H.load("Server/Tournament")
Config.UI4=true
local sounds={};K.sound=function(what) table.insert(sounds,what) end
local bodies={}
Body.new=function(holder,model,o)
	local b={holder=holder,model=model,o=o,alive=true,moods={}}
	b.cf=o.lens and o.lens(model)
	function b:show(v) self.seen=v end
	function b:pose(t) self.t=t end
	function b:mood(m) table.insert(self.moods,m) end
	function b:gone() assert(self.alive,"let go twice");self.alive=false end
	table.insert(bodies,b);return b
end
local function window(w,h) Gui.view={X=w,Y=h};lens.ViewportSize=roblox.Vector2.new(w,h);return Gui.new("ScreenGui",screens) end
local function run(seconds) for _=1,math.ceil(seconds*60-1e-6) do clock+=1/60;for _,fn in frames do fn(1/60) end end;assert(#warned==0,table.concat(warned," / ")) end
local function press(code,typed) H.frame();for _,fn in keys do fn({KeyCode=Enum.KeyCode[code],UserInputType=Enum.UserInputType.Keyboard,Position=V3(0,0,0)},typed==true) end end
local function hand(what) last=if what=="touch" then Enum.UserInputType.Touch else {Name=if what=="pad" then "Gamepad1" else "Keyboard"} end

local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local function hex(c) return "#"..string.upper(c:ToHex()) end
local function seen(o,root) while o and o~=root do if o.Visible==false then return false end;o=o.Parent end return true end
local function text(t)
	local x=t.AbsolutePosition.X
	if t.TextXAlignment==Enum.TextXAlignment.Center then x+=(t.AbsoluteSize.X-t.TextBounds.X)/2 end
	return {x=x,y=t.AbsolutePosition.Y,w=t.TextBounds.X,h=t.AbsoluteSize.Y}
end
local function said(p) local out={};for _,o in p.root:GetDescendants() do if o:IsA("TextLabel") and o.Text~="" and o.TextTransparency<.6 and seen(o,p.root) then table.insert(out,o) end end return out end
-- the village's masters, where they stand
local village,masters=Gui.new("Folder"),Gui.new("Folder");village.Name="NinjaDuelHub";masters.Name="Masters";masters.Parent=village
for i,id in Cup.Seats do local m=person();m.Name=id;m:FindFirstChild("HumanoidRootPart").CFrame=CF.new(i*20,0,0);m:FindFirstChild("Head").CFrame=CF.new(i*20,1.6,0);m.Parent=masters end
env.workspace.FindFirstChild=function(_,n) return if n=="NinjaDuelHub" then village else nil end
env.workspace.GetDescendants=function() return {} end

-- A tournament as the server has it: `won`: {[match]=seat}. What it says of it is the server's own (Tournament.view).
local server=setmetatable({odds={}},Cup)
local function table_(fighter,won,o)
	local cup={seats=table.clone(Cup.Seats),me=table.find(Cup.Seats,fighter),winners=table.clone(won or {}),skipped={},build={nodes={},spent=95,budget=100}}
	for k,v in o or {} do cup[k]=v end
	cup.match=Cup.following(cup)
	return cup
end
local ui
local function open(w,h,o)
	o=o or {}
	for _,l in {frames,keys,moves,ends,bodies,sounds} do table.clear(l) end
	if Ask.gui then Ask.gui:Destroy();Ask.gui=nil end;Ask.q,Ask.leaving=nil,nil
	hand(o.hand or (if h<560 then "touch" else "keys"))
	local sent={}
	ui={gui=window(w,h),kits=if o.kits==nil then {exam={enabled=true,open=true,["in"]=200000}} else o.kits}
	local screen=Screen.new(ui,function(a,p) table.insert(sent,{a,p}) end,UI.kit)
	return screen,sent
end
local function tell(screen,cup,phase) screen:render({phase=phase or "Bracket",cup=server:view(cup)});return screen.page end
local function part(screen) return screen.page.part end
local function known(w) local n=0;for m=1,7 do if w.known[m] then n+=1 end end return n end

-- ------------------------------------------------------------------ the mock-ups
local NAMES={Legion="Ken",GentleFist="You",Lion="Hana",Sand="Sumi",Leaf="Goro",Flashstep="Jun",Mirage="Mimi",Copycat="Wataru"}
test("the mock-ups' own eight: every word, every disc, every stretch of the way, the gate, its brush, the red, the keys where they are drawn",function()
	local name,week=Q.name,Q.week
	Q.name=function(id,how) return if how==nil and id=="Sand" then "Sumi, in the great street" else NAMES[id] end
	Q.week=function() return {"It closes on Sunday at 9 pm","closes Sunday at 9 pm","Closes Sunday at 9 pm"} end
	for _,m in {{"tournoi",1600,900},{"tournoi-telephone",844,390}} do
		local screen=open(m[2],m[3]);local cup=table_("GentleFist",{2,4,6,7})
		local view=server:view(cup);view.own.line=nil;screen:render({phase="Bracket",cup=view})
		local p=screen.page;local w=p.part;run(3)
		assert(p:shown() and not screen.root.Visible and p.ground.Visible and p.root.Visible)
		local n,k=0,0
		local wide=m[2]==1600
		local discs={};for _,h in w:heads() do if h.of then table.insert(discs,h) end end;assert(#discs==12,#discs.." heads")
		for _,l in measures[m[1]].calques do
			local say=m[1].." "..l.calque.." "..tostring(l.mots or l.x)
			local function near(o,t) local b=Gui.box(o);return math.abs(b.x-l.x)<=t and math.abs(b.y-l.y)<=t and math.abs(b.x+b.w-l.x-l.l)<=t and math.abs(b.y+b.h-l.y-l.h)<=t end
			if l.genre=="text" then
				if l.mots=="A" then continue end
				local mots=if l.mots=="Next, Sumi in the great street" then "Next, Sumi" else l.mots
				local best,far=nil,math.huge
				for _,o in said(p) do if o.Text==mots then
					local b=text(o)
					local side=if l.cale=="droite" then math.abs(b.x+b.w-l.x-l.l) elseif l.cale=="milieu" then math.abs(b.x+b.w/2-l.x-l.l/2) else math.abs(b.x-l.x)
					local d=math.max(side,math.abs(b.y+b.h/2-l.y-l.h/2));if d<far then best,far=o,d end
				end end
				assert(best,"it does not say « "..mots.." »");assert(far<=2.6,string.format("%s is %.1f px away",say,far))
				if #l.mots>1 then assert(math.abs(best.TextSize-l.corps*F.EM)<=1.1 and hex(best.TextColor3)==(if l.couleur=="#fff" then "#FFFFFF" else l.couleur),say.." is "..best.TextSize.." "..hex(best.TextColor3)) end
				n+=1
			elseif l.calque=="le chemin" or l.calque=="le chemin gagne" then
				local on=l.calque=="le chemin gagne"
				local found=false;for _,q in w.ways do local o=if on then q.won else q.way;if o.Visible and near(o,3.2) and o.ImageTransparency<.02 and hex(o.ImageColor3)==l.couleur and q.won.Visible==on then found=true;if on then assert(q.fade.Transparency.Keypoints[1].Value==0 and #q.fade.Transparency.Keypoints==2 and q.fade.Transparency.Keypoints[2].Value==0,say.." is not painted to its end") end end end
				assert(found,say.." goes elsewhere");k+=1
			elseif l.calque=="galet" then
				local found=nil;for _,h in discs do if near(h.disc,1.5) then found=h end end;assert(found and found.disc.ImageTransparency<.02,say.." is elsewhere");k+=1
			elseif l.calque=="anneau" then local found=false;for _,h in discs do found=found or (near(h.ring,1.5) and h.ring.Visible and h.of.me==true) end;assert(found,say.." is elsewhere");k+=1
			elseif l.calque=="a jouer" then local found=false;for _,q in w.tops do found=found or (near(q.disc,1) and q.disc.ImageTransparency<.02 and hex(q.disc.ImageColor3)=="#26315C") end;assert(found,say.." is elsewhere");k+=1
			elseif l.calque=="icone duels" then local found=false;for _,q in w.tops do local b=Gui.box(q.sign);found=found or (math.abs(b.x+b.w/2-l.x-l.l/2)<=2 and math.abs(b.y+b.h/2-l.y-l.h/2)<=2 and math.abs(b.w-l.l)<=3 and q.sign.ImageTransparency<.02) end;assert(found,say.." is elsewhere");k+=1
			elseif l.calque=="icone trophy" or l.calque=="icone shop" then local b=Gui.box(w.gains[if l.calque=="icone trophy" then 1 else 2].sign);assert(math.abs(b.x+b.w/2-l.x-l.l/2)<=2 and math.abs(b.y+b.h/2-l.y-l.h/2)<=2.5,say.." "..b.x.." "..b.y);k+=1
			elseif l.calque=="coup de pinceau" then assert(near(w.brush_,1) and math.abs(w.brush_.ImageTransparency-.1)<.02 and hex(w.brush_.ImageColor3)=="#4A66B8",say);k+=1
			elseif l.calque=="la Porte, au bout du chemin" then assert(near(w.gate,1) and w.gate.ImageTransparency<.02 and w.gate.ZIndex>w.brush_.ZIndex,say);k+=1
			elseif l.calque=="trait" then local b=Gui.box(w.red);assert(math.abs(b.x-l.x)<=2 and math.abs(b.w-l.l)<=11 and math.abs(b.y+b.h/2-l.y-l.h/2)<=4 and hex(w.red.ImageColor3)==l.couleur,say.." "..b.x.." "..b.w.." "..b.y+b.h/2);k+=1
			elseif l.calque=="touche" then
				local found=false;for _,c in {p.otherKey.cap,p.backKey.cap,w.redKey.cap} do local b=Gui.box(c);found=found or ((if c==w.redKey.cap then math.abs(b.x+b.w-l.x-l.l)<=2 else math.abs(b.x-l.x)<=2) and math.abs(b.y-l.y)<=2 and math.abs(b.h-l.h)<=1) end;assert(found,say.." is elsewhere");k+=1
			elseif l.calque=="les cretes" then local b=Gui.box(p.ridges);assert(math.abs(b.y-l.y)<=1 and math.abs(b.h-l.h)<=1 and math.abs(p.ridges.ImageTransparency-.74)<.02);k+=1
			elseif l.calque=="retour" then local b=Gui.box(p.backDisc);assert(math.abs(b.x-l.x)<=1 and math.abs(b.y-l.y)<=1 and math.abs(b.w-l.l)<=1);k+=1 end
		end
		assert(n==(if wide then 19 else 12) and k==(if wide then 41 else 37),m[1]..": "..n.." words, "..k.." things")
		-- (the right one of a pair is the left one's mirror, and is painted from its own foot)
		for i,q in w.ways do local mirror=if i<=12 then i%2==0 else i==14
			for _,o in {q.way,q.won} do local s=o.ImageRectSize;assert((s.X<0)==mirror and o.ImageRectOffset.X==(if mirror then -s.X else 0) and o.ImageRectOffset.Y==0,"way "..i.." is not the mirror of its pair") end
			assert(if mirror then q.fade.Rotation<-91 and q.fade.Rotation>-179 else q.fade.Rotation<-1 and q.fade.Rotation>-89,"way "..i.." is painted towards "..q.fade.Rotation) end
		-- (who is out is dim, the others are not; his own is larger)
		for i,q in w.feet do local dim=table.find({1,3,5,8},i)~=nil;assert(math.abs(q.head.faint-(if dim then .55 else 0))<.02 and hex(q.head.disc.ImageColor3)==(if dim then "#3A4676" else "#8FA3DA") and q.head.ring.Visible==(i==2),"seat "..i) end
		assert(not w.door.head.box.Visible and w.watch.Visible==not wide and p.otherWord.Visible==wide and w.weekWord.Visible==wide)
	end
	Q.name,Q.week=name,week
end)

-- ------------------------------------------------------------------ what it reads
test("what is read of a tournament: who meets whom, who is out and where, each stretch, what is left to settle",function()
	assert(#Q.SEATS==8);for i,id in Cup.Seats do assert(Q.SEATS[i]==id,"another seat "..i) end
	for m=1,7 do
		assert(Q.round(m)==Cup.roundOf(m),m)
		for _,won in {{},{2},{2,3},{2,4,6,7},{[3]=5,[4]=8},{1,3,5,7,1,5}} do local a,b=Q.pair(won,m);local x,y=Cup.pair({winners=won},m);assert(a==x and b==y,m) end
	end
	-- nothing yet: his own match, the first he can watch, nobody out
	local r=Q.read(server:view(table_("Leaf",{})))
	assert(r.me==5 and r.own.match==3 and r.foe==6 and r.round==1 and r.watch==1 and not r.owed and next(r.lost)==nil);for i=1,14 do assert(r.ways[i]==false) end
	-- he is through: the others of that round are owed; the first of them is his to watch
	r=Q.read(server:view(table_("Leaf",{[3]=5})));assert(r.owed==true and r.watch==1 and r.own.match==6 and r.foe==nil and r.round==2 and r.lost[6] and r.lostAt[6]==3 and r.ways[5] and not r.ways[6] and not r.ways[11])
	r=Q.read(server:view(table_("Leaf",{1,[3]=5,[4]=8})));assert(r.owed==true and r.watch==2 and r.foe==8)
	-- all of the round: nothing is owed; theirs of the next is not his to settle before he has won his
	r=Q.read(server:view(table_("Leaf",{1,4,5,8})));assert(not r.owed and r.watch==5 and r.own.match==6 and r.round==2 and r.lost[2] and r.lost[3] and r.lost[6] and r.lost[7] and not r.lost[1])
	r=Q.read(server:view(table_("Leaf",{1,4,5,8,[6]=5})));assert(r.owed==true and r.watch==5 and r.own.match==7 and r.foe==nil and r.round==3 and r.ways[11] and not r.ways[9] and not r.ways[12] and not r.ways[14] and r.lostAt[8]==6)
	r=Q.read(server:view(table_("Leaf",{1,4,5,8,4,5})));assert(not r.owed and r.watch==nil and r.foe==4 and r.ways[10] and not r.ways[9] and not r.ways[13])
	r=Q.read(server:view(table_("Leaf",{1,4,5,8,4,5,5},{over=true,champion=5})));assert(r.over and r.champion==5 and r.own==nil and r.watch==nil and not r.owed and r.ways[14] and not r.ways[13] and r.lost[4] and r.lostAt[4]==7)
	-- out: nothing is his to watch any more
	r=Q.read(server:view(table_("Leaf",{1,4,6,8},{out=true})));assert(r.out and r.watch==nil and not r.owed and r.lost[5] and r.lostAt[5]==3)
	r=Q.read({seats=Cup.Seats,me=1});assert(r.round==3 and r.me==1 and next(r.lost)==nil)
	-- (the shapes: eight from the feet, four from the middle, two from under the gate, a pair the mirror of the other)
	for _,M in {Q.WIDE,Q.PHONE} do
		local want={};for i=1,8 do want[i]={"a",M.seats[1]+(i-1)*M.seats[2],i%2==0} end;for i=1,4 do want[8+i]={"b",M.seats[1]+M.seats[2]*({.5,2.5,4.5,6.5})[i],i%2==0} end;want[13]={"c",M.seats[1]+M.seats[2]*1.5,false};want[14]={"c",M.seats[1]+M.seats[2]*5.5,true}
		for i,q in want do local kind,x,mirror=Q.wayOf(M,i);assert(kind==q[1] and math.abs(x-q[2])<.01 and mirror==q[3],"way "..i) end
	end
end)
test("its words: names under a head and in a line, the day and the hour by his own clock, what it brings, names in two rows only where they would touch",function()
	assert(Q.name("Sand")=="The Untouchable" and Q.name("Sand","line")=="the Untouchable" and Q.name("Sand","short")=="Untouchable");for _,id in Cup.Seats do assert(Q.name(id,"short")~="" and not string.find(Q.name(id,"short"),"^The "),id) end
	-- (31/12) os.time reads a table as London does, the page writes the hour of who reads it: his own offset is taken off, or this
	-- test is red in Paris (found by the DESIGN).
	local function at(y,mo,d,h,mi) local t=os.time({year=y,month=mo,day=d,hour=h,min=mi});local l=os.date("*t",t);return 2*t-os.time({year=l.year,month=l.month,day=l.day,hour=l.hour,min=l.min}) end
	local now=at(2026,12,27,8,0)
	assert(Q.when(now,13*3600)=="Sunday at 9 pm" and Q.when(now,13*3600-61)=="Sunday at 9 pm" and Q.when(now,4*3600)=="Sunday at 12 pm" and Q.when(now,16*3600)=="Monday at 12 am" and Q.when(now,25*3600+1500)=="Monday at 9:25 am",Q.when(now,13*3600-61))
	local w=Q.week({enabled=true,open=true,["in"]=13*3600},now);assert(w[1]=="It closes on Sunday at 9 pm" and w[2]=="closes Sunday at 9 pm" and w[3]=="Closes Sunday at 9 pm")
	w=Q.week({enabled=true,open=false,["in"]=13*3600},now);assert(w[1]=="The week's best are picked from Sunday at 9 pm" and w[2]=="ranked from Sunday at 9 pm" and w[3]=="Ranked from Sunday at 9 pm")
	assert(Q.week(nil,now)==nil and Q.week({enabled=false,["in"]=5},now)==nil and Q.week({enabled=true},now)==nil)
	local g=Q.gains({});assert(#g==2 and g[1][2]=="A title for the week" and g[2][2]==Shop.Ryo.Champion.." Ryō, "..Shop.Ryo.Finalist.." for the finalist")
	g=Q.gains({me=2,champion=2,reward={amount=150,ryo=300}});assert(#g==3 and g[1][2]=="Champion of the week" and g[2][2]=="+300 Ryō" and g[3][2]=="+150 mastery")
	g=Q.gains({me=2,champion=5,reward={amount=60,ryo=150}});assert(#g==2 and g[1][2]=="+150 Ryō" and g[2][2]=="+60 mastery");g=Q.gains({me=2,champion=5,reward={amount=0,ryo=0}});assert(#g==2 and g[1][1]=="trophy")
	local function wide(t) return #t*10 end
	local names,two=Q.rows(Cup.Seats,5,wide,200);assert(not two and #names==8 and names[5][1]=="You" and names[7][1]=="Perfect Brother" and names[7][2]==nil)
	names,two=Q.rows(Cup.Seats,1,wide,110);assert(two and names[6][1]=="Yellow" and names[6][2]=="Flash" and names[1][1]=="You" and names[4][1]=="Untouchable" and names[4][2]==nil and names[5][1]=="Hard Worker" and names[5][2]==nil and names[7][1]=="Perfect Brother")
	-- (whoever he is, at any room, no two touch unless neither can be cut)
	for me_=1,8 do for room=40,160,5 do names=Q.rows(Cup.Seats,me_,wide,room);local function long(q) return math.max(wide(q[1]),q[2] and wide(q[2]) or 0) end
		for i=1,7 do local a,b=names[i],names[i+1];assert((long(a)+long(b))/2<=room or ((a[2] or not string.find(a[1]," ")) and (b[2] or not string.find(b[1]," "))),names[i][1].." touches "..names[i+1][1]);assert(table.concat(a," ")==(if i==me_ then "You" else Q.name(Cup.Seats[i],"short"))) end end end
	names,two=Q.rows(Cup.Seats,1,wide,75);assert(names[7][2]=="Brother" and names[5][2]=="Worker" and names[2][2]=="Genius" and names[8][2]==nil);names,two=Q.rows(nil,nil,wide,10);assert(#names==0 and not two)
end)

-- ------------------------------------------------------------------ a whole tournament
-- The server's own rules, without its arenas: what the page asks for is played, `mine(match)`: whether he wins it.
local function hall(screen,sent,cup,mine)
	local h={phase="Bracket",n=0,asked={},waits=false}
	local function decide(m,seat) cup.winners[m]=seat end
	function h:answer()
		while h.n<#sent do
			h.n+=1;local action,q=sent[h.n][1],sent[h.n][2];table.insert(h.asked,action)
			if action=="CupFight" then
				local a,b=Cup.pair(cup,q.match);assert(a and b and not cup.winners[q.match] and not cup.over and not cup.out,"it asks for a match that cannot be played: "..tostring(q.match))
				if a==cup.me or b==cup.me then
					local won=mine(q.match);decide(q.match,if won then cup.me elseif a==cup.me then b else a)
					if not won then cup.out=true;for m=1,7 do if not cup.winners[m] then local x=Cup.pair(cup,m);decide(m,x) end end;cup.over=true;cup.champion=cup.winners[7];cup.eliminatedIn="X" end
				else decide(q.match,b) end
				if cup.winners[7]==cup.me then cup.over=true;cup.champion=cup.me;cup.reward={amount=150,ryo=300};cup.host=h.waits;h.phase="Champion" end
			elseif action=="CupOthers" then
				for m=1,6 do if not cup.winners[m] and Cup.through(cup,Cup.roundOf(m)) then local a,b=Cup.pair(cup,m);if a and b then decide(m,a) end end end
			end
			cup.match=if cup.over then cup.match else Cup.following(cup)
			tell(screen,cup,h.phase)
		end
	end
	function h:run(seconds) for _=1,math.ceil(seconds*10) do run(.1);h:answer() end end
	tell(screen,cup,h.phase)
	return h
end
test("won to the gate, for each of the eight: his way is painted first, the others' after it, the next rival is named, the red fights him",function()
	for seat,id in Cup.Seats do
		local screen,sent=open(1600,900);local cup=table_(id,{})
		local h=hall(screen,sent,cup,function() return true end);h.waits=seat%2==0
		local p=screen.page;local w=p.part
		h:run(1.5);assert(#h.asked==0,"it settles before he has fought")
		local first=(seat+1)//2;local foe=if seat%2==1 then seat+1 else seat-1
		assert(w.roundWord.Text=="Quarter-finals" and w.foe.Text==Q.name(id and Cup.Seats[foe]) and w.redWord.Text=="Fight "..Q.name(Cup.Seats[foe],"line") and w.next.Text=="Next, for you" and p.backWord.Text=="Leave the tournament",w.redWord.Text)
		-- (what the other says, whole, right of the gate's brush)
		local whole=w.lines[1].Text..(if w.lines[2].Visible then " "..w.lines[2].Text else "");assert(whole=="“"..w.state.own.line.."”" and whole~="“”",whole)
		for _,l in w.lines do if l.Visible then local b=text(l);assert(b.x>=1205+14 and math.abs(b.x+b.w-1536)<=1.5,l.Text.." stands at "..b.x) end end
		w.button.Activated:Fire();assert(#sent==1 and sent[1][1]=="CupFight" and sent[1][2].match==first)
		-- back from it: his stretch is being painted, his head is not there yet, the others' matches are still to come
		h:answer();run(.2);local q=w.ways[seat];assert(q.won.Visible and #q.fade.Transparency.Keypoints==4 and not w.mids[first].head.box.Visible and w.feet[foe].head.faint<.02 and not w.red.Visible and not w.watch.Visible,"his way is there at once")
		run(.5);assert(#q.fade.Transparency.Keypoints==2 and w.mids[first].head.box.Visible and w.mids[first].head.of.me and w.feet[foe].head.faint>.5 and #h.asked==1,"his head does not come")
		h:run(2.2);assert(#h.asked==2 and h.asked[2]=="CupOthers" and known(w)==4 and w.roundWord.Text=="Semi-finals" and w.red.Visible and w.state.foe,"the others are not settled")
		for m=1,4 do assert(w.mids[m].head.box.Visible and w.mids[m].head.of and not w.mids[m].disc.Visible) end
		w.button.Activated:Fire();h:run(3);assert(known(w)==6 and w.roundWord.Text=="The final" and h.asked[4]=="CupOthers",w.roundWord.Text)
		w.button.Activated:Fire();h:run(2)
		assert(h.phase=="Champion" and p:shown() and not screen.root.Visible and w.roundWord.Text=="You went through the gate" and w.door.head.box.Visible and w.door.head.of.me and w.door.head.ring.Visible and w.door.head.faint<.02 and w.ways[if seat<=4 then 13 else 14].won.Visible and not w.ways[if seat<=4 then 14 else 13].won.Visible)
		-- (those who fell on the way are dim where they stood)
		for _,list in {w.mids,w.tops} do for _,q in list do assert(math.abs(q.head.faint-(if q.head.of.me then 0 else .55))<.02,"who is out is seen as who is in") end end
		assert(math.abs(Gui.box(w.tops[1].head.disc).w-84)<=1 and math.abs(Gui.box(w.mids[1].head.disc).w-84)<=1 and math.abs(Gui.box(w.door.head.disc).w-116)<=1)
		assert(w.gains[1].word.Text=="Champion of the week" and w.gains[3].word.Text=="+150 mastery" and p.backWord.Text=="Back to the village" and not p.otherWord.Visible and w.said.line==nil and not w.lines[1].Visible)
		assert(w.redWord.Text==(if h.waits then "Face the Ōtsutsuki" else "Enter again") and w.next.Text==(if h.waits then "Its host comes down to face you" else "Champion of the week"),w.redWord.Text)
		w.button.Activated:Fire();local ask=sent[#sent];assert(ask[1]==(if h.waits then "StoryFinal" else "CupStart") and (if h.waits then ask[2].page==true else ask[2].player==id),ask[1])
		local n=#sent;run(2.1);press("B");assert(#sent==n+1 and sent[#sent][1]=="CupLeave" and Ask.q==nil,"he is asked twice")
		screen:render({phase="Selection"});assert(not p:shown() and not p.root.Visible and not w.brush_.Visible)
	end
end)
test("out: where he lost, who goes through the gate, once more or back to the village; what he won as a finalist",function()
	for lost=1,3 do
		local screen,sent=open(1600,900);local cup=table_("Leaf",{})
		local n=0;local h=hall(screen,sent,cup,function() n+=1;return n<lost end)
		local w=part(screen)
		for i=1,lost do h:run(2.5);w.button.Activated:Fire() end
		if lost==3 then cup.reward={amount=60,ryo=150} end
		h:run(2.5)
		assert(w.roundWord.Text=="Out in "..({"the quarter-finals","the semi-finals","the final"})[lost],w.roundWord.Text)
		assert(w.next.Text=="Through the gate" and w.foe.Text==Q.name(cup.seats[cup.champion]) and w.redWord.Text=="Try again" and w.door.head.of.master==cup.seats[cup.champion] and not w.door.head.ring.Visible and w.feet[5].head.faint>.5 and screen.page.backWord.Text=="Back to the village" and not screen.page.otherWord.Visible)
		if lost==3 then assert(w.gains[1].word.Text=="+150 Ryō" and w.gains[2].word.Text=="+60 mastery" and not w.gains[3].word.Visible,w.gains[1].word.Text) else assert(w.gains[1].word.Text=="A title for the week") end
		for _,q in w.tops do assert(not q.button.Visible) end;for _,q in w.mids do assert(not q.button.Visible) end
		local k=#sent;press("Return");assert(#sent==k+1 and sent[#sent][1]=="CupStart" and sent[#sent][2].player=="Leaf");run(2.2)
		press("Escape");assert(sent[#sent][1]=="CupLeave" and Ask.q==nil)
	end
end)

-- ------------------------------------------------------------------ hands
test("keys and a pad: the red, the others watched, the way out asked once; pressed, it holds; typed or under the question, nothing",function()
	local screen,sent=open(1600,900);local cup=table_("Leaf",{});local p=tell(screen,cup);local w=p.part;run(1)
	assert(w.redKey.text.Text=="Enter" and p.backKey.text.Text=="B" and p.otherKey.text.Text=="Q" and p.otherWord.Text=="Watch "..Q.name("Legion","line").." and "..Q.name("GentleFist","line") and Gui.box(w.redKey.cap).x+Gui.box(w.redKey.cap).w<Gui.box(w.red).x,p.otherWord.Text)
	press("Return",true);press("Q",true);press("B",true);assert(#sent==0 and Ask.q==nil,"typed in the chat");for _,k in {"X","E","Left","Down","Space"} do press(k) end;assert(#sent==0)
	-- one press, one ask; the red is seen pressed; nothing came of it: it is there again
	table.clear(sounds);press("Return");assert(#sent==1 and sent[1][1]=="CupFight" and sent[1][2].match==3 and sounds[1]=="brush");press("Return");w.button.Activated:Fire();press("Q");assert(#sent==1,"asked again and again")
	run(1/60);assert(math.abs(w.red.ImageTransparency-.5)<.02 and math.abs(w.redWord.TextTransparency-.5)<.02,"nothing shows that it was pressed");run(2.1);assert(w.red.ImageTransparency<.02 and w.redWord.TextTransparency<.02)
	table.clear(sounds);press("Q");assert(#sent==2 and sent[2][2].match==1 and sounds[1]=="paper");run(2.1)
	-- the way out
	press("B");assert(Ask.q and Ask.q.word=="GIVE UP?" and #sent==2);run(.5);press("Return");assert(#sent==2 and not (Ask.on and Ask.on()),"« Stay » starts his match");press("Q");press("B");assert(#sent==2);run(1);assert(Ask.q==nil and p:shown())
	press("Escape");assert(Ask.q);run(.4);Ask.answer(false);assert(sent[3][1]=="CupLeave" and #sent==3);run(1)
	p.backButton.Activated:Fire();assert(Ask.q);Ask.answer(true);run(1)
	-- (the bracket has moved on under the question: it asks about nothing)
	press("B");assert(Ask.q);screen:render({phase="Duel"});run(1);assert(Ask.q==nil and not p:shown(),"it still asks");press("Return");press("B");assert(#sent==3,"closed, it hears")
	-- a pad
	screen,sent=open(1600,900,{hand="pad"});p=tell(screen,table_("Leaf",{1,4,5,8}));w=p.part;run(1)
	assert(w.redKey.text.Text==Controls.face("A") and p.backKey.text.Text==Controls.face("B") and p.otherKey.text.Text==Controls.face("Y") and w.said.watch=="Watch "..Q.name("Legion","line").." and "..Q.name("Sand","line"))
	press("ButtonY");assert(sent[1][2].match==5);run(2.1);press("ButtonB");assert(Ask.q);run(.4);press("ButtonB");assert(sent[2][1]=="CupLeave","B on the question does not leave")
	-- (won: B leaves at once)
	screen,sent=open(1600,900,{hand="pad"});p=tell(screen,table_("Leaf",{1,4,5,8,4,5,5},{over=true,champion=5}),"Champion");run(1);press("ButtonB");assert(#sent==1 and sent[1][1]=="CupLeave" and Ask.q==nil)
end)
test("two who are to meet: pressed to watch them, or to fight if one is his; those nobody knows yet, nothing",function()
	local screen,sent=open(844,390);local cup=table_("Leaf",{1});local p=tell(screen,cup);local w=p.part;run(1)
	local can={};for _,q in w.mids do can[q.match]=q.button.Visible end;for _,q in w.tops do can[q.match]=q.button.Visible end
	assert(not can[1] and can[2] and can[3] and can[4] and not can[5] and not can[6])
	assert(w.watch.Text=="Watch another one" and w.watchButton.Visible and not w.redKey.cap.Visible and not p.otherWord.Visible and not p.backKey.cap.Visible and p.backDisc.Visible)
	table.clear(sounds);w.mids[2].button.Activated:Fire();assert(sent[1][1]=="CupFight" and sent[1][2].match==2 and sounds[1]=="paper");run(2.1);table.clear(sounds);w.mids[3].button.Activated:Fire();assert(sent[2][2].match==3 and sounds[1]=="brush");run(2.1)
	w:meet(1);w:meet(5);w:meet(7);assert(#sent==2,"a match that is not to be played");w.watchButton.Activated:Fire();assert(sent[3][2].match==2);run(2.1)
	-- (a meeting nobody knows yet is less seen than one to play)
	assert(w.tops[1].disc.ImageTransparency>.35 and w.tops[1].sign.ImageTransparency>.5 and w.mids[2].disc.ImageTransparency<.02 and w.mids[2].sign.ImageTransparency<.02)
	tell(screen,table_("Leaf",{1,4,5}));run(1.2);assert(w.watch.Text=="Watch another one" and w.tops[1].button.Visible);tell(screen,table_("Leaf",{1,4,5,8,5}));run(1)
	tell(screen,table_("Leaf",{1,4,5,8}));run(1);assert(w.watch.Text=="Watch the other one");p.backButton.Activated:Fire();assert(Ask.q);Ask.close()
	tell(screen,table_("Leaf",{1,4,6,8,4,8,8},{out=true,over=true,champion=8}));run(1.5);assert(not w.watch.Visible and not w.watchButton.Visible);local n=#sent;w:second();assert(#sent==n)
end)
test("the same told twice is not drawn again; a packet lost is asked for again; another tournament starts from nothing",function()
	local screen,sent=open(1600,900);local p=tell(screen,table_("Leaf",{}));local w=p.part;run(1.5)
	assert(w.red.ImageTransparency<.02);tell(screen,table_("Leaf",{}));run(1/60);assert(w.red.ImageTransparency<.02 and w.next.TextTransparency<.02,"it comes in again")
	-- his win: the others are asked for, and again if nothing comes; never twice at once
	tell(screen,table_("Leaf",{[3]=5}));run(1.4);assert(#sent==1 and sent[1][1]=="CupOthers");run(2);assert(#sent==1);run(1.5);assert(#sent==2,"lost, it is not asked for again")
	-- they come one after the other: a head already there stays
	tell(screen,table_("Leaf",{1,[3]=5}));run(1.2);local h=w.mids[1].head;assert(h.box.Visible and h.of.master=="Legion" and w.mids[3].head.box.Visible);tell(screen,table_("Leaf",{1,4,5,8}));run(1/60);assert(h.box.Visible and w.ways[1].won.Visible and #w.ways[1].fade.Transparency.Keypoints==2 and not w.mids[2].head.box.Visible,"what was there comes again");run(1.2);assert(w.mids[2].head.box.Visible and w.mids[4].head.of.master=="Copycat")
	-- another tournament, another seat: nothing of the one before
	tell(screen,table_("Leaf",{1,4,6,8,4,8,8},{out=true,over=true,champion=8}));run(1.5);tell(screen,table_("Leaf",{}));run(1/60);assert(not w.mids[1].head.box.Visible and not w.door.head.box.Visible,"nobody's head goes away slowly");run(1);assert(not w.mids[1].head.box.Visible and not w.door.head.box.Visible and not w.ways[1].won.Visible and known(w)==0 and w.feet[5].head.faint<.02)
	tell(screen,table_("Legion",{}));run(1);assert(w.feet[1].name.Text=="You" and w.feet[1].head.of.me and w.feet[5].name.Text==Q.name("Leaf","short") and w.feet[5].head.of.master=="Leaf" and w.feet[1].head.ring.Visible and not w.feet[5].head.ring.Visible)
	-- back from a duel: what he had seen is there at once, what he has just won is painted, then what the others have won since
	tell(screen,table_("Legion",{1,4,5,8}));run(2);screen:render({phase="Duel"});run(.3);assert(not p:shown());tell(screen,table_("Legion",{1,4,5,8,1,8}));run(.1)
	assert(w.ways[1].at<clock-1 and #w.ways[1].fade.Transparency.Keypoints==2 and w.ways[4].at<clock-1 and w.ways[9].at>clock and w.ways[12].at>w.ways[9].at+.3 and not w.tops[1].head.box.Visible,"all of his way is painted again");run(1.6);assert(w.mids[1].head.of.me and w.mids[2].head.of.master=="Sand" and w.mids[2].head.box.Visible and w.tops[1].head.of.me and w.tops[1].head.box.Visible and w.tops[2].head.box.Visible)
	-- (one he comes to on its way: the others' stretches are there, his own are painted)
	screen=open(1600,900);p=tell(screen,table_("Legion",{1,4,5,8}));w=p.part;run(.1);assert(w.ways[4].at==-9 and w.ways[1].at>clock and w.ways[4].won.Visible and not w.ways[1].won.Visible)
	assert(w.mids[2].born.x==1 and w.mids[2].head.of.master=="Sand" and w.mids[1].born.x==0,"the heads that were there grow again")
	-- (another one, with the same fighter, its first packets lost: nothing of the one before is taken for seen)
	run(1.5);tell(screen,table_("Legion",{1,3}));assert(w.ways[1].at>clock-.01 and w.ways[3].at>w.ways[1].at and w.mids[3].seat==nil)
	run(1.5);tell(screen,table_("Legion",{1,4,5,8}));run(1.5)
	-- (his head and the next one's are drawn live, the others' now and then)
	for i,q in w.feet do assert(q.head.pace==(if i==1 or i==4 then nil else Q.PACE),"seat "..i) end;for _,q in w.mids do assert(q.head.pace==(if q.match==1 then nil else Q.PACE)) end
end)

-- ------------------------------------------------------------------ windows
test("at every window, at every moment of it: all inside, apart, readable, under a thumb",function()
	local STATES={{{}},{{[3]=5}},{{1,4,5,8}},{{2,3,5,7,3,5}},{{1,4,5,8,4,5,5},{over=true,champion=5,reward={amount=150,ryo=300},host=true},"Champion"},{{1,3,6,7,3,7,7},{out=true,over=true,champion=7,reward={amount=60,ryo=150}}}}
	local function each(s,what,k)
		bar=s[3]
		local screen=open(s[1],s[2],{hand=what});local q=STATES[k]
		-- (he is in turn each of the four whose names are the longest)
		local cup=table_("Leaf",q[1],q[2]);local p=tell(screen,cup,q[3]);local w=p.part;run(1.4)
		local at=s[1].."x"..s[2].." "..what.." "..k
		local boxes={}
		for _,o in said(p) do
			assert(o.TextSize>=13,at..": « "..o.Text.." » is "..o.TextSize)
			if o.Parent.Name~="Key" then local b=text(o);table.insert(boxes,{o.Text,b.x,b.y+b.h*.14,b.x+b.w,b.y+b.h*.86}) end
		end
		local function box(name,o) if seen(o,p.root) then local b=Gui.box(o);table.insert(boxes,{name,b.x,b.y,b.x+b.w,b.y+b.h}) end end
		for _,c in {{"key B",p.backKey},{"key Q",p.otherKey},{"key",w.redKey}} do box(c[1],c[2].cap) end
		if what=="touch" then for _,c in {w.redKey.cap,p.backKey.cap,p.otherKey.cap} do assert(not seen(c,p.root),at..": a key under a finger") end end
		if s[2]<560 then box("back",p.backDisc);assert(Gui.box(p.backDisc).x>=bar,at..": the way back is under Roblox's buttons") end
		for i,q in w.gains do if q.sign.Visible then box("sign "..i,q.sign) end end
		-- (the heads: their discs, his with its ring)
		for i,h in w.feet do local b=Gui.box(h.head.disc);table.insert(boxes,{"head "..i,b.x+b.w*.06,b.y+b.h*.06,b.x+b.w*.94,b.y+b.h*.94}) end
		for _,list in {w.mids,w.tops} do for _,h in list do local b=Gui.box(if h.head.box.Visible then h.head.disc else h.disc);table.insert(boxes,{"meeting "..h.match,b.x+2,b.y+2,b.x+b.w-2,b.y+b.h-2}) end end
		local b=Gui.box(p.name.gui);table.insert(boxes,{"title",b.x,b.y+1,b.x+p.name.width,b.y+p.name.cap})
		-- (what is written does not stand on the gate, nor where its brush is thick)
		local g=Gui.box(w.gate);table.insert(boxes,{"gate",g.x+g.w*.02,g.y+g.h*.2,g.x+g.w*.98,g.y+g.h*.76})
		for i,m in boxes do
			assert(m[2]>=0 and m[4]<=s[1]+.5 and m[3]>=0 and m[5]<=s[2]+.5,string.format("%s: « %s » leaves the screen (%.0f %.0f %.0f %.0f)",at,m[1],m[2],m[3],m[4],m[5]))
			assert(m[1]=="gate" or m[3]>=57 or m[2]>=bar or s[3]==0,at..": « "..m[1].." » is under Roblox's buttons")
			for j=i+1,#boxes do local o=boxes[j]
				-- (through the gate: the head that goes in it)
				assert(m[4]<=o[2]+1.5 or o[4]<=m[2]+1.5 or m[5]<=o[3]+1.5 or o[5]<=m[3]+1.5,string.format("%s: « %s » (%.0f %.0f %.0f %.0f) on « %s » (%.0f %.0f %.0f %.0f)",at,m[1],m[2],m[3],m[4],m[5],o[1],o[2],o[3],o[4],o[5])) end
		end
		local pressed={}
		for _,o in p.root:GetDescendants() do if o:IsA("TextButton") and seen(o,p.root) then local q=Gui.box(o);assert(q.w>=43.5 and q.h>=43.5,at..": "..o.Name.." is "..q.w.." by "..q.h);table.insert(pressed,{o.Name,q}) end end
		assert(#pressed>=(if k==2 then 1 else 2),at..": "..#pressed.." buttons")
		for i,m in pressed do for j=i+1,#pressed do
			local a,c=m[2],pressed[j][2]
			assert(math.min(a.x+a.w,c.x+c.w)-math.max(a.x,c.x)<=1.5 or math.min(a.y+a.h,c.y+c.h)-math.max(a.y,c.y)<=1.5,string.format("%s: %s is under %s",at,m[1],pressed[j][1]))
		end end
	end
	for _,s in {{1600,900,0},{800,600,140},{1280,720,162},{1920,1080,162},{2560,1080,162},{1292,860,162},{1024,768,140},{1194,834,140},{844,390,0},{844,390,104},{932,430,104},{667,375,104},{693,320,104},{640,360,104},{568,320,104}} do
		for _,what in {"keys","touch"} do if s[2]>=560 or what=="touch" then for k=1,#STATES do each(s,what,k) end end end
	end
	bar=0
end)

test("a wide or a tall window keeps the hill whole and in the middle; names in two rows lift it; the two ways at the foot stay apart",function()
	local screen=open(2560,1080);local p=tell(screen,table_("Leaf",{1,4,5,8}));local w=p.part;run(1.5)
	local u,over=1.2,(2560-1920)/2
	local function mid(o) local b=Gui.box(o);return b.x+b.w/2,b.y+b.h/2 end
	for i=1,8 do local x,y=mid(w.feet[i].head.disc);assert(math.abs(x-over-(130+(i-1)*191)*u)<=1 and math.abs(y-708*u)<=1,"seat "..i.." "..x) end
	local g,b=Gui.box(w.gate),Gui.box(w.brush_);assert(math.abs(g.x+g.w/2-1280)<=1 and math.abs(b.x-over-395*u)<=1 and math.abs(Gui.box(w.red).x+Gui.box(w.red).w-(2560-(1600-1558)*u))<=2,"the gate is not in the middle")
	local q=w.ways[13].way;assert(math.abs(Gui.box(q).x+Gui.box(q).w-1280)<=6,"the last way does not reach the gate")
	screen=open(1200,900);p=tell(screen,table_("Leaf",{1,4,5,8}));w=p.part;run(1.5);u=.75
	for _,i in {1,8} do local x,y=mid(w.feet[i].head.disc);assert(math.abs(x-(130+(i-1)*191)*u)<=1 and math.abs(y-(900-(900-708)*u))<=1) end;assert(math.abs(Gui.box(w.gate).y-(900-906*u))<=1,"the gate does not stand on its hill")
	-- a small phone: the hill goes up by what its second rows need, whole; one where they fit does not move it
	bar=104;screen=open(568,320);p=tell(screen,table_("Leaf",{}));w=p.part;run(1.5);u=568/844
	local _,y=mid(w.feet[1].head.disc);local lift=320-(390-318)*u-y;assert(lift>1 and lift<6,"it goes up by "..lift)
	local _,top=mid(w.tops[1].disc);assert(math.abs(320-(390-172)*u-lift-top)<=1.2 and math.abs(Gui.box(w.gate).y-(320-402*u-lift))<=1.2 and math.abs(Gui.box(w.brush_).y-(320-429*u-lift))<=1.2 and math.abs(({mid(w.mids[1].disc)})[2]-(320-(390-232)*u-lift))<=1.2,"it goes up in pieces")
	local n=0;for i,f in w.feet do if f.under.Visible then n+=1;local a,b=text(f.name),text(f.under);assert(b.y>=a.y+a.h*.9 and b.y<a.y+a.h*1.25 and math.abs(a.x+a.w/2-b.x-b.w/2)<=1 and b.y+b.h*.8<=320-Q.FOOT+1.5,f.under.Text) end end;assert(n>=2 and n<=4,n)
	assert(w.weekWord.Visible and w.weekWord.AbsolutePosition.Y-w.roundWord.AbsolutePosition.Y>=w.roundWord.TextSize+2,"the date stands on the round")
	screen=open(844,390);p=tell(screen,table_("Leaf",{}));w=p.part;run(1.5);_,y=mid(w.feet[1].head.disc);assert(math.abs(y-318)<=.6);for _,f in w.feet do assert(not f.under.Visible) end
	bar=0
	-- the date under the round where the brush leaves no room beside it
	bar=0;screen=open(844,390,{kits={exam={enabled=true,open=true,["in"]=200000}}});local week=Q.week;Q.week=function() return {"","closes Wednesday at 12:45 pm","Closes Wednesday at 12:45 pm"} end
	p=tell(screen,table_("Leaf",{}));w=p.part;run(1);assert(w.roundWord.Text=="Quarter-finals" and w.weekWord.Visible and w.weekWord.Text=="Closes Wednesday at 12:45 pm" and w.weekWord.AbsolutePosition.Y>w.roundWord.AbsolutePosition.Y+12);Q.week=week
	p:hide();ui.kits=nil;tell(screen,table_("Leaf",{[3]=6},{out=true}));run(1);assert(w.roundWord.Text=="Out in the quarter-finals" and not w.weekWord.Visible)
	-- (a small window: the second way waits for the end of the first)
	screen=open(800,600);p=tell(screen,table_("Leaf",{}));run(1);local a,k=text(p.backWord),Gui.box(p.otherKey.cap);assert(k.x-a.x-a.w>=19 and k.x-a.x-a.w<30 and Gui.box(p.otherButton).x<=k.x and Gui.box(p.otherButton).x>a.x+a.w,"the second way is "..k.x-a.x-a.w.." px after the first")
end)
test("reduced motion: all of it at once; still, a frame writes nothing; closed and opened again it makes nothing more, and nobody stays",function()
	attributes.NinjaReducedMotion=true
	local screen=open(1600,900);local p=tell(screen,table_("Leaf",{[3]=5}));local w=p.part;run(2/60)
	assert(w.ways[5].won.Visible and #w.ways[5].fade.Transparency.Keypoints==2 and w.mids[3].head.box.Visible and w.mids[3].head.of.me and w.feet[6].head.faint>.5 and w.next.TextTransparency<.02 and w.roundWord.TextTransparency<.02,"it comes in")
	attributes.NinjaReducedMotion=nil
	screen=open(1600,900);p=tell(screen,table_("Leaf",{1,4,5,8}));w=p.part;run(3)
	w.redWord.TextTransparency=.5;w.gate.ImageTransparency=.5;w.ways[1].won.ImageTransparency=.5;w.feet[1].name.TextTransparency=.5;w.tops[1].sign.ImageTransparency=.5;w.roundWord.TextTransparency=.5;p.ridges.ImageTransparency=.5
	run(1);for _,v in {w.redWord.TextTransparency,w.gate.ImageTransparency,w.ways[1].won.ImageTransparency,w.feet[1].name.TextTransparency,w.tops[1].sign.ImageTransparency,w.roundWord.TextTransparency,p.ridges.ImageTransparency} do assert(v==.5,"it writes the same thing again every frame") end
	local function count() local k=0;local function all(o) for _,c in o:GetChildren() do k+=1;all(c) end end;all(p.root);all(p.ground);return k end
	screen:render({phase="Duel"});run(.1);tell(screen,table_("Leaf",{1,4,5,8}));run(1.5);local k=count()
	for i=1,5 do screen:render({phase="Duel"});run(.2);assert(not p.root.Visible and not p.ground.Visible);tell(screen,table_(Cup.Seats[i],{1,4,5,8}));run(1.2) end;assert(count()<=k+6,"it grows: "..k.." then "..count())
	-- (closed: nobody is drawn for nothing)
	screen:render({phase="Duel"});for _,h in w:heads() do assert(h.of==nil and h.key==nil) end
	run(.1);local s=w.state;assert(s==nil)
end)

-- ------------------------------------------------------------------ who holds it
test("held by the tournament's screen: the page before it when the switch is off; the banner of a match he watches; it goes when anything else comes",function()
	local screen,sent=open(1600,900);local cup=table_("Leaf",{1,4,5,8})
	local p=tell(screen,cup);run(1);assert(screen:shown() and not screen.root.Visible and p:shown() and p.gui==ui.gui)
	-- a match he watches
	-- (31/12: the street's own line says it, « Skip » in it; the banner before it with the switch off only)
	local Say=H.load("Client/Say");local function said() for _,q in Say.list do if q.key=="watch" then return q end end return nil end
	local match={phase="Duel",spectate=true,cup=server:view(cup),human={fighterId="Legion"},bot={fighterId="Sand"}}
	screen:render(match);local line=said();assert(not screen:shown() and not screen.banner.Visible and line and line.words=="Skip" and string.find(line.phrase,"^%u%l[^%u]*, .+ against .+$") and not string.find(line.phrase,"%u%u"),line and line.phrase)
	screen:render(match);assert(said()==line,"it is said again at every packet");line.act();assert(sent[#sent][1]=="CupSkip")
	screen:render(match);assert(said());screen:render({phase="Result"});assert(said()==nil,"it stays over what comes next")
	Config.UI4=false;screen:render(match);assert(screen.banner.Visible and said()==nil and string.find(screen.bannerText.Text,"SPECTATING",1,true));Config.UI4=true
	for _,phase in {"Selection","Result","Duel"} do tell(screen,cup);run(.3);assert(p:shown());screen:render({phase=phase});assert(not screen:shown() and not p.root.Visible,phase) end
	-- the switch turned while it is there (F3, in the work places)
	tell(screen,cup);run(.3);Config.UI4=false
	local ok,err=pcall(function()
		tell(screen,cup);assert(screen.root.Visible and not p:shown() and screen:shown() and screen.shell.Visible and screen.primary.Text=="WATCH","the page before it is lost")
		screen:press("primary");assert(sent[#sent][1]=="CupFight" and sent[#sent][2]==nil)
		tell(screen,table_("Leaf",{1,4,5,8,4,5,5},{over=true,champion=5,host=true}),"Champion");assert(screen.championCard.Visible and screen.championAgain.Text=="FACE THE ŌTSUTSUKI" and not p:shown())
		screen:render({phase="Selection"});assert(not screen:shown())
	end)
	Config.UI4=true;assert(ok,err)
	tell(screen,cup);assert(p:shown() and not screen.root.Visible)
	-- (never seen with the switch off: nothing of it is made)
	Config.UI4=false;local other=open(1600,900);tell(other,cup);assert(other.page==nil and other.root.Visible);Config.UI4=true
	-- its place: a pad starts on the red, its sheets are of the game's own, the tour shows it
	local main,skin=(fs.readFile("src/Client/Main.client.luau")..fs.readFile("src/Client/PadPages.luau")),fs.readFile("src/Client/InkSkin.luau")
	assert(string.find(main,"cupScreen.page.part",1,true) and string.find(main,"ui.cupScreen=cupScreen",1,true) and string.find(skin,'"CupPage","CupPageGround"',1,true) and p.part.button==p.part.button and p.root.Name=="CupPage" and p.ground.Name=="CupPageGround",p.root.Name)
	assert(P.tag(server:view(cup))~=P.tag(server:view(cup),true) and P.tag(server:view(cup))==P.tag(server:view(table_("Leaf",{1,4,5,8}))) and P.tag(server:view(cup))~=P.tag(server:view(table_("Lion",{1,4,5,8}))) and P.tag(server:view(cup))~=P.tag(server:view(table_("Leaf",{1,4,5,7}))))
end)

for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
print("PASS "..passed.." checks of the tournament's page")
