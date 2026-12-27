-- (DEV 27/12, the DESIGN's V8) Who fights, before a duel between two players (Client/PickInk), held by Client/UI in the place of its
-- roster: made for real on stand-in screen objects (tools/ui/gui), laid beside the mock-ups' own measures (mesures.json:
-- combattants and its phone); then what is said of each of the eight, who he can take, what the server hears and when, the other one's
-- choice, the time left, keys, pad and finger, his body and the one before it, the street behind, the switch, every window.
-- How it looks: tools/ui/dessine.py combattants@1600x900 (ND_UI_KIT, ND_UI_CAS, ND_UI_LUI), and Studio.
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
-- Roblox's own counter: what is asked of it, what it answers (nil: it does not)
local market={asked={},prices={}}
function market:GetProductInfo(id,kind) table.insert(self.asked,{id,kind});local n=self.prices[id];if n==nil then error("HTTP 500") end;return {PriceInRobux=n} end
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
do local o=Gui.new("Model",me);o.Name="NinjaOutfit";o:SetAttribute("NinjaOutfit","TopTunicNavy,BottomPantsDark,FeetSandals,HeadbandBlue") end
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
	if name=="MarketplaceService" then return market end
	if name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	return before:GetService(name)
end}
local Config=H.load("Shared/Config")
local K=H.load("Client/PageKit")
local P=H.load("Client/PickInk")
local Page=H.load("Client/DuelPage")
local Cast=H.load("Client/PageCast")
local F=H.load("Client/FightHud")
local Body=H.load("Client/FightBody")
local UI=H.load("Client/UI")
local Masters=H.load("Shared/Masters")
local Fighters=H.load("Shared/Fighters")
local KitTexts=H.load("Shared/KitTexts")
local Controls=H.load("Shared/Controls")
local Camera=H.load("Client/Camera")
local Clips=H.load("Client/AuthoredClips")
local I=H.load("Client/Ink")
local C=I.C
Config.UI4=true
local sounds={};K.sound=function(what) table.insert(sounds,what) end
local drawn={};local show=I.show;I.show=function(l,n) drawn[l]=n;return show(l,n) end
-- the heads and the bodies: what is asked of them (they are filmed in Studio)
local cams,bodies={},{}
H.load("Client/FaceCam").new=function(parent,o)
	local c={view=Gui.new("ViewportFrame",parent),overlay=Gui.new("Frame",parent),o=o,steps=0}
	function c:watch(model) self.model=model end
	function c:express(mood) self.mood=mood end
	function c:step() self.steps+=1 end
	function c:clear() self.model=nil end
	table.insert(cams,c);return c
end
local real=Body.new
Body.new=function(holder,model,o)
	local b={holder=holder,model=model,o=o,posed=0,alive=true,at=clock}
	b.cf=o.lens and o.lens(model)
	function b:show(v) self.seen=v end
	function b:pose(t) self.posed+=1;self.t=t end
	function b:gone() assert(self.alive,"let go twice");self.alive=false end
	table.insert(bodies,b);return b
end
local hidden={}
Cast.unseen=function(on) table.insert(hidden,on) end
env.task=setmetatable({spawn=function() end,defer=function(fn) fn() end,delay=function() end},{__index=env.task})
-- the eight, where they stand in the village
local village,masters=Gui.new("Folder"),Gui.new("Folder");village.Name="NinjaDuelHub";masters.Name="Masters";masters.Parent=village
for _,id in Masters.Kits do local m=person();m.Name=id;m.Parent=masters end
local there_=true
env.workspace.FindFirstChild=function(_,n) return if n=="NinjaDuelHub" and there_ then village else nil end

