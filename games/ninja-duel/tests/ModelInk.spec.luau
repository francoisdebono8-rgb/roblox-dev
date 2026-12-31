-- (DEV 27/12, the DESIGN's V8) Which one does he want to be like (Client/ModelInk, the strokes of Client/ChoiceInk, the lens of
-- Client/TalkLens): made for real on stand-in screen objects (tools/ui/gui) and laid beside the mock-ups' own measures
-- (mesures.json: choix-maitre, choix-maitre-arrivee and their phones); then its rules: when he is asked and who speaks, what each
-- key and each push of the stick does and what is left to his walk, that he walks off, the server's yes, the lens before each of
-- them and given back, the village behind it, the names at the gate. How it looks: tools/ui/dessine.py modele@1600x900, and Studio.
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
local warned={}
env.warn=function(...) table.insert(warned,table.concat({...}," ")) end
local clock=100
env.os=setmetatable({clock=function() return clock end},{__index=env.os or os})
local later={}
env.task=setmetatable({defer=function(fn) table.insert(later,fn) end},{__index=env.task or {}})
local frames,bound={},{}
local before=env.game
local screens,lighting=Gui.new("PlayerGui"),Gui.new("Frame")
local last={Name="Keyboard"}
local lens=Gui.new("Camera");env.workspace.CurrentCamera=lens
local player={DisplayName="ForgeStudio",UserId=1,FindFirstChildOfClass=function() return screens end,WaitForChild=function() return screens end,GetAttribute=function() return nil end}
local held={} -- the page's hand on his keys
local CAS={BindActionAtPriority=function(_,name,fn,_,priority,...) held[name]={fn=fn,priority=priority,keys={...}} end,UnbindAction=function(_,name) held[name]=nil end}
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer=player,GetPlayerByUserId=function() return nil end} end
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end},BindToRenderStep=function(_,n,_,fn) bound[n]=fn end,UnbindFromRenderStep=function(_,n) bound[n]=nil end} end
	if name=="UserInputService" then return {GamepadEnabled=true,TouchEnabled=false,InputBegan={Connect=function() end},InputEnded={Connect=function() end},GetLastInputType=function() return last end} end
	if name=="ContextActionService" then return CAS end
	if name=="Lighting" then return lighting end
	if name=="AssetService" then return {CreateEditableImage=function(_,o) return {Size=o.Size,WritePixelsBuffer=function() end,Destroy=function() end} end} end
	if name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	if name=="ReplicatedStorage" then return setmetatable({FindFirstChild=function() return nil end},{__index=before:GetService(name)}) end
	return before:GetService(name)
