-- (DEV 27/12, the DESIGN's V8) The tournament's entry (Client/EntryInk, EntryPack, held by Client/CupEntry): made for real on stand-in
-- screen objects (tools/ui/gui), given the mock-ups' own pieces and laid beside their measures (mesures.json: inscription and its
-- phone); then its rules: the eight's whole trees on its walls, what comes with what, never a choice the server would refuse,
-- what is told of it, keys, pad, mouse, finger, every window, and the page that holds it.
-- How it looks: tools/ui/dessine.py inscription@1600x900, @844x390t (ND_UI_KIT, ND_UI_MUR, ND_UI_CAS), and Studio.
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
local player={DisplayName="ForgeStudio",UserId=1,Character=me,WaitForChild=function() return screens end,GetAttribute=function(_,k) return attributes[k] end,SetAttribute=function(_,k,v) attributes[k]=v end}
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
local E=H.load("Client/CupEntry")
local P=H.load("Client/EntryInk")
local Q=H.load("Client/EntryPack")
local F=H.load("Client/FightHud")
local Body=H.load("Client/FightBody")
local UI=H.load("Client/UI")
local Controls=H.load("Shared/Controls")
local Trees=H.load("Shared/SkillTrees")
local KITS=H.load("Shared/Masters").Kits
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
local BEST={};for _,k in KITS do BEST[k]=Cup.defaultBuild(k,nil) end
-- `o`: hand, kit, active (his own), best (false: the server says nothing)
local function open(w,h,o)
	o=o or {}
	for _,l in {frames,keys,moves,ends,bodies,sounds} do table.clear(l) end
	if not o.keep then E.last={} end
	hand(o.hand or (if h<560 then "touch" else "keys"))
	local sent={}
	local kit=o.kit or "Lion"
	local entry=E.new(UI.kit,window(w,h),function(a,p) table.insert(sent,{a,p}) end)
	entry:show(kit,{active=o.active or {},best=if o.best==false then nil else table.clone(BEST[kit])})
	run(1.5)
	return entry.page,entry,sent
end
local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local function hex(c) return "#"..string.upper(c:ToHex()) end
local function seen(o,root) while o and o~=root do if o.Visible==false then return false end;o=o.Parent end return true end
local function text(t)
	local x=t.AbsolutePosition.X
	if t.TextXAlignment==Enum.TextXAlignment.Center then x+=(t.AbsoluteSize.X-t.TextBounds.X)/2 end
	return {x=x,y=t.AbsolutePosition.Y,w=t.TextBounds.X,h=t.AbsoluteSize.Y}
end
local function said(p) local out={};for _,o in p.root:GetDescendants() do if o:IsA("TextLabel") and o.Text~="" and o.TextTransparency<.6 and seen(o,p.root) then table.insert(out,o) end end return out end
local function has(list,id) return table.find(list,id)~=nil end
-- The mock-up's own twelve, on this page: what is left of the drawing to compare.
local DRAWN={{"Fire","Phoenix Flower",10,true,"Great Fireball",15,true,"Dragon Flame",20,false},{"Lightning","Chidori",25,true,"Chidori Stream",15,false,"From a wall run",10,true},
	{"Wire","Wire Trap",10,true,"Wire Pin",10,true,"Wire Cancel",10,false},{"Body","Lion Combo",15,true,"Air fan",10,false,"Quick hands",10,false}}
local function drawn(p)
	local w=p.part
	local wall,kept={},{}
	for i,c in DRAWN do local items={};for r=0,2 do table.insert(items,{id=c[2+r*3],name=c[2+r*3],cost=c[3+r*3],says=""});kept[c[2+r*3]]=c[4+r*3] end;wall[i]={name=c[1],kind="tech",first=true,items=items} end
	w.walls={wall};w.tell=function(self) for _,q in self.pieces do q.taken=q.item~=nil and kept[q.item.id]==true end;self.spent=95;self.rest=false end
	w.look=function(self) self:say({"5 points left. Wire Cancel needs 10"}) end
	w:hang(1,0,0);run(2)
end