local function window(w,h) Gui.view={X=w,Y=h};lens.ViewportSize=roblox.Vector2.new(w,h);return Gui.new("ScreenGui",screens) end
local function run(seconds) for _=1,math.ceil(seconds*60-1e-6) do clock+=1/60;for _,fn in frames do fn(1/60) end end;assert(#warned==0,table.concat(warned," / ")) end
local function press(code,typed) H.frame();for _,fn in keys do fn({KeyCode=Enum.KeyCode[code],UserInputType=Enum.UserInputType.Keyboard,Position=V3(0,0,0)},typed==true) end end
local function hand(what) last=if what=="touch" then Enum.UserInputType.Touch else {Name=if what=="pad" then "Gamepad1" else "Keyboard"} end
local THREE={Legion=true,Lion=true,Leaf=true}
local function kits(owned) return {state="ready",owned=owned or THREE,selected="Lion",mastery={}} end
local function clear() for _,l in {frames,keys,moves,ends,bodies,cams,sounds,hidden} do table.clear(l) end end
local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local function hex(c) return "#"..string.upper(c:ToHex()) end
local function seen(o,root) while o and o~=root do if o.Visible==false then return false end;o=o.Parent end return true end
local function text(t) return {x=t.AbsolutePosition.X,y=t.AbsolutePosition.Y,w=t.TextBounds.X,h=t.AbsoluteSize.Y} end
local function said(p) local out={};for _,o in p.root:GetDescendants() do if o:IsA("TextLabel") and o.Text~="" and o.TextTransparency<.6 and seen(o,p.root) then table.insert(out,o) end end return out end
-- `o`: me, them, name, ready, theirs, hand, kits, left, wait
local function open(w,h,o)
	o=o or {};clear();hand(o.hand or (if h<560 then "touch" else "keys"))
	local got={}
	local on={me=o.me or "Lion",them=o.them,opponent=o.name or "PaperFox",ready=o.ready==true,theirReady=o.theirs==true,remaining=o.left or 12}
	local page
	page=P.new(window(w,h),window(w,h),{pick=function(id) table.insert(got,{"pick",id});if o.deaf then return end;on.me=id end,confirm=function() table.insert(got,{"confirm"});if o.waits then return false end;on.ready=true return true end,leave=function() table.insert(got,{"leave"}) end})
	page:tell(on,o.kits or kits(o.owned));run(o.wait or 1.6)
	return page,page.part,got,on
end
local function index(id) return table.find(Masters.Kits,id) end

-- ------------------------------------------------------------------ the mock-ups
test("the mock-up and its phone: the blade, his place, the eight, his name, his two linens, the bars, the red, every word",function()
	for _,m in {{"combattants",1600,900},{"combattants-telephone",844,390}} do
		local wide=m[2]==1600
		local p,q=open(m[2],m[3],{them="Mirage"})
		local n,k,disc,leaf,bar_,lock=0,0,0,0,0,0
		-- (what the drawing says otherwise, at the same place: the game's own words)
		local own={["« Don't get in my way. »"]="“Don't talk to me.”",["Kick him into the air, follow him up there, finish it."]="With him: fire, lightning and a lot of hate.",["Kick him into the air, follow, finish it."]="Fire, lightning and a lot of hate.",
			["Great Fireball"]="Chidori",["Hard to learn"]="Chakra",Hard="Chakra"}
		for _,l in measures[m[1]].calques do
			local say=m[1].." "..l.calque.." "..tostring(l.mots or l.x)
			local function at(b,t) assert(math.abs(b.x+b.w/2-l.x-l.l/2)<=t and math.abs(b.y+b.h/2-l.y-l.h/2)<=t,string.format("%s is at %.1f %.1f, %.1f by %.1f",say,b.x,b.y,b.w,b.h));k+=1 end
			if l.genre=="text" then
				local words=own[l.mots] or l.mots
				local best,far=nil,math.huge
				for _,o in said(p) do if o.Text==words then
					local b=text(o);local d=math.max(math.abs(if l.cale=="milieu" then b.x+b.w/2-l.x-l.l/2 else b.x-l.x),math.abs(b.y+b.h/2-l.y-l.h/2));if d<far then best,far=o,d end
				end end
				assert(best,"it does not say « "..words.." »");assert(far<=2.8,string.format("%s is %.1f px away",say,far))
				assert(math.abs(best.TextSize-l.corps*F.EM)<=1.1 and hex(best.TextColor3)==(if l.couleur=="#fff" then "#FFFFFF" else l.couleur),say.." is "..best.TextSize.." "..hex(best.TextColor3));n+=1
			elseif l.calque=="rect" then assert(math.abs(1-p.ground.BackgroundTransparency-l.opacite)<.01 and hex(p.ground.BackgroundColor3)==l.couleur);k+=1
			elseif l.calque=="la lame" then
				local head,foot=p.cut.edge(0),p.cut.edge(m[3]);assert(math.abs(head-l.x-l.l)<=1 and math.abs(foot-l.x-.007*m[2])<=1,say.." goes from "..head.." to "..foot);k+=1
			elseif l.calque=="coup de pinceau, le sien" then assert(drawn[p.wash]=="sp_duels" and math.abs(1-p.wash.ImageTransparency-l.opacite)<.01);at(Gui.box(p.wash),1)
			elseif l.calque=="trait d'encre" then at(Gui.box(q.stroke),1);assert(math.abs(Gui.box(q.stroke).w-l.l)<=1 and math.abs(1-q.stroke.ImageTransparency-l.opacite)<.01,say)
			elseif l.calque=="galet" then
				disc+=1;local h=q.heads[disc];local b=Gui.box(h.head.disc);at(b,1);assert(math.abs(b.w-l.l)<=1 and hex(h.head.disc.ImageColor3)==(if disc==2 then "#F3EAD8" else "#26315C"),say)
				assert(cams[disc].model==masters:FindFirstChild(h.id) and math.abs((1-cams[disc].view.ImageTransparency)-(if disc<=3 then 1 else .42))<.02,h.id.." is seen at "..(1-cams[disc].view.ImageTransparency))
			elseif l.calque=="icone padlock" then lock+=1;local s=q.heads[3+lock].lock;assert(s.Visible);at(Gui.box(s),2.5)
			elseif string.sub(l.calque,1,5)=="Lame " then local g=q.title.gui.AbsolutePosition;assert(math.abs(g.X-l.x)<=2 and math.abs(g.Y+q.title.cap/2-l.y-l.h/2)<=5 and math.abs(q.title.width-l.l)<=9 and math.abs(q.title.cap-(if wide then 58 else 32))<.6,say.." "..g.X.." "..q.title.width);k+=1
			elseif l.calque=="trait" and l.y<m[3]*.6 then at(Gui.box(q.line),4)
			elseif l.calque=="trait" then local b=Gui.box(q.red);assert(math.abs(b.x-l.x)<=2 and math.abs(b.y+b.h/2-l.y-l.h/2)<=4 and math.abs(b.w-l.l)<=11,say.." "..b.x.." "..b.w);k+=1
			elseif l.calque=="pan de lin" then
				leaf+=1;local b=Gui.box(q.leaves[leaf].box);assert(hex(q.leaves[leaf].linen.body.ImageColor3)==l.couleur and q.leaves[leaf].linen.body.ImageTransparency<.02);at(b,2.6);assert(math.abs(b.w-(if wide then 190 else 104))<=1)
			elseif l.calque=="fond" then bar_+=1;local b=q.bars[bar_].bar;at({x=b.x,y=b.y,w=b.w,h=b.h},1.2);assert(hex(b.back.ImageColor3)==l.couleur and math.abs(1-b.back.ImageTransparency-l.opacite)<.02) end
		end
		assert(n==(if wide then 10 else 10) and disc==8 and leaf==2 and bar_==4 and lock==(if wide then 5 else 0) and k==(if wide then 26 else 21),m[1]..": "..n.." words, "..k.." things")
		if not wide then for _,h in q.heads do assert(not h.lock.Visible,"a padlock of twelve points on a phone") end end
		-- him: in his guard, whole, on his side of the blade, his face to the night
		local b=bodies[#bodies];local g=Gui.box(q.stage);local M=if wide then P.WIDE else P.PHONE
		assert(#bodies==1 and b.model==masters:FindFirstChild("Lion") and b.o.clip=="Lion.Idle" and b.o.loop and b.o.at==0 and b.o.face==nil and b.holder==q.stage and b.seen==1 and math.abs(g.w-M.him[2])<=1 and math.abs(g.x+g.w/2-M.him[1])<=1 and math.abs(g.y-M.him[3])<=1)
		assert(g.x+g.w/2+g.w/2*b.o.room<p.cut.edge(m[3]*.72),"his fists are over the blade");assert(b.cf.Position.X>0 and b.cf.Position.Z<0,"he looks away from the night")
	end
end)

-- ------------------------------------------------------------------ what is told
test("the eight: each has his own guard, his words, two lines and two scrolls with their signs, and what he is made of is the game's own numbers",function()
	local two,signs_={},{}
	for i,id in Masters.Kits do
		assert(Clips.length==nil or true)
		local rows=P.words(id);assert(#rows>=1 and #rows<=2 and string.find(rows[1],"^“") and string.find(rows[#rows],"”$"),id)
		for _,r in rows do assert((utf8.len(r) or 99)<=P.ROW+2,id..": "..r) end
		local own=(H.load("Shared/Banter").Inspirations)[id].greet;assert("“"..own.."”"==table.concat(rows," "),id..": "..table.concat(rows," "))
		local a,b=P.about(id);assert(string.find(a,"^%u[%l%d ]+%. %u.+[%.!]$") and #a<=54 and b~="" and #b<=68,id..": "..a.." / "..b);assert(not two[a]);two[a]=true
		local f=P.first(id);assert(#f==2 and f[1].name~=f[2].name,id);for j,e in f do assert(H.load("Client/InkArt").signs[e.sign] and e.sign==F.sign(Fighters[id].Techniques[j].Id),id.." "..e.name) end
		for _,q in P.made(id) do assert(q[2]>=.05 and q[2]<=1) end
	end
	local function of(id,word) for _,q in P.made(id) do if q[1]==word then return q[2] end end return -1 end
	assert(of("Sand","Range")==1 and of("Leaf","Speed")==1 and of("Legion","Chakra")==1 and of("GentleFist","Hands")>of("Lion","Hands") and of("Sand","Speed")<of("Copycat","Speed") and of("Leaf","Range")<of("Mirage","Range"))
	assert(P.about("Lion")=="Lightning in hand. Trains out of pure spite." and P.about("Legion")=="Clones everywhere. Never gives up." and P.about("GentleFist")=="Palms that drain. Sure that you lose.")
	assert(table.concat(P.words("GentleFist")," | ")=="“Your stance is wrong. | All of it.”" and table.concat(P.words("Legion")," | ")=="“New guy! I'll be the | strongest. Write it down!”" and #P.words("Lion")==1)
	-- a line too long for a small screen loses its end, never its sense; a name in two rows
	local function under(n) return function(s) return #s<=n end end
	local long="Marked kunai, teleports and blinking at the worst moment."
	assert(P.short(long,under(99))==long and P.short(long,under(30))=="Marked kunai and teleports." and P.short(long,under(14))=="Marked kunai." and P.short("Fire.",under(2))=="Fire." and P.short(long,under(3))=="Marked kunai.")
	assert(table.concat(P.halves("Leaf Great Whirlwind"),"|")=="Leaf Great|Whirlwind" and #P.halves("Chidori")==1)
	-- who he faces
	local a,b=P.facing({opponent="PaperFox",them="Mirage"});assert(a=="Against PaperFox" and b=="with the Perfect Brother")
	_,b=P.facing({opponent="PaperFox",them="Mirage",theirReady=true});assert(b=="with the Perfect Brother, ready");_,b=P.facing({theirReady=true});assert(b=="ready");a,b=P.facing({});assert(a=="Against someone" and b=="")
end)
test("he looks at one, then another: his name, his lines, his scrolls, his bars follow; the brush passes, the body comes, and the one before stays until he is dressed",function()
	local p,q,got=open(1600,900,{them="Mirage",owned={Lion=true,Leaf=true,Sand=true}})
	assert(q.at==index("Lion") and q.redWord.Text=="Fight like him" and q.can and #got==0,"the server knows this one already")
	local first=bodies[1];table.clear(sounds)
	press("Right");assert(q.at==index("Leaf") and sounds[1]=="brush" and #sounds==1);run(1/60)
	assert(first.alive and first.seen==1 and #bodies==1 and p.wash.ImageRectSize.X<P.CELL*.3 and p.wash.Size.X.Offset<p.washAt.side*.3 and q.title.text==I.spell("THE HARD WORKER") and q.tells[1].Text==P.about("Leaf"))
	run(.12);assert(#bodies==2 and first.alive and bodies[2].model.Name=="Leaf" and bodies[2].o.clip=="Leaf.Idle","he waits");run(.12);assert(first.alive,"nobody stands there while he dresses")
	run(.3);assert(not q.rest,"the bars stop on their way");assert(not first.alive and bodies[2].alive and bodies[2].seen==1 and #bodies==2 and p.wash.ImageRectSize==roblox.Vector2.new(P.CELL,P.CELL) and math.abs(p.wash.Size.X.Offset-p.washAt.side)<1)
	run(1);assert(q.rest);q.line.ImageTransparency=.5;run(.05);assert(q.line.ImageTransparency==.5,"it is written again every frame");q.line.ImageTransparency=0
	for i,e in P.made("Leaf") do assert(math.abs(q.bars[i].bar.part-e[2])<.01,e[1]) end
	assert(q.says[2].Visible);local small=q.says[1].TextSize
	assert(q.leaves[1].word.Text=="Leaf Great Whirlwind" and not q.leaves[1].more.Visible and q.rest and hex(q.heads[index("Leaf")].head.disc.ImageColor3)=="#F3EAD8" and hex(q.heads[index("Lion")].head.disc.ImageColor3)=="#26315C")
	press("Left");run(1);assert(not q.says[2].Visible and small<q.says[1].TextSize*.9,"two rows as large as one");press("Right");run(1)
	-- (several, quickly: only the one he stops on puts his clothes on, and only that one is told)
	table.clear(got);local n=#bodies;press("Left");press("Down");assert(q.at==index("Mirage"));press("Left");assert(q.at==index("Sand"));run(1);assert(#bodies==n+1 and bodies[#bodies].model.Name=="Sand" and #got==1 and got[1][2]=="Sand",#got.." told")
	local alive=0;for _,b in bodies do if b.alive then alive+=1 end end;assert(alive==1)
	-- (the rows' ends)
	table.clear(sounds);q.heads[q.at].button.Activated:Fire();run(.1);assert(#sounds==0 and #bodies==n+1,"he is looked at twice")
	press("Left");press("Down");assert(q.at==index("Sand"));press("Up");assert(q.at==index("Legion"));press("Left");press("Up");assert(q.at==1);for _=1,5 do press("Right") end;assert(q.at==4)
	assert(P.beside(4,1,0,4)==4 and P.beside(4,1,0,8)==5 and P.beside(8,1,0,8)==8 and P.beside(5,0,-1,4)==1 and P.beside(3,0,1,8)==3)
	-- closed: nobody stays, and it opens again on the one he came with
	-- (while one takes the place of the other: neither stays)
	run(1);press("Left");run(.13);press("Right");run(.13);press("Left");run(.15);local two=0;for _,b in bodies do if b.alive then two+=1 end end;assert(two==2,two.." of them")
	p:hide();for _,b in bodies do assert(not b.alive) end;for _,c in cams do assert(c.model==nil,"a head goes on being filmed") end
	local last_=q.shown;assert(last_==nil);p:tell({me="Leaf",opponent="A",remaining=9},kits());run(.6);local leaf=bodies[#bodies];assert(q.at==index("Leaf") and leaf.model.Name=="Leaf","it opens on the last one he looked at");p:hide();assert(not leaf.alive);p:tell({me="Leaf",opponent="A",remaining=9},kits());run(.6);assert(bodies[#bodies]~=leaf and bodies[#bodies].alive,"nobody stands there the second time");p:hide()
	assert(not p:shown() and not p.ground.Visible and not p.root.Visible);p:tell({me="Leaf",opponent="A",remaining=9},kits());run(.6);assert(q.at==index("Leaf") and bodies[#bodies].model.Name=="Leaf" and bodies[#bodies].alive)
end)
test("whoever he does not have: he can look, the red says so, the server is told nothing; those he has are told once, after a breath",function()
	local p,q,got,on=open(1600,900,{})
	table.clear(got);q.heads[4].button.Activated:Fire();run(1)
	assert(q.at==4 and q.redWord.Text=="Not yours yet" and not q.can and not q.button.Active and not q.redKey.cap.Visible and q.red.ImageTransparency>.5 and #got==0,"told of one he does not have")
	assert(q.heads[4].lock.Visible and hex(q.heads[4].lock.ImageColor3)=="#17181C" and hex(q.heads[5].lock.ImageColor3)=="#F3EAD8" and not q.heads[1].lock.Visible and math.abs(1-cams[4].view.ImageTransparency-1)<.02 and math.abs(1-cams[5].view.ImageTransparency-P.DIM)<.02)
	table.clear(sounds);press("Return");q.button.Activated:Fire();assert(#got==0 and sounds[1]=="wood" and on.me=="Lion")
	press("Left");assert(q.at==3 and #got==0);run(.05);assert(#got==0,"told before he has stopped");run(.1);assert(#got==1 and got[1][1]=="pick" and got[1][2]=="Leaf");run(2);assert(#got==1,"told twice")
	-- (the first press on him: told, then ready, in that order)
	press("Left");table.clear(got);table.clear(sounds);press("Return");assert(#got==2 and got[1][1]=="pick" and got[1][2]=="Lion" and got[2][1]=="confirm" and sounds[#sounds]=="cloth",#got.." words")
	-- without the path of kits, or before it is known, the eight are his
	p,q=open(1600,900,{kits={state="off"}});assert(q:has("Flashstep") and not q.heads[8].lock.Visible)
	-- (one is his meanwhile: it is seen)
	p,q,got,on=open(1600,900,{});assert(q.heads[8].lock.Visible);local left=q:left();on.remaining=left-.01;p:tell(on,kits({Lion=true,Flashstep=true}));run(.05);assert(q:left()==left);assert(not q.heads[8].lock.Visible and q.heads[3].lock.Visible)
end)
test("ready: nothing moves any more, it waits for the other one; the other's choice, that he is ready, the seconds left are written as they change",function()
	local p,q,got,on=open(1600,900,{them="Mirage",left=12})
	assert(q.count.Text=="11 s left" or q.count.Text=="12 s left",q.count.Text);assert(q.others[1].Text=="Against PaperFox" and q.others[2].Text=="with the Perfect Brother" and q.heads[index("Mirage")].foe.Visible and not q.heads[index("Lion")].foe.Visible)
	press("Return");assert(got[1][1]=="confirm" and #got==1);on.remaining=7;p:tell(on,kits());run(.1)
	assert(q.redWord.Text=="Ready" and not q.can and not q.redKey.cap.Visible and q.count.Text=="7 s left");press("Right");q.heads[1].button.Activated:Fire();press("Return");assert(q.at==index("Lion") and #got==1,"he changes his mind")
	run(1);assert(q.count.Text=="6 s left",q.count.Text);on.them,on.theirReady="Copycat",true;p:tell(on,kits());run(.05);assert(q.others[2].Text=="with the Copycat, ready" and q.heads[index("Copycat")].foe.Visible and not q.heads[index("Mirage")].foe.Visible)
	run(9);assert(q.count.Text=="0 s left",q.count.Text)
	-- (both the same: the sign over his head all the same)
	on.them="Lion";p:tell(on,kits());run(.05);local l=q.heads[index("Lion")];assert(l.foe.Visible and l.spot.Visible and l.spot.ZIndex<l.foe.ZIndex and hex(l.spot.ImageColor3)=="#141A30" and Gui.box(l.spot).w>Gui.box(l.foe).w and not q.heads[1].spot.Visible)
	-- (the word that accepted the challenge is not « ready »: the page asks, the answer is no)
	p,q,got=open(1600,900,{waits=true});table.clear(sounds);press("Return");assert(#got==1 and #sounds==0)
end)

-- ------------------------------------------------------------------ hands
test("keys, pad, finger: B leaves and Escape does not; a pad's stick shows and its button takes; a finger slides along the eight",function()
	local p,q,got=open(1600,900,{})
	assert(p.backWord.Text=="Leave" and p.backKey.text.Text=="B" and q.redKey.text.Text=="Enter" and not p.under.Visible and #p.name.gui:GetChildren()==0)
	press("Escape");press("B",true);assert(#got==0,"Roblox's own menu ends the duel");press("B");assert(#got==1 and got[1][1]=="leave" and p:shown());p.backButton.Activated:Fire();assert(#got==2)
	for _,w in p.tabWords do assert(not w.word.Visible and not w.button.Visible and not w.button.Selectable) end
	-- a pad
	p,q,got=open(1600,900,{hand="pad"});assert(q.redKey.text.Text==Controls.face("A") and p.backKey.text.Text==Controls.face("B") and p.part.button==q.button and q.button.Selectable)
	q.heads[3].button.SelectionGained:Fire();run(.3);assert(q.at==3 and got[1][2]=="Leaf");q.heads[3].button.Activated:Fire();assert(got[2][1]=="confirm");press("ButtonB");assert(got[3][1]=="leave")
	-- (the mouse: pressed again, he is looked at, not taken)
	p,q,got=open(1600,900,{});q.heads[2].button.Activated:Fire();assert(#got==0)
	-- a finger, on the smallest phone
	p,q,got=open(568,320,{});local T=Enum.UserInputType
	local function mid(i) local b=Gui.box(q.heads[i].button);return b.x+b.w/2,b.y+b.h/2 end
	local finger={UserInputType=T.Touch,Position=V3(q.heads[1].x,30,0)};q.heads[1].button.InputBegan:Fire(finger);q.heads[1].button.Activated:Fire();assert(q.at==1)
	for _,i in {2,3} do finger.Position=V3(q.heads[i].x+3,34,0);for _,fn in moves do fn(finger) end;assert(q.at==i,"under his finger: "..q.at) end
	for _,fn in moves do fn({UserInputType=T.Touch,Position=V3(q.heads[1].x,30,0)}) end;assert(q.at==3,"another finger");for _,fn in ends do fn(finger) end;finger.Position=V3(q.heads[1].x,30,0);for _,fn in moves do fn(finger) end;assert(q.at==3,"it was lifted");run(.3);assert(#got<=1)
	assert(not q.redKey.cap.Visible)
	-- (on a tablet, from one row to the other; a mouse that is held does nothing of it)
	p,q,got=open(1024,768,{hand="touch"});assert(not q.redKey.cap.Visible and not p.backKey.cap.Visible and q.can);local x,y=mid(6);finger={UserInputType=T.Touch,Position=V3(x,y,0)};q.heads[6].button.InputBegan:Fire(finger);finger.Position=V3(x+5,y+3,0);for _,fn in moves do fn(finger) end;assert(q.at==6,"his finger is on the sixth: "..q.at)
	x,y=mid(3);finger.Position=V3(x-6,y+8,0);for _,fn in moves do fn(finger) end;assert(q.at==3);for _,fn in ends do fn(finger) end
	local mouse={UserInputType=T.MouseButton1,Position=V3(x,y,0)};q.heads[3].button.InputBegan:Fire(mouse);x,y=mid(1);mouse.Position=V3(x,y,0);for _,fn in moves do fn(mouse) end;assert(q.at==3)
end)

-- ------------------------------------------------------------------ who holds it
test("behind the switch: on, the page is there and the roster is not; off, or if it fails, the roster; the street behind it, soft, without him; the lens keeps still",function()
	local function held(o)
		clear();hand("keys")
		local sent={};local ui=setmetatable({gui=window(1600,900),kits=kits(),send=function(a,q) table.insert(sent,{a,q}) end,refreshSelection=function() end},UI)
		for k,v in o or {} do ui[k]=v end
		local data={phase="Pick",online={me="Lion",them="Mirage",opponent="PaperFox",remaining=12}}
		return ui,data,sent
	end
	local ui,data,sent=held();ui.onlineInfo=data.online
	assert(ui:chooses(data)==true and ui.chooser:shown() and hidden[1]==true and #hidden==1);run(.6);local blur=ui.chooser.blur;assert(blur.Enabled and math.abs(blur.Size-P.BLUR)<.1)
	ui.chooser:key(Enum.KeyCode.Left);run(.3);assert(sent[1][1]=="Pick" and sent[1][2].player=="Legion" and ui.player=="Legion");ui.keyAnsweredAt=clock;ui.chooser:key(Enum.KeyCode.Return);assert(#sent==1,"the Enter that accepted a challenge says « ready »");run(1.3);ui.chooser:key(Enum.KeyCode.Return);assert(sent[2][1]=="Confirm")
	ui.chooser:key(Enum.KeyCode.B);assert(sent[3][1]=="Cancel");assert(ui:chooses({phase="Duel",online=data.online})==false and not ui.chooser:shown() and hidden[2]==false and not blur.Enabled);assert(ui:chooses({phase="Selection"})==false and #hidden==2)
	-- (made ahead, it is not shown; the switch turned while he chooses: the roster)
	local ahead,later=held();local made=ahead:choicePage();assert(made and made==ahead.chooser and not made:shown() and #hidden==0 and ahead:choicePage()==made);assert(ahead:chooses(later) and ahead.chooser==made and made:shown())
	Config.UI4=false;assert(ahead:chooses(later)==false and not made:shown());table.clear(hidden);local ui2,d2=held();assert(ui2:chooses(d2)==false and ui2.chooser==nil and #hidden==0);Config.UI4=true
	-- (it fails: said once, and the roster is there)
	local make=P.new;P.new=function() error("no page") end;local ui3,d3=held();assert(ui3:chooses(d3)==false and ui3:chooses(d3)==false and #warned==1);table.clear(warned);P.new=make
	local ui4,d4=held();assert(ui4:chooses(d4));ui4.chooser.tell=function() error("torn") end;assert(ui4:chooses(d4)==false and ui4.chooser==false and #warned==1 and hidden[#hidden]==false);table.clear(warned)
	-- (the roster is not drawn under it: each fighter he looked at was put on its stage)
	local touched=false;local under=setmetatable({picking=true,chooser={shown=function() return true end}},{__index=function(_,k) if k=="tablets" then touched=true end return UI[k] end});UI.refreshSelection(under);assert(not touched,"the roster follows under the page")
	-- the lens
	local cam=setmetatable({mouse=function() end,stays=function() return true end,menuShot=function() error("the roster's own set") end},{__index=Camera});lens.CFrame=CF.new(5,6,7);cam:update(data,1/60);assert(lens.CFrame==CF.new(5,6,7))
	local Lobby=H.load("Client/LobbyPanel");local n,delay=0,env.task.delay;env.task.delay=function(_,fn) fn() end
	local panel=setmetatable({ui={choicePage=function() n+=1 end},blocked={},drawInvite=function() end,status=function() end,tell=function() end},Lobby);if getmetatable(panel).__index==nil then setmetatable(panel,{__index=Lobby}) end
	panel:receive({kind="invite",id="1",from="A",fromId=5});panel:receive({kind="sent",id="2",to="B"});env.task.delay=delay;assert(n==2,"the page is made when it opens: "..n)
	local main,inside=(fs.readFile("src/Client/Main.client.luau")..fs.readFile("src/Client/PadPages.luau")),fs.readFile("src/Client/UI.luau")
	assert(string.find(main,"camera.stays=",1,true) and string.find(main,"ui.chooser.part",1,true) and string.find(inside,'(data.phase=="Pick" and not chooses)',1,true) and string.find(fs.readFile("src/Client/InkSkin.luau"),'"PickPage","PickPageGround"',1,true))
end)
test("on the server two players of two villages meet on there is no village: the eight of the roster stand there, once they have come whole",function()
	there_=false
	run(.1)
	local all=Gui.new("Folder");all.Name="NinjaDuelPortraits";local m=person();m.Name="Lion";m.Parent=all;m:SetAttribute("Descendants",99)
	local find=store.FindFirstChild;store.FindFirstChild=function(_,n) return if n=="NinjaDuelPortraits" then all else nil end
	local p,q=open(1600,900,{});assert(#bodies==0 and Cast.master("Lion")==nil,"half of him is shown");m:SetAttribute("Descendants",#m:GetDescendants());run(.4);assert(#bodies==1 and bodies[1].model==m and bodies[1].seen==1 and Cast.master("Sand")==nil)
	-- (a village where he does not stand yet: the same one)
	there_=true;local his=masters:FindFirstChild("Lion");his.Parent=nil;assert(Cast.master("Lion")==m);his.Parent=masters;assert(Cast.master("Lion")==his)
	store.FindFirstChild=find
end)

test("his guard goes round without a breath, and he is framed as he is in it; any other gesture is held at its end, framed as he stood before it",function()
	-- (the body itself, on a stand-in picture: Client/FightBody)
	local Move=H.load("Client/MovePreview");local shot,pose,authored=Move.shot,Move.pose,Move.Authored
	local at,framed={},{}
	Move.shot=function(parent) local m=person();return {vp=Gui.new("ViewportFrame",parent),cam=Gui.new("Camera"),model=m,root=m:FindFirstChild("HumanoidRootPart"),plates={}} end
	Move.pose=function(f,name,t) table.insert(at,t);f.at=t end
	Move.Authored={length=function() return 2 end}
	H.load("Client/InkBody").new=function() error("no line here") end
	local ok,err=pcall(function()
		for _,loop in {true,false} do
			table.clear(at);table.clear(framed)
			local b=real(Gui.new("Frame",screens),person(),{clip="Lion.Idle",loop=loop or nil,moves={{"Guard",0}},at=.5,lens=function(m) table.insert(framed,#at);return CF.new() end})
			assert(framed[1]==(if loop then 1 else 0),"framed after "..framed[1].." images");assert(at[1]==.5)
			b:pose(1.5);assert(at[#at]==1.5);b:pose(2.4);assert(math.abs(at[#at]-(if loop then .4 else 2))<1e-6,"at 2.4 s he is at "..at[#at]);b:pose(99);assert(at[#at]==.5)
		end
	end)
	Move.shot,Move.pose,Move.Authored=shot,pose,authored
	table.clear(warned);assert(ok,err)
end)

-- ------------------------------------------------------------------ windows
test("every window, each of the eight: all of it is there, read, apart from what is beside it, right of the blade; a thumb finds each thing",function()
	for _,s in {{1600,900,0},{800,600,140},{1280,720,162},{1920,1080,162},{2560,1080,162},{1292,860,162},{1024,768,140},{1194,834,140},{844,390,0},{844,390,104},{932,430,104},{667,375,104},{693,320,104},{640,360,104},{568,320,104}} do
		bar=s[3]
		local w,h=s[1],s[2]
		for i,id in Masters.Kits do
			local p,q=open(w,h,{them=Masters.Kits[(i+2)%8+1],theirs=i%2==0,name=if i%3==0 then "WWWWWWWWWWWWWWWWWWWW" else "PaperFox",owned=if i%2==0 then {} else nil,me="Lion",wait=.9})
			if q.at~=i then q:look(i);run(.9) end
			local where=string.format("%dx%d %s: ",w,h,id)
			local list={}
			for _,o in said(p) do
				local b=text(o);b.o=o
				assert(o.TextSize>=13,where..o.Text.." is "..o.TextSize)
				assert(b.x>=-.5 and b.x+b.w<=w+.5 and b.y>=-.5 and b.y+b.h<=h+.5,where.."« "..o.Text.." » leaves the screen: "..math.floor(b.x).." "..math.floor(b.x+b.w).." "..math.floor(b.y))
				assert(not string.find(o.Text,"…",1,true) or i%3==0,where.."« "..o.Text.." » is cut")
				table.insert(list,b)
			end
			local g=q.title.gui.AbsolutePosition;table.insert(list,{x=g.X,y=g.Y,w=q.title.width,h=q.title.cap,o={Text="his name"}});assert(g.X+q.title.width<=w,where.."his name leaves the screen")
			for a=1,#list do for b=a+1,#list do local x,y=list[a],list[b]
				local tight=.18*math.min(x.h,y.h)
				assert(x.x+x.w<=y.x+.5 or y.x+y.w<=x.x+.5 or x.y+x.h-tight<=y.y+tight+.5 or y.y+y.h-tight<=x.y+tight+.5,where.."« "..x.o.Text.." » is on « "..y.o.Text.." »")
			end end
			-- (the drawing is a band in the middle: its blade there, he in the middle of what is left of it)
			local M,u=P.measures(w,h);assert(math.abs(p.cut.edge(h/2-M.h/2*u)-(w-(1-M.blade[1])*M.w*u))<1,where.."the blade is at "..p.cut.edge(h/2-M.h/2*u))
			local him=Gui.box(q.stage);assert(math.abs(him.x+him.w/2-M.him[1]*u-math.max(0,w-M.w*u)/2)<1 and math.abs(him.y-(h/2+(M.him[3]-M.h/2)*u))<1,where.."he stands at "..him.x)
			local k=Gui.box(q.stroke);assert(k.x+k.w<=p.cut.edge(k.y+k.h/2)-2,where.."what he says goes over the blade");assert(q.says[2].Visible==(P.words(id)[2]~=nil),where.."two rows")
			-- the night's side, and his
			for _,b in list do
				local e=p.cut.edge(b.y+b.h/2)
				local his=b.o==q.says[1] or b.o==q.says[2] or b.o==p.backWord or b.o==p.backKey.text
				if his then assert(b.x+b.w<=e-2,where.."« "..b.o.Text.." » is over the blade") elseif b.o.Text~="his name" then assert(b.x>=e-1,where.."« "..b.o.Text.." » is on the blade: "..b.x.." "..e) end
			end
			if h<560 then local d=Gui.box(p.backDisc);assert(Gui.box(q.stroke).x>=d.x+d.w-1 and d.x>=bar,where.."his words are under the way back") end
			-- the eight: apart, whole, right of the blade, under a finger
			local least=if h<560 then 25 else 44
			for k,e in q.heads do
				local b,t=Gui.box(e.head.disc),Gui.box(e.button)
				assert(b.x>=p.cut.edge(b.y+b.h/2)-3 and b.x+b.w<=w and b.y>=0,where..k.." is at "..b.x);assert(t.w>=least and t.h>=48-.5 and t.x+t.w<=w+1 and t.y>=0,where..k.." is "..t.w.." by "..t.h)
				if k>1 then local o=Gui.box(q.heads[k-1].button);assert(o.x+o.w<=t.x+.6 or t.y>=o.y+o.h-1,where..k.." is under the one before") end
			end
			local r=Gui.box(q.button);assert(r.w>=44 and r.h>=44 and r.x+r.w<=w+1 and r.y+r.h<=h+1);local z=Gui.box(p.backButton);assert(z.w>=44 and z.h>=44 and z.x>=0 and z.y>=0)
			if q.redKey.cap.Visible then local c=Gui.box(q.redKey.cap);assert(c.x+c.w<=Gui.box(q.red).x+2);for _,o in q.others do local b=text(o);assert(b.x+b.w<=c.x,where.."« "..o.Text.." » is under the key") end end
			for _,o in q.others do local b=text(o);assert(b.x+b.w<=Gui.box(q.red).x+2,where.."« "..o.Text.." » is under the red") end
			for _,o in q.bars do assert(math.abs(o.bar.x+o.bar.w-(w-(M.w-M.bars[1]-M.bars[5]-M.bars[7])*u))<1 and o.bar.w>=24 and o.bar.x>=text(o.word).x+o.word.TextBounds.X+1.5,where.."a bar") end
		end
	end
	bar=0
	-- (a long name is made smaller at once, not a second later)
	local _,q=open(640,360,{name="WWWWWWWWWWWWWWWWWWWW",them="Mirage",theirs=true,wait=.3});for _,o in q.others do local b=text(o);assert(q:left()==12 and b.x+b.w<=Gui.box(q.red).x+2,"« "..o.Text.." » is under the red at first") end
end)
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
print("PASS "..passed.." checks of who fights")
