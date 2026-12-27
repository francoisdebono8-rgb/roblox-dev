-- (DEV 27/12, the DESIGN's V8) « Tables », the last word of the duels' page (Client/DuelTables, in Client/DuelPage): who is first,
-- by what is counted. Made for real on stand-in screen objects (tools/ui/gui) and laid beside the mock-ups' own measures
-- (mesures.json: classement and its phone); then its rules: the seven tables, this week and all time, the first three and those
-- who come after, his own line always there and what he lacks, an empty table and one nobody has read yet, long names and long
-- numbers, what moves, and the server's own writing (Server/Leaderboards) read by the page.
-- How it looks: tools/ui/dessine.py classement@1600x900 (ND_UI_CAS=vide, deux, premier, milieu, dixieme, loin, longs, toits,
-- attente), and Studio.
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
env.CFrame=roblox.CFrame
local warned={}
env.warn=function(...) table.insert(warned,table.concat({...}," ")) end
local clock=100
env.os=setmetatable({clock=function() return clock end},{__index=env.os or os})
local frames,keys={},{}
local before=env.game
local screens=Gui.new("PlayerGui")
local focus={}
local bar=0
-- (what the server writes for everyone: ReplicatedStorage.NinjaDuelBoards, a text for each table)
local folder={}
local function written() return setmetatable({GetChildren=function() local out={};for id,v in folder do table.insert(out,{Name=id,Value=v}) end;return out end},{__index=function(_,id) return folder[id] and {Name=id,Value=folder[id]} or nil end}) end
local store=setmetatable({FindFirstChild=function(_,n) return if n=="NinjaDuelBoards" then written() else nil end},{__index=function(_,k) if k=="NinjaDuelBoards" then return written() end;return before:GetService("ReplicatedStorage")[k] end})
local last={Name="Keyboard"}
env.workspace.CurrentCamera=Gui.new("Camera")
env.workspace.CurrentCamera.ViewportSize=roblox.Vector2.new(1600,900)
local me=Gui.new("Model");Gui.new("Part",me).Name="Head"
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer={DisplayName="ForgeStudio",UserId=1,Character=me,WaitForChild=function() return screens end},GetPlayerByUserId=function() return nil end} end
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end}} end
	if name=="UserInputService" then return {GamepadEnabled=true,TouchEnabled=false,KeyboardEnabled=true,InputBegan={Connect=function(_,fn) table.insert(keys,fn) end},GetLastInputType=function() return last end} end
	if name=="Lighting" then return Gui.new("Frame") end
	if name=="ReplicatedStorage" then return store end
	if name=="GuiService" then return setmetatable({TopbarInset=setmetatable({},{__index=function(_,k) return if k=="Min" then {X=bar,Y=0} else {X=1600,Y=58} end})},{__index=focus,__newindex=focus}) end
	if name=="AssetService" then return {CreateEditableImage=function(_,o) return {Size=o.Size,WritePixelsBuffer=function() end,Destroy=function() end} end} end
	if name=="HttpService" then return {JSONEncode=function(_,q) return serde.encode("json",q) end,JSONDecode=function(_,s) return serde.decode("json",s) end} end
	if name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" or name=="StarterGui" then return {} end
	return before:GetService(name)
end}
local Config=H.load("Shared/Config")
local K=H.load("Client/PageKit")
local I=H.load("Client/Ink")
local D=H.load("Client/DuelPage")
local T=H.load("Client/DuelTables")
local Cast=H.load("Client/PageCast")
local F=H.load("Client/FightHud")
local Board=H.load("Client/DuelBoard")
local Merit=H.load("Shared/Merit")
local L=H.load("Server/Leaderboards")
local Ranked=H.load("Shared/Ranked")
local C=I.C
Config.UI4=true
local sounds={};K.sound=function(what) table.insert(sounds,what) end
-- the live heads and the bodies: what is asked of them (they are filmed in Studio)
local cams={}
H.load("Client/FaceCam").new=function(parent,o)
	local c={view=Gui.new("ViewportFrame",parent),overlay=Gui.new("Frame",parent),o=o,steps=0}
	function c:watch(model) self.model=model end
	function c:express(mood) self.mood=mood end
	function c:step() self.steps+=1 end
	function c:clear() self.model=nil end
	table.insert(cams,c);return c
end
local here={}
local function body(id) if not here[id] then local m=Gui.new("Model");m.Name="Body"..id;Gui.new("Part",m).Name="Head";here[id]=m end;return here[id] end
local away={} -- (those who are not in this village)
Cast.player=function(id) return if away[id] then nil else body(id) end
local photos={}
Cast.photo=function(id,done) table.insert(photos,id);done("photo"..id) end