-- ------------------------------------------------------------------ the mock-ups
test("the mock-ups' own pieces: every word, every linen, the bar, the keys, the red, the brush and him where they are drawn",function()
	for _,m in {{"inscription",1600,900},{"inscription-telephone",844,390}} do
		local p=open(m[2],m[3]);drawn(p)
		local w=p.part
		local n,k,rows=0,0,measures[m[1]].calques
		local linens={}
		for _,q in w.pieces do local b=Gui.box(q.hold);table.insert(linens,{q=q,b=b}) end
		for _,l in rows do
			local say=m[1].." "..l.calque.." "..tostring(l.mots)
			if l.genre=="text" then
				-- (the pad's own letter is not a keyboard's)
				if l.mots=="A" then continue end
				local best,far=nil,math.huge
				for _,o in said(p) do if o.Text==l.mots then local b=text(o);local d=math.max(math.min(math.abs(b.x-l.x),math.abs(b.x+b.w/2-l.x-l.l/2)),math.abs(b.y+b.h/2-l.y-l.h/2));if d<far then best,far=o,d end end end
				assert(best,"it does not say « "..l.mots.." »");assert(far<=2.6,string.format("%s is %.1f px away",say,far))
				if #l.mots>1 then assert(math.abs(best.TextSize-l.corps*F.EM)<=1.1 and hex(best.TextColor3)==(if l.couleur=="#fff" then "#FFFFFF" else l.couleur),say.." is "..best.TextSize.." "..hex(best.TextColor3)) end
				if l.opacite then assert(math.abs(1-best.TextTransparency-l.opacite)<.02,say.." is seen "..1-best.TextTransparency) end
				n+=1
			elseif l.calque=="pan de lin" then
				local found=nil
				for _,x in linens do if math.abs(x.b.x-l.x-1)<=2 and math.abs(x.b.y-l.y-1)<=2 then found=x end end
				assert(found,say.." hangs elsewhere");assert(math.abs(found.b.w-(if m[2]==1600 then 214 else 124))<=1 and math.abs(found.b.h-(if m[2]==1600 then 120 else 54))<=1)
				local lit=1-found.q.lit.body.ImageTransparency
				assert(if l.couleur=="#EEE4CE" then lit>.98 and hex(found.q.lit.body.ImageColor3)==l.couleur else lit<.02 and hex(found.q.dark.body.ImageColor3)==l.couleur and found.q.dark.torn.ImageTransparency<.02,say.." is not of that colour")
				local shade=1-found.q.shade.body.ImageTransparency;assert(if l.couleur=="#EEE4CE" then shade>.98 else shade<.02,say..": its shadow")
				k+=1
			elseif l.calque=="ombre" then
				local ok=false;for _,x in linens do local b=Gui.box(x.q.under);ok=ok or (math.abs(b.x-l.x-1)<=2 and math.abs(b.y-l.y-1)<=2) end;assert(ok,say.." is elsewhere");k+=1
			elseif l.calque=="icone check" then
				local ok=false;for _,x in linens do local b=Gui.box(x.q.check);ok=ok or (math.abs(b.x+b.w/2-l.x-l.l/2)<=3 and math.abs(b.y+b.h/2-l.y-l.h/2)<=4 and x.q.check.ImageTransparency<.02) end;assert(ok,say.." is elsewhere");k+=1
			elseif l.calque=="fond" then local b=Gui.box(w.bar.back);assert(math.abs(b.x-l.x)<=3 and math.abs(b.y-l.y)<=2 and math.abs(b.w-l.l)<=6 and math.abs(b.h-l.h)<=3,say);k+=1
			elseif l.calque=="trait" then local b=Gui.box(w.red);assert(math.abs(b.x-l.x)<=2 and math.abs(b.w-l.l)<=11 and math.abs(b.y+b.h/2-l.y-l.h/2)<=4,say.." "..b.x.." "..b.w.." "..b.y+b.h/2);k+=1
			elseif l.calque=="touche" then
				local ok=false;for _,c in {p.bestKey.cap,p.otherKey.cap,p.backKey.cap,w.cap.cap} do local b=Gui.box(c);ok=ok or (math.abs(b.x+b.w-l.x-l.l)<=2 and math.abs(b.y-l.y)<=2 and math.abs(b.h-l.h)<=1) end;assert(ok,say.." is elsewhere");k+=1
			elseif l.calque=="coup de pinceau" then local b=Gui.box(p.brush);assert(math.abs(b.x-l.x)<=1 and math.abs(b.y-l.y)<=1 and math.abs(b.w-l.l)<=1 and math.abs(p.brush.ImageTransparency-.1)<.02,say);k+=1
			elseif l.calque=="lui, pret" then
				-- (in his picture: the top of his skull at .2, his soles at .933; the drawing's is cut at his hair)
				local b=Gui.box(w.stage);assert(math.abs(b.x+b.w/2-l.x-l.l/2)<=3 and math.abs(b.y+b.h*.933-l.y-l.h)<=4 and b.y+b.h*.2>l.y and b.y+b.h*.2<l.y+l.h*.06,say.." "..b.y+b.h*.2);k+=1
			elseif l.calque=="retour" then local b=Gui.box(p.backDisc);assert(math.abs(b.x-l.x)<=1 and math.abs(b.y-l.y)<=1 and math.abs(b.w-l.l)<=1);k+=1 end
		end
		assert(n==(if m[2]==1600 then 39 else 35) and k==(if m[2]==1600 then 34 else 31),m[1]..": "..n.." words, "..k.." things")
		assert(math.abs(w.bar.fill.AbsoluteSize.X/w.bar.back.AbsoluteSize.X-.95)<.01 and not w.more.Visible and not w.moreButton.Visible and not (w.marks[1] and w.marks[1].Visible),"one wall, and another is promised")
		assert(#bodies==1 and bodies[1].alive and bodies[1].seen>.98 and bodies[1].o.face=="focus" and bodies[1].o.moves[1][1]=="Power")
	end
end)

-- ------------------------------------------------------------------ the trees
test("the whole tree of each of the eight hangs there, once, as the techniques' page hangs it; no technique cut in two walls",function()
	local most=0
	for _,kit in KITS do
		local got={};local cols=E.columns(kit,3)
		for i,c in cols do
			assert(#c.items>=1 and #c.items<=3 and (c.first or cols[i-1].name==c.name) and (not c.first or i==1 or cols[i-1].name~=c.name),kit..": the columns of "..c.name)
			if not c.first then assert(#cols[i-1].items==3,kit.." "..c.name..": a hole before its next column") end
			for _,q in c.items do assert(got[q.id]==nil,kit..": "..q.id.." twice");got[q.id]=q;assert(q.name~="" and q.says~="" and not string.find(q.name,"^Learn"),kit..": "..q.id.." says « "..q.name.." » « "..q.says.." »") end
		end
		for _,n in Trees[kit].Nodes do assert(got[n.Id] and got[n.Id].cost==n.Cost,kit..": "..n.Id.." is nowhere, or at another price");got[n.Id]=nil end
		assert(next(got)==nil)
		local names=E.names(kit);local by={};for id,name in names do assert(not by[name],kit..": two are called "..name);by[name]=id end
		local walls=E.walls(cols,4)
		most=math.max(most,#walls)
		local k=0
		for w,wall in walls do
			assert(#wall>=1 and #wall<=4)
			for i,c in wall do k+=1;assert(cols[k]==c,"in another order");if i==1 and not c.first then local long=0;for _,x in cols do if x.name==c.name then long+=1 end end;assert(long>4,kit..": "..c.name.." is cut in two") end end
			local says=E.after(walls,w)
			local next_=walls[w%#walls+1];local tech,style,body=false,false,false;for _,c in next_ do tech=tech or c.kind=="tech" or c.kind=="awaken";style=style or c.kind=="style";body=body or c.kind=="body" end
			assert(says==(if w==#walls then "The first techniques" elseif tech then "More techniques" elseif style and body then "The style, the body" elseif style then "The style" else "The body"),kit.." "..w..": "..tostring(says))
		end
		assert(k==#cols)
	end
	assert(most==3,most.." walls")
	assert(E.after({{}},1)==nil and #E.walls({},4)==0 and #E.columns("nobody",3)==0)
	-- (one longer than a wall goes on to the next)
	local long={};for i=1,6 do long[i]={name="a",first=i==1,kind="style",items={}} end;local cut=E.walls(long,4);assert(#cut==2 and #cut[1]==4 and #cut[2]==2)
	table.insert(long,1,{name="b",first=true,kind="tech",items={}});cut=E.walls(long,4);assert(#cut==2 and #cut[1]==4 and #cut[2]==3)
end)
test("whatever he takes and leaves, in any order, the server lets him in; what a piece asks for comes with it",function()
	local seed=7
	local function roll(n) seed=(seed*1103515245+12345)%2147483648;return seed//65536%n+1 end
	local refused={budget=0,either=0};local brought,left=0,0
	for _,kit in KITS do
		local list=Trees[kit].Nodes
		for _=1,4 do
			local nodes={}
			for step=1,45 do
				local id=list[roll(#list)].Id
				local was=table.clone(nodes);local spent=E.spent(kit,nodes)
				if has(nodes,id) then
					local gone=E.leave(kit,nodes,id);left+=#gone
					assert(not has(nodes,id) and #nodes==#was-1-#gone);for _,g in gone do assert(has(was,g) and not has(nodes,g)) end
				else
					local more,q=E.with(kit,nodes,id)
					local ok,why=E.take(kit,nodes,id)
					if ok then
						brought+=#why
						assert(has(nodes,id) and #nodes==#was+1+#why and more and #more==#why and E.spent(kit,nodes)==spent+q.cost and E.spent(kit,nodes)<=100,kit.." "..id)
						for _,g in why do assert(not has(was,g) and has(nodes,g)) end
					else
						refused[why.kind]+=1
						assert(#nodes==#was and E.spent(kit,nodes)==spent,"refused, and something is taken")
						if why.kind=="budget" then assert(why.left==100-spent and why.cost>why.left and why.id==id and #why.more==#more) else assert(more==nil and has(nodes,why.other) or #nodes>0) end
					end
				end
				if step%5==0 then local good,because=Cup.admit(kit,nodes);assert(good,kit..": the server refuses "..table.concat(nodes," ")..": "..tostring(because)) end
			end
		end
		-- (the server's own best goes in whole)
		local best=E.fromState(kit,{active=BEST[kit]},100);assert(#best==#BEST[kit] and #best>5 and Cup.admit(kit,best),kit..": the best for him is cut")
	end
	assert(refused.budget>10 and refused.either>0 and brought>20 and left>5,refused.budget.." "..refused.either.." "..brought.." "..left)
	-- one or the other; one of several
	local nodes={};assert(E.take("Flashstep",nodes,"AirExit"));assert(has(nodes,"AirSwitchSeal") and has(nodes,"FlashEconomy") and not has(nodes,"SpikeAnchor") and nodes[#nodes]=="AirExit",table.concat(nodes," "))
	local ok,why=E.take("Flashstep",nodes,"SpikeAnchor");assert(not ok and why.kind=="either" and why.id=="SpikeAnchor" and why.other=="AirSwitchSeal")
	nodes={};assert(E.take("Flashstep",nodes,"SpikeAnchor"));local more=E.with("Flashstep",nodes,"AirExit");assert(#more==0,"it brings the other one of the two")
	assert(E.with("Lion",{},"Nothing")==nil and select(2,E.with("Lion",{},"Nothing")).kind=="unknown" and not E.take("Lion",{},"Nothing"));assert(#E.leave("Lion",{},"Stamina")==0)
	local all={"Stamina"};assert(E.take("Lion",all,"Stamina") and #all==1,"taken twice")
	-- no points for nothing: what is for a technique he has to learn never comes without it (the server would let it)
	for _,kit in KITS do
		local learn={};for _,n in Trees[kit].Nodes do if n.Item then learn[n.Item]=n.Id end end
		local n_=0
		for _,n in Trees[kit].Nodes do
			for _,e in n.Effects or {} do
				local tech=string.match(e[1],"^tech%.(%w+)") or string.match(e[1],"^graph%.stringCancels%.(%w+)") or (if string.match(e[1],"^def%.Awakening%.") then "Awakening" else nil)
				local key=tech and learn[tech]
				if key and key~=n.Id then
					n_+=1
					local some={};assert(E.take(kit,some,n.Id,999) and has(some,key),kit..": "..n.Id.." comes without "..key)
					local gone=E.leave(kit,some,key);assert(has(gone,n.Id) and not has(some,n.Id),kit..": "..n.Id.." stays there for nothing")
				end
			end
		end
		assert(n_>=1,kit..": nothing to learn")
	end
	-- (what was there without it, his own tree's, is left as he has it)
	local own={"ChidoriFocus","Stamina"};assert(#E.leave("Lion",own,"Stamina")==0 and #own==1 and own[1]=="ChidoriFocus")
end)
test("what is told: why it cannot come, what comes with it, what stays without it, what still fits",function()
	assert(E.refusal("Lion",{kind="budget",id="WireCancel",more={},cost=10,left=5})[1]=="5 points left. Wire Cancel needs 10")
	local one=E.refusal("Lion",{kind="budget",id="ChidoriEconomy",more={"LearnChidori"},cost=13,left=1});assert(one[1]=="1 point left. Chidori and Cheaper Chidori need 13" and one[2]=="Chidori and Cheaper Chidori need 13" and one[3]=="Cheaper Chidori needs 13" and #one==3,one[1])
	assert(E.refusal("Lion",{kind="budget",id="ChidoriEconomy",more={"LearnChidori","Stamina"},cost=17,left=0})[1]=="No points left. Cheaper Chidori and what it asks for need 17")
	assert(E.refusal("Flashstep",{kind="either",id="SpikeAnchor",other="AirSwitchSeal"})[1]=="Spike Anchor or Switch Seal, not both");assert(E.refusal("Lion",{kind="unknown",id="x"})[1]=="It cannot come with you")
	assert(E.brings("Lion",{"LearnChidori"})=="Chidori comes with it" and E.brings("Lion",{"LearnChidori","Stamina"})=="Chidori and Stamina come with it" and E.brings("Lion",{"a","b","c"})=="3 more come with it")
	assert(E.stays("Lion",{"Stamina"})=="Stamina stays too" and E.stays("Lion",{"LearnChidori","Stamina"})=="Chidori and Stamina stay too" and E.stays("Lion",{"a","b","c","d"})=="4 more stay too")
	-- what is left: the dearest that fits, with what it asks for; with a lot left, nothing is pushed on him
	assert(E.rest("Lion",{})[1]=="100 points left" and #E.rest("Lion",{})==1 and E.rest("Lion",{},0)[1]=="Every point is used" and E.rest("Lion",{},1)[1]=="1 point left")
	local r=E.rest("Lion",{},10);assert(#r==2 and string.find(r[1],"^10 points left%. .+ still fits$") and r[2]=="10 points left",r[1])
	for _,kit in KITS do for _,left in {0,3,4,5,9,14,25} do
		local id=E.fits(kit,{},left);local dear=0
		for _,n in Trees[kit].Nodes do local more,q=E.with(kit,{},n.Id);if more and q.cost<=left then dear=math.max(dear,q.cost) end end
		if id then local _,q=E.with(kit,{},id);assert(q.cost==dear and q.cost<=left,kit.." "..left..": "..id) else assert(dear==0,kit.." "..left) end
	end end
	assert(E.fits("Lion",{"Stamina","ChakraFlow","Reserves"},16)~="Stamina")
	-- the longest that has the room
	local function ten(t) return #t*10 end
	assert(Q.choose({"12345678","1234","12"},80,ten)=="12345678" and Q.choose({"12345678","1234","12"},79,ten)=="1234" and Q.choose({"12345678","1234","12"},5,ten)=="12" and Q.choose({},5,ten)=="")
	-- a name in as few rows as it can, cut where they are the shortest
	local function cut(t,room) return table.concat(Q.cut(t,room,ten),"/") end
	assert(cut("Wire Pin",80)=="Wire Pin" and cut("Cheaper Lightning Blade",150)=="Cheaper/Lightning Blade" and cut("Cheaper Lightning Blade",90)=="Cheaper/Lightning/Blade" and cut("Cheaper Lightning Blade",20)=="Cheaper/Lightning/Blade" and cut("Stamina",20)=="Stamina" and cut("Counter-Rush",120)=="Counter-Rush" and cut("Counter-Rush",100)=="Counter-/Rush",cut("Cheaper Lightning Blade",150))
end)

-- ------------------------------------------------------------------ what he does
test("a piece he presses lights up and the bar goes on; pressed again it goes dark; too dear, it draws back and he is told why",function()
	local p,entry,sent=open(1600,900,{active={"Stamina"}})
	local w=p.part
	local function piece(id) for k,q in w.pieces do if q.item and q.item.id==id then return q,k end end return nil end
	assert(w.sum.Text=="4 of 100" and w.line.Text=="96 points left" and #entry.nodes==1,w.sum.Text.." "..w.line.Text)
	local q,k=piece("LearnChidori");table.clear(sounds)
	local focus_=piece("ChidoriFocus");focus_.button.MouseEnter:Fire();run(.6);assert(w.line.Text=="Charged in 0.51 s instead of 0.62. Chidori comes with it" and focus_.near.x>.98 and hex(focus_.dark.body.ImageColor3)=="#33407A" and #sounds==0,w.line.Text)
	focus_.button.Activated:Fire();run(.05);local mid=q.on.x;assert(mid>.05 and mid<.98,"it is lit at once: "..mid);run(.8)
	assert(has(entry.nodes,"LearnChidori") and has(entry.nodes,"ChidoriFocus") and q.on.x==1 and q.check.ImageTransparency<.01 and w.sum.Text=="17 of 100" and w.line.Text=="Chidori comes with it" and sounds[1]=="paper",w.line.Text)
	assert(hex(q.rows[1].TextColor3)=="#17181C" and hex(q.cost.TextColor3)=="#3A332D" and q.lit.body.ImageTransparency<.01 and piece("WallChidori").check.ImageTransparency>.99)
	-- his mouse goes away: what he was told stays; on another, what that one does; nowhere, still that; pressed again: it stays, and the one that needs it
	focus_.button.MouseLeave:Fire();run(.3);assert(w.line.Text=="Chidori comes with it" and focus_.near.x<.02)
	local other=piece("WallChidori");other.button.MouseEnter:Fire();run(.2);assert(w.line.Text=="Charged in 0.3 s from a wall run");other.button.MouseLeave:Fire();run(.2);assert(w.line.Text=="83 points left",w.line.Text)
	q.button.Activated:Fire();run(.8);assert(not has(entry.nodes,"LearnChidori") and not has(entry.nodes,"ChidoriFocus") and w.line.Text=="Chidori Focus stays too" and q.on.x<.01 and w.sum.Text=="4 of 100" and hex(q.rows[1].TextColor3)=="#F3EAD8",w.line.Text)
	-- too dear
	entry.nodes=E.fromState("Lion",{active=BEST.Lion},100);w:tell();run(.5);local spent=E.spent("Lion",entry.nodes)
	local dear=nil;for n,x in w.pieces do if x.item and not x.taken then local ok,y=E.take("Lion",table.clone(entry.nodes),x.item.id);if not ok and y.kind=="budget" then dear=n end end end
	assert(dear,"nothing is too dear");local x=w.pieces[dear];local was=x.hold.Position.X.Offset;table.clear(sounds)
	x.button.Activated:Fire();run(.12);assert(x.hold.Position.X.Offset>was+4 and sounds[1]=="wood" and not x.taken and bodies[1].moods[#bodies[1].moods]=="wow","it does not draw back");run(.4)
	assert(math.abs(x.hold.Position.X.Offset-was)<.5 and x.on.x==0 and E.spent("Lion",entry.nodes)==spent and string.find(w.line.Text," left%. ") and string.find(w.line.Text," needs? %d+$"),w.line.Text);run(1.2);assert(bodies[1].moods[#bodies[1].moods]=="focus","he keeps that face")
	assert(#sent==0)
end)
test("the best for him, nothing at all, his own; he enters with what hangs there, and finds it again the next time",function()
	-- nothing of his own: the best is proposed; his own: it is left to him
	local p,entry,sent=open(1600,900,{kit="Sand"});local w=p.part
	assert(#entry.nodes==#BEST.Sand and w.line.Text=="The best 100 points for you. Change what you like" and sounds[1]=="open" and #sounds==1 and w.sum.Text==E.spent("Sand",entry.nodes).." of 100",w.line.Text)
	p.otherButton.Activated:Fire();run(.4);assert(#entry.nodes==0 and w.sum.Text=="0 of 100" and w.line.Text=="100 points left" and w.bar.fill.Visible==false);table.clear(sounds);p.otherButton.Activated:Fire();assert(sounds[1]=="wood","emptied twice")
	p.bestButton.Activated:Fire();run(.4);assert(#entry.nodes==#BEST.Sand and bodies[1].moods[1]=="joy")
	w.button.Activated:Fire();assert(#sent==1 and sent[1][1]=="CupStart" and sent[1][2].player=="Sand" and #sent[1][2].nodes==#BEST.Sand and not entry:shown() and not p.root.Visible and not p.ground.Visible and not bodies[1].alive,"he does not enter")
	table.clear(entry.nodes);assert(#sent[1][2].nodes==#BEST.Sand,"what is sent changes with the page")
	-- (the next time: what he entered with)
	p,entry,sent=open(1600,900,{kit="Leaf",active={"Stamina"}});assert(#entry.nodes==1 and p.part.line.Text~="The best 100 points for you. Change what you like")
	press("Space");assert(#sent==1 and sent[1][2].nodes[1]=="Stamina" and #sent[1][2].nodes==1);entry:show("Leaf",{active={},best=BEST.Leaf});run(1);assert(#entry.nodes==1 and entry:shown())
	-- without the server's best nothing is offered, and he enters all the same
	p,entry,sent=open(1600,900,{best=false});assert(#entry.nodes==0 and not p.bestWord.Visible and not p.bestButton.Visible and not p.bestKey.cap.Visible and p.otherWord.Visible)
	press("X");run(.2);assert(#entry.nodes==0 and #sent==0);press("Return");assert(#sent==1 and #sent[1][2].nodes==0)
	entry:show("Lion",nil);run(.5);assert(entry:shown() and #entry.nodes==0);entry:hide()
	-- (another number of points: the page says that one)
	entry.budget=60;entry:show("Lion",{active={},best=BEST.Lion});run(1);assert(p.part.big.Text=="Everyone enters with 60 points" and string.find(p.part.sum.Text," of 60$") and E.spent("Lion",entry.nodes)<=60);entry:hide()
end)

-- ------------------------------------------------------------------ hands
test("keys: the arrows from piece to piece, to the red, to the next wall; Space and Enter act where he stands; X, Y, E, B; typed, nothing",function()
	-- (pure) three columns of 3, 1 and 2
	local rows={3,1,2}
	assert(Q.beside(rows,0,0,-1)==8 and Q.beside(rows,0,-1,0)==8 and Q.beside(rows,0,0,1)==1 and Q.beside(rows,0,1,0)==1)
	assert(Q.beside(rows,1,0,-1)==1 and Q.beside(rows,1,0,1)==2 and Q.beside(rows,3,0,1)==0 and Q.beside(rows,4,0,1)==0 and Q.beside(rows,3,1,0)==4 and Q.beside(rows,4,1,0)==7 and Q.beside(rows,8,-1,0)==4)
	local a,b=Q.beside(rows,1,-1,0);assert(a==nil and b==-1);a,b=Q.beside(rows,8,1,0);assert(a==nil and b==1)
	local p,entry,sent=open(1600,900,{active={"Stamina"}});local w=p.part
	assert(w.at==0 and w.cap.text.Text=="Space" and Gui.box(w.cap.cap).x<Gui.box(w.red).x and Gui.box(w.cap.cap).x>Gui.box(w.red).x-90 and w.wall==1 and #w.walls==3 and w.more.Text=="More techniques" and w.moreKey.text.Text=="E")
	press("Down");run(.3);assert(w.at==1 and w.pieces[1].near.x>.98 and w.line.Text=="Back after 4.2 s instead of 5",w.line.Text)
	local c,h=Gui.box(w.cap.cap),Gui.box(w.pieces[1].hold);assert(c.x+c.w>h.x+h.w and c.y<h.y and c.y+c.h>h.y,"the key is not on the piece")
	press("Space");run(.4);assert(w.pieces[1].taken and entry.nodes[#entry.nodes]=="PhoenixTempo" and #sent==0);press("Return");run(.4);assert(not w.pieces[1].taken)
	press("D");assert(w.at==4);press("Right");assert(w.at==7);press("Right");assert(w.at==10);press("S");assert(w.at==11);press("Down");assert(w.at==0);press("W");assert(w.at==11);press("A");assert(w.at==7,"on the row of a shorter column");press("Right");assert(w.at==10)
	entry.nodes={"FireMastery"};table.clear(sounds);press("Right");run(1/60);assert(w.pieces[1].taken and w.pieces[1].on.x==1,"what he takes is lit again on each wall");run(.5);assert(w.wall==2 and w.at==1 and sounds[1]=="paper" and w.pieces[1].item.id=="FireMastery" and w.marks[2].BackgroundTransparency<.05 and w.marks[1].BackgroundTransparency>.6,"the next wall")
	press("Left");run(.5);assert(w.wall==1 and w.at==10);press("Down");press("Right");run(.4);assert(w.wall==2 and w.at==1,"the row of a column of one");press("Left");run(.2)
	press("E");run(.4);assert(w.wall==2 and w.at==1);press("Up");assert(w.at==1);while w.at~=0 do press("Down") end;press("E");run(.4);assert(w.wall==3 and w.at==0 and w.more.Text=="The first techniques");press("E");run(.4);assert(w.wall==1)
	press("X");run(.4);assert(#entry.nodes==#BEST.Lion);press("Y");run(.4);assert(#entry.nodes==0)
	for _,k in {"X","E","Space","Return","Down","B"} do press(k,true) end;assert(#entry.nodes==0 and w.wall==1 and w.at==0 and entry:shown() and #sent==0,"typed in the chat")
	press("B");assert(not entry:shown() and sounds[#sounds]=="close" and #sent==0);press("X");press("E");press("Space");assert(#entry.nodes==0 and #sent==0,"closed, it hears")
	entry:show("Lion",{active={}});press("Escape");assert(not entry:shown());entry:show("Lion",{active={}});p.backButton.Activated:Fire();assert(not entry:shown() and #sent==0)
end)
test("a pad: its own signs, what it stands on is where he is, R1 turns the wall; a mouse over a piece, a wheel",function()
	local p,entry,sent=open(1600,900,{hand="pad",active={"Stamina"}});local w=p.part
	assert(w.cap.text.Text==Controls.face("A") and p.bestKey.text.Text==Controls.face("X") and p.otherKey.text.Text==Controls.face("Y") and p.backKey.text.Text==Controls.face("B") and w.moreKey.text.Text==Controls.PadLabel.Modifier and w.moreKey.text.Text=="R1")
	w.pieces[5].button.SelectionGained:Fire();run(.3);assert(w.at==5 and w.pieces[5].near.x>.98 and Gui.box(w.cap.cap).y<Gui.box(w.pieces[5].hold).y);w.pieces[5].button.Activated:Fire();run(.3);assert(w.pieces[5].taken)
	w.button.SelectionGained:Fire();run(.2);assert(w.at==0);p:turn(1);run(.3);assert(w.wall==2);p:turn(-1);run(.3);assert(w.wall==1);p:turn(-1);run(.3);assert(w.wall==3)
	press("ButtonX");run(.2);assert(#entry.nodes==#BEST.Lion);press("ButtonY");run(.2);assert(#entry.nodes==0);press("ButtonB");assert(not entry:shown() and #sent==0)
	-- the wheel: once a click, not once a frame
	p,entry=open(1600,900);w=p.part
	local function wheel(z) for _,fn in moves do fn({UserInputType=Enum.UserInputType.MouseWheel,Position=V3(0,0,z)}) end end
	wheel(-1);wheel(-1);assert(w.wall==2);run(.3);wheel(-1);assert(w.wall==3);run(.3);wheel(1);assert(w.wall==2);entry:hide();run(.3);wheel(1);assert(w.wall==2)
	-- the mouse is on a piece, he stands on the red: the line speaks of the piece, the key stays by the red
	p,entry=open(1600,900,{active={"Stamina"}});w=p.part;w.pieces[1].button.MouseEnter:Fire();run(.2);assert(w.line.Text=="Back after 4.2 s instead of 5" and w.at==0 and Gui.box(w.cap.cap).y>700)
	w.pieces[1].button.MouseLeave:Fire();w.pieces[2].button.MouseEnter:Fire();w.pieces[1].button.MouseLeave:Fire();run(.2);assert(w.over==2,"the one he left takes his mouse away from the next")
	-- (he stands on another: his mouse speaks first)
	w.pieces[2].button.MouseLeave:Fire();press("Down");w.pieces[2].button.MouseEnter:Fire();run(.2);assert(w.at==1 and string.find(w.line.Text,w.pieces[2].item.says,1,true)==1,w.line.Text);w.pieces[2].button.MouseLeave:Fire();run(.2);assert(w.line.Text==w.pieces[1].item.says);press("Up");for _=1,3 do press("Down") end;w:stand(0)
	-- (the wall turns under his mouse: nothing of the one before is told, nothing of it is still lifted)
	w.pieces[1].button.MouseEnter:Fire();run(.3);p:turn(1);assert(w.pieces[1].near.x==0,"the next one is lifted by his mouse");run(.3);assert(w.over==nil and w.line.Text=="96 points left",w.line.Text)
	-- (nor what he was just told)
	p:turn(-1);run(.3);for k,q in w.pieces do if q.item and q.item.id=="ChidoriFocus" then w:take(k) end end;assert(w.words[1]=="Chidori comes with it");p:turn(1);run(.3);assert(w.line.Text=="83 points left",w.line.Text);entry:hide()
end)
test("a finger: a slide turns the wall and takes nothing, a press takes; no key on the glass",function()
	local p,entry=open(844,390,{active={"Stamina"}});local w=p.part
	local T=Enum.UserInputType.Touch
	local function at(x) return {UserInputType=T,KeyCode=Enum.KeyCode.Unknown,Position=V3(x,200,0)} end
	local function slide(b,from,to) b.InputBegan:Fire(at(from));for _,fn in moves do fn(at((from+to)/2));fn(at(to)) end;b.Activated:Fire();for _,fn in ends do fn(at(to)) end end
	slide(w.pieces[1].button,600,500);run(.3);assert(w.wall==2 and #entry.nodes==1,"a slide takes a piece");slide(w.pieces[1].button,500,600);run(.3);assert(w.wall==1)
	slide(w.pieces[1].button,500,520);run(.3);assert(w.wall==1 and #entry.nodes==2,"a press that trembles is lost");slide(p.root,600,400);run(.3);assert(w.wall==2)
	for _,o in {w.cap.cap,w.moreKey.cap,p.bestKey.cap,p.otherKey.cap,p.backKey.cap} do assert(not seen(o,p.root),"a key under a finger") end
	w.moreButton.Activated:Fire();run(.3);assert(w.wall==3 and w.big.Text=="100 points for everyone");p.otherButton.Activated:Fire();run(.2);assert(#entry.nodes==0);p.bestButton.Activated:Fire();run(.2);assert(#entry.nodes>5);p.backButton.Activated:Fire();assert(not entry:shown())
end)

-- ------------------------------------------------------------------ windows
test("at every window, every wall of the eight: all inside, apart, readable, under a thumb",function()
	for n,s in {{1600,900,0},{800,600,140},{1280,720,162},{1920,1080,162},{2560,1080,162},{1292,860,162},{1024,768,140},{1194,834,140},{844,390,0},{844,390,104},{932,430,104},{667,375,104},{640,360,104},{568,320,104}} do
		for _,what in {"keys","touch"} do
			if s[2]<560 and what~="touch" then continue end
			bar=s[3]
			local p,entry=open(s[1],s[2],{hand=what,kit=KITS[(n-1)%#KITS+1]})
			local w=p.part
			for i=1,(if s[1]<=800 then #KITS else 2) do
				entry:hide();E.last={};entry:show(KITS[(n+i-2)%#KITS+1],{active={},best=table.clone(BEST[KITS[(n+i-2)%#KITS+1]])});run(1)
				for wall=1,#w.walls do
					if wall>1 then p:turn(1);run(.9) end
					-- (what is told at its longest: the dearest that cannot come)
					local long=nil
					for k,q in w.pieces do if q.item and not q.taken then local ok,why=E.take(entry.fighter,table.clone(entry.nodes),q.item.id);if not ok then local t=E.refusal(entry.fighter,why)[1];if not long or #t>#long[2] then long={k,t} end end end end
					if long then w:take(long[1]);run(.6) end
					local at=s[1].."x"..s[2].." "..what.." "..entry.fighter.." "..wall
					local boxes={}
					for _,o in said(p) do
						assert(o.TextSize>=13,at..": « "..o.Text.." » is "..o.TextSize)
						if o.Parent.Name~="Key" then local q=text(o);table.insert(boxes,{o.Text,q.x,q.y+q.h*.14,q.x+q.w,q.y+q.h*.86}) end
					end
					for _,q in w.pieces do
						if not q.item then continue end
						local b=Gui.box(q.hold)
						assert(b.x>=0 and b.x+b.w<=s[1]+.5 and b.y+b.h<=s[2],at..": "..q.item.name.." leaves the screen")
						local said_="";for _,t in q.rows do if t.Visible then said_..=(if said_=="" or string.sub(said_,-1)=="-" then "" else " ")..t.Text end end;assert(said_==q.item.name,at..": « "..q.item.name.." » is written « "..said_.." »")
						for _,t in {q.rows[1],q.rows[2],q.rows[3],q.cost} do if t.Visible then local x=text(t);assert(x.x+x.w<=b.x+b.w-1 and x.y+x.h*.14>=b.y-1 and x.y+x.h*.86<=b.y+b.h-1,string.format("%s: « %s » leaves its linen (%.0f of %.0f, %.0f..%.0f of %.0f..%.0f)",at,t.Text,x.x+x.w,b.x+b.w,x.y,x.y+x.h,b.y,b.y+b.h)) end end
						local c=Gui.box(q.check);local y=text(q.cost);assert(c.x+c.w*.18>=y.x+y.w,at..": the check is on « "..q.cost.Text.." »")
					end
					local function box(name,o) if seen(o,p.root) then local b=Gui.box(o);table.insert(boxes,{name,b.x,b.y,b.x+b.w,b.y+b.h}) end end
					for _,k in {{"key X",p.bestKey},{"key Y",p.otherKey},{"key B",p.backKey},{"key E",w.moreKey},{"key",w.cap}} do box(k[1],k[2].cap) end
					for i,d in w.marks do if d.Visible then box("mark "..i,d) end end
					if s[2]<560 then box("back",p.backDisc);assert(Gui.box(p.backDisc).x>=bar,at..": the way back is under Roblox's buttons") end
					if s[2]<560 then local a,c=text(p.bestWord),text(p.otherWord);assert(c.x-a.x-a.w>=13,at..": the two ways are "..c.x-a.x-a.w.." px apart") end
					local b=Gui.box(p.name.gui);table.insert(boxes,{"title",b.x,b.y+1,b.x+p.name.width,b.y+p.name.cap})
					for k,m in boxes do
						assert(m[2]>=0 and m[4]<=s[1]+.5 and m[3]>=0 and m[5]<=s[2]+.5,string.format("%s: « %s » leaves the screen (%.0f %.0f %.0f %.0f)",at,m[1],m[2],m[3],m[4],m[5]))
						assert(m[3]>=57 or m[2]>=bar or s[3]==0,at..": « "..m[1].." » is under Roblox's buttons")
						for j=k+1,#boxes do local n_=boxes[j];assert(m[4]<=n_[2]+1.5 or n_[4]<=m[2]+1.5 or m[5]<=n_[3]+1.5 or n_[5]<=m[3]+1.5,string.format("%s: « %s » (%.0f %.0f %.0f %.0f) on « %s » (%.0f %.0f %.0f %.0f)",at,m[1],m[2],m[3],m[4],m[5],n_[1],n_[2],n_[3],n_[4],n_[5])) end
					end
					-- what is pressed: as large as a thumb; what is under another is still as large
					local pressed={}
					for _,o in p.root:GetDescendants() do if o:IsA("TextButton") and seen(o,p.root) then local q=Gui.box(o);assert(q.w>=43.5 and q.h>=43.5,at..": "..o.Name.." is "..q.w.." by "..q.h);table.insert(pressed,{o.Name,q}) end end
					assert(#pressed>=6,#pressed.." buttons")
					for k,m in pressed do for j=k+1,#pressed do
						local a,c=m[2],pressed[j][2]
						local wide=math.min(a.x+a.w,c.x+c.w)-math.max(a.x,c.x);local tall=math.min(a.y+a.h,c.y+c.h)-math.max(a.y,c.y)
						-- (« More » has a thumb's room over the last row of the wall: what is left of the piece is a thumb's too)
						if m[1]=="More" or pressed[j][1]=="More" then local other=if m[1]=="More" then c else a;assert(wide<=1.5 or tall<=1.5 or other.h-tall>=43.5,string.format("%s: More takes %.0f px of %s, %.0f high",at,tall,if m[1]=="More" then pressed[j][1] else m[1],other.h))
						else assert(wide<=1.5 or tall<=1.5,string.format("%s: %s is under %s",at,m[1],pressed[j][1])) end
					end end
				end
			end
		end
	end
	bar=0
end)
test("a wide or a tall window keeps the drawing whole; a phone taller than it gives the pieces what is left",function()
	local p=open(2560,1080);local w=p.part
	local over=(2560-1920)/2;local b=Gui.box(w.pieces[1].hold);assert(math.abs(b.x-over-620*1.2)<=1 and math.abs(Gui.box(p.name.gui).x-over-64*1.2)<=1 and math.abs(Gui.box(p.brush).x-over)<=1 and math.abs(Gui.box(w.red).x-over-1240*1.2)<=2 and math.abs(Gui.box(p.bestKey.cap).x-over-580*1.2)<=1 and math.abs(Gui.box(w.stage).x-over-(334-451.5)*1.2)<=1,"it is torn apart")
	p=open(1200,900);w=p.part;local down=(900-675)/2
	assert(math.abs(Gui.box(w.pieces[1].hold).y-down-270*.75)<=1 and math.abs(Gui.box(p.brush).y-down-18*.75)<=1 and math.abs(Gui.box(w.stage).y-down-41*.75)<=1 and math.abs(Gui.box(w.bar.back).y-down-156*.75)<=1 and math.abs(Gui.box(p.name.gui).y-46*.75)<=1 and math.abs(Gui.box(w.red).y-(900-110*.75))<=1)
	-- (on a phone what is written stands in the middle of its piece, in two rows as in one; a technique that goes on from the wall before still has its name)
	for _,at in {{667,375},{844,390}} do
		p=open(at[1],at[2],{kit="Sand"});w=p.part
		local rowed=0;for _,q in w.pieces do if q.item then
			local b,a,z=Gui.box(q.hold),text(q.rows[1]),text(q.cost)
			local top,foot=a.y+a.h*.2-b.y,b.y+b.h-(z.y+z.h*.82);assert(top>=4.4 and foot>=4.4 and math.abs(top-foot)<7,string.format("%s: %.1f above it, %.1f under",q.item.name,top,foot));if q.rows[2].Visible then rowed+=1 end
		end end;assert(rowed>=3)
	end
	w.walls={{{name="The style",kind="style",first=false,items=w.walls[1][1].items},{name="The style",kind="style",first=false,items=w.walls[1][1].items},w.walls[1][2]}};w:hang(1,0,0);run(1);assert(w.heads[1].Visible and w.heads[1].Text=="The style" and not w.heads[2].Visible and w.heads[3].Visible,"a wall without its name")
	p=open(667,375);w=p.part;local u=667/844
	local first,third=Gui.box(w.pieces[1].hold),Gui.box(w.pieces[3].hold);assert(first.h>54*u+8 and math.abs(first.y-126*u)<=1 and third.y+third.h<=375-(390-318)*u+2,"the pieces do not take the room: "..first.h)
end)
test("reduced motion: all of it at once; still, a frame writes nothing; opened again it makes nothing more",function()
	attributes.NinjaReducedMotion=true
	local p,entry=open(1600,900,{active={"Stamina"}});entry:hide();entry:show("Lion",{active={"Stamina"},best=BEST.Lion});run(3/60);local w=p.part
	assert(w.pieces[1].rows[1].TextTransparency<.21 and w.redWord.TextTransparency<.01 and p.bestWord.TextTransparency<.01 and p.name.gui.Visible and w.sum.Text=="4 of 100","it comes in")
	press("X");run(1/60);assert(w.sum.Text==E.spent("Lion",entry.nodes).." of 100");attributes.NinjaReducedMotion=nil
	p,entry=open(1600,900,{active={"Stamina"}});w=p.part;run(1)
	-- (the three ways at the foot come in together)
	entry:hide();entry:show("Lion",{active={"Stamina"},best=BEST.Lion});run(2/60);assert(p.otherWord.TextTransparency>.3 and p.bestWord.TextTransparency==p.otherWord.TextTransparency and p.bestKey.cap.BackgroundTransparency==p.otherWord.TextTransparency,"the best is there before the others");run(1.5)
	w.pieces[1].cost.TextTransparency=.5;w.big.TextTransparency=.5;w.line.TextTransparency=.5;p.ridges.ImageTransparency=.5;w.red.ImageTransparency=.5
	run(1);assert(w.pieces[1].cost.TextTransparency==.5 and w.big.TextTransparency==.5 and w.line.TextTransparency==.5 and p.ridges.ImageTransparency==.5 and w.red.ImageTransparency==.5,"it writes the same thing again every frame")
	assert(bodies[#bodies].t>1,"he does not go on")
	local function count() local k=0;local function all(o) for _,c in o:GetChildren() do k+=1;all(c) end end;all(p.root);all(p.ground);return k end
	for _=1,3 do p:turn(1);run(.3) end;local k=count()
	for i=1,6 do entry:hide();run(.1);entry:show(KITS[i],{active={},best=BEST[KITS[i]]});run(.3);p:turn(1);run(.3) end;assert(count()<=k+3,"it grows: "..k.." then "..count())
	local alive=0;for _,b in bodies do if b.alive then alive+=1 end end;assert(alive==1,alive.." of him");entry:hide()
	-- (nobody there yet: the page without him, then with him)
	player.Character=nil;p,entry=open(1600,900);assert(#bodies==0 and p.part.sum.TextTransparency<.02);player.Character=me;run(.8);assert(#bodies==1 and bodies[1].alive and bodies[1].seen>.98);entry:hide()
end)

-- ------------------------------------------------------------------ who holds it
test("behind the switch: the grid he knew; who opens it asks the same thing; nothing of it over a duel's glass",function()
	local p,entry,sent=open(1600,900);assert(entry:shown() and not entry.root.Visible and entry.page==p and p:shown());entry:hide();assert(not entry:shown() and not p.ground.Visible)
	Config.UI4=false
	local ok,err=pcall(function() entry:show("Lion",{active={"Stamina"}});assert(entry.root.Visible and not p:shown() and entry:shown() and entry.chips.Stamina);entry:hide();assert(not entry:shown() and not entry.root.Visible) end)
	Config.UI4=true;assert(ok,err)
	entry.root.Visible=true;entry:show("Lion",{active={}});assert(not entry.root.Visible and p:shown(),"both at once");entry:hide();assert(#sent==0)
	local hub,main,skin=fs.readFile("src/Client/HubClient.luau"),(fs.readFile("src/Client/Main.client.luau")..fs.readFile("src/Client/PadPages.luau")),fs.readFile("src/Client/InkSkin.luau")
	assert(string.find(hub,"(ui.cupEntry and ui.cupEntry:shown())",1,true) and string.find(main,"ui.cupEntry.page.part",1,true) and string.find(main,"ui.cupEntry.page:turn(step)",1,true) and string.find(skin,'"EntryPage","EntryPageGround"',1,true))
end)
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
print("PASS "..passed.." checks of the tournament's entry")
