-- (DEV 27/12, the DESIGN's V8) « WHO ARE YOU? » (Client/CreatorInk), the page at the great gate: made for real on stand-in
-- screen objects (tools/ui/gui) and laid beside the mock-ups' own measures (mesures.json: creation and its phone); then its
-- rules: what can be chosen, that every head is his own in what it offers, that he is dressed once he has stopped choosing,
-- keys, pad, wheel and finger, what it sends and that the server takes it, the lens given back, how it fits.
-- How it looks: tools/ui/dessine.py creation@1600x900 (ND_UI_ONGLET=outfit, hair, color, headband ; ND_UI_SIX), and Studio.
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
-- him: the pieces the page measures him by
local function person(tall)
	local m=Gui.new("Model");m.Name="ForgeStudio"
	local function part(name,size,at) local p=Gui.new("Part",m);p.Name=name;p.Size=V3(table.unpack(size));p.CFrame=CF.new(table.unpack(at)) return p end
	part("HumanoidRootPart",{2,2,1},{0,0,0});part("Head",{1.2,1.2,1.2},{0,1.6+(tall or 0),0});part("LeftFoot",{1,.3,1},{-.5,-2.85,0});part("RightFoot",{1,.3,1},{.5,-2.85,0})
	return m
end
local me=person()
local player={DisplayName="ForgeStudio",UserId=1,Character=me,WaitForChild=function() return screens end,GetAttribute=function() return nil end}
local function signal(list) return {Connect=function(_,fn) table.insert(list,fn);return {Disconnect=function() end} end} end
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer=player} end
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
local Q=H.load("Client/CreatorInk")
local C=H.load("Client/CreatorPanel")
local Cast=H.load("Client/PageCast")
local F=H.load("Client/FightHud")
local Body=H.load("Client/FightBody")
local UI=H.load("Client/UI")
local Shop=H.load("Shared/Shop")
local Banter=H.load("Shared/Banter")
local Controls=H.load("Shared/Controls")
local Map=H.load("Shared/HubMap")
local Face=H.load("Client/FaceCam")
Config.UI4=true
local sounds={};K.sound=function(what) table.insert(sounds,what) end
-- the heads and the bodies: what is asked of them (they are filmed in Studio)
local cams,bodies={},{}
Face.new=function(parent,o)
	local c={view=Gui.new("ViewportFrame",parent),overlay=Gui.new("Frame",parent),o=o,steps=0}
	function c:watch(model) self.model=model end
	function c:express(mood) self.mood=mood end
	function c:step() self.steps+=1 end
	function c:clear() self.model=nil end
	table.insert(cams,c);return c
end
local realBody=Body.new
local function fakeBody(holder,model,o)
	local b={holder=holder,model=model,o=o,posed=0,alive=true,at=clock,moods={}}
	b.cf=o.lens and o.lens(model)
	function b:show(v) self.seen=v end
	function b:pose(t) self.posed+=1;self.t=t end
	function b:mood(m) table.insert(self.moods,m) end
	function b:look(cf) self.cf=cf end
	function b:gone() self.alive=false end
	table.insert(bodies,b);return b
end
Body.new=fakeBody
-- (what each disc, and he, is dressed in: {ids, paint}; ready at once, or later)
local realLook=Cast.look
local dressed,wait={},0
local function look(key,ids,paint,holder)
	assert(holder and holder.Name=="Person" and holder.Visible,"he puts his clothes on where nothing is drawn")
	local q=dressed[key]
	if not q then local m=person();m.Name=key;q={model=m,ids=ids,paint=paint,at=clock};dressed[key]=q end
	return if clock-q.at>=wait then q.model else nil
end
Cast.look=look
local drops=0
local realDrop=Cast.drop
Cast.drop=function() drops+=1;realDrop() end