-- the mock-up's own names, those who follow them, and him
local WHO={{21,"Sumi",2044},{22,"Paper Yuki",1912},{23,"Clumsy Riku",1870},{24,"Jun the Echo",1801},{11,"Mimi_Lune",1766},{14,"BigGoro77",1702},{15,"nao.exe",1688},{12,"xX_Pogo_Xx",1650},{13,"HanaTheCat",1612},{16,"sleepy_nobu",1590}}
local function rows(list) local out={};for i,q in list or WHO do out[i]={rank=i,id=q[1],name=q[2],value=q[3],text=q[4]} end return out end
local function write(id,list,places) folder[id]=serde.encode("json",{id=id,title=id,rows=rows(list),at=clock,places=places}) end
local function kits(o) local r=Ranked.new();r.rating=1390;r.peak=1390;r.games=40;r.wins=26;r.run=2;r.best=5;local k={owned={Lion=true},selected="Lion",ranked=Ranked.view(r),story={},ninja={},mastery={Lion=340},merit=Merit.view({points=61,wins=20,pvpWins=3}),exam={best=0},race=0};for a,b in o or {} do k[a]=b end;return k end
local function run(seconds) for _=1,math.ceil(seconds*60-1e-6) do clock+=1/60;for _,fn in frames do fn(1/60) end end;assert(#warned==0,table.concat(warned," / ")) end
local function press(code,typed) H.frame();for _,fn in keys do fn({KeyCode=Enum.KeyCode[code]},typed==true) end end
local function hand(what) last=if what=="touch" then Enum.UserInputType.Touch else {Name=if what=="pad" then "Gamepad1" else "Keyboard"} end
local function window(w,h) Gui.view={X=w,Y=h};env.workspace.CurrentCamera.ViewportSize=roblox.Vector2.new(w,h);return Gui.new("ScreenGui",screens) end
local function open(w,h,what,k,after)
	table.clear(frames);table.clear(keys);table.clear(cams);table.clear(sounds);table.clear(photos);hand(what or (if h<560 then "touch" else "keys"))
	local got={sent=0,back=0,before={}}
	local p=D.new(window(w,h),nil,{send=function() got.sent+=1 end,back=function() got.back+=1 end,before=function(tab) table.insert(got.before,tab) end})
	p:show(k or kits(),"ranks");run(after or 1.6)
	return p,p.part,got
end
local function all() for _,b in L.Boards do write(b.id,WHO) end end
local function empty() table.clear(folder) end
local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local function near(what,got,want,slack) assert(math.abs(got-want)<=(slack or 1.5),string.format("%s is %.1f, the mock-up has %.1f",what,got,want)) end
local function seen(o,root) while o and o~=root do if o.Visible==false then return false end;o=o.Parent end return true end
local function words(root) local out={};for _,o in root:GetDescendants() do if o:IsA("TextLabel") and o.Text~="" and o.TextTransparency<.6 and seen(o,root) then table.insert(out,o) end end return out end
-- (where its letters are: a label of no width is held by its own point)
local function text(t)
	local w=t.TextBounds.X
	local x=t.Position.X.Offset-(if t.TextXAlignment==Enum.TextXAlignment.Center then w/2 elseif t.TextXAlignment==Enum.TextXAlignment.Right then w else 0)
	if t.AbsoluteSize.X>1 then x=t.AbsolutePosition.X+(if t.TextXAlignment==Enum.TextXAlignment.Center then (t.AbsoluteSize.X-w)/2 else 0) end
	return {x=x,y=t.AbsolutePosition.Y,w=w,h=t.AbsoluteSize.Y}
end
-- what stands on the lines, from the top: « 4 Jun the Echo 1,801 »
local function told(w)
	local out={}
	for i,l in w.lines do if l.name.Visible then out[i]=l.place.Text.." "..l.name.Text.." "..l.value.Text..(if l.note.Visible then " | "..l.note.Text else "") end end
	return table.concat(out," / ")
end
local function firsts(w) local out={};for i,p in w.posts do out[i]=if p.name.Visible then p.name.Text.." "..p.value.Text else "-" end return table.concat(out," / ") end

-- ------------------------------------------------------------------ the mock-ups
test("the two mock-ups: each word where it is drawn and as large; three strokes, the heads, his own line on linen",function()
	for _,phone in {false,true} do
		empty();write("Rating",WHO,{["1"]={13,1390}})
		local p,w=open(if phone then 844 else 1600,if phone then 390 else 900)
		local list=measures[if phone then "classement-telephone" else "classement"].calques
		local mine=words(p.root)
		local n=0
		for _,l in list do
			if l.genre=="text" then
				local t=({["1,262"]="1,390"})[l.mots] or l.mots
				local best,far=nil,math.huge
				for _,o in mine do if o.Text==t then
					local b=text(o)
					local function at(q,wide) return q+(if l.cale=="milieu" then wide/2 elseif l.cale=="droite" then wide else 0) end
					local d=math.sqrt((at(b.x,b.w)-at(l.x,l.l))^2+(b.y+b.h/2-(l.y+l.h/2))^2)
					if d<far then best,far=o,d end
				end end
				assert(best,"it does not say « "..t.." »")
				-- (all five words are there on a phone: « Tables » comes after « Tournament »)
				if not (phone and t=="Tables") then assert(far<=3,string.format("« %s » is %.1f px away",t,far)) end
				assert(math.abs(best.TextSize-math.max(l.corps*1.21,13))<=1,t.." is "..best.TextSize)
				if string.sub(l.couleur,1,1)=="#" then assert("#"..string.upper(best.TextColor3:ToHex())==string.upper(l.couleur),t.." is "..best.TextColor3:ToHex()) end
				n+=1
			end
		end
		assert(n==(if phone then 30 else 35),tostring(n))
		-- the strokes (turned a quarter: their picture's length is their height), the discs, the linen, the brush behind
		local strokes,discs=0,0
		local order={w.posts[1],w.posts[2],w.posts[3]}
		for _,q in w.lines do table.insert(order,q) end
		for _,l in list do
			if l.calque=="son rang" then
				strokes+=1
				local s=w.posts[strokes].stroke
				local cx,cy=s.AbsolutePosition.X+s.AbsoluteSize.X/2,s.AbsolutePosition.Y+s.AbsoluteSize.Y/2
				near("stroke "..strokes..", its middle",cx,l.x+l.l/2,3);near("its height",s.AbsoluteSize.X,l.h,6);near("its foot",cy+s.AbsoluteSize.X/2,l.y+l.h,4);near("its width",s.AbsoluteSize.Y,l.l,3)
				assert(s.Rotation==90 and "#"..string.upper(s.ImageColor3:ToHex())==string.upper(l.couleur) and s.ImageTransparency<.01)
			elseif l.calque=="galet" then
				discs+=1
				local d=order[discs].head.disc
				near("disc "..discs..", across",d.AbsolutePosition.X,l.x);near("down",d.AbsolutePosition.Y,l.y);near("its side",d.AbsoluteSize.X,l.l)
				assert(d.ImageColor3==Cast.DISC)
			elseif l.calque=="pan de lin" then
				local b,f=w.linen.body,w.linen.torn
				near("the linen, across",b.AbsolutePosition.X+b.AbsoluteSize.X*5/640,l.x,3);near("its width",b.AbsoluteSize.X*629.5/640,l.l,5);near("its top",b.AbsolutePosition.Y+3.7/104*b.AbsoluteSize.Y,l.y,3);near("its foot",f.AbsolutePosition.Y+f.AbsoluteSize.Y*20.6/28,l.y+l.h,8)
				assert("#"..string.upper(b.ImageColor3:ToHex())==string.upper(l.couleur) and b.ImageTransparency<.01)
			elseif l.calque=="coup de pinceau" then near("the brush",p.brush.AbsolutePosition.X,l.x,2);near("its top",p.brush.AbsolutePosition.Y,l.y,2);near("its side",p.brush.AbsoluteSize.X,l.l,2) end
		end
		assert(strokes==3 and discs==8)
		for _,q in order do assert(q.head.box.Visible) end
		if phone then assert(w.whenLine.Visible and not p.otherWord.Visible) else assert(p.otherWord.Text=="This week" and p.otherWord.Visible and not w.whenLine.Visible) end
	end
end)

-- ------------------------------------------------------------------ what is counted
test("seven tables, each its own in the server's; three of them have one of this week; the old page's six are all there",function()
	local known={}
	for _,q in T.WORDS do
		for _,week in {false,true} do local id=T.board(q,week,"Lion");assert(L.ById[id],"no table "..id);known[id]=true end
		assert(#q.none<=60 and #(q.one or "")<=40 and not string.find(q.none..(q.one or "")..(q.once or ""),"%.$"),q.id)
		if q.week then assert(L.ById[q.week].weekly and not L.ById[q.id].weekly and q.once) end
	end
	for _,q in Board.TABLES do assert(known[if q.id=="kit" then "Kit_Lion" else q.id],q.id.." is lost") end
	assert(#T.WORDS==7 and T.WORDS[1].name=="Rating" and T.WORDS[2].name=="Wins" and T.WORDS[3].name=="Streak","the DESIGN's three come first")
	assert(T.board(T.WORDS[4],false,nil)=="Kit_nil" and L.ById.Kit_nil==nil)
	-- (« Tournament » is a page: a table does not have its name)
	for _,q in T.WORDS do for _,t in D.TABS do assert(q.name~=t.name and q.phone~=t.name,q.name) end end
end)
test("his own line: what he has, what he lacks, what would put him there",function()
	local W={};for _,q in T.WORDS do W[q.id]=q end
	local ten=rows()
	local k=kits()
	local function own(id,week,list,place,o) local q=T.own(W[id],week,o or k,list or ten,place);return (if q.rank then q.rank.." " else "- ")..T.value(q,1,W[id].unit).." | "..(q.note or "") end
	-- the rating: the way to the next rank, whatever his place; a thousand and a word for whoever has not fought
	assert(own("Rating",false)=="- 1,390 | 60 more to Jonin" and own("Rating",false,nil,{13,1390})=="13 1,390 | 60 more to Jonin",own("Rating",false))
	assert(own("Rating",true)=="- 1,390 | Fight once this week to be on it" and own("Rating",true,nil,{12,1390})=="12 1,390 | 60 more to Jonin")
	assert(own("Rating",false,{},nil,kits({ranked=Ranked.view(Ranked.new())}))=="- 1,000 | One ranked duel, and you are on it")
	local top=Ranked.new();top.rating=Ranked.Ranks[#Ranked.Ranks].from+40;top.games=90;assert(own("Rating",false,nil,nil,kits({ranked=Ranked.view(top)}))=="- "..T.comma(top.rating).." | The highest rank there is")
	-- the others: from him to the tenth, one more to pass him; nothing to say when there is room
	assert(own("Wins",false)=="- 26 | 1,565 more to the first ten",own("Wins",false));assert(own("Wins",false,{})=="- 26 | ");assert(own("Run",false)=="- 5 | 1,586 more to the first ten")
	assert(own("Wins",true)=="-  | One win puts you on it" and own("Wins",true,nil,{31,2})=="31 2 | 1,589 more to the first ten" and own("Run",true,{},nil)=="-  | One win puts you on it")
	assert(own("kit",false)=="- 340 XP | 1,251 more to the first ten" and own("kit",false,nil,nil,kits({mastery={}}))=="-  | Fight one duel with it" and own("Merit",false)=="- 61 | 1,530 more to the first ten")
	assert(own("Exam",false)=="-  | Play the week's tournament" and own("Exam",false,nil,nil,kits({exam={best=1200}}))=="- 1,200 | 391 more to the first ten")
	assert(own("Wins",false,nil,nil,kits({ranked=Ranked.view(Ranked.new())}))=="-  | One win puts you on it")
	-- the race: a clock, and how far behind
	local race={};for i=1,10 do race[i]={5000+i,"R"..i,4000+i*10,"0:4"..i} end;race=rows(race)
	assert(own("Rooftops",false,race)=="-  | The race starts at the gate" and own("Rooftops",false,race,nil,kits({race=4231}))=="- 0:42.31 | 1.3 s behind the tenth" and own("Rooftops",false,race,{11,4101})=="11 0:41.01 | 0.1 s behind the tenth" and own("Rooftops",false,race,nil,kits({race=4050}))=="- 0:40.50 | ",own("Rooftops",false,race,nil,kits({race=4231})))
	-- (nothing is known of him yet)
	assert(own("Rating",false,nil,nil,{})=="- 1,000 | One ranked duel, and you are on it" and own("Merit",false,nil,nil,{})=="-  | One win puts you on it")
end)
test("the first three on the strokes, five after them, his own among them or last",function()
	local own={value=1390,note="60 more to Jonin"}
	local function split(list,me,o) local three,after=T.split(rows(list),me,if o==false then nil else o or own);local a,b={},{};for i=1,3 do a[i]=if three[i] then tostring(three[i].id)..(if three[i].you then "*" else "") else "-" end;for i,q in after do b[i]=(q.rank or "?")..":"..tostring(q.id)..(if q.you then "*" else "")..(if q.note then "+" else "") end;return table.concat(a," ").." | "..table.concat(b," ") end
	assert(split(WHO,1)=="21 22 23 | 4:24 5:11 6:14 7:15 ?:1*+",split(WHO,1))
	local own13={value=1390,note="n",rank=13};assert(split(WHO,1,own13)=="21 22 23 | 4:24 5:11 6:14 7:15 13:1*+")
	assert(split(WHO,14)=="21 22 23 | 4:24 5:11 6:14*+ 7:15 8:12" and split(WHO,12)=="21 22 23 | 4:24 5:11 6:14 7:15 8:12*+" and split(WHO,24)=="21 22 23 | 4:24*+ 5:11 6:14 7:15 8:12")
	assert(split(WHO,13)=="21 22 23 | 4:24 5:11 6:14 7:15 9:13*+" and split(WHO,16)=="21 22 23 | 4:24 5:11 6:14 7:15 10:16*+")
	assert(split(WHO,21)=="21* 22 23 | 4:24 5:11 6:14 7:15 8:12" and split(WHO,23)=="21 22 23* | 4:24 5:11 6:14 7:15 8:12")
	assert(split({},1)=="- - - | ?:1*+" and split({WHO[1]},1)=="21 - - | ?:1*+" and split({WHO[1],WHO[2],WHO[3],WHO[4]},1)=="21 22 23 | 4:24 ?:1*+" and split(WHO,nil,false)=="21 22 23 | 4:24 5:11 6:14 7:15 8:12")
end)

-- ------------------------------------------------------------------ the page
test("the strokes have the first of each side: second, first, third; what is counted goes up; himself is « You »",function()
	empty();all()
	local p,w=open(1600,900)
	assert(firsts(w)=="Paper Yuki 1,912 / Sumi 2,044 / Clumsy Riku 1,870",firsts(w));assert(told(w)=="4 Jun the Echo 1,801 / 5 Mimi_Lune 1,766 / 6 BigGoro77 1,702 / 7 nao.exe 1,688 / – You 1,390 | 60 more to Jonin",told(w))
	-- on a phone, one word of each
	p,w=open(844,390);assert(firsts(w)=="Yuki 1,912 / Sumi 2,044 / Riku 1,870" and string.sub(told(w),1,14)=="4 Jun the Echo",firsts(w))
	-- he is the first
	local list=table.clone(WHO);table.insert(list,1,{1,"ForgeStudio",2101});table.remove(list);empty();write("Rating",list)
	p,w=open(1600,900);assert(firsts(w)=="Sumi 2,044 / You 2,101 / Paper Yuki 1,912" and w.posts[2].head.of.me and not string.find(told(w),"You"));assert(w.linen.body.ImageTransparency>.99,"linen under nobody")
	-- he is the fifth: his line is in its place, on linen
	list=table.clone(WHO);table.insert(list,5,{1,"ForgeStudio",1790});table.remove(list);empty();write("Rating",list)
	p,w=open(1600,900);assert(told(w)=="4 Jun the Echo 1,801 / 5 You 1,790 | 60 more to Jonin / 6 Mimi_Lune 1,766 / 7 BigGoro77 1,702 / 8 nao.exe 1,688",told(w))
	assert(w.lines[2].name.TextColor3==C.ink and w.lines[1].name.TextColor3==C.ivory and w.lines[2].head.of.me and w.linen.body.ImageTransparency<.01)
	near("the linen under him",w.linen.body.AbsolutePosition.Y+3.7/104*w.linen.body.AbsoluteSize.Y,270+98-4,3);near("the next one is a step below",w.lines[3].name.AbsolutePosition.Y-w.lines[2].name.AbsolutePosition.Y,98,1)
	-- he is the fourth, the first of the lines: his linen clear of the words above it, on a phone too
	list=table.clone(WHO);table.insert(list,4,{1,"ForgeStudio",1850});table.remove(list);empty();write("Rating",list)
	for _,v in {{1600,900,266,245.5+7.9},{844,390,96,88.4+5.9}} do
		p,w=open(v[1],v[2]);assert(string.sub(told(w),1,11)=="4 You 1,850",told(w));local top=w.linen.body.AbsolutePosition.Y+3.7/104*w.linen.body.AbsoluteSize.Y
		near("his linen's head",top,v[3],2.5);assert(top>=v[4]-1,"it is over the line under the word")
	end
	-- and back among the others: his line is not left in ink
	empty();all();p,w=open(1600,900);w:turn(2);run(1);assert(w.lines[2].name.TextColor3==C.ivory and w.lines[5].name.TextColor3==C.ink)
end)
test("a word is another table, Q another time; a key, a pad, a finger; nothing is sent",function()
	empty();all()
	write("Wins",{{31,"Aya",88},{32,"Bo",80},{33,"Cy",71}});write("WeekWins",{{41,"Dai",9}});write("Kit_Lion",{{51,"Eri",4200}});write("Rooftops",{{61,"Fumi",4231,"0:42.31"}},{["1"]={14,5120}});write("Exam",{{71,"Gen",3100}})
	local p,w,got=open(1600,900)
	w.words[2].button.Activated:Fire();run(1.5)
	assert(firsts(w)=="Bo 80 / Aya 88 / Cy 71" and told(w)=="– You 26" and w.words[2].word.TextColor3==C.ivory and w.words[1].word.TextColor3==T.DIM and sounds[#sounds]=="brush",told(w))
	near("the line under the word",w.under.AbsolutePosition.X,w.words[2].word.Position.X.Offset-3,.6)
	-- the same one again: nothing
	local n=#sounds;w.words[2].button.Activated:Fire();assert(#sounds==n)
	assert(w.when.Text=="All time" and p.otherWord.Text=="This week");press("Q");run(1.5)
	assert(w.when.Text=="This week" and p.otherWord.Text=="All time" and firsts(w)=="- / Dai 9 / -" and told(w)=="– You  | One win puts you on it" and sounds[#sounds]=="paper",told(w))
	near("nothing to count: the note is at the edge",w.lines[1].note.Position.X.Offset,1522,1)
	press("Q");run(.1);assert(w.when.Text=="All time" and firsts(w)~="- / Dai 9 / -");press("Q")
	-- to the next: this week is not kept for a table that may have none
	press("Right");run(1.5);assert(w.at==3 and w.when.Text=="All time" and p.otherWord.Text=="This week");press("Right");run(1.5)
	assert(w.at==4 and firsts(w)=="- / Eri 4,200 XP / -" and told(w)=="– You 340 XP" and p.otherWord.Text=="" and not w.whenButton.Visible,told(w));press("Q");assert(w.when.Text=="All time" and w.id=="Kit_Lion")
	press("Right");run(1.5);assert(w.at==5 and firsts(w)=="- / Fumi 0:42.31 / -" and told(w)=="14 You 0:51.20",told(w))
	press("Right");press("Right");run(1.5);assert(w.at==7 and w.when.Text=="This week" and not p.otherWord.Visible and firsts(w)=="- / Gen 3,100 / -" and told(w)=="– You  | Play the week's tournament");press("Right");assert(w.at==7);press("Left");assert(w.at==6);press("Up");press("Down");assert(w.at==6)
	for _=1,9 do press("Left") end;assert(w.at==1);press("Left",true);press("Q",true);assert(w.at==1 and not w.week,"typed in the chat")
	press("Escape");assert(got.back==1 and got.sent==0)
	-- a pad: where it stands is what is counted
	local saved=env.task;env.task=setmetatable({defer=function(fn) fn() end},{__index=saved})
	p,w=open(1600,900,"pad");env.task=saved;assert(focus.SelectedObject==w.words[1].button)
	w.words[3].button.SelectionGained:Fire();run(1);assert(w.at==3 and w.button==w.words[3].button);press("ButtonY");run(.1);assert(w.week and w.when.Text=="This week")
	-- a finger: the time is a word it can press
	p,w=open(844,390);assert(w.whenLine.Visible and w.whenButton.Visible);w.whenButton.Activated:Fire();run(1);assert(w.week and w.when.Text=="This week" and w.id=="WeekRating");w.words[4].button.Activated:Fire();run(1);assert(not w.whenLine.Visible and not w.whenButton.Visible and w.words[4].word.Text=="Kit")
	-- another page and back: what he looked at is still there
	assert(w.posts[2].head.of);p:turnTo("ladder");assert(not w.root.Visible and w.posts[2].head.of==nil and w.lines[1].head.of==nil,"their heads are still filmed");p:turnTo("ranks");run(1);assert(w.at==4 and w.root.Visible and w.posts[2].head.of)
end)
test("a table with nobody on it, one that has not been read yet: they are not said the same; his own line below",function()
	empty();write("Rating",{})
	local p,w=open(1600,900,nil,kits({ranked=Ranked.view(Ranked.new())}))
	assert(w.none[1].Visible and w.none[1].Text=="Nobody yet" and w.none[2].Text=="Win a ranked duel: your name opens the table" and firsts(w)=="- / - / -" and told(w)=="– You 1,000 | One ranked duel, and you are on it",told(w))
	for _,q in w.posts do assert(not q.head.box.Visible and not q.name.Visible and math.abs(q.stroke.ImageTransparency-.6)<.01,"a stroke for nobody is faint") end
	assert(w.lines[1].name.AbsolutePosition.Y>w.none[2].AbsolutePosition.Y+w.none[2].AbsoluteSize.Y+30)
	near("its head follows",w.lines[1].head.box.AbsolutePosition.Y,w.linen.body.AbsolutePosition.Y+46,8)
	-- not read yet: nothing is claimed; it comes by itself
	w:turn(2);run(1);assert(w.none[1].Text=="Still being counted" and w.none[2].Text=="It comes within a minute or two" and told(w)=="– You ",told(w))
	write("Wins",{{31,"Aya",88}});run(2.2);assert(not w.none[1].Visible and firsts(w)=="- / Aya 88 / -",firsts(w))
	-- a phone
	empty();p,w=open(844,390);assert(w.none[1].Text=="Still being counted" and told(w)=="– You 1,390 | 60 more to Jonin")
	-- (no kit yet: there is no table to wait for)
	p,w=open(1600,900,nil,kits({owned={},needStarter=true}));w:turn(4);run(1);assert(w.none[1].Text=="Nobody yet",w.none[1].Text)
end)
test("what the server writes while he looks is there within two seconds, and nothing of it is played again",function()
	empty();write("Rating",WHO)
	local p,w=open(1600,900)
	local list=table.clone(WHO);list[1]={21,"Sumi",2060};write("Rating",list);run(.5)
	local rises=0;local h=w.posts[2].stroke.AbsoluteSize.X
	for _=1,130 do run(1/60);if math.abs(w.posts[2].stroke.AbsoluteSize.X-h)>.5 or w.posts[2].value.TextTransparency>.01 then rises+=1 end end
	assert(firsts(w)=="Paper Yuki 1,912 / Sumi 2,060 / Clumsy Riku 1,870" and rises==0,firsts(w).." "..rises)
	-- (the same thing written again is not laid again)
	local laid=0;local lay=w.lay;w.lay=function(...) laid+=1;return lay(...) end;run(5);assert(laid==0,"laid "..laid.." times for nothing");w.lay=nil
end)
test("the server's own writing, read by the page: ten rows, his place when he comes after them, a duel he has just won",function()
	empty()
	local data={}
	local l=L.new({ordered=function(name) data[name]=data[name] or {};local d=data[name];return {SetAsync=function(_,k,v) d[k]=v end,UpdateAsync=function(_,k,fn) local v=fn(d[k]);if v~=nil then d[k]=v end end,GetSortedAsync=function(_,up,n) local r={};for k,v in d do table.insert(r,{key=k,value=v}) end;table.sort(r,function(a,b) if up then return a.value<b.value end return a.value>b.value end);local page={};for i=1,math.min(n,#r) do page[i]=r[i] end;return {GetCurrentPage=function() return page end} end} end,
		now=function() return 1795200000 end,name=function(id) return "N"..id end,present=function(id) return id==1 end,publish=function(id,s) folder[id]=s end,encode=function(q) return serde.encode("json",q) end,spawn=function(fn,...) fn(...) end})
	data.NinjaDuelRating={["1"]=1390};for i=1,12 do data.NinjaDuelRating[tostring(100+i)]=2000-i*20 end
	l:refresh()
	local p,w=open(1600,900);assert(firsts(w)=="N102 1,960 / N101 1,980 / N103 1,940" and told(w)=="4 N104 1,920 / 5 N105 1,900 / 6 N106 1,880 / 7 N107 1,860 / 13 You 1,390 | 60 more to Jonin",told(w))
	-- he comes back from a duel he has won: it is there when he opens the page
	local r=Ranked.new();r.rating=1990;r.peak=1990;r.games=41;r.wins=27;r.run=3;r.best=5
	l:ranked({UserId=1,Name="ForgeStudio"},r,true)
	p,w=open(1600,900,nil,kits({ranked=Ranked.view(r)}));assert(firsts(w)=="N101 1,980 / You 1,990 / N102 1,960",firsts(w));press("Q");run(1);assert(firsts(w)=="- / You 1,990 / -");w:turn(3);run(1);assert(firsts(w)=="- / You 5 / -");press("Q");run(1);assert(firsts(w)=="- / You 3 / -",firsts(w))
end)

-- ------------------------------------------------------------------ what moves
test("the strokes rise one after the other from their foot, what is counted is counted up; then all is still; none of it for whoever asked for less",function()
	empty();all()
	local p,w=open(1600,900,nil,nil,1/60)
	local function foot(q) return q.stroke.AbsolutePosition.Y+q.stroke.AbsoluteSize.Y/2+q.stroke.AbsoluteSize.X/2 end
	local starts,full,low={},{},math.huge
	local rolled={}
	for f=2,120 do
		run(1/60)
		for i,q in w.posts do
			local h=q.stroke.AbsoluteSize.X
			assert(math.abs(foot(q)-810)<=3,"it leaves the ground: "..foot(q))
			if not starts[i] and h>q.tall*.978*.14 then starts[i]=f/60 end
			if not full[i] and h>=q.tall*.978*.99 then full[i]=f/60 end
			-- (its head stands on it all the way)
			if q.head.seen>.02 then near("head on its stroke",q.head.box.AbsolutePosition.Y,812-h/.978-150*.42,2) end
			rolled[i]=rolled[i] or {};rolled[i][q.value.Text]=true
		end
	end
	assert(starts[1]<starts[2] and starts[2]<starts[3] and math.abs(starts[2]-starts[1]-T.TIME.apart)<.03,table.concat(starts," "));assert(full[3]<.6 and full[1]-starts[1]<.32,table.concat(full," "))
	for i=1,3 do local n=0;for _ in rolled[i] do n+=1 end;assert(n>8,"its number does not roll: "..n) end
	-- at rest: not one thing is written
	assert(w.rest==true,"it never rests")
	local before={};for _,o in p.root:GetDescendants() do before[o]=table.concat({tostring(o.Position),tostring(o.Size),tostring(o.Text),tostring(o.TextTransparency),tostring(o.ImageTransparency)},"|") end
	run(1);for o,v in before do assert(table.concat({tostring(o.Position),tostring(o.Size),tostring(o.Text),tostring(o.TextTransparency),tostring(o.ImageTransparency)},"|")==v,o.Name.." still moves") end
	-- the heads are alive
	local n=0;for _,c in cams do n+=c.steps end;run(.5);local m=0;for _,c in cams do m+=c.steps end;assert(#cams==8 and m-n>=8*6 and m-n<=8*9,"looks at the heads in half a second: "..(m-n))
	-- another table: they rise again
	w:turn(6);run(1/60);assert(w.posts[2].stroke.AbsoluteSize.X<w.posts[2].tall*.3);run(1.2);assert(w.posts[2].stroke.AbsoluteSize.X>w.posts[2].tall*.97)
	-- less motion: all of it at once
	local saved=K.reduced;K.reduced=function() return true end
	p,w=open(1600,900,nil,nil,2/60)
	local function there() assert(w.posts[3].stroke.AbsoluteSize.X>=w.posts[3].tall*.97 and w.posts[3].value.Text=="1,870" and w.posts[3].value.TextTransparency<.01 and w.lines[5].name.Text=="You" and w.lines[5].name.TextTransparency<.01 and w.under.ImageTransparency<.01) end
	there();assert(w.lines[5].value.Text=="1,390");w:turn(2);run(2/60);there();K.reduced=saved
end)
test("who is not in this village has his picture, the others their live head; each his own face",function()
	empty();all();table.clear(away);away[22]=true;away[14]=true
	local p,w=open(1600,900);table.sort(photos);assert(table.concat(photos," ")=="14 22" and w.posts[1].head.photo.Visible and w.posts[1].head.photo.Image=="photo22" and not w.posts[2].head.photo.Visible,table.concat(photos," "))
	local moods={};for _,c in cams do moods[c.mood or "?"]=true end;local n=0;for _ in moods do n+=1 end;assert(n>=3,"they all have the same face");table.clear(away)
	-- (one portrait is built in a frame: eight are there in eight frames, not in half a second)
	local built=nil
	local new=H.load("Client/FaceCam").new
	H.load("Client/FaceCam").new=function(...) local c=new(...);function c:watch(model) if self.model==model or built==clock then return end;built=clock;self.model=model end;return c end
	p,w=open(1600,900,nil,nil,12/60);n=0;for _,c in cams do if c.model then n+=1 end end;H.load("Client/FaceCam").new=new;assert(n==8,"heads after a fifth of a second: "..n)
end)

-- ------------------------------------------------------------------ its room
test("on eight windows, each table, long names and long numbers: each word has its room and can be read, each thing to press its 44 px",function()
	local long={{21,"xX_TheLegendaryNinja_XxX",12345678},{22,"WWWWWWWWWWWWWWWWWWWW",9876543},{23,"Élodie_du_quatre-vingt93",9876542},{24,"WWWWWWWWWWWWWWWWWWWW",9876541},{11,"xX_TheLegendaryNinja_XxX",987654},{14,"BigGoro77",98765},{15,"さくらの忍者",9876},{12,"a",987},{13,"b",98},{16,"c",9}}
	for _,v in {{1600,900},{2560,1080},{1280,720},{1024,768,"touch"},{1180,820,"touch"},{844,390},{932,430},{667,375}} do for _,case in {"long","short","none"} do for _,b in {0,140} do
		bar=b
		empty();for _,q in L.Boards do write(q.id,if case=="long" then long elseif case=="short" then {long[1],long[2]} else {},if case=="long" then {["1"]={87,1234567}} else nil) end
		local p,w=open(v[1],v[2],v[3],nil,1.3)
		for at=1,7 do
			if at>1 then w:turn(at);run(1.3) end
			if at==3 then w:second();run(1.3) end
			local where=string.format("%dx%d, %s, table %d",v[1],v[2],case,at)
			local list={}
			for _,o in words(p.root) do
				local t=text(o)
				assert(o.TextSize>=13,where..": « "..o.Text.." » is "..o.TextSize.." px")
				assert(t.x>=-1 and t.x+t.w<=v[1]+1 and t.y>=-1 and t.y+t.h<=v[2]+1,where..": « "..o.Text.." » leaves the screen");table.insert(list,{o,t})
			end
			for i,a in list do for j=i+1,#list do local q=list[j]
				local x=math.min(a[2].x+a[2].w,q[2].x+q[2].w)-math.max(a[2].x,q[2].x);local y=math.min(a[2].y+a[2].h*.8,q[2].y+q[2].h*.8)-math.max(a[2].y+a[2].h*.2,q[2].y+q[2].h*.2)
				assert(x<=1 or y<=1,where..": « "..a[1].Text.." » and « "..q[1].Text.." » touch")
			end end
			-- a name stays on its stroke, and off the lines
			for i,q in w.posts do if q.q then local t=text(q.name);assert(t.w<=w.L.px(w.M.w)-6,where..": « "..q.name.Text.." » is wider than its stroke: "..t.w.." at "..q.name.TextSize);assert(q.x+w.L.px(w.M.w)/2<=w.L.right(w.M.list[1]+w.M.linen[1])+2,where..": a stroke under the lines") end end
			local pressed={}
			for _,o in p.root:GetDescendants() do if o:IsA("TextButton") and seen(o,p.root) and o.AbsoluteSize.X>0 then
				local a,s=o.AbsolutePosition,o.AbsoluteSize
				assert(s.X>=43.5 and s.Y>=43.5,where..": "..o.Name.." is "..s.X.."x"..s.Y);assert(a.X>=-14 and a.X+s.X<=v[1]+14 and a.Y>=-12 and a.Y+s.Y<=v[2]+12,where..": "..o.Name.." is outside")
				for _,q in pressed do local c,z=q.AbsolutePosition,q.AbsoluteSize;local x=math.min(a.X+s.X,c.X+z.X)-math.max(a.X,c.X);local y=math.min(a.Y+s.Y,c.Y+z.Y)-math.max(a.Y,c.Y);assert(x<=1 or y<=1,where..": "..o.Name.." and "..q.Name.." are one over the other") end
				table.insert(pressed,o)
			end end
		end
	end end end
	bar=0
end)
test("nothing is asked of a Roblox object that it does not have",function()
	local bad={};for k in Gui.refused do table.insert(bad,k) end;assert(#bad==0,table.concat(bad,", "))
end)
print("NinjaDuel the tables, a word of the duels' page (DESIGN V8, DEV 27/12): "..passed.." PASS")