end}
-- (the enums Lune does not know)
env.Enum=setmetatable({ContextActionResult={Sink="sink",Pass="pass"},ContextActionPriority={High={Value=3000}}},{__index=function(_,k) return Enum[k] end})
local V,CF=roblox.Vector3.new,H.C -- (Lune's own CFrame.lookAt looks the wrong way)
for _,n in {"MovePreview","MenuPoses","PagePoses","PageActor","MenuScene","StylePreview","InkPan","InkBar","Glass","FaceCam"} do pcall(H.load,"Client/"..n) end
local Config=H.load("Shared/Config")
local K=H.load("Client/PageKit")
local P=H.load("Client/ModelInk")
local Lens=H.load("Client/TalkLens")
local Cast=H.load("Client/PageCast")
local F=H.load("Client/FightHud")
local Say=H.load("Client/Say")
local C=H.load("Client/Ink").C
local View=H.load("Shared/MastersView")
local Masters=H.load("Shared/Masters")
local Map=H.load("Shared/HubMap")
local About=H.load("Shared/Inspirations")
Config.UI4=true
local sounds={};K.sound=function(what) table.insert(sounds,what) end
local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local function near(what,got,want,slack) for k,v in want do assert(math.abs(got[k]-v)<=(slack or 1.5),string.format("%s: %s is %.1f, the mock-up has %.1f",what,k,got[k],v)) end end
local function text(t) return {x=t.AbsolutePosition.X,y=t.AbsolutePosition.Y,w=t.TextBounds.X,h=t.AbsoluteSize.Y} end
local function middle(t) return t.AbsolutePosition.Y+t.AbsoluteSize.Y/2 end
-- the street: three who wait, as they are set at the gate (Shared/HubMap.Welcome), and he
local hub,holder=Gui.new("Folder"),Gui.new("Folder");hub.Name="NinjaDuelHub";holder.Name="Masters";holder.Parent=hub
env.workspace.FindFirstChild=function(_,n) return if n=="NinjaDuelHub" then hub else nil end
local function body(at,face)
	local m=Gui.new("Model")
	local root=Gui.new("Part",m);root.Name="HumanoidRootPart";root.Size=V(2,2,1);root.Transparency=1;root.CFrame=CF.lookAt(at,at+face)
	for name,q in {Head={0,1.5,1.2},UpperTorso={0,.2,1.6},LowerTorso={0,-.8,.4},LeftFoot={-.5,-2.7,.3},RightFoot={.5,-2.7,.3}} do local p=Gui.new("Part",m);p.Name=name;p.Size=V(1.2,q[3],1);p.CFrame=root.CFrame*CF.new(q[1],q[2],0) end
	return m,root
end
-- (where they wait in the village of today: Shared/RoundVillage)
Map.Welcome=H.load("Shared/RoundVillage").Welcome
local ORDER={}
for id in Map.Welcome do table.insert(ORDER,id) end
table.sort(ORDER,function(a,b) return Map.Welcome[a].at.X<Map.Welcome[b].at.X end)
local street={}
for id,w in Map.Welcome do local m,root=body(V(w.at.X,2.85,w.at.Z),V(w.face.X,0,w.face.Z).Unit);m.Name=id;m.Parent=holder;street[id]=root end
local me,mine=body(V(0,2.85,0),V(0,0,-1));me.Parent=hub;player.Character=me
mine.AssemblyLinearVelocity=V(0,0,0)
local walls={}
env.workspace.Raycast=function(_,from,dir)
	if dir.Y<0 and dir.X==0 and dir.Z==0 then return if from.Y+dir.Y<=0 then {Position=V(from.X,0,from.Z),Distance=from.Y} else nil end
	for _,w in walls do local d=w(from,dir.Unit);if d and d<=dir.Magnitude then return {Position=from+dir.Unit*d,Distance=d} end end
	return nil
end
local kits,free,sent,changed=nil,true,{},0
local function fresh() kits={state="ready",needStarter=true,owned={},mastery={},trees={}} end
local function chooses(id) kits={state="ready",needStarter=false,starter=id,selected=id,owned={[id]=true},mastery={[id]=0},trees={[id]={points=0,free=0,unlocked={},active={}}}} end
local function hand(what) last=if what=="touch" then Enum.UserInputType.Touch else {Name=if what=="pad" then "Gamepad1" else "Keyboard"} end
local function run(seconds,walks) for _=1,math.ceil(seconds*60-1e-6) do
	clock+=1/60
	local now=later;later={};for _,fn in now do fn() end
	if walks then walks:walk(mine) end
	for _,fn in frames do fn(1/60) end
	for _,fn in table.clone(bound) do fn(1/60) end
end;assert(#warned==0,table.concat(warned," / ")) end
local page
local function stand(id,studs,aside) local w=Map.Welcome[id];local at=w.at+V(aside or 0,0,studs);mine.CFrame=CF.new(at.X,2.85,at.Z);mine.Position=V(at.X,2.85,at.Z) end
local function make(w,h,what)
	table.clear(frames);table.clear(bound);table.clear(held);table.clear(sounds);table.clear(sent);table.clear(walls)
	Lens.leave();changed=0;free=true
	hand(what or (if h<560 then "touch" else "keys"))
	Gui.view={X=w,Y=h};lens.ViewportSize=roblox.Vector2.new(w,h)
	lens.CFrame=CF.lookAt(V(0,9,40),V(0,4,0));lens.FieldOfView=70;lens.CameraType=Enum.CameraType.Custom
	fresh()
	local function card(id) return H.load("Client/HubClient").cardActions({kits=kits},id) end
	page=P.new({order=function() return ORDER end,model=function(id) return holder:FindFirstChild(id) end,card=card,act=function(id,which) table.insert(sent,{id,which,card(id)[which]}) end,
		wants=function() return kits.needStarter end,free=function() return free end,place=function(id) return (if id=="Proctor" then Map.Proctor else Map.Masters[id]).place end,
		says=function(id) return H.load("Client/HubClient").words(setmetatable({kits=kits},H.load("Client/HubClient")),id) end,later=#Masters.Kits-#Masters.Starters,changed=function() changed+=1 end})
	stand(ORDER[2],40)
	return page
end
local function open(w,h,what,id,wait) make(w,h,what);stand(id or ORDER[1],7);assert(page:show(id or ORDER[1]));run(wait or 1.2);return page end
local function press(name,state) local q=held.NinjaModel;return q~=nil and q.fn("NinjaModel",{Name=state or "Begin"},{KeyCode=Enum.KeyCode[name]})=="sink" end
local function stick(x,y) return held.NinjaModel.fn("NinjaModel",{Name="Change"},{KeyCode=Enum.KeyCode.Thumbstick1,Position=V(x,y,0)})=="sink" end

-- ------------------------------------------------------------------ beside the mock-ups
test("the two pages near one of them: the three heads, the padlocks, what can be done, the linen, his name and his words",function()
	for _,s in {{"choix-maitre",1600,900,"keys"},{"choix-maitre-telephone",844,390,"touch"}} do
		local name,phone=s[1],s[4]=="touch"
		open(s[2],s[3],s[4])
		local words,by,heads,locks={},{},{},{}
		for _,l in measures[name].calques do
			if l.genre=="text" then words[(l.dans or "").."/"..l.mots]=l
			else local n=(l.dans or "").."/"..l.calque;by[n]=by[n] or l;if l.calque=="plus tard" then table.insert(locks,l) end end
		end
		for i,n in {"The Loudmouth","The Hard Worker","The Avenger"} do
			local d=by["/"..n];local h=page.heads[i]
			assert(About.of(ORDER[i]).title==string.upper(n),"they are not in the order he sees them: "..n)
			near("the head of "..n,{x=h.disc.AbsolutePosition.X,y=h.disc.AbsolutePosition.Y,w=h.disc.AbsoluteSize.X},{x=d.x,y=d.y,w=d.l},1)
			assert(h.ring.Visible==(i==1) and math.abs((1-h.disc.ImageTransparency)-(if i==1 then 1 else .82))<.02,n.." is not seen as he should be")
		end
		assert(#page.locks==5 and #locks==5)
		for i,l in locks do near("a padlock",{x=page.locks[i].disc.AbsolutePosition.X,y=page.locks[i].disc.AbsolutePosition.Y,w=page.locks[i].disc.AbsoluteSize.X},{x=l.x,y=l.y,w=l.l},1);assert(page.locks[i].sign.ImageColor3==P.LOCKED) end
		local r=by["/trait d'encre"];near("the stroke under them",Gui.box(page.row),{x=r.x,y=r.y,w=r.l,h=r.h})
		-- the linen (turned as his is: the box round it says so)
		local b=by["le lin des paroles/pan de lin"];local W,Hh=page.strip.AbsoluteSize.X,page.strip.AbsoluteSize.Y
		local a=math.rad(.7);near("the linen",{w=W*math.cos(a)+Hh*math.sin(a),h=W*math.sin(a)+Hh*math.cos(a),x=page.strip.AbsolutePosition.X+W/2,y=page.strip.AbsolutePosition.Y+Hh/2},{w=b.l,h=b.h,x=b.x+b.l/2,y=b.y+b.h/2},8)
		assert(page.strip.Rotation==-.7 and page.band.Rotation==-2)
		local n=words["son nom/The Loudmouth"];assert(page.name.Text=="The Loudmouth" and math.abs(page.name.TextSize-n.corps*1.21)<.6);near("his name",text(page.name),{x=n.x,w=n.l},4);assert(math.abs(middle(page.name)-(n.y+n.h/2))<5)
		for _,line in page.lines do local l=assert(words["/"..line.Text],"he says « "..line.Text.." »");near(line.Text,text(line),{x=l.x,w=l.l},3);assert(math.abs(middle(line)-(l.y+l.h/2))<2.5,line.Text.." is "..middle(line)-(l.y+l.h/2).." px off");assert(math.abs(line.TextSize-l.corps*1.21)<.6 and "#"..string.upper(line.TextColor3:ToHex())==l.couleur) end
		for i,title in {"He's my inspiration","Try his kit","Later"} do
			local row,at=page.three.rows[i],"choix "..title
			local q=assert(by[at.."/"..(if i==1 then "trait" else "trait d'encre")],at)
			near("the stroke of "..title,Gui.box(row.stroke),{x=q.x,y=q.y,h=q.h},if i==1 then 2.5 else 1.5);assert(row.stroke.AbsoluteSize.X>=q.l-2)
			assert(row.title.Text==title);local t=words[at.."/"..title];near(title,text(row.title),{x=t.x,w=t.l},2.5);assert(math.abs(middle(row.title)-(t.y+t.h/2))<2.5)
			local u=assert(words[at.."/"..row.sub.Text],"it says « "..row.sub.Text.." »");near(row.sub.Text,text(row.sub),{x=u.x},1.5);assert(math.abs(middle(row.sub)-(u.y+u.h/2))<2.5 and "#"..string.upper(row.sub.TextColor3:ToHex())==string.gsub(u.couleur,"^#fff$","#FFFFFF") and row.halo.Enabled and row.halo.Color==(if i==1 then C.red else C.night))
			for k,l in by do if string.sub(k,1,#at+7)==at.."/icone " then local g=if row.icon and row.icon.Visible then row.icon else row.sign;near("the sign of "..title,{x=g.AbsolutePosition.X+g.AbsoluteSize.X/2,y=middle(g)},{x=l.x+l.l/2,y=l.y+l.h/2},if phone then 3 else 6) end end
		end
		assert(page.three.rows[1].icon.Visible and page.three.rows[1].icon.Name=="Icon" and not page.three.rows[1].sign.Visible and page.three.rows[2].sign.Visible)
		if phone then
			assert(not page.next.Visible and not page.caps[1].cap.Visible)
			for i,g in {"le precedent","le suivant"} do local l=by["/"..g];local q=page.arrows[i].button;assert(q.Visible);near(g,Gui.box(q),{x=l.x,y=l.y,w=l.l,h=l.h}) end
		else
			local w=words["/Look at the next one"];near("how to pass",text(page.next),{x=w.x,w=w.l},3);assert(math.abs(middle(page.next)-(w.y+w.h/2))<2.5 and page.next.Visible and not page.arrows[1].button.Visible)
			for i,k in {{"A",160},{"D",194}} do local q=page.caps[i];assert(q.text.Text==k[1]);near("the key "..k[1],Gui.box(q.cap),{x=k[2],y=858,w=28,h=28}) end
			for i,k in {"E","2","3"} do assert(page.three.rows[i].key.text.Text==k) end
		end
	end
end)
test("the question in the street, computer and phone: two lines on one stroke, in the middle",function()
	for _,s in {{"choix-maitre-arrivee",1600,900},{"choix-maitre-arrivee-telephone",844,390}} do
		make(s[2],s[3]);run(1,page)
		assert(page:asks() and page.gui.Enabled and page.ask.Visible and not page.page.Visible and not page:holds())
		local n=0
		for _,l in measures[s[1]].calques do if l.dans=="ce qu'on lui demande" then
			if l.genre=="text" then local t=if l.mots==page.question.Text then page.question elseif l.mots==page.hint.Text then page.hint else error("it does not say « "..l.mots.." »");n+=1;assert(math.abs(middle(t)-(l.y+l.h/2))<2.5,l.mots);assert(math.abs(t.TextSize-l.corps*1.21)<.6 and math.abs(t.TextBounds.X-l.l)<4 and "#"..string.upper(t.TextColor3:ToHex())==l.couleur);assert(math.abs(t.AbsolutePosition.X+t.AbsoluteSize.X/2-s[2]/2)<=t.TextBounds.X/2+1)
			else n+=1;near("its stroke",Gui.box(page.askStroke),{x=l.x,y=l.y,w=l.l,h=l.h}) end
		end end
		assert(n==3)
	end
end)

-- ------------------------------------------------------------------ when he is asked, who speaks
test("he is asked while he has chosen nobody, near enough, nothing else open; he stops before one: that one speaks, once",function()
	make(1600,900)
	stand(ORDER[2],125);run(.5,page);assert(not page:asks() and not page.gui.Enabled,"asked from the other end of the street")
	stand(ORDER[2],40);run(.5,page);assert(page:asks() and page.question.TextTransparency<.02 and changed==1,"changed "..changed)
	free=false;run(.5,page);assert(not page:asks() and not page.ask.Visible and not page.gui.Enabled and changed==2,"it stays over a page");free=true;run(.5,page)
	-- he runs by him: nothing
	stand(ORDER[1],5);mine.AssemblyLinearVelocity=V(0,0,-20);run(1,page);assert(not page:holds(),"he runs by, and is stopped")
	-- he stops: that one speaks; the question goes
	mine.AssemblyLinearVelocity=V(0,0,0);run(P.STAY-.05,page);assert(not page:holds());run(.12,page);assert(page:shown() and page.id==ORDER[1] and not page:asks(),"he does not speak")
	run(.5,page);assert(not page.ask.Visible and page.page.Visible and table.find(sounds,"paper"))
	-- « Later »: not again before he has walked off and come back
	assert(press("Three") and not page:shown());run(2,page);assert(not page:holds() and page:asks(),"he says it again at once")
	stand(ORDER[1],P.AGAIN-1);run(.5,page);stand(ORDER[1],5);run(1,page);assert(not page:holds(),"two steps back, and he says it again")
	stand(ORDER[1],P.AGAIN+1);run(.2,page);stand(ORDER[1],5);run(1,page);assert(page:shown(),"never again");page:hide();run(.5,page)
	-- the one he stands before, not another; E asks him again whatever he heard
	stand(ORDER[3],6);run(1,page);assert(page:shown() and page.id==ORDER[3]);press("Three");run(1,page);assert(page:show(ORDER[3]) and page:shown())
	assert(page:show(ORDER[1]) and page.id==ORDER[1] and page.i==1,"he asks another, and the same one goes on")
	-- once he has chosen, nobody asks
	page:hide();run(.5,page);chooses(ORDER[3]);stand(ORDER[1],5);run(1,page);assert(not page:asks() and not page:holds() and not page.gui.Enabled)
	-- nobody there yet (they come after the village): no page, no error
	make(1600,900);street[ORDER[1]].Parent.Parent=nil;assert(page:show(ORDER[1])==false and not page:holds());street[ORDER[1]].Parent.Parent=holder
end)
test("he walks off: it closes; nearer, or round him, it stays; a page of the village opens: it closes; a duel: at once",function()
	open(1600,900)
	stand(ORDER[1],7);run(.2,page);stand(ORDER[1],3);run(.5,page);assert(page:shown(),"he comes nearer, and it closes")
	stand(ORDER[1],0,P.NEAR-1);run(.3,page);assert(page:shown(),"he goes round him, and it closes")
	stand(ORDER[1],P.NEAR-2+P.AWAY-.5);run(.3,page);assert(page:shown());stand(ORDER[1],P.NEAR-2+P.AWAY+.5);run(.05,page);assert(not page:shown() and page:holds());run(P.TIME.go+.05,page);assert(not page:holds() and held.NinjaModel==nil,"he has walked off, and it stays")
	-- asked from afar by E, from there
	make(1600,900);stand(ORDER[1],11.5);assert(page:show(ORDER[1]));run(.5,page);assert(page:shown());stand(ORDER[1],15.5);run(.3,page);assert(page:shown());stand(ORDER[1],17);run(.1,page);assert(not page:shown())
	open(1600,900);free=false;run(.05,page);assert(not page:shown())
	open(1600,900);assert(Lens.holds());page:hide(true);assert(not page:holds() and not page.gui.Enabled and not Lens.holds() and lens.CameraType==Enum.CameraType.Custom,"something of it stays over the duel")
	page:hide(true);run(.3);assert(not page.gui.Enabled)
	for _,h in page.heads do assert(h.of==nil and h.shot==nil,"their heads go on living behind the duel") end
	make(1600,900);run(1,page);assert(page.ask.Visible);page:hide(true);assert(not page.ask.Visible and not page.gui.Enabled and not page:asks(),"the question stays over the duel")
end)

-- ------------------------------------------------------------------ his keys, his stick
test("each key does one thing and is kept from the walk; the others are his; only while it is there",function()
	for _,k in {{"E","primary"},{"Return","primary"},{"KeypadEnter","primary"},{"ButtonA","primary"},{"Two","second"},{"KeypadTwo","second"},{"ButtonX","second"}} do
		open(1600,900,if string.find(k[1],"^Button") then "pad" else "keys")
		assert(held.NinjaModel.priority>3000 and press(k[1]) and (k[2]=="second" or press(k[1],"End")),k[1].." goes to the walk too");press(k[1])
		assert(#sent==1 and sent[1][1]==ORDER[1] and sent[1][2]==k[2],k[1]..": "..#sent.." sent")
		assert(page:shown()==(k[2]=="primary"),"the try stays under its page")
	end
	for _,k in {"Three","KeypadThree","ButtonB","Backspace","N"} do open(1600,900);assert(press(k) and #sent==0 and not page:shown() and held.NinjaModel==nil,k) end
	for _,k in {{"A",3},{"D",2},{"Left",3},{"Right",2},{"DPadLeft",3},{"DPadRight",2},{"ButtonL1",3},{"ButtonR1",2}} do open(1600,900);table.clear(sounds);assert(press(k[1]) and page.i==k[2] and page.id==ORDER[k[2]] and sounds[1]=="brush",k[1].." goes to "..page.i) end
	open(1600,900);press("D");press("D");assert(page.i==3);press("D");assert(page.i==1,"after the last, nobody")
	for _,k in {"W","S","Space","Q","F","LeftShift"} do assert(not table.find(held.NinjaModel.keys,Enum.KeyCode[k]) and not press(k),k.." is taken from the walk") end
	for _,k in {"A","E","Two","ButtonA","Thumbstick1"} do assert(table.find(held.NinjaModel.keys,Enum.KeyCode[k]),k) end
	-- one he was holding as it opened: its end is the walk's (or he would walk on for ever)
	assert(not press("A","End") and press("A") and press("A","End") and not press("A","End"),"a key he was holding never comes up")
end)
test("the stick pushed aside from its rest: the next one, once a push; pushed on, or already walking: he walks",function()
	open(1600,900,"pad")
	assert(not stick(0,.1));assert(stick(.5,0) and page.i==1);assert(stick(.9,.1) and page.i==2,"it does not pass");assert(stick(1,0) and stick(.7,0) and page.i==2,"twice in one push")
	assert(stick(.1,0) and not stick(0,0));assert(stick(-1,0) and page.i==1);stick(0,0);stick(0,0)
	assert(not stick(.2,.9) and not stick(1,.1) and not stick(.9,-.2) and page.i==1,"he was walking");assert(not stick(0,0));assert(stick(1,0) and page.i==2)
	stick(0,0);stick(0,0);assert(not stick(.7,.7) and page.i==2,"he walks askew, and it passes")
end)
test("a finger: the two arrows, a head, a stroke; what is written on the keys follows what he has in hand",function()
	open(844,390,"touch");page.arrows[2].button.Activated:Fire();assert(page.i==2);page.arrows[1].button.Activated:Fire();assert(page.i==1)
	page.heads[3].button.Activated:Fire();assert(page.i==3 and page.id==ORDER[3]);run(.4);assert(page.heads[3].ring.Visible and not page.heads[1].ring.Visible)
	page.three.rows[1].button.Activated:Fire();assert(#sent==1 and sent[1][1]==ORDER[3] and sent[1][3].send[1]=="ChooseStarter" and sent[1][3].send[2].player==ORDER[3])
	open(1600,900,"keys");hand("pad");run(.1);local Controls=H.load("Shared/Controls")
	assert(page.three.rows[1].key.text.Text==Controls.face("A") and page.three.rows[2].key.text.Text==Controls.face("X") and page.three.rows[3].key.text.Text==Controls.face("B") and page.caps[1].text.Text=="←" and page.caps[2].text.Text=="→")
	hand("touch");run(.1);assert(not page.next.Visible and page.arrows[1].button.Visible and not page.three.rows[1].key.cap.Visible);hand("keys");run(.1);assert(page.next.Visible and not page.arrows[1].button.Visible)
	-- (a keyboard whose letters are elsewhere)
	local was=Controls.layout;Controls.layout={A="Q",D="D",E="E"};local _,pass=P.keys("keys");Controls.layout=was;assert(pass[1]=="Q" and pass[2]=="D")
end)

-- ------------------------------------------------------------------ the server's yes
test("he says yes: sent once, the two others step back, nothing else is taken; no answer: he can say it again",function()
	open(1600,900);press("E");run(.4,page);assert(#sent==1 and page:shown() and page.three.rows[2].title.TextTransparency>.6 and page.three.rows[1].title.TextTransparency<.02)
	press("E");press("Two");press("Three");press("D");page.heads[2].button.Activated:Fire();assert(#sent==1 and page.i==1 and page:shown(),"something else was taken while the server is asked")
	run(P.WAIT,page);assert(page.three.rows[2].title.TextTransparency<.05,"they never come back");press("E");assert(#sent==2)
end)
test("the server has said yes: the same page offers his first duel, no other to be looked at; his tree, or later",function()
	open(1600,900);press("E");run(.3,page);table.clear(sounds);chooses(ORDER[1]);run(1,page)
	assert(page:shown() and sounds[1]=="tie" and page.chosen,"it goes, or says nothing")
	local rows=page.three.rows
	assert(rows[1].title.Text=="Your first duel" and string.find(rows[1].sub.Text,"^Against the %u") and rows[2].title.Text=="His techniques" and string.find(rows[3].sub.Text,"^He will be at %a"),rows[1].sub.Text.." / "..rows[3].sub.Text)
	assert(rows[1].sign.Visible and not rows[1].icon.Visible and rows[2].title.TextTransparency<.05,"the others stay back")
	assert(string.find(page.lines[1].Text,"^Show me on the %u[%w' ]+ first%.$") and page.lines[2].Text=="I'm watching." and page.lines[3].Text=="His kit is yours now.",page.lines[1].Text)
	assert(not page.row.Visible and not page.heads[1].box.Visible and not page.heads[1].button.Visible and page.next.TextTransparency>.98 and not page.locks[1].disc.Visible,"he can still look at another")
	press("D");page.heads[2].button.Activated:Fire();assert(page.i==1);press("E");assert(#sent==2 and sent[2][2]=="primary" and sent[2][3].send[1]=="First" and sent[2][3].send[2].player==ORDER[1] and not page:shown())
	run(.5,page);assert(page:show(ORDER[1]));run(.5,page);assert(page.chosen and page.three.rows[1].title.Text=="Your first duel" and not page.row.Visible);press("Two");assert(#sent==3 and sent[3][3].tree==ORDER[1])
end)
test("what each says: his line in two, what fighting like him brings; nothing in capitals; every line in its linen",function()
	for i,id in ORDER do
		fresh();local w=P.words(id,View.card(kits,id));local about=About.of(id)
		assert(w[1].." "..w[2]==about.line and w[3]==about.with and string.sub(w[1],-1)=="." and w[2]~="",id)
		chooses(id);for _,line in P.words(id,View.card(kits,id)) do assert(not string.find(line,"%u%u"),line) end
		for _,r in P.rows(View.card(kits,id),"THE FATED GENIUS",Map.Masters[id].place) do assert(not string.find(r.title..r.sub,"%u%u") and r.sub~="",r.sub) end
	end
	local a,b=P.halves("One line only");assert(a=="One line only" and b=="")
	assert(P.plain("Show me on THE FATED GENIUS first.")=="Show me on the Fated Genius first." and P.plain("I run.")=="I run.")
end)

-- (31/12) « One moment » is for the kits that are on their way, for nothing else
test("whoever he goes to see at home, with whatever he has: the page knows every button of his card, and says what each does",function()
	local n=0
	local function look(kits_,what)
		for id in Map.Masters do
			local card=View.card(kits_,id)
			for _,slot in {"primary","second","third"} do
				local b=card[slot]
				if b and b.label~="LOADING YOUR KITS…" then local q=P.does(b);n+=1;assert(q.title~="One moment",what..", "..id..": « "..b.label.." » is not known") end
			end
			local rows=P.alone(card,Map.Masters[id].place)
			assert(#rows>=2 and rows[#rows].later and not (kits_ and rows[1].shut),what..", "..id..": "..rows[1].title)
			for _,r in rows do assert(r.sub~="" and not string.find(r.title..r.sub,"%u%u"),r.title.." / "..r.sub) end
		end
	end
	local three=Masters.Starters or {"Legion","Lion","Leaf"}
	look({state="ready",owned={},mastery={},masters={},needStarter=true,trees={},ryo=0,style={owned={},equipped={}}},"no inspiration yet")
	for _,first in three do
		for _,xp in {0,40,4000} do
			local k={state="ready",starter=first,selected=first,owned={[first]=true},mastery={[first]=xp},masters={},trees={[first]={free=if xp>0 then 2 else 0,unlocked={},active={}}},ryo=0,style={owned={},equipped={}}}
			look(k,first.." at "..xp)
			for id in Map.Masters do k.masters[id]={ready=true,via=first} end;look(k,first..", all of them ready for him")
			for id in Map.Masters do k.owned[id]=true;k.mastery[id]=k.mastery[id] or 0 end;look(k,first..", all of them his")
		end
	end
	local wait=View.card({state="loading"},"Leaf");assert(wait.primary.label=="LOADING YOUR KITS…" and P.does(wait.primary).title=="One moment" and P.alone(wait,"x")[1].shut);assert(n>200,n)
end)

-- ------------------------------------------------------------------ the lens
test("the lens stands before his face, he at the place the mock-ups give him; it glides to the next, and is given back",function()
	for _,s in {{1600,900,.27,.74,.77},{844,390,.27,.88,.885},{1024,768},{2560,1080}} do
		open(s[1],s[2]);run(1,page)
		for i,id in ORDER do
			if i>1 then press("D");page:turn(0);if page.i~=i then page:look(i) end;run(1.2,page) end
			assert(page.i==i);local root=street[id]
			local eye=lens.CFrame.Position;local to=(eye-root.Position)*V(1,0,1);local face=root.CFrame.LookVector*V(1,0,1)
			assert(math.abs(to.Magnitude-Lens.REAL.far)<=3 and to.Unit:Dot(face.Unit)>(if s[1]>2000 then .9 else .975),id.." is not seen from the front: "..to.Unit:Dot(face.Unit))
			-- (he looks towards what is written; the other way only where another of them would stand behind it)
			local r=-to.Unit;local q=face.Unit:Dot(V(-r.Z,0,r.X));assert(math.abs(q)>.05 and math.abs(q)<(if s[1]>2000 then .42 else .3) and (q>0 or id=="Legion"),id.." looks away: "..q)
			for other,o in street do if other~=id then local p=lens.CFrame:PointToObjectSpace(o.Position);local x=.5+p.X/-p.Z/math.tan(math.rad(lens.FieldOfView/2))/2*s[2]/s[1];assert(p.Z>0 or x<0 or x>1,other.." stands behind what is written about "..id..": "..x) end end
			-- where he is drawn: his middle, his top, his feet
			local half=math.tan(math.rad(lens.FieldOfView/2))
			local function at(p) local q=lens.CFrame:PointToObjectSpace(p);return .5+q.X/-q.Z/half/2*s[2]/s[1],.5-q.Y/-q.Z/half/2 end
			local x,foot=at(V(root.Position.X,0,root.Position.Z));local _,top=at(V(root.Position.X,Lens.at.his,root.Position.Z))
			local M,u=P.measures(s[1],s[2]);local want=P.stands(M,u,s[1],s[2])
			assert(math.abs(x-want.x)<.03 and math.abs(foot-want.foot)<.02 and math.abs(foot-top-want.tall)<.03,string.format("%s at %.2f, %.2f to %.2f in %d x %d",id,x,top,foot,s[1],s[2]))
			if s[3] then assert(want.x==s[3] and want.tall==s[4] and want.foot==s[5]) end
			-- clear of what can be done
			assert(x*s[1]<page.three.rows[3].stroke.AbsolutePosition.X)
		end
		assert(hub:FindFirstChild("Masters") and Lens.folder==nil and next(Lens.bodies)~=nil,"a copy of him")
		page:hide();run(1,page);assert(not Lens.holds() and lens.CameraType==Enum.CameraType.Custom and lens.FieldOfView==70 and (lens.CFrame.Position-(mine.Position+(V(0,9,40)-V(Map.Welcome[ORDER[1]].at.X,2.85,Map.Welcome[ORDER[1]].at.Z+7)))).Magnitude<.6,"the lens is not given back")
	end
end)
test("where he stands in a window of another shape: his feet on the linen's own edge, his middle with the rest; their heads are theirs",function()
	local function at(x,y) local M,u=P.measures(x,y);return P.stands(M,u,x,y) end
	near("in a square window",at(1024,768),{x=.27,tall=.555,foot=.8275},.001);near("in a very wide one",at(2560,1080),{x=.3275,tall=.74,foot=.77},.001);near("in a small phone",at(667,375),{x=.27,tall=.88*390*667/844/375,foot=1-.115*390*667/844/375},.001)
	open(1600,900);run(.5);for i,h in page.heads do assert(h.of.master==ORDER[i] and h.key==ORDER[i] and Cast.master(ORDER[i])==street[ORDER[i]].Parent,"another one's head");assert(h.cam and h.cam.sketch==nil and h.cam.sketched~=true,"a drawn face over a master's own") end
	assert(Cast.master("Nobody")==nil)
end)
test("half a second from one to the next; a wall before him: the side where there is room; he stands in the way: he is not drawn",function()
	open(1600,900);run(1,page);local from=lens.CFrame.Position;page:turn(1);run(.10,page);local on=lens.CFrame.Position;run(.38,page);local there=lens.CFrame.Position;run(1,page)
	local whole=(lens.CFrame.Position-from).Magnitude;assert(whole>12 and (on-from).Magnitude>.02*whole and (on-from).Magnitude<.75*whole,"it jumps");assert((lens.CFrame.Position-there).Magnitude<.12*whole,"it is still on its way: "..(lens.CFrame.Position-there).Magnitude.." of "..whole)
	-- a wall on one side, four studs away: the lens comes from the other, as far as it can
	make(1600,900);local root=street[ORDER[1]];local face=math.deg(math.atan2(root.CFrame.LookVector.X,root.CFrame.LookVector.Z))
	table.insert(walls,function(_,d) local a=(math.deg(math.atan2(d.X,d.Z))-face+180)%360-180;return if a<2 then 4 else nil end)
	stand(ORDER[1],7);page:show(ORDER[1]);run(1,page);local side=(lens.CFrame.Position-root.Position);side=(math.deg(math.atan2(side.X,side.Z))-face+180)%360-180
	assert(Lens.at.far==Lens.REAL.far and side>2 and side<20,"it looks at him through a wall: "..Lens.at.far..", "..side)
	walls={function() return 3 end};make(1600,900);table.insert(walls,function() return 3 end);stand(ORDER[1],7);page:show(ORDER[1]);run(.5,page);assert(Lens.at.far==Lens.NEAR)
	-- his own body: between the lens and him it is not drawn; aside it is
	local Menu=H.load("Client/MenuScene");local faded={};local was=Menu.fade;Menu.fade=function(m,v) faded[m]=v end
	open(1600,900);stand(ORDER[1],7,0);run(.6,page);assert(faded[me]==1,"his back is over the one who speaks");assert(faded[street[ORDER[1]].Parent]==nil,"the one who speaks is hidden")
	stand(ORDER[1],5,2.5);run(.3,page);assert(faded[me]==1,"his back is beside the one who speaks");stand(ORDER[1],-4,1);run(.3,page);assert(faded[me]==0,"he is gone from the street")
	-- given back behind him: he is there again before the lens has done
	stand(ORDER[1],7,0);run(.3,page);assert(faded[me]==1);page:hide();run(.34,page);assert(faded[me]==0 and Lens.holds(),"the street is empty as the lens comes back");run(1,page);Menu.fade=was
	-- (nor hidden before the lens has come, nor where the picture does not reach)
	faded={};Menu.fade=function(m,v) faded[m]=v end
	make(1600,900);stand(ORDER[1],7);lens.CFrame=CF.lookAt(mine.Position+V(0,6,14),mine.Position);page:show(ORDER[1]);run(.05,page);assert(faded[me]~=1,"he vanishes before the lens has moved");run(1,page);assert(faded[me]==1)
	stand(ORDER[1],3,-9);run(.3,page);assert(page:shown() and faded[me]==0,"he is hidden where nobody looks");Menu.fade=was
	assert(Lens.sees(V(0,3,0),V(0,0,-1),30,16/9,V(0,0,-20)) and not Lens.sees(V(0,3,0),V(0,0,-1),30,16/9,V(.5,0,1)) and not Lens.sees(V(0,3,0),V(0,0,-1),30,16/9,V(14,0,-20)))
	-- the time it takes is its own
	open(1600,900);run(1,page);local slow=Lens.REAL.slide;Lens.REAL.slide=4;local at=lens.CFrame.Position;page:turn(1);run(.5,page);local gone=(lens.CFrame.Position-at).Magnitude;Lens.REAL.slide=slow;assert(gone<whole*.6,"it goes at another pace: "..gone.." of "..whole)
end)
test("someone speaks in the street before or after: each has the lens his own way; another window: he is framed again",function()
	open(1600,900);local him=street[ORDER[1]].Parent
	-- after: a copy, as in any dialogue
	assert(Lens.begin()==true and Lens.folder~=nil and Lens.at==nil,"the dialogue has the lens of the first choice");run(.1)
	-- before: the copy goes, the one who is there is looked at; what is said to the copy is not said to him
	local folder=Lens.folder;assert(Lens.near(him,{x=.27,tall=.74,foot=.77}) and Lens.folder==nil and folder.Parent==nil and Lens.at.real==him,"two of them in the street")
	Lens.speak(street[ORDER[2]].Parent,nil);assert(Lens.at.real==him,"a copy of another one");Lens.leave()
	-- the window changes while he speaks
	open(1600,900);Gui.view={X=2560,Y=1080};lens.ViewportSize=roblox.Vector2.new(2560,1080);run(1.5,page)
	local p=lens.CFrame:PointToObjectSpace(street[ORDER[1]].Position);local x=.5+p.X/-p.Z/math.tan(math.rad(lens.FieldOfView/2))/2*1080/2560;assert(math.abs(x-.3275)<.02,"he stays where the other window had him: "..x)
	local o=lens.CFrame:PointToObjectSpace(street[ORDER[2]].Position);local y=.5+o.X/-o.Z/math.tan(math.rad(lens.FieldOfView/2))/2*1080/2560;assert(o.Z>0 or y<0 or y>1,"another one behind the words, once the window is wide")
end)

-- ------------------------------------------------------------------ how it stands
test("in every window: nothing over something else, all of it in the glass, read and pressed as the rules say",function()
	for _,s in {{1600,900},{1920,1080},{1292,860},{1024,768},{2560,1080},{1280,720},{844,390},{667,375},{932,430},{568,320}} do
		local w,h=s[1],s[2];local what=w.." x "..h
		for _,yes in {false,true} do
			make(w,h);if yes then chooses(ORDER[1]) end
			stand(ORDER[1],7);page:show(ORDER[1]);run(1.2)
			for i=1,if yes then 1 else 3 do
				page:look(i);run(.6)
				local strip=page.strip
				local M,u=P.measures(w,h);assert(math.abs(h-(strip.AbsolutePosition.Y+strip.AbsoluteSize.Y)-(M.h-M.strip[2]-M.strip[3])*u)<1.5,what..": the linen is not at the foot of the window")
				for k,l in page.lines do local q=text(l);assert(l.TextSize>=13 and q.x+q.w<strip.AbsolutePosition.X+strip.AbsoluteSize.X-6 and q.y>strip.AbsolutePosition.Y-2 and q.y+q.h<math.min(h,strip.AbsolutePosition.Y+strip.AbsoluteSize.Y)+2,what..": line "..k.." runs out");if k>1 then assert(q.y>=text(page.lines[k-1]).y+text(page.lines[k-1]).h*.72,what..": his lines touch") end end
				local n=text(page.name);assert(n.y>0 and n.y+n.h<text(page.lines[1]).y+2,what..": his name over his words")
			end
			local last_=nil
			for i,row in page.three.rows do
				local b=Gui.box(row.button);assert(b.h>=43.5 or h<340,what..": "..b.h.." to press");local t,u=text(row.title),text(row.sub);assert(u.x+u.w<w-4 and t.x+t.w<w-4 and row.sub.TextSize>=13 and t.y+t.h<=u.y+u.h,what)
				if last_ then assert(b.y>=last_-1,what..": one press over another's") end;last_=b.y+b.h
				assert(u.y+u.h<=page.strip.AbsolutePosition.Y+6,what..": « "..row.title.Text.." » is on the linen: "..u.y+u.h-page.strip.AbsolutePosition.Y)
			end
			if not yes then
				assert(page.row.AbsolutePosition.Y+page.row.AbsoluteSize.Y*.8<page.three.rows[1].title.AbsolutePosition.Y,what..": the heads are on the red one")
				for i,q in page.heads do local b=Gui.box(q.button);assert(b.w>=44 and b.y>=-6 and b.x+b.w<w,what);if i>1 then assert(b.x>=Gui.box(page.heads[i-1].button).x+Gui.box(page.heads[i-1].button).w-1 or h<340,what..": two heads under one finger") end end
				local z=page.locks[5].disc;assert(z.AbsolutePosition.X+z.AbsoluteSize.X<w-4,what)
				if page.next.Visible then local q=text(page.next);assert(q.y+q.h<=h and page.next.TextSize>=13,what..": how to pass is out of the glass") else for _,q in page.arrows do local b=Gui.box(q.button);assert(b.w>=44 and b.x>=0 and b.y+b.h<page.strip.AbsolutePosition.Y+8 and b.x+b.w<page.three.rows[3].stroke.AbsolutePosition.X+b.w*.7,what..": an arrow is over something") end end
			end
			page:hide();run(.4)
		end
	end
end)
test("quiet for who asked for it: all there at once, gone at once; the linen stays while they pass",function()
	open(1600,900);run(1);local y=page.strip.AbsolutePosition.Y;press("D");run(1/60);assert(math.abs(page.strip.AbsolutePosition.Y-y)<.1 and page.linen and page.lines[1].TextTransparency>.5 and page.stroke.ImageTransparency<.1,"the linen goes with his words");run(.5);assert(page.lines[1].TextTransparency<.02)
	local was=K.reduced;K.reduced=function() return true end
	make(1600,900);stand(ORDER[1],7);page:show(ORDER[1]);run(1/60);for _,t in {page.name,page.lines[1],page.lines[3],page.three.rows[3].title,page.next} do assert(t.TextTransparency<.01,t.Name.." comes late") end
	page:turn(1);run(1/60);assert(page.lines[1].TextTransparency<.01);page:hide();run(1/60);assert(not page:holds());K.reduced=was
end)

-- ------------------------------------------------------------------ whoever else he talks to
-- (31/12, the DESIGN: « la page choix-maitre telle quelle … rouge = l'action, les traits de nuit = les autres, jamais plus de
-- trois, « Later » compris … sans la rangée des têtes »)
local HOME={"Sand","GentleFist","Copycat","Mirage","Flashstep"}
do local x=120;for _,id in {"Sand","GentleFist","Copycat","Mirage","Flashstep","Proctor"} do local m=body(V(x,2.85,-60),V(0,0,1));m.Name=id;m.Parent=holder;x+=40 end end
local function home(id) local at=(holder:FindFirstChild(id)::any).HumanoidRootPart.Position;mine.CFrame=CF.new(at.X,2.85,at.Z+7);mine.Position=V(at.X,2.85,at.Z+7) end
local function known(more) chooses("Lion");kits.mastery.Lion=500;kits.masters={};kits.story={next={kind="cup"}};for k,v in more or {} do kits[k]=v end end
local function rows() local t={};for i,row in page.three.rows do if row.q then t[i]=row.title.Text..(if row.q.shut then " (shut)" else "") end end;return table.concat(t," | ") end
local function said() return page.lines[1].Text.." / "..page.lines[2].Text.." / "..page.lines[3].Text end
test("a master at home, the proctor: the same page, alone; what he says, what he asks, the red one, one other, later",function()
	local cases={
		{"GentleFist",{masters={GentleFist={ready=true,via="Lion"}}},"Duel him | Try his kit | Later","Beat him with the Avenger and his kit is yours.",{"MasterTrial","Tutorial"}},
		{"Copycat",{masters={Copycat={ready=false,best=0}}},"Try his kit | Later","First, level 4 with the ",{"Tutorial"}},
		{"Lion",{},"Spar with him | His techniques | Later","You are level ",{"Start"}},
		{"Leaf",{owned={Lion=true,Leaf=true},mastery={Lion=500,Leaf=0},trees={Leaf={points=1,free=1}}},"Spar with him | Make it my kit | Later","You are level 1 with his kit.",{"Start","SelectKit"}},
		{"Proctor",{},"Enter the tournament | Other duels | Later","Win it, and the Ōtsutsuki comes down to face you.",{"CupStart"}},
	}
	for _,q in cases do
		local id=q[1]
		for i=1,#q[5]+1 do
			make(1600,900,"keys");known(q[2]);home(id);assert(page:show(id,true)==true,id);run(1.2)
			assert(rows()==q[3],id..": « "..rows().." »");assert(string.find(page.lines[3].Text,q[4],1,true),id..": « "..page.lines[3].Text.." »")
			assert(page:holds() and page:single()==id and not page:asks())
			for _,l in page.lines do assert(not string.find(l.Text,"%u%u%u"),id.." shouts: « "..l.Text.." »") end;assert(not string.find(page.name.Text,"%u%u"),page.name.Text)
			assert(#page.lines[1].Text>0 and #page.lines[2].Text>0,id..": « "..said().." »")
			assert(not page.row.Visible,"the heads are there");for _,h in page.heads do assert(not h.button.Visible and not h.box.Visible) end;for _,l in page.locks do assert(not l.disc.Visible) end
			for _,c in page.caps do assert(c.text.TextTransparency>.99 and c.cap.BackgroundTransparency>.99,"how to look at the next one") end
			-- the lens is before him, not before one of the three
			assert(Lens.at.real==holder:FindFirstChild(id),"the lens looks at somebody else")
			press("D");run(.3);assert(page:single()==id,"another one")
			if i<=#q[5] then
				press(({"E","Two"})[i]);run(1);assert(#sent==1 and sent[1][1]==id and sent[1][3].send[1]==q[5][i],id..", "..i..": "..tostring(sent[1] and sent[1][3].label));assert(not page:holds(),id..", "..i..": he stays");assert(not Lens.holds(),id..", "..i..": the lens is not given back")
			else
				press("B");run(.6);assert(#sent==0 and not page:holds(),"« Later » asks something")
			end
		end
	end
	-- what is offered only by the second stroke: his techniques, the board of the duels
	make(1600,900,"pad");known();home("Lion");page:show("Lion",true);run(1);press("ButtonX");run(.5);assert(#sent==1 and sent[1][3].tree=="Lion")
	make(1600,900,"keys");known();home("Proctor");page:show("Proctor",true);run(1);press("Two");run(.5);assert(#sent==1 and sent[1][3].board==true)
	-- only one thing to offer: the second stroke is « Later », and so are three, B and N
	for _,k in {"Two","Three","B","N"} do make(1600,900,"keys");known();home("Copycat");page:show("Copycat",true);run(1);press(k);run(.5);assert(#sent==0 and not page:holds(),k) end
end)
test("his kits on their way: he says so and nothing is pressed; they come: the same page, what it offers",function()
	make(1600,900,"keys");kits={state="loading"};home("GentleFist");page:show("GentleFist",true);run(1);assert(rows()=="One moment (shut) | Later",rows());press("E");run(.3);assert(#sent==0 and page:holds())
	known({masters={GentleFist={ready=true,via="Lion"}}});page:read();run(.3);assert(rows()=="Duel him | Try his kit | Later",rows());press("E");run(.5);assert(#sent==1 and sent[1][2]=="primary")
	-- a first player who goes to the others before he has chosen
	make(1600,900,"keys");home("Sand");page:show("Sand",true);run(1);assert(rows()=="Try his kit | Later" and string.find(page.lines[3].Text,"choose one of the three",1,true),rows().." "..said())
	-- the proctor, once this week's is won: his board (the page is open while it changes)
	make(1600,900,"keys");known();home("Proctor");page:show("Proctor",true);run(1);kits.story.next.kind="free";page:read();run(.2);assert(rows()=="Other duels | Later",rows());press("E");run(.4);assert(sent[1][3].board==true)
end)
test("he walks off from someone who is not at the gate; he is not in this player's street: his words all the same",function()
	make(1600,900,"keys");known();home("Mirage");page:show("Mirage",true);run(1,page);assert(page:holds(),"he goes by himself")
	mine.Position=V(mine.Position.X,2.85,mine.Position.Z+3);run(.5,page);assert(page:holds(),"three studs and he is gone");mine.Position=V(mine.Position.X,2.85,mine.Position.Z+12);run(1.2,page);assert(not page:holds(),"he speaks to someone far away");assert(not Lens.holds(),"the lens stays before someone far away")
	home("Mirage");run(1,page);assert(not page:holds(),"he speaks first, he who is at home")
	local him=holder:FindFirstChild("Mirage");him.Parent=nil;assert(page:show("Mirage",true)==true);run(1,page);assert(page:holds() and not Lens.holds() and #page.name.Text>0);press("B");run(.5);assert(not page:holds());him.Parent=holder
	-- one of the three at the gate, then somebody else: each his own page
	make(1600,900,"keys");stand(ORDER[1],7);page:show(ORDER[1]);run(1);home("Proctor");assert(page:show("Proctor",true)==true);run(1.2);assert(page:single()=="Proctor" and page:holds())
	press("B");run(.5);stand(ORDER[2],7);page:show(ORDER[2]);run(1);assert(page:single()==nil and page.row.Visible and page.id==ORDER[2] and #rows()>0,"the three heads do not come back")
end)
test("alone, in every window: his words are on the linen, whole, and nothing is on something else",function()
	for _,s in {{1600,900},{1920,1080},{1024,768},{2560,1080},{1280,720},{844,390},{667,375},{932,430},{568,320}} do
		local w,h=s[1],s[2]
		for _,id in {"Lion","Leaf","Legion","Sand","GentleFist","Copycat","Mirage","Flashstep","Proctor"} do for _,ready in {false,true} do
			make(w,h);known({masters={[id]={ready=ready,via="Lion",best=0}}});page:show(id,true);run(1)
			local what=w.." x "..h..", "..id
			local strip=page.strip
			for k,l in page.lines do local q=text(l);assert(l.TextSize>=13 and q.x+q.w<strip.AbsolutePosition.X+strip.AbsoluteSize.X-6 and q.y>strip.AbsolutePosition.Y-2 and q.y+q.h<math.min(h,strip.AbsolutePosition.Y+strip.AbsoluteSize.Y)+2,what..": line "..k.." runs out of the linen: "..q.x+q.w.." « "..l.Text.." »") end
			local n=text(page.name);assert(n.y>0 and n.y+n.h<text(page.lines[1]).y+2,what)
			for _,row in page.three.rows do if row.q then
				local t,u=text(row.title),text(row.sub);assert(u.x+u.w<w-4 and t.x+t.w<w-4 and row.sub.TextSize>=13 and u.y+u.h<=strip.AbsolutePosition.Y+6,what..": « "..row.title.Text.." »")
				local b=Gui.box(row.button);assert(b.h>=43.5 or h<340,what)
			end end
			page:hide(true)
		end end
	end
end)

-- ------------------------------------------------------------------ the village behind it (last: it takes the whole village in)
test("the village: a first master's card is the page, the others keep theirs; blows, map, goal and names wait behind it; it is his to walk off",function()
	local Hub=H.load("Client/HubClient")
	local Skin=H.load("Client/InkSkin")
	open(1600,900);assert(Skin.OWN[page.gui.Name],"its keys and its linen would be painted over: "..page.gui.Name)
	local shown,cards={},{}
	local fake=setmetatable({active=true,kits=kits,card={Visible=false},ui={},showHud=function() end,fillCard=function() end,input=function() return "keys" end,refreshMarkers=function() end,anyPanel=function() return false end},Hub)
	local stand_in={shown=function() return shown.on==true end,holds=function() return shown.on==true end,asks=function() return false end,show=function(_,id,alone) shown.on=true;shown.id=id;shown.alone=alone;return true end,hide=function() shown.on=false end}
	fake.model=stand_in
	fake:showCard("Lion");assert(shown.id=="Lion" and fake.cardId==nil and not fake.card.Visible,"the old card comes up")
	assert(fake:barred()==true and fake:menuHolds()==true and fake:screenName()=="Card" and fake:quiet()==true,"the village goes on under him");shown.on=false;assert(fake:barred()==false)
	-- his first duel: the page too; a master who has nothing to do with the gate, or no more: the page, alone on it (31/12)
	kits={state="ready",needStarter=false,starter="Lion",selected="Lion",owned={Lion=true},mastery={Lion=0},trees={}};fake.kits=kits;shown.id=nil;fake:showCard("Lion");assert(shown.id=="Lion");shown.on=false
	assert(shown.alone==nil);kits.mastery.Lion=40;shown.id=nil;fake:showCard("Lion");assert(shown.id=="Lion" and shown.alone==true and fake.cardId==nil,"a duel he has already fought is asked again");shown.on=false
	for _,id in {"GentleFist","Proctor"} do shown.id=nil;fake:showCard(id);assert(shown.id==id and shown.alone==true and fake.cardId==nil and not fake.card.Visible,"the old card of "..id);shown.on=false end
	fake.kits=nil;shown.id=nil;fake:showCard("Sand");assert(shown.id=="Sand" and shown.alone==true and fake.cardId==nil,"the old card while his kits are on their way");shown.on=false;fake.kits=kits
	-- off: the card as it was
	Config.UI4=false;fresh();fake.kits=kits;fake.model=nil;fake:showCard("Lion");assert(fake.cardId=="Lion" and fake.model==nil,"the page while his screens are off");Config.UI4=true
	-- made for real by the village: its order, its people, its words
	fake.cardId=nil;fake.card.Visible=false;fake.active=true
	local made=fake:modelPage();assert(made and made==fake.model and made==fake:modelPage() and #made.order==3 and made.order[1]==ORDER[1] and #made.locks==5)
	assert(made.ctx.wants() and made.ctx.free() and made.ctx.model("Lion")==street.Lion.Parent and made.ctx.card("Lion").kind=="choose" and made.ctx.place("Lion")==Map.Masters.Lion.place)
	fake.menuOpen=true;assert(not made.ctx.free());fake.menuOpen=false;fake.gainLoud=true;assert(not made.ctx.free());fake.gainLoud=false;fake.active=false;assert(not made.ctx.free());fake.active=true
	local asked={};fake.request=function(_,what,payload) table.insert(asked,{what,payload}) end;made.ctx.act("Lion","primary");assert(#asked==1 and asked[1][1]=="ChooseStarter" and asked[1][2].player=="Lion" and fake.cardId==nil);made.ctx.act("Lion","second");assert(asked[2][1]=="Tutorial" and asked[2][2].here=="Lion","he tries the kit far from him")
	-- the source: what waits, what goes at once
	local source=fs.readFile("src/Client/HubClient.luau")
	for _,line in {"if not walking and self.model then self.model:hide(true) end","or (model and model:holds()) or false",'goal=if model and model:asks() then "" else self.goalHead.Text',"if model then pcall(model.walk,model,root) end","not (self.model and self.model:holds())\n			if marker.id then","PPS.Enabled=walking and not panel and not self:waiting() and not self:barred() and not (self.model and self.model:holds())"} do assert(string.find(source,line,1,true),line) end
	-- the names at the gate: alone, on a stroke, as large as the mock-ups'; as they were once he has chosen
	for _,q in {{"choix-maitre-arrivee",false},{"choix-maitre-arrivee-telephone",true}} do
		local gui=Gui.new("BillboardGui",screens);local name,tag,far=Gui.new("TextLabel",gui),Gui.new("TextLabel",gui),Gui.new("TextLabel",gui);Gui.new("UIStroke",name)
		for i,id in ORDER do
			local title=({"The Loudmouth","The Hard Worker","The Avenger"})[i];name.Text=title;name.FontFace=H.load("Client/Ink").FONT.strong;name.TextXAlignment=Enum.TextXAlignment.Center
			local marker={gui=gui,name=name,tag=tag,distance=far};Hub.gateName(marker,true,q[2])
			local l,t;for _,c in measures[q[1]].calques do if c.dans=="nom "..title then if c.genre=="text" then t=c else l=c end end end
			assert(math.abs(gui.Size.X.Offset-l.l)<2 and gui.Size.Y.Offset==l.h and marker.stroke.Visible and not tag.Visible and not far.Visible and math.abs(name.TextSize-t.corps*1.21)<.1,title)
			local x=name.Position.X.Offset+name.Size.X.Offset/2;assert(math.abs(x-(t.x+t.l/2-l.x))<4 and math.abs(name.Position.Y.Offset+name.Size.Y.Offset/2-(t.y+t.h/2-l.y))<3,title.." is not where he drew it: "..x)
			Hub.gateName(marker,false,q[2]);assert(tag.Visible and far.Visible and not marker.stroke.Visible and gui.Size.X.Offset==220);marker.stroke:Destroy()
		end
	end
end)
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
print("PASS "..passed.." checks of the first choice")