local function window(w,h) Gui.view={X=w,Y=h};lens.ViewportSize=roblox.Vector2.new(w,h);return Gui.new("ScreenGui",screens) end
local function run(seconds) for _=1,math.ceil(seconds*60-1e-6) do clock+=1/60;for _,fn in frames do fn(1/60) end end;assert(#warned==0,table.concat(warned," / ")) end
local function press(code,typed) H.frame();for _,fn in keys do fn({KeyCode=Enum.KeyCode[code],UserInputType=Enum.UserInputType.Keyboard,Position=V3(0,0,0)},typed==true) end end
local function hand(what) last=if what=="touch" then Enum.UserInputType.Touch else {Name=if what=="pad" then "Gamepad1" else "Keyboard"} end
local function open(w,h,what,before_)
	table.clear(frames);table.clear(keys);table.clear(moves);table.clear(ends);table.clear(bodies);table.clear(cams);table.clear(dressed);table.clear(sounds);hand(what or (if h<560 then "touch" else "keys"))
	local sent={}
	local panel=C.new(UI.kit,window(w,h),function(a,p) table.insert(sent,{a,p}) end)
	if before_ then before_(panel) end
	panel:show();run(2)
	return panel.leaf,panel,sent
end
local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local function near(what,got,want,slack) for k,v in want do assert(math.abs(got[k]-v)<=(slack or 1.5),string.format("%s: %s is %.1f, the mock-up has %.1f",what,k,got[k],v)) end end
local function hex(c) return "#"..string.upper(c:ToHex()) end
-- (what is written, not its label: in the middle of a wider one)
local function text(t)
	local x=t.AbsolutePosition.X
	if t.TextXAlignment==Enum.TextXAlignment.Center then x+=(t.AbsoluteSize.X-t.TextBounds.X)/2 end
	return {x=x,y=t.AbsolutePosition.Y,w=t.TextBounds.X,h=t.AbsoluteSize.Y}
end
local function heads(p) local out={};for _,h in p.heads do if h.choice and h.box.Visible then table.insert(out,h) end end;return out end
local function on(p) local h=nil;for _,q in p.heads do if q.choice and q.near.x>.98 then assert(not h,"two of them are looked at");h=q end end;return h end
local function tab(p,id) for i,step in C.STEPS do if step.id==id then p.words[i].button.Activated:Fire() end end;run(.6) end

-- ------------------------------------------------------------------ the mock-ups
test("the two mock-ups: the blade and its night, him, the guard's word, the title, the four words, the six heads, the red",function()
	-- (the DESIGN drew the bowl cut second)
	local before_=C.options
	C.options=function(slot) if slot~="hair" then return before_(slot) end;local all=before_(slot);local out={all[1]};for _,o in all do if o.id=="HairBowl" then table.insert(out,o) end end;for _,o in all do if o.id~="" and o.id~="HairBowl" then table.insert(out,o) end end;return out end
	local ok,err=pcall(function()
		for _,s in {{"creation",1600,900,"keys"},{"creation-telephone",844,390,"touch"}} do
			local page,phone=s[1],s[4]=="touch"
			local p=open(s[2],s[3],s[4],function(panel) panel.picks.hair="HairBowl" end)
			p.said_="Your mom would love it.";p.saidAt=0;run(.1)
			local rows=measures[page].calques
			local by,words,discs={},{},{}
			for _,l in rows do
				if l.genre=="text" then words[(l.dans or "").."/"..l.mots]=l else local n=(l.dans or "").."/"..l.calque;by[n]=by[n] or l;if l.calque=="galet" then table.insert(discs,l) end end
			end
			local function same(what,t,l,slack)
				assert(l,page..": the mock-up has no « "..what.." »")
				local b=text(t)
				local x,lx=b.x,l.x
				if l.cale=="milieu" then x,lx=b.x+b.w/2,l.x+l.l/2 end
				assert(math.abs(x-lx)<=(slack or 2) and math.abs(b.y+b.h/2-(l.y+l.h/2))<=2,string.format("%s « %s »: %.1f %.1f, the mock-up has %.1f %.1f",page,what,x,b.y+b.h/2,lx,l.y+l.h/2))
				assert(math.abs(t.TextSize-math.max(l.corps*1.21,13))<=1,page.." « "..what.." » is "..t.TextSize..", "..l.corps*1.21)
				assert(hex(t.TextColor3)==(if #l.couleur==4 then "#FFFFFF" else l.couleur),what.." is "..hex(t.TextColor3))
			end
			-- the blade: where it is at the head and at the foot, the night right of it, nothing of it on his side
			local g=by["/la lame"]
			assert(math.abs(p.edgeAt(0)-(g.x+g.l))<=1.5 and math.abs(p.edgeAt(s[3])-by["/la nuit"].x)<=1.5,"the blade goes from "..p.edgeAt(0).." to "..p.edgeAt(s[3]))
			assert(hex(p.blade.BackgroundColor3)==g.couleur and hex(p.night.BackgroundColor3)==by["/la nuit"].couleur and p.blade.ZIndex>p.night.ZIndex)
			local lean=math.rad(p.night.Rotation);local n=Vector2 and nil
			for _,q in {{p.night,1},{p.blade,-1}} do
				-- (its left edge, or the blade's right one, is the line itself: seen at three heights)
				local f,side=q[1],q[2]
				local half=f.Size.X.Offset/2
				local mx,my=f.Position.X.Offset-side*half*math.cos(lean),f.Position.Y.Offset-side*half*math.sin(lean)
				for _,y in {0,s[3]/2,s[3]} do local x=mx-(y-my)*math.tan(lean);assert(math.abs(x-p.edgeAt(y))<=1,string.format("%s at %d: %.1f, the blade is at %.1f",f.Name,y,x,p.edgeAt(y))) end
				assert(f.Size.Y.Offset*math.cos(lean)>=s[3]*1.05,f.Name.." does not reach the edges")
			end
			g=by["/coup de pinceau"];near("the brush",Gui.box(p.brush),{x=g.x,y=g.y,w=g.l},2);assert(math.abs(p.brush.ImageTransparency-.45)<.02)
			-- the ridges, in slices: together the drawing's own, each stopped at the blade
			g=by["/les cretes"]
			local low,top=0,1e9
			for i,r in p.ridges do
				local b=Gui.box(r);low=math.max(low,b.y+b.h);top=math.min(top,b.y)
				assert(math.abs(b.x+b.w-(g.x+g.l))<=2,"a slice ends at "..b.x+b.w)
				assert(b.x>=p.edgeAt(b.y)-p.blade.Size.X.Offset*1.5 and b.x<=math.max(p.edgeAt(b.y+b.h),g.x)+p.blade.Size.X.Offset,"a slice of the ridges begins at "..b.x.." where the blade is at "..p.edgeAt(b.y+b.h/2))
				if i>1 then assert(math.abs(b.y-(Gui.box(p.ridges[i-1]).y+Gui.box(p.ridges[i-1]).h))<=1,"a gap between two slices") end
				assert(math.abs(r.ImageRectOffset.X/800-(b.x-g.x)/g.l)<=.005 and math.abs(r.ImageRectOffset.Y/320-(b.y-g.y)/g.h)<=.005,"a slice shows another part of the ridges")
			end
			near("the ridges",{y=top,h=low-top},{y=g.y,h=g.h},2)
			-- him: his skull and his soles where the drawing has them (its shoes stand a little lower: his are to be seen)
			g=by["/lui, a la porte"];local b=Gui.box(p.stage)
			local skull,sole=b.y+b.h*Cast.SKULL,b.y+b.h*Cast.SOLE
			assert(skull>=g.y and skull<=g.y+g.h*.07 and sole<=s[3]-4 and sole>=s[3]*.96,"he goes from "..skull.." to "..sole)
			assert(b.x+b.w/2>g.x+g.l*.45 and b.x+b.w/2<g.x+g.l*.65,"he stands at "..b.x+b.w/2)
			-- the guard
			g=by["le garde/trait d'encre"];near("under the guard's word",Gui.box(p.stroke),{x=g.x,y=g.y,w=g.l,h=g.h},1.5);assert(p.guard.Text=="“The guards want a face.”");same("the guard",p.guard,words["le garde/« The guards want a face. »"])
			-- the title, the words
			g=by["/Lame WHO ARE YOU?"];b=Gui.box(p.title.gui);assert(math.abs(b.x-g.x)<=2 and math.abs(p.title.width-g.l)<=g.l*.03,"the title: "..b.x.." "..p.title.width)
			for i,w in {"Outfit","Hair","Colour","Headband"} do same(w,p.words[i].word,words["/"..w],3) end
			local traits={};for _,l in rows do if l.calque=="trait" and not l.dans then table.insert(traits,l) end end
			b=Gui.box(p.under);near("under « Hair »",{x=b.x,y=b.y,h=b.h},{x=traits[1].x,y=traits[1].y,h=traits[1].h},2.5);assert(math.abs(b.w-traits[1].l)<=6)
			-- the heads
			for i,h in p.heads do
				g=discs[i];near("disc "..i,Gui.box(h.disc),{x=g.x,y=g.y,w=g.l,h=g.h},1.5);assert(hex(h.disc.ImageColor3)=="#8FA3DA")
				assert(h.ring.Visible==(i==2) and h.line.Visible==(i==2),"head "..i)
			end
			g=by["/anneau"];near("the ring",Gui.box(p.heads[2].ring),{x=g.x,y=g.y,w=g.l},1.5)
			b=Gui.box(p.heads[2].line);near("under the chosen one",{x=b.x,y=b.y,h=b.h},{x=traits[2].x,y=traits[2].y,h=traits[2].h},2.5);assert(math.abs(b.w-traits[2].l)<=4)
			assert(p.name.Text=="Bowl cut");same("its name",p.name,words["/Bowl cut"]);assert(p.line.Text=="“Your mom would love it.”");same("what is said of it",p.line,words["/« Your mom would love it. »"])
			-- the actions
			same("Surprise me",p.chance,words["/Surprise me"])
			g=by["action : That's me/trait"];b=Gui.box(p.red);near("the red",{x=b.x,y=b.y+b.h/2,w=b.w},{x=g.x,y=g.y+g.h/2,w=g.l},if phone then 7 else 11);assert(hex(p.red.ImageColor3)==g.couleur)
			local l=words["action : That's me/That's me"];b=text(p.redWord);near("the red's word",{x=b.x+b.w/2,y=b.y+b.h/2},{x=l.x+l.l/2,y=l.y+l.h/2},2)
			assert(p.redKey.cap.Visible==not phone and p.chanceKey.cap.Visible==not phone)
			if not phone then
				local caps={};for _,q in rows do if q.calque=="touche" then table.insert(caps,q) end end
				near("X",Gui.box(p.chanceKey.cap),{x=caps[1].x,y=caps[1].y,w=28},1.5);b=Gui.box(p.redKey.cap);assert(p.redKey.text.Text=="Enter" and math.abs(b.x+b.w-(caps[2].x+caps[2].l))<=2 and math.abs(b.y-caps[2].y)<=1.5,"the red's key ends at "..b.x+b.w)
			end
			p.panel:hide()
		end
	end)
	C.options=before_
	assert(ok,err)
end)

-- ------------------------------------------------------------------ what can be chosen
test("what can be chosen: his own hair once, a row for each kind of clothing, every name read once and well",function()
	local size={outfit={4,11,2},hair={7,19,4},color={7,19,4},headband={1,2,1}}
	for _,step in C.STEPS do
		local rows=Q.rows(step,C.options)
		local n,seen=0,{}
		for _,row in rows do
			assert(#row>=1 and #row<=3)
			for _,q in row do
				n+=1;assert(q.slot==row[1].slot,"two kinds in a row")
				local name=Q.written(q.name);assert(name~="" and not seen[q.slot..name],step.id..": « "..name.." » twice");seen[q.slot..name]=true
				assert(not string.find(name,"•",1,true) and not string.find(name,", ,",1,true) and string.upper(string.sub(name,1,1))==string.sub(name,1,1) and string.sub(name,2)~=string.upper(string.sub(name,2)),"« "..name.." »")
				local r,c=Q.find(rows,q.slot,q.id);assert(rows[r][c]==q)
			end
		end
		local want=size[step.id];assert(#rows==want[1] and n==want[2] and math.ceil(#rows/2)==want[3],step.id..": "..#rows.." rows, "..n)
	end
	-- (and all of it is given at the gate: Server/Progression)
	local P=H.load("Server/Progression")
	for _,slot in {"top","bottom","feet","headband","hair","hairColor"} do for _,o in C.options(slot) do assert(P.createPicks({[slot]=o.id})[slot]==o.id,slot..": the server does not give "..o.name) end end
	local hair=C.options("hair");local own=0;for _,o in hair do if string.find(o.name,"OWN HAIR",1,true) then own+=1 end end;assert(own==1 and hair[1].id=="","his own hair, "..own.." times")
	assert(Q.written("GENIN TUNIC • NAVY")=="Genin tunic, navy" and Q.written("MY OWN HAIR")=="My own hair" and Q.written("YOUR OWN COLOUR")=="My own colour" and Q.written("KONOHA HEADBAND")=="Konoha headband")
	assert(Q.sentence("The guards want a face. Pick an outfit too.")=="The guards want a face." and Q.sentence("No end")=="No end" and Q.sentence(nil)=="")
end)
test("one step from a choice: along its row and on to the next, down to the next row; another kind is looked at, not changed",function()
	local hair,outfit=Q.rows(C.STEPS[2],C.options),Q.rows(C.STEPS[1],C.options)
	local all=C.options("hair")
	local picks={hair=""}
	for i=2,#all do local to=Q.beside(hair,picks,"hair",1,0);assert(to and to.pick and to.id==all[i].id,"right of "..picks.hair);picks.hair=to.id end
	assert(Q.beside(hair,picks,"hair",1,0)==nil and Q.beside(hair,picks,"hair",0,1)==nil,"past the last one")
	for i=#all-1,1,-1 do picks.hair=Q.beside(hair,picks,"hair",-1,0).id;assert(picks.hair==all[i].id) end
	assert(Q.beside(hair,picks,"hair",-1,0)==nil and Q.beside(hair,picks,"hair",0,-1)==nil)
	picks.hair=all[3].id;assert(Q.beside(hair,picks,"hair",0,1).id==all[6].id)
	picks.hair=all[18].id;assert(Q.beside(hair,picks,"hair",0,1).id==all[19].id,"a short row takes the nearest")
	-- the clothes: five tops, three trousers, three pairs of shoes
	local w={top="TopSleeveless",bottom="BottomShorts",feet="FeetBlack"}
	local to=Q.beside(outfit,w,"top",0,1);assert(to.slot=="bottom" and to.id=="BottomShorts" and not to.pick,"going down changes his trousers")
	to=Q.beside(outfit,w,"bottom",0,1);assert(to.slot=="feet" and to.id=="FeetBlack" and not to.pick)
	to=Q.beside(outfit,w,"bottom",0,-1);assert(to.slot=="top" and not to.pick)
	assert(Q.beside(outfit,w,"bottom",1,0)==nil,"the last trousers lead to a shoe");assert(Q.beside(outfit,w,"top",1,0)==nil)
	assert(Q.beside(outfit,w,"feet",1,0).id=="FeetNone")
end)

-- ------------------------------------------------------------------ whose heads they are
test("the heads are his own, each in what it offers; the chosen one smiles; a piece of clothing is looked at from near",function()
	local p,panel=open(1600,900)
	assert(p.tab==2 and C.STEPS[2].id=="hair","it opens on "..C.STEPS[p.tab].id)
	local all=C.options("hair")
	for i,h in p.heads do
		local q=dressed[h.of.look];assert(q and h.choice.id==all[i].id)
		assert(q.ids==table.concat({"TopTunicNavy","HeadbandBlue",all[i].id~="" and all[i].id or nil},","),"head "..i.." wears "..q.ids);assert(h.of.part==nil)
		assert(cams[i].model==q.model and cams[i].mood==(if i==1 then "joy" else "calm"),"head "..i.." is "..tostring(cams[i].mood))
	end
	p.heads[4].button.Activated:Fire();run(.5)
	assert(panel.picks.hair==all[4].id and on(p)==p.heads[4] and cams[4].mood=="joy" and cams[1].mood=="calm" and p.name.Text==Q.written(all[4].name))
	assert(not p.heads[1].ring.Visible and p.heads[4].ring.Visible and p.heads[4].line.Visible and not p.heads[1].line.Visible)
	-- in each colour: with the hair he has just chosen
	tab(p,"color")
	local dyes=C.options("hairColor")
	for i,h in p.heads do
		local q=dressed[h.of.look];local want=dyes[i].color
		assert(string.find(q.ids,all[4].id,1,true) and h.choice.id==dyes[i].id)
		if i==1 then assert(q.paint==nil) else assert(q.paint and q.paint:ToHex()==(if typeof(want)=="Color3" then want else roblox.Color3.fromRGB(want[1],want[2],want[3])):ToHex(),dyes[i].id) end
	end
	p.heads[2].button.Activated:Fire();run(.3);tab(p,"headband")
	assert(#heads(p)==2 and not p.heads[3].button.Visible and string.find(dressed[p.heads[1].of.look].ids,"HeadbandBlue",1,true) and string.find(dressed[p.heads[2].of.look].ids,"HeadbandNone",1,true))
	for i=1,2 do assert(string.find(dressed[p.heads[i].of.look].ids,all[4].id,1,true) and dressed[p.heads[i].of.look].paint) end
	-- his clothes: a piece from near, never one without the other
	tab(p,"outfit")
	local tops=C.options("top")
	for i,h in p.heads do
		if i==6 then assert(h.choice==nil and not h.box.Visible) else
			assert(h.of.part=="top" and h.choice.id==tops[i].id and h.shot and h.window and h.window.ClassName=="CanvasGroup" and not h.window:IsA("ViewportFrame"),"top "..i)
			assert(string.find(dressed[h.of.look].ids,"BottomPantsDark",1,true),"a bare leg under a tunic")
			local win,disc=Gui.box(h.window),Gui.box(h.disc);assert(math.abs(win.x+win.w/2-(disc.x+disc.w/2))<=1 and win.w<disc.w)
		end
	end
	p:leaf(1);run(.5)
	assert(p.slot=="bottom" and p.name.Text=="Tied pants, dark" and p.heads[1].of.part=="bottom" and p.heads[4].of.part=="feet","after the tops: "..p.name.Text)
	assert(p.heads[1].ring.Visible and p.heads[4].ring.Visible and p.heads[1].line.Visible and not p.heads[4].line.Visible,"what he wears of each kind keeps its ring")
	p.heads[6].button.Activated:Fire();run(.4);assert(panel.picks.feet=="FeetNone" and on(p)==p.heads[6] and p.name.Text=="Bare feet" and panel.picks.bottom=="BottomPantsDark")
end)
test("where a piece of clothing is looked at: the lens is in front of it, from near, and takes in its width",function()
	for part,P in Cast.PARTS do
		local cf=Cast.near(part,-3,5.2)
		local at=V3(0,-3+(P[1]+P[2])/2*5.2,0)
		assert((cf.Position-at).Unit:Dot(cf.LookVector)<-.999,part..": it looks elsewhere")
		assert(cf.Position.Z<0,part..": from behind")
		local d=(cf.Position-at).Magnitude
		local seen=2*d*math.tan(math.rad(Cast.FOV)/2);assert(seen>=1.7 and seen<=3.6 and seen>(P[2]-P[1])*5.2,part.." "..seen.." studs")
	end
	assert(Cast.near("feet",-3,5.2).Position.Y>Cast.near("bottom",-3,5.2).Position.Y-2.4 and Cast.PARTS.top[1]>.2 and Cast.PARTS.top[2]<=.84,"his face without its features would be in the window")
	local low,top=Cast.stature(me);assert(math.abs(low+3)<.01 and math.abs(top-2.2)<.01,low.." "..top)
end)

-- ------------------------------------------------------------------ him
test("he is there at once as he is; then in what he tries, once he has stopped choosing; one at a time, the one before stays until",function()
	wait=0
	table.clear(bodies)
	local p,panel=open(1600,900,"keys")
	assert(bodies[1].model==me and bodies[1].at-p.t0<=.02,"he does not come first as he is")
	assert(bodies[1].o.moves[2][1]=="PalmOn" and bodies[1].o.face=="look")
	assert(#bodies==2 and not bodies[1].alive and bodies[2].alive and p.him.body==bodies[2],"bodies: "..#bodies)
	assert(dressed[bodies[2].model.Name].ids=="TopTunicNavy,BottomPantsDark,FeetSandals,HeadbandBlue",dressed[bodies[2].model.Name].ids)
	-- five in a row, quickly: he is dressed once, in the last
	local n=#bodies
	for i=1,5 do press("Right");run(.08) end
	assert(#bodies==n,"dressed while he goes past");run(Q.PAUSE+Q.SIT+.1);assert(#bodies==n+1 and bodies[n+1].alive and bodies[n].alive and p.him.body==bodies[n],"the one before leaves too soon")
	local want=C.options("hair")[6].id;assert(string.find(bodies[n+1].model.Name,want,1,true),bodies[n+1].model.Name)
	assert(bodies[n+1].holder.ZIndex<bodies[n].holder.ZIndex,"the new one is over the one before")
	run(Q.SWAP);assert(p.him.body==bodies[n+1] and not bodies[n].alive and p.next==nil and bodies[n+1].seen==1)
	-- he looks at it where it is on him, then holds his hand out again; and his face says it
	local m=bodies[n+1].o.moves
	assert(m[1][1]=="PalmOn" and m[1][2]==0 and m[2][1]=="SideA" and m[#m][1]=="PalmOn" and #m>=5,"his moves for a new hair")
	for i=2,#m do assert(m[i][2]>m[i-1][2],"his poses are not in order") end
	assert(#bodies[n+1].moods==1);run(2);assert(bodies[n+1].moods[2]=="look" and #bodies[n+1].moods==2,"he keeps the face")
	-- another one while the first is on its way: only the last comes
	n=#bodies
	press("Right");run(Q.PAUSE+Q.SIT+.05);assert(#bodies==n+1);press("Right");run(Q.PAUSE+Q.SIT+.05);assert(#bodies==n+2)
	local alive=0;for _,b in bodies do if b.alive then alive+=1 end end;assert(alive<=2,alive.." of him");run(1);alive=0;for _,b in bodies do if b.alive then alive+=1 end end;assert(alive==1 and p.him.body==bodies[#bodies])
	-- (ready before the first one has taken his place: that one never does)
	local swap=Q.SWAP;Q.SWAP=1;n=#bodies;press("Left");run(Q.PAUSE+Q.SIT+.05);press("Left");run(Q.PAUSE+Q.SIT+.05);Q.SWAP=swap
	assert(#bodies==n+2 and not bodies[n+1].alive and bodies[n+1].holder.Parent==nil and bodies[n+2].alive and bodies[n].alive,"three of him");run(1)
	-- a body that is long to dress: the one he was stays
	wait=1.5;n=#bodies;press("Left");press("Left");press("Left");run(1);assert(#bodies==n and p.him.body.alive);run(1.5);wait=0;assert(#bodies==n+1)
	-- the same again: nothing
	n=#bodies;run(2);assert(#bodies==n)
	for slot in {top=1,bottom=1,feet=1,hair=1,hairColor=1,headband=1,set=1} do
		local r=H.load("Client/Dressing").REACT[slot] or Q.DOWN;local v=Q.moves(r)
		assert(#v>=4 and v[#v][1]=="PalmOn",slot)
		for _,q in v do assert(H.load("Client/MenuPoses")[q[1]],slot..": no pose « "..q[1].." »") end
	end
	assert(#Q.moves(nil)==1)
end)
test("he is as tall whatever stands on his head; turned by hand, he comes back",function()
	local near_=Cast.whole(-3,2.2,20)
	local size=roblox.Vector2.new(1000,1000)
	for _,turn in {0,20,90,-60} do
		local cf=Cast.whole(-3,2.2,turn)
		local _,top=Face.project(cf,Cast.FOV,size,V3(0,2.2,0));local _,low=Face.project(cf,Cast.FOV,size,V3(0,-3,0))
		assert(math.abs(top/1000-Cast.SKULL)<=.012 and math.abs(low/1000-Cast.SOLE)<=.012,turn.." degrees: "..top.." "..low)
	end
	local x=Face.project(near_,Cast.FOV,size,V3(0,0,0));assert(math.abs(x-500)<1 and near_.Position.X<0 and near_.Position.Z<0,"he is seen from the other side")
	-- (tall hair is no part of the measure)
	local tall=person();local h=Gui.new("Part",tall);h.Name="Hair";h.Size=V3(1.3,3,1.3);h.CFrame=CF.new(0,3.4,0)
	local a,b=Cast.stature(tall);local c,d=Cast.stature(me);assert(a==c and b==d)
	local p=open(1600,900)
	local rest=bodies[#bodies].cf
	-- a mouse on him, not on the heads
	local function mouse(x,y,what,kind) return {UserInputType=Enum.UserInputType[kind or "MouseButton1"],KeyCode=Enum.KeyCode.Unknown,Position=V3(x,y,0)} end
	p.root.InputBegan:Fire(mouse(500,500));assert(p.drag==500)
	for _,fn in moves do fn(mouse(700,500,nil,"MouseMovement")) end;run(.5)
	assert((bodies[#bodies].cf.Position-rest.Position).Magnitude>2 and math.abs(p.turned.x-120)<1,"he does not turn: "..p.turned.x)
	for _,fn in ends do fn(mouse(700,500)) end;run(1.2);assert((bodies[#bodies].cf.Position-rest.Position).Magnitude<.05 and p.drag==nil,"he keeps his back turned")
	p.root.InputBegan:Fire(mouse(1200,500));assert(p.drag==nil,"a click on the night turns him")
	-- a pad's second stick
	for _,fn in moves do fn({UserInputType=Enum.UserInputType.Gamepad1,KeyCode=Enum.KeyCode.Thumbstick2,Position=V3(1,0,0)}) end;run(1);assert(p.turned.x>140)
	for _,fn in moves do fn({UserInputType=Enum.UserInputType.Gamepad1,KeyCode=Enum.KeyCode.Thumbstick2,Position=V3(0,0,0)}) end;run(1.2);assert(math.abs(p.turned.x)<.5)
end)

-- ------------------------------------------------------------------ hands
test("keys, wheel, finger, pad: a choice, the next six, another word, a throw of the dice; a finger that slides chooses nothing",function()
	local p,panel,sent=open(1600,900)
	local all=C.options("hair")
	press("Right");run(.3);assert(panel.picks.hair==all[2].id);press("Down");run(.3);assert(panel.picks.hair==all[5].id and p.at==1);press("Down");run(.4);assert(panel.picks.hair==all[8].id and p.at==2 and p.heads[2].choice.id==all[8].id and on(p)==p.heads[2],"the six do not follow him")
	assert(p.marks[2].BackgroundTransparency<.05 and p.marks[1].BackgroundTransparency>.5 and p.marks[4].Visible and not (p.marks[5] and p.marks[5].Visible))
	press("Up");press("Left");run(.4);assert(panel.picks.hair==all[4].id and p.at==1)
	press("Right",true);assert(panel.picks.hair==all[4].id,"a key typed elsewhere chooses")
	-- the chevrons: only where there is somewhere to go; the choice stays
	assert(not p.turns[1].icon.Visible and not p.turns[1].button.Visible and p.turns[2].icon.Visible)
	p.turns[2].button.Activated:Fire();run(.4);assert(p.at==2 and panel.picks.hair==all[4].id and p.heads[1].choice.id==all[7].id and p.turns[1].icon.Visible and p.name.Text==Q.written(all[4].name))
	p:leaf(1);p:leaf(1);run(.4);assert(p.at==4 and not p.turns[2].icon.Visible and #heads(p)==1);p:leaf(1);assert(p.at==4)
	-- a wheel, one step at a time
	local function wheel(z) for _,fn in moves do fn({UserInputType=Enum.UserInputType.MouseWheel,KeyCode=Enum.KeyCode.Unknown,Position=V3(0,0,z)}) end end
	wheel(1);wheel(1);wheel(1);assert(p.at==3,"a turn of the wheel goes "..4-p.at);run(.3);wheel(1);run(.3);wheel(-1);assert(p.at==3)
	press("Right");run(.3);assert(p.at==1 and panel.picks.hair==all[5].id,"an arrow starts from what he has chosen")
	press("E");assert(p.tab==3);press("Q");press("Q");assert(p.tab==1);press("Q");assert(p.tab==4);run(.3)
	press("X");run(.2);assert(p.line.Text~="" and #sent==0)
	-- a finger: a tap chooses, a slide turns, and what is under it is not chosen
	p,panel=open(844,390,"touch")
	local function touch(x,y) return {UserInputType=Enum.UserInputType.Touch,KeyCode=Enum.KeyCode.Unknown,Position=V3(x,y,0)} end
	local b=p.heads[2].button
	b.InputBegan:Fire(touch(620,130));for _,fn in moves do fn(touch(600,131)) end;for _,fn in ends do fn(touch(600,131)) end;b.Activated:Fire();run(.3);assert(panel.picks.hair==all[2].id and p.at==1,"a tap that trembles")
	b.InputBegan:Fire(touch(620,130));for _,x in {600,570,540} do for _,fn in moves do fn(touch(x,132)) end end;for _,fn in ends do fn(touch(540,132)) end;b.Activated:Fire();run(.4)
	assert(p.at==2 and panel.picks.hair==all[2].id,"the finger that slides chooses")
	p.heads[1].button.InputBegan:Fire(touch(500,130));for _,fn in moves do fn(touch(560,132)) end;for _,fn in ends do fn(touch(560,132)) end;run(.3);assert(p.at==1)
	p.heads[3].button.InputBegan:Fire(touch(720,130));for _,fn in ends do fn(touch(720,130)) end;p.heads[3].button.Activated:Fire();assert(panel.picks.hair==all[3].id,"after a slide, no tap is heard")
	assert(not p.redKey.cap.Visible and not p.chanceKey.cap.Visible)
	-- a pad: the cross and the stick choose, X throws the dice, the red is what A presses
	-- (deferred work never runs here, but for this)
	local defer=env.task.defer;env.task.defer=function(fn) fn() end
	p,panel,sent=open(1600,900,"pad");env.task.defer=defer
	assert(p.redKey.text.Text==Controls.face("A") and p.chanceKey.text.Text==Controls.face("X"),p.redKey.text.Text)
	assert(focus.SelectedObject==p.button,"nothing is selected for a pad")
	press("DPadRight",true);run(.2);assert(panel.picks.hair==all[2].id)
	local function stick(x,y) for _,fn in moves do fn({UserInputType=Enum.UserInputType.Gamepad1,KeyCode=Enum.KeyCode.Thumbstick1,Position=V3(x,y,0)}) end end
	stick(.9,0);stick(1,0);assert(panel.picks.hair==all[3].id,"one push, one step");stick(0,0);stick(0,-1);assert(panel.picks.hair==all[6].id);stick(0,0)
	press("ButtonA");assert(#sent==0,"A is heard twice");p:turn(1);assert(p.tab==3);p:turn(-1);p:turn(-1);assert(p.tab==1)
	for _,o in p.root:GetDescendants() do if o:IsA("TextButton") and o~=p.button and (string.sub(o.Name,1,6)=="Choice" or o.Name=="More" or o.Name=="Less" or o.Name=="Surprise") then assert(o.Selectable==false,o.Name.." takes a pad's selection") end end
	press("ButtonX");run(.2);assert(p.line.Text~="")
end)
test("a word on it when he stays there, never the same twice in a row, all of them before one comes back",function()
	local p,panel=open(1600,900)
	assert(p.line.Text=="","it speaks before he has chosen")
	press("Right");run(.3);assert(p.line.Text=="");press("Right");run(.4);assert(p.line.Text=="","he is still choosing");run(.5);assert(string.sub(p.line.Text,1,3)=="“" and p.line.TextTransparency<.05,p.line.Text)
	local first=p.line.Text;press("Right");run(.1);assert(p.line.Text=="","the word of the one before");run(1);assert(p.line.Text~="" and p.line.Text~=first)
	local seen,before_={},nil
	for i=1,30 do local q=p:quip();assert(q~=before_,"twice in a row");before_=q;seen[q]=(seen[q] or 0)+1 end
	for _,q in Banter.Creation.quips do assert((seen[q] or 0)>=5 and seen[q]<=7,q.." "..tostring(seen[q])) end
end)

-- ------------------------------------------------------------------ what it sends
test("« Surprise me » and « That's me »: six choices the server takes, sent once; the lens, the blur and his copies are given back",function()
	local P=H.load("Server/Progression")
	local at,fov=CF.new(5,6,7),63
	lens.CFrame=at;lens.FieldOfView=fov;lens.CameraType=Enum.CameraType.Custom
	local p,panel,sent=open(1600,900)
	-- the street behind him: from the gate, ahead
	assert(lens.CameraType==Enum.CameraType.Scriptable and panel:holds() and panel:shown())
	local gate=Map.Origin+Map.Spawns.gate.at
	assert((lens.CFrame.Position-gate).Magnitude<14 and lens.CFrame.LookVector:Dot(Map.Spawns.gate.face.Unit)>.98,"it looks elsewhere than down the street")
	local blur=p.blur;assert(blur and blur.Parent==lighting and blur.Name=="NinjaCreatorBlur" and blur.Enabled and blur.Size==Q.BLUR)
	local was=table.clone(panel.picks)
	for _=1,40 do
		p.chanceButton.Activated:Fire();run(1/60)
		local got=P.createPicks(panel.picks)
		for _,slot in {"top","bottom","feet","headband","hair","hairColor"} do assert(got[slot]==panel.picks[slot],slot..": the server does not take "..tostring(panel.picks[slot])) end
	end
	run(.6);assert(p.at==(Q.find(p.rows_,"hair",panel.picks.hair)-1)//2+1 and on(p).choice.id==panel.picks.hair and p.line.Text~="")
	local picks=table.clone(panel.picks)
	local before_drops=drops
	press("Return");press("Return");p.button.Activated:Fire()
	assert(#sent==1 and sent[1][1]=="Create","sent "..#sent.." times");for _,slot in {"top","bottom","feet","headband","hair","hairColor"} do assert(sent[1][2][slot]==picks[slot],slot) end
	-- it leaves in a quarter of a second, and the lens is its own until then
	-- (in the night: it is whole when the lens is given back, and lifts then)
	assert(not panel:shown() and panel:holds() and p.root.Visible);run(Q.TIME.close/2);assert(panel:holds() and p.hold.Position.X.Offset>50 and p.veil.BackgroundTransparency<.5)
	run(Q.TIME.close/2+1/60);assert(not panel:holds() and lens.CameraType==Enum.CameraType.Custom and p.ground.Visible and p.veil.BackgroundTransparency<.2 and not p.hold.Visible,"the cut is seen: "..p.veil.BackgroundTransparency)
	run(Q.TIME.lift+2/60)
	assert(not panel:holds() and not p.root.Visible and not p.ground.Visible and lens.CameraType==Enum.CameraType.Custom and lens.FieldOfView==fov and (lens.CFrame.Position-at.Position).Magnitude<.01 and not blur.Enabled,"the lens is not given back")
	assert(drops==before_drops+1,"his looks are kept, and nobody looks at them")
	for _,b in bodies do assert(not b.alive,"a copy of him stays") end;assert(p.him==nil and p.next==nil)
	for _,c in cams do assert(c.model==nil,"a head is still filmed") end
	local steps=0;for _,c in cams do steps+=c.steps end;run(1);local after=0;for _,c in cams do after+=c.steps end;assert(steps==after)
	-- the gate did not hear him: the page again, with what he had chosen (Client/ForestIntro)
	-- (it comes out of the night, too; asked twice, it does not begin again)
	panel:show();run(1/60);assert(p.veil.BackgroundTransparency<.2 and p.hold.Visible);run(.5);assert(math.abs(p.veil.BackgroundTransparency-(1-Q.VEIL))<.01)
	local began=p.t0;panel:show();assert(p.t0==began,"it begins again");run(1);assert(panel:shown() and lens.CameraType==Enum.CameraType.Scriptable and on(p).choice.id==picks.hair and p.tab==2 and p.him)
	panel:hide();panel:show();run(1);assert(panel:shown() and p.root.Visible and p.him,"closed and opened at once, it goes");panel:hide();run(1)
	assert(not panel:holds() and lens.CameraType==Enum.CameraType.Custom)
end)
test("the village leaves it the lens; behind the switch the card he knew is there",function()
	local Hub=H.load("Client/HubClient")
	local held=true
	local hub=setmetatable({ui={creator={holds=function() return held end}}},{__index=Hub})
	assert(Hub.menuHolds(hub)==true);held=false;assert(not Hub.menuHolds(hub));hub.ui.creator=nil;assert(not Hub.menuHolds(hub))
	Config.UI4=nil
	local panel=C.new(UI.kit,window(1600,900),function() end)
	panel:show();assert(panel.root.Visible and panel:shown() and not panel.leaf and not panel:holds());panel:hide();assert(not panel:shown())
	Config.UI4=true;panel:show();assert(panel.leaf and panel.leaf:shown() and not panel.root.Visible and panel:shown());panel:hide()
	run(.5)
end)

-- ------------------------------------------------------------------ windows
test("at every window: all inside, apart, readable, under a thumb; nothing of the night's crosses the blade",function()
	for _,s in {{1600,900,0},{1280,720,162},{1920,1080,162},{2560,1080,162},{1292,860,162},{1024,768,140},{1194,834,140},{844,390,0},{844,390,104},{667,375,104},{568,320,104},{932,430,104}} do
		bar=s[3]
		local p,panel=open(s[1],s[2])
		local where=s[1].."x"..s[2]
		local phone=p.M==Q.PHONE
		assert(phone==(s[2]<560))
		local foot=Gui.box(p.ridges[#p.ridges]);assert(foot.x<=p.edgeAt(s[2]-foot.h/2)+3 and foot.x+foot.w>=s[1]-1,where..": the ridges begin at "..foot.x.." and the blade is at "..p.edgeAt(s[2]))
		for i in C.STEPS do
			p:turnTo(i,true);run(.4)
			for leaf=1,p:leaves() do
				if leaf>1 then p:leaf(1) end
				for _,slot in C.STEPS[i].slots do
					local options=C.options(slot)
					local long=options[1];for _,o in options do if #o.name>#long.name then long=o end end
					panel.picks[slot]=long.id;p.slot=slot;p.said_="The guards are pretending not to laugh.";p.saidAt=0;p.sayAt=nil;p.laid=nil;run(3/60)
					local at=where.." "..C.STEPS[i].id.." "..leaf
					local boxes={}
					local function add(what,t) if t.Visible and t.Text~="" then local q=text(t);assert(t.TextSize>=13,at..": « "..what.." » is "..t.TextSize);table.insert(boxes,{what,q.x,q.y+q.h*.14,q.x+q.w,q.y+q.h*.9}) end end
					for _,q in p.words do add(q.word.Text,q.word) end
					add("name",p.name);add("line",p.line);add("chance",p.chance);add("red",p.redWord);add("guard",p.guard)
					local b=Gui.box(p.title.gui);table.insert(boxes,{"title",b.x,b.y+2,b.x+p.title.width,b.y+p.title.cap})
					for _,q in {{"red key",p.redKey.cap},{"X",p.chanceKey.cap}} do if q[2].Visible then b=Gui.box(q[2]);table.insert(boxes,{q[1],b.x,b.y,b.x+b.w,b.y+b.h}) end end
					for k,h in p.heads do if h.choice then b=Gui.box(h.disc);table.insert(boxes,{"disc "..k,b.x,b.y,b.x+b.w,b.y+b.h});assert(h.button.AbsoluteSize.X>=44 and h.button.AbsoluteSize.Y>=44) end end
					for k,d in p.marks do if d.Visible then b=Gui.box(d);table.insert(boxes,{"mark "..k,b.x-1,b.y-1,b.x+b.w+1,b.y+b.h+1}) end end
					for k,q in p.turns do if q.icon.Visible then b=Gui.box(q.icon);table.insert(boxes,{"chevron "..k,b.x+b.w*.25,b.y,b.x+b.w*.75,b.y+b.h}) end end
					for k,m in boxes do
						assert(m[2]>=0 and m[4]<=s[1] and m[3]>=0 and m[5]<=s[2],string.format("%s: « %s » leaves the screen (%.0f %.0f %.0f %.0f)",at,m[1],m[2],m[3],m[4],m[5]))
						if m[1]~="guard" then assert(m[2]>=p.edgeAt(m[3])-2,string.format("%s: « %s » begins at %.0f, the blade is at %.0f",at,m[1],m[2],p.edgeAt(m[3]))) else assert(m[4]<=p.edgeAt(m[3]) and (bar==0 or m[3]>=56),at..": the guard's word at "..m[3]) end
						for j=k+1,#boxes do local n=boxes[j];assert(m[4]<=n[2]+.5 or n[4]<=m[2]+.5 or m[5]<=n[3]+.5 or n[5]<=m[3]+.5,string.format("%s: « %s » (%.0f %.0f %.0f %.0f) on « %s » (%.0f %.0f %.0f %.0f)",at,m[1],m[2],m[3],m[4],m[5],n[1],n[2],n[3],n[4],n[5])) end
					end
					for _,q in {p.button,p.chanceButton,p.words[1].button,p.words[4].button} do assert(q.AbsoluteSize.X>=44 and q.AbsoluteSize.Y>=44,at..": "..q.Name.." is "..tostring(q.AbsoluteSize)) end
					for _,q in p.turns do if q.button.Visible then b=Gui.box(q.button);assert(b.w>=44 and b.h>=44 and b.x+b.w<=s[1]+6,at.." "..q.button.Name) end end
					-- (his picture stays his: his feet on the screen, and none of what is read is behind him)
					b=Gui.box(p.stage);assert(b.y+b.h*Cast.SOLE<=s[2] and b.y+b.h*Cast.SKULL>=s[2]*.1,at..": he stands at "..b.y+b.h*Cast.SOLE)
				end
			end
		end
		panel:hide();run(.4)
	end
	bar=0
end)
test("a name longer than its line is written smaller, before the marks; never under what can be read",function()
	local before_=C.options
	C.options=function(slot) local all=before_(slot);if slot=="hair" then all[2].name="THE VERY LONGEST TWIN SWEPT SPIKES OF THE WHOLE VILLAGE" end;return all end
	local ok,err=pcall(function()
		for _,s in {{1600,900},{844,390},{667,375}} do
			local p,panel=open(s[1],s[2])
			local z=p.name.TextSize;p.heads[2].button.Activated:Fire();run(.4)
			local mark=Gui.box(p.marks[1])
			assert(p.name.TextSize<z and p.name.TextSize>=13,s[1]..": "..p.name.TextSize)
			assert(p.name.TextSize==13 or text(p.name).x+text(p.name).w<=mark.x,s[1]..": the name ends at "..text(p.name).x+text(p.name).w.." on the marks at "..mark.x)
			panel:hide();run(.6)
		end
	end)
	C.options=before_
	assert(ok,err)
end)
test("reduced motion: all of it at once, nothing moves; still, a frame writes nothing but the living; opened again it makes nothing more",function()
	player.GetAttribute=function(_,k) return if k=="NinjaReducedMotion" then true else nil end
	table.clear(frames);table.clear(keys);table.clear(bodies);table.clear(cams);table.clear(dressed);hand("keys")
	local panel=C.new(UI.kit,window(1600,900),function() end)
	panel:show();run(2/60);local p=panel.leaf
	assert(p.hold.Position.X.Offset==0 and p.name.TextTransparency==0 and p.red.ImageTransparency==0 and p.title.gui.Visible,"it comes in steps")
	run(1);press("Right");run(1);local b=bodies[#bodies];assert(#b.o.moves==1 and b.t==99,"he moves");assert(p.heads[2].ring.Visible)
	panel:hide();assert(not panel:holds() and not p.root.Visible,"it leaves in steps")
	player.GetAttribute=function() return nil end
	p,panel=open(1600,900);run(1.5)
	local one=roblox.UDim2.fromOffset(1,1)
	p.words[1].word.TextTransparency=.5;p.brush.ImageTransparency=.5;p.name.Position=one;p.ridges[3].Size=one;p.heads[3].disc.Size=one
	run(1);assert(p.words[1].word.TextTransparency==.5 and p.brush.ImageTransparency==.5 and p.name.Position==one and p.ridges[3].Size==one and p.heads[3].disc.Size==one,"it writes the same thing again every frame")
	press("Right");run(.2);assert(p.name.Position~=one and p.ridges[3].Size~=one)
	local function count() local n=0;local function all(o) for _,c in o:GetChildren() do n+=1;all(c) end end;all(p.root);all(p.ground);return n end
	panel:hide();run(1);panel:show();run(2);local n=count()
	for _=1,6 do panel:hide();run(.5);panel:show();run(1.6) end
	assert(count()<=n+4,"it grows: "..n.." then "..count())
	-- nobody there yet (he comes back to life): the page is there without him, he comes when he does
	panel:hide();run(1);player.Character=nil;Cast.look=function(...) return if player.Character then look(...) else nil end;table.clear(bodies);panel:show();run(1);assert(#bodies==0 and p.name.TextTransparency<.01)
	player.Character=me;run(1.5);assert(#bodies>=1 and p.him,"he never comes");Cast.look=look;panel:hide();run(1)
end)

-- ------------------------------------------------------------------ how he is dressed for it
test("his looks are made one at a time, out of sight; the last ones are kept, the one on show is never let go",function()
	Cast.look=realLook;Cast.drop()
	local Preview=H.load("Client/StylePreview")
	local before_=Preview.new
	local made={}
	Preview.new=function(parent)
		local q={parent=parent,word=Gui.new("TextLabel",parent)}
		function q:show(ids,body,paint,whole) assert(whole==true and body==me);self.ids,self.paint=ids,paint;self.model=person();table.insert(made,self);return true end
		return q
	end
	local ok,err=pcall(function()
		local box=Gui.new("Frame",screens)
		clock+=1
		assert(Cast.look("a","TopTunicNavy",nil,box)~=nil and Cast.look("b","TopTunicBlack",nil,box)==nil and #made==1,"two bodies in one frame")
		clock+=Cast.GAP+.001;local b=Cast.look("b","TopTunicBlack",nil,box);assert(b and #made==2 and made[2].ids=="TopTunicBlack");assert(Cast.look("b","TopTunicBlack",nil,box)==b and #made==2)
		assert(made[1].parent.Name=="Wardrobe" and made[1].parent.Visible and made[1].parent.Size.X.Offset<=30)
		clock+=Cast.SIT+.1;Cast.look("a","",nil,box);assert(not made[1].parent.Visible,"a dressed body goes on being drawn")
		for i=1,30 do clock+=.1;assert(Cast.look("x"..i,"HairBowl",nil,box));assert(Cast.look("a","",nil,box),"the one he looks at is let go") end
		local n=0;for _ in Cast.looks do n+=1 end;assert(n<=Cast.SHELF+1 and Cast.looks.x30 and not Cast.looks.x1,"kept: "..n)
		local frames_=0;for _,c in box:GetChildren() do if c.Name=="Wardrobe" then frames_+=1 end end;assert(frames_==n,"let go, and still there")
		-- (all of them on the screen: none is let go, whatever the shelf holds)
		local shelf=Cast.SHELF;Cast.SHELF=2;Cast.drop()
		for _=1,12 do clock+=.06;for i=1,5 do Cast.look("y"..i,"HairBowl",nil,box) end end
		for i=1,5 do assert(Cast.looks["y"..i],"one of the five on the screen is let go") end
		Cast.SHELF=shelf
		Cast.drop();n=0;for _ in Cast.looks do n+=1 end;assert(n==0 and #box:GetChildren()==0)
		assert(Cast.look("a","TopTunicNavy",nil,nil)==nil);player.Character=nil;clock+=1;assert(Cast.look("a","TopTunicNavy",nil,box)==nil);player.Character=me
	end)
	Preview.new=before_;Cast.look=look
	assert(ok,err)
end)
print("PASS "..passed.." checks of who he is")
