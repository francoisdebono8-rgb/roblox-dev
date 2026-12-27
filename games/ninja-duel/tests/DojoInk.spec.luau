-- (DEV 27/12, the DESIGN's V8) The techniques on their scrolls (Client/DojoInk, Client/ScrollInk, Client/DojoSheet): made for
-- real on stand-in screen objects (tools/ui/gui) and laid beside the mock-ups' own measures (mesures.json: dojo-apprise,
-- dojo-style, dojo-arts and their phones; the leaf of dojo for a technique not his yet); then its rules: what each state shows,
-- what each key, each push of the stick, each finger does, what is asked of the game and what is shown of its answer, the
-- gesture between the two pages, nothing cut or written over at any size for the eight fighters. What is on each scroll:
-- tests/Scrolls. How it looks: tools/ui/dessine.py techniques@1600x900, and Studio.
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
local waits={}
env.task=setmetatable({defer=function(fn) table.insert(waits,{at=clock,fn=fn}) end,delay=function(t,fn) table.insert(waits,{at=clock+t,fn=fn}) end},{__index=env.task or {}})
local frames={}
local before=env.game
local screens,lighting=Gui.new("PlayerGui"),Gui.new("Frame")
local last={Name="Keyboard"}
local heard={}
local function signal(name) heard[name]={};return {Connect=function(_,fn) table.insert(heard[name],fn);return {Disconnect=function() end} end} end
local UIS={GamepadEnabled=true,TouchEnabled=false,InputBegan=signal("InputBegan"),InputChanged=signal("InputChanged"),InputEnded=signal("InputEnded"),GetLastInputType=function() return last end}
local held={} -- the page's hand on his keys
local CAS={BindActionAtPriority=function(_,name,fn,_,priority,...) held[name]={fn=fn,priority=priority,keys={...}} end,UnbindAction=function(_,name) held[name]=nil end}
local player={DisplayName="ForgeStudio",UserId=1,FindFirstChildOfClass=function() return screens end,WaitForChild=function() return screens end,GetAttribute=function() return nil end}
local bar=0
local GS={GetPropertyChangedSignal=function() return {Connect=function() end} end}
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer=player,GetPlayerByUserId=function() return nil end} end
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end}} end
	if name=="UserInputService" then return UIS end
	if name=="ContextActionService" then return CAS end
	if name=="GuiService" then return setmetatable({},{__index=function(_,k) if k=="TopbarInset" then return roblox.Rect.new(bar,0,900,58) end return GS[k] end,__newindex=function(_,k,v) GS[k]=v end}) end
	if name=="Lighting" then return lighting end
	if name=="AssetService" then return {CreateEditableImage=function(_,o) return {Size=o.Size,WritePixelsBuffer=function() end,Destroy=function() end} end} end
	if name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	return before:GetService(name)
end}
env.Enum=setmetatable({ContextActionResult={Sink="sink",Pass="pass"},ContextActionPriority={High={Value=3000}}},{__index=function(_,k) return Enum[k] end})
for _,n in {"InkPan","InkBar","Glass","PageMenu"} do pcall(H.load,"Client/"..n) end
local Config=H.load("Shared/Config")
local K=H.load("Client/PageKit")
local I=H.load("Client/Ink")
local D=H.load("Client/DojoInk")
local P=H.load("Client/ScrollInk")
local Sheet=H.load("Client/DojoSheet")
local Scrolls=H.load("Shared/Scrolls")
local Ninja=H.load("Shared/NinjaTree")
local Trees=H.load("Shared/SkillTrees")
local Say=H.load("Client/Say")
local C=I.C
Config.UI4=true
local sounds={};K.sound=function(what) table.insert(sounds,what) end
local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local KITS={"Lion","Leaf","Mirage","GentleFist","Legion","Flashstep","Sand","Copycat"}

-- ------------------------------------------------------------------ he and his page
local screen,page,sent,kits,shows,hides
local rec
local function tree(kit,level,free,on,off) local all=table.clone(on or {});for _,id in off or {} do table.insert(all,id) end;kits.trees[kit]={points=free,free=free,mastery=(level-1)*100,unlocked=all,active=table.clone(on or {})};kits.owned[kit]=true end
local function fresh(points) rec={learned={"NatureLightning","InfusedKunai","WallRunner","QuickRise"},active={"NatureLightning","InfusedKunai","WallRunner"}};kits={state="ready",owned={},trees={},mastery={},ninja=Ninja.view(rec,points or 36)} end
local function hand(what) last=if what=="touch" then Enum.UserInputType.Touch else {Name=if what=="pad" then "Gamepad1" else "Keyboard"} end
local function run(seconds)
	for _=1,math.ceil(seconds*60-1e-6) do
		clock+=1/60
		local now=waits;waits={}
		for _,w in now do if w.at<=clock then w.fn() else table.insert(waits,w) end end
		for _,fn in frames do fn(1/60) end
	end
	assert(#warned==0,table.concat(warned," / "))
end
local function make(w,h,what)
	table.clear(frames);table.clear(held);table.clear(sounds);table.clear(waits);for _,l in heard do table.clear(l) end
	sent={};shows,hides=0,0
	hand(what or (if h<560 then "touch" else "keys"))
	Gui.view={X=w,Y=h}
	screen=Gui.new("ScreenGui");screen.Name="Hud";screen.Parent=screens
	page=D.new(screen,function(action,payload) table.insert(sent,{action,payload}) end,{})
	page.onShow=function() shows+=1 end;page.onHide=function() hides+=1 end
	return page
end
local function open(w,h,what,kit,wait) make(w,h,what);page:openAt(kit,kits);run(wait or 1.4);return page end
local function press(name,state) local q=held.NinjaDojo;assert(q,"it does not hold his keys");return q.fn("NinjaDojo",{Name=state or "Begin"},{KeyCode=Enum.KeyCode[name]})=="sink" end
local function tap(name) local r=press(name);if held.NinjaDojo then press(name,"End") end;return r end
local function stick(x,y) return held.NinjaDojo.fn("NinjaDojo",{Name="Change"},{KeyCode=Enum.KeyCode.Thumbstick1,Position=roblox.Vector3.new(x,y,0)})=="sink" end
local function answer() kits=table.clone(kits);page:refresh(kits);run(1/60) end
local function seen(o) while o and o~=screen do if o.Visible==false then return false end;o=o.Parent end return true end
local function words(root) local out={};for _,o in root:GetDescendants() do if o:IsA("TextLabel") and o.Text~="" and o.TextTransparency<.5 and seen(o) then table.insert(out,o) end end return out end
local function said(root) local out={};for _,t in words(root) do out[t.Text]=t end return out end
-- where a word starts, ends, its middle (as it is held: by its left, its middle, its right)
local function span(t) local x,w=t.AbsolutePosition.X,t.TextBounds.X;local how=t.TextXAlignment.Name;if t.AbsoluteSize.X<w+.5 or t.AutomaticSize.Name=="X" then return x,x+w,t.AbsolutePosition.Y+t.AbsoluteSize.Y/2 end;local W=t.AbsoluteSize.X;local l=if how=="Center" then x+(W-w)/2 elseif how=="Right" then x+W-w else x;return l,l+w,t.AbsolutePosition.Y+t.AbsoluteSize.Y/2 end
local function near(what,got,want,slack) assert(math.abs(got-want)<=(slack or 1.5),string.format("%s is %.1f, the mock-up has %.1f",what,got,want)) end
local function calques(name) local by={};for _,l in measures[name].calques do local d=l.dans or "";by[d]=by[d] or {};table.insert(by[d],l) end return by end
local function one(list,calque,n) local k=0;for _,l in list or {} do if l.calque==calque then k+=1;if k==(n or 1) then return l end end end error("the mock-up has no « "..calque.." »") end
local function rollOf(name) for i,q in page.wall.rolls do if q.name==name then return page.rolls[i],i end end error("no scroll « "..name.." »") end
-- a group turned about its middle: the box round it
local function round(o,w,h) local a=math.rad(math.abs(o.Rotation));local cx,cy=o.AbsolutePosition.X+o.AbsoluteSize.X/2,o.AbsolutePosition.Y+o.AbsoluteSize.Y/2;local W,Hh=w*math.cos(a)+h*math.sin(a),w*math.sin(a)+h*math.cos(a);return cx-W/2,cy-Hh/2,W,Hh end
local SAME={["9 pages to spend"]="9 points to spend",["6 pages to spend"]="6 points to spend",["7 ninja pages"]="15 ninja points",["9 pages"]="9 points",["6 pages"]="6 points",["8 pages"]="8 points",["5 pages"]="5 points",["4 pages"]="4 points",
	["Learn it, 8 pages"]="Learn it, 8 points",["Learn it, 4 pages"]="Learn it, 8 points",["The Perfect Copy, level 6"]="The Copycat, level 6",["A"]="Enter"}
local CASES={
	{"dojo-apprise","Legion",function() fresh();tree("Legion",9,9,{"LearnCloneRasengan","LearnMassShadowClone","RasenganFocus","RasenganEconomy","CloneCraft","KunaiChain","KunaiFan","SwapRush","Stamina"},{"RasenganTempo"});tree("Lion",1,0) end,2,"RasenganThrow"},
	{"dojo-style","Copycat",function() fresh();tree("Copycat",6,6,{"LearnWaterDragon","Tanto","TantoReach","FangCancel","SharperEyes","PackTempo","Stamina","Reserves"},{"CutCancel"});tree("Lion",1,0) end,6,"CutCancel"},
	{"dojo-arts","Legion",function() fresh();tree("Legion",9,9);tree("Lion",1,0) end,nil,nil},
}
local function stage(case,phone,what)
	case[3]()
	open(if phone then 844 else 1600,if phone then 390 else 900,what or (if phone then "touch" else "keys"),case[2])
	if case[4] then
		page:look(case[4]);page:toLine((function() for i,l in page.wall.rolls[case[4]].lines do if l.id==case[5] then return i end end end)())
	else page:turn();page:toArt(2,1) end
	run(1.2)
end

-- ------------------------------------------------------------------ beside the mock-ups
test("each word of the six pages is where the mock-up has it, at its size",function()
	for _,case in CASES do for _,phone in {false,true} do
		local name=case[1]..(if phone then "-telephone" else "")
		stage(case,phone)
		local by=calques(name)
		local mine=words(page.root)
		local n,missing=0,{}
		for d,list in by do
			-- (the scrolls are turned: theirs are measured with them, further down)
			if string.sub(d,1,9)~="parchemin" and string.sub(d,1,4)~="art " then for _,l in list do if l.genre=="text" then
				local t=SAME[l.mots] or l.mots
				local best,far=nil,math.huge
				for _,o in mine do if o.Text==t then
					local a,b,m=span(o)
					local x=if l.cale=="droite" then b elseif l.cale=="milieu" then (a+b)/2 else a
					local want=if l.cale=="droite" then l.x+l.l elseif l.cale=="milieu" then l.x+l.l/2 else l.x
					local away=math.sqrt((x-want)^2+(m-(l.y+l.h/2))^2)
					if away<far then best,far=o,away end
				end end
				-- (the order of what waits is the tree's own; « Or Pack Call » goes on two rows beside a wide key)
				local other=l.mots=="Wall Read" or l.mots=="Read and Step" or l.mots=="Copy Twice" or (l.mots=="Or Pack Call, not both" and not phone)
				if not other then
					n+=1
					if not best then table.insert(missing,t) else
						assert(far<=(if t=="Enter" then 26 else 3.5),string.format("%s: « %s » is %.1f px away",name,t,far))
						if t~="Enter" then assert(math.abs(best.TextSize-math.max(l.corps*1.21,13))<.8,name..": « "..t.." » is "..best.TextSize..", not "..l.corps*1.21) end
					end
				end
			end end end
		end
		assert(#missing==0,name..": it does not say "..table.concat(missing," | "))
		assert(n>=(if case[1]=="dojo-style" then 17 else 12),name.." "..n)
	end end
end)
test("the scrolls hang where they hang, as large and as leaning; the one he looks at comes forward",function()
	local alike=0
	for _,case in {CASES[1],CASES[2]} do for _,phone in {false,true} do
		local name=case[1]..(if phone then "-telephone" else "")
		stage(case,phone)
		local by=calques(name)
		local n=0
		for d,list in by do
			local title=string.match(d,"^parchemin (.+)$")
			if title then
				local r,i=rollOf(title)
				local linen=one(list,"pan de lin")
				local L=page.L
				local w,h=r.box.AbsoluteSize.X,r.box.AbsoluteSize.Y
				local x,y,W,Hh=round(r.box,w,h)
				-- (the order of a fighter's techniques is his keys': the mock-up of the style has another)
				local slot=case[1]=="dojo-apprise" or i>=5
				if slot then near(title.."'s left",x+W/2,linen.x+linen.l/2,3);near(title.."'s top",y,linen.y,2.5) end
				near(title.."'s width",W+2.4,linen.l,3);near(title.."'s height",Hh+4,linen.h,3.5) -- (its torn foot goes past it)
				assert(math.abs(r.box.Rotation-(if i==page.pick then -1.4 else .7))<.01,title.." leans "..r.box.Rotation)
				local lit=string.upper(linen.couleur)=="#EEE4CE"
				assert(r.lit==lit and r.cloth.body.ImageColor3==(if lit then P.LINEN else P.DARK),title.." is not as open as the mock-up's")
				-- its name, turned with it
				local rows={};for _,l in list do if l.genre=="text" and not string.find(l.mots,"%d") then table.insert(rows,l) end end
				for k,l in rows do assert(r.rows[k].Visible and r.rows[k].Text==l.mots,title..": row "..k.." is « "..r.rows[k].Text.." », not « "..l.mots.." »") end
				-- what is on it, turned with it
				local function on(what,o,l,slack,onlyDown)
					local a,b,m
					if o:IsA("TextLabel") then a,b,m=span(o) else a=o.AbsolutePosition.X;b=a+o.AbsoluteSize.X;m=o.AbsolutePosition.Y+o.AbsoluteSize.Y/2 end
					local cx,cy=r.box.AbsolutePosition.X+w/2,r.box.AbsolutePosition.Y+h/2
					local c,sn=math.cos(math.rad(r.box.Rotation)),math.sin(math.rad(r.box.Rotation))
					local dx,dy=(a+b)/2-cx,m-cy
					if not slot then return end
					if not onlyDown then near(title..", "..what..", across",cx+dx*c-dy*sn,l.x+l.l/2,slack) end;near(title..", "..what..", down",cy+dx*sn+dy*c,l.y+l.h/2,slack)
				end
				-- (« Nine-Tails Chakra » is drawn a row too low: an empty one before it)
				for k,l in rows do if title~="Nine-Tails Chakra" then on("row "..k,r.rows[k],l,2.6) end;assert(math.abs(r.rows[k].TextSize-math.max(l.corps*1.21,13))<.8,title..": its name is "..r.rows[k].TextSize) end
				-- (the game has more to add to some of them than was drawn: their height only, then)
				local dot,drawn=0,0
				for _,l in list do if string.sub(l.calque,1,7)=="losange" then drawn+=1 end end
				local same=drawn==#r.q.lines;if same and drawn>0 then alike+=1 end
				for _,l in list do
					if string.sub(l.calque,1,7)=="losange" then
						dot+=1
						if r.dots[dot].f.Visible then on("diamond "..dot,r.dots[dot].f,l,if same then 2.2 else 2.6,not same);if r.dots[dot].how~="off" then near(title.."'s diamond",r.dots[dot].f.AbsoluteSize.X*1.4142,l.l,2.4) end end
						-- (one put out: its outline, as on the leaf; the drawing has the trace of what is not his)
						local how=r.dots[dot].how
						if same then assert(how==(if l.calque=="losange, allume" then "on" else "no") or (how=="off" and l.calque~="losange, allume" and r.q.lines[dot].status=="off"),title.." "..dot.." "..how) end
					elseif l.calque=="galet" then on("the pebble",r.pebble,l,2.2);near(title.."'s pebble",r.pebble.AbsoluteSize.X*1.0238,l.l,2)
					elseif l.genre=="text" and string.find(l.mots,"%d") then on("the foot",r.foot,l,2.6);assert(string.find(r.foot.Text,if string.find(l.mots," of ",1,true) then "^%d+ of %d+$" else "^%d+ points?$"),r.foot.Text) end
				end
				for k,rod in r.rods do on("rod "..k,rod,one(list,"baton",k),2.2) end
				if L then n+=1 end
			end
		end
		-- (a phone shows three of them, one alone beside a long list)
		local shown=0;for _,r in page.rolls do if r.box.Visible then shown+=1 end end
		local want=if not phone then 7 elseif case[1]=="dojo-style" then 1 else 3
		assert(n==want and shown==want,name.." "..n.." "..shown)
	end end
	assert(alike>=4,"hardly any has the diamonds that were drawn: "..alike)
end)
local FILLS={["icone wind"]=.8855,["icone strike"]=.84,["icone jump"]=.657} -- (their width, of their box's)
test("the leaf, its sign, its numbers, its red, its key: the mock-ups' own",function()
	for _,case in CASES do for _,phone in {false,true} do
		local name=case[1]..(if phone then "-telephone" else "")
		stage(case,phone)
		local by=calques(name)
		local leaf=by["la page"]
		local s=page.sheet
		local linen=one(leaf,"pan de lin")
		near(name..": the leaf's left",s.box.AbsolutePosition.X,linen.x+(if phone then 1 else 1.4),2);near("its top",s.box.AbsolutePosition.Y,linen.y+1.1,2)
		near("its width",s.box.AbsoluteSize.X,linen.l-2.2,3);near("its height",s.box.AbsoluteSize.Y,linen.h-6.2,4)
		for _,q in {{"coup de pinceau",s.brush},{"galet",s.pebble}} do
			local l=nil;for _,k in leaf do if k.calque==q[1] then l=k end end
			assert(q[2].Visible==(l~=nil),name..": "..q[1])
			if l then near(q[1].."'s left",q[2].AbsolutePosition.X,l.x,1);near("its top",q[2].AbsolutePosition.Y,l.y,1);near("its size",q[2].AbsoluteSize.X,l.l,1) end
		end
		-- the red stroke
		for d,list in by do if string.sub(d,1,18)=="la page / action :" then
			local l=one(list,"trait")
			assert(s.red.Visible and not s.ink.Visible)
			near("the red's right",s.red.AbsolutePosition.X+s.red.AbsoluteSize.X,l.x+l.l,1.5);near("its top",s.red.AbsolutePosition.Y,l.y,1);near("its height",s.red.AbsoluteSize.Y,l.h,1);assert(s.red.AbsoluteSize.X>=l.l-1)
		end end
		-- the brush under the line he looks at
		for d,list in by do if string.find(d,"^la page / ligne ") and #list>0 then for _,l in list do if l.calque=="celle qu'il regarde" then
			local w=s.lines[page.line].wash
			near("the brush's left",w.AbsolutePosition.X,l.x,1.5);near("its top",w.AbsolutePosition.Y,l.y,1.5);near("its width",w.AbsoluteSize.X,l.l,2);near("its height",w.AbsoluteSize.Y,l.h,2)
		end end end end
		-- its name, cut, and its sign (an icon fills the same part of its box wherever it is); the page's own name
		local title=0
		for _,l in leaf do
			if string.sub(l.calque,1,5)=="Lame " then
				title+=1
				local w=assert(s.names[title],"« "..l.calque.." » is not cut")
				near(l.calque..", across",w.gui.AbsolutePosition.X,l.x,2.5);near(l.calque..", its middle",w.gui.AbsolutePosition.Y+w.gui.AbsoluteSize.Y/2,l.y+l.h/2,2.5);near(l.calque..", its width",w.width,l.l,7)
			elseif FILLS[l.calque] then
				local g=s.sign.g
				near(l.calque.."'s size",g.AbsoluteSize.X*FILLS[l.calque],l.l,2);near("its middle, across",g.AbsolutePosition.X+g.AbsoluteSize.X/2,l.x+l.l/2,5.5);near("its middle, down",g.AbsolutePosition.Y+g.AbsoluteSize.Y/2,l.y+l.h/2,5.5)
			end
		end
		assert(title==#s.names,"names cut: "..#s.names)
		if not phone then
			for i,t in {"Lame TECHNIQUES","Lame NINJA ARTS"} do for _,l in by[""] do if l.calque==t then
				local w=page.titles[i];assert(w.gui.Visible);near(t.."'s width",w.width,l.l,7);near("its middle",w.gui.AbsolutePosition.Y+w.gui.AbsoluteSize.Y/2,l.y+l.h/2,2)
			end end end
		end
		local cap=nil;for _,l in leaf do if l.calque=="touche" then cap=l end end
		assert(s.key.cap.Visible==(cap~=nil),"a finger has no key to be told")
		if cap then near("the key's right",s.key.cap.AbsolutePosition.X+s.key.cap.AbsoluteSize.X,cap.x+cap.l,1.5);near("its top",s.key.cap.AbsolutePosition.Y,cap.y,1.5);near("its height",s.key.cap.AbsoluteSize.Y,cap.h,1) end
	end end
end)
test("his arts: five natures on their thread, the one he keeps in its colour and ringed, eight slips of linen",function()
	for _,phone in {false,true} do
		stage(CASES[3],phone)
		local by=calques("dojo-arts"..(if phone then "-telephone" else ""))
		for i,name in {"Fire","Wind","Lightning","Earth","Water"} do
			local list=by["nature "..name];local n=page.natures[i]
			local l=one(list,"galet")
			near(name.."'s left",n.stone.AbsolutePosition.X,l.x,1);near("its top",n.stone.AbsolutePosition.Y,l.y,1);near("its size",n.stone.AbsoluteSize.X,l.l,1)
			assert((n.stone.ImageColor3==P.STONE)==(name~="Lightning") and (n.ring.ImageTransparency<.01)==(name=="Lightning"),name)
		end
		assert("#"..string.upper(page.natures[3].stone.ImageColor3:ToHex())=="#6A62B8")
		for _,l in by[""] do if l.calque=="le fil d'encre" then near("the thread's left",page.span.AbsolutePosition.X,l.x,3);near("its width",page.span.AbsoluteSize.X,l.l,6);near("its middle",page.span.AbsolutePosition.Y+page.span.AbsoluteSize.Y/2,l.y+l.h/2,2) end end
		local slips=0
		for i,s in page.slips do
			local list=assert(by["art "..page.arts.arts[i].name],page.arts.arts[i].name)
			local l=one(list,"pan de lin")
			local x,y,W,Hh=round(s.box,s.box.AbsoluteSize.X,s.box.AbsoluteSize.Y)
			near(page.arts.arts[i].name.."'s middle",x+W/2,l.x+l.l/2,2.5);near("its top",y,l.y,2.5);near("its width",W,l.l,4)
			-- (its words, turned with it)
			local cx,cy=s.box.AbsolutePosition.X+s.box.AbsoluteSize.X/2,s.box.AbsolutePosition.Y+s.box.AbsoluteSize.Y/2
			local c,sn=math.cos(math.rad(s.box.Rotation)),math.sin(math.rad(s.box.Rotation))
			local row=0
			for _,k in list do if k.genre=="text" then
				local price=string.find(k.mots,"^%d")
				if not price then row+=1 end
				local o=if price then s.price else s.rows[row]
				assert(o.Visible and (price or o.Text==k.mots),"« "..k.mots.." »");near("« "..k.mots.." »'s size",o.TextSize,math.max(k.corps*1.21,13),.8)
				-- (a dearer price is longer: held by its right)
				local a,b,m=span(o);local x=if price then b else (a+b)/2
				near("« "..k.mots.." », across",cx+(x-cx)*c-(m-cy)*sn,if price then k.x+k.l else k.x+k.l/2,2.6);near("« "..k.mots.." », down",cy+(x-cx)*sn+(m-cy)*c,k.y+k.h/2,2.6)
			end end
			local lock=false;for _,k in list do if k.calque=="icone padlock" then lock=true end end
			assert(s.lock.Visible==lock,page.arts.arts[i].name);slips+=1
			local how=nil;for _,k in list do if k.calque=="losange, allume" then how="on" elseif k.calque=="losange, eteint" then how="off" end end
			assert(s.dot.f.Visible==(how~=nil) and (not how or s.dot.how==how))
		end
		assert(slips==8)
	end
end)
test("a technique that is not his yet: its sign, large, what it does, what comes after, its price (the first mock-up's leaf)",function()
	fresh();tree("Lion",6,6,{"PhoenixTempo","WiredFlames","FireMastery"});open(1600,900,"keys","Lion")
	assert(page.wall.rolls[page.pick].key=="WireTrap","it opens on what he can learn: "..page.wall.rolls[page.pick].key)
	local by=calques("dojo")["la page"]
	local mine=said(page.sheet.box)
	local n=0
	for _,l in by do if l.genre=="text" then
		local t=({["16"]="18",["8 s"]="6 s",["Then: Wire Pin, Wire Cancel"]="Then: Wire Pin",["Learn it, 1 page"]="Learn it, 6 points"})[l.mots] or l.mots
		local o=assert(mine[t],"it does not say « "..t.." »")
		local a,b,m=span(o)
		-- (longer words than « Learn it, 1 page »: the stroke grows to the left with them)
		if t~="Learn it, 6 points" then near("« "..t.." »",a,l.x,3) else local r=page.sheet.red;assert(a>r.AbsolutePosition.X+r.AbsoluteSize.X*.06 and b<r.AbsolutePosition.X+r.AbsoluteSize.X*.8,"the red's words leave their stroke") end
		near("« "..t.." », its height",m,l.y+l.h/2,3);n+=1
	end end
	assert(n==9,tostring(n))
	for _,l in by do if l.calque=="Lame WIRE TRAP" then local w=page.sheet.names[1];near("its name's width",w.width,l.l,7);near("its name's middle",w.gui.AbsolutePosition.Y+w.gui.AbsoluteSize.Y/2,l.y+l.h/2,2.5);assert(#page.sheet.names==1) end end
	assert(page.sheet.brush.Visible and page.sheet.sign.g.AbsoluteSize.X>200,"its sign is not large")
	assert(not page.sheet.lines[1] or not page.sheet.lines[1].box.Visible,"what it can become is one line, not a list")
	-- (short words keep the drawing's own stroke, and stand where it has them)
	kits.trees.Lion.free=2;answer();run(.3);local s=page.sheet;assert(s.word.Text=="4 more points" and not s.key.cap.Visible,s.word.Text)
	near("where short words stand",(s.word.AbsolutePosition.X+s.word.AbsoluteSize.X/2-s.red.AbsolutePosition.X)/s.red.AbsoluteSize.X,.467,.01)
end)

-- ------------------------------------------------------------------ nothing cut, nothing written over
local function rect(t) local a,b,m=span(t);local z=t.TextSize*.36;return {a,m-z,b,m+z,t.Text} end
local function apart(list,where)
	for i=1,#list do for j=i+1,#list do
		local p,q=list[i],list[j]
		local x,y=math.min(p[3],q[3])-math.max(p[1],q[1]),math.min(p[4],q[4])-math.max(p[2],q[2])
		assert(x<=1 or y<=1,where..": « "..p[5].." » over « "..q[5].." »")
	end end
end
local STAGES={
	function(kit) tree(kit,1,0) end,
	-- (half of them his, one in three of those put out, some points)
	function(kit) local on,off={},{};for i,n in Trees[kit].Nodes do if i%2==0 then table.insert(if i%6==0 then off else on,n.Id) end end;tree(kit,5,5,on,off) end,
	function(kit) local on={};for _,n in Trees[kit].Nodes do if n.Item then table.insert(on,n.Id) end end;tree(kit,12,60,on) end,
}
local function check(where)
	local s,phone=page.sheet,page.L.phone
	local box=s.box
	local l,t,r,b=box.AbsolutePosition.X,box.AbsolutePosition.Y,box.AbsolutePosition.X+box.AbsoluteSize.X,box.AbsolutePosition.Y+box.AbsoluteSize.Y
	assert(l>=-1 and r<=page.L.view.X+1 and t>=0 and b<=page.L.view.Y+12*page.L.u,where..": the leaf leaves the screen")
	local list={}
	for _,w in words(box) do
		local q=rect(w);table.insert(list,q)
		assert(q[1]>=l+3 and q[3]<=r-2,where..": « "..w.Text.." » goes past the leaf ("..math.floor(q[1]-l)..", "..math.floor(r-q[3])..")")
		assert(q[2]>=t and q[4]<=b+1,where..": « "..w.Text.." » is off the leaf")
		assert(w.TextSize>=13-.01,where..": « "..w.Text.." » is too small: "..w.TextSize)
	end
	apart(list,where)
	for _,w in s.names do
		local x,W=w.gui.AbsolutePosition.X,w.width
		assert(x+W<=r-3*page.L.u,where..": its name goes past the leaf")
		-- (its cut letters take the room of their capitals)
		for _,q in list do local y0,y1=w.gui.AbsolutePosition.Y+2,w.gui.AbsolutePosition.Y+w.gui.AbsoluteSize.Y-2;assert(q[1]>=x+W-1 or q[3]<=x+1 or q[2]>=y1-1 or q[4]<=y0+1,where..": « "..q[5].." » over its name") end
	end
	if s.red.Visible or s.ink.Visible then
		local g=if s.red.Visible then s.red else s.ink
		local a,e=span(s.word)
		local x,W=g.AbsolutePosition.X,g.AbsoluteSize.X
		assert(a>=x+W*.03 and e<=x+W*.86,where..": « "..s.word.Text.." » leaves its stroke")
		local left=if s.key.cap.Visible then s.key.cap.AbsolutePosition.X else x
		for _,n in s.notes do if n.Visible then local _,q=span(n);assert(q<=left+1,where..": « "..n.Text.." » under the red or its key") end end
	end
	for _,q in page.rolls do if q.box.Visible then
		local w=q.box.AbsoluteSize.X
		local rows,low=0,0
		for _,n in q.rows do if n.Visible then rows+=1;assert(n.TextBounds.X<=w+1,where..": « "..n.Text.." » is wider than its scroll");low=n.Position.Y.Offset+n.TextSize end end
		assert(rows>=1 and rows<=3 and (not q.foot.Visible or low<q.foot.Position.Y.Offset),where..": the name of "..q.q.name)
	end end
end
local SCREENS={{1600,900,"keys"},{1280,720,"pad"},{1024,768,"touch"},{844,390,"touch"},{667,375,"touch"}}
test("the eight fighters, every scroll, every line, five screens: each word has its room",function()
	local reduced=K.reduced
	K.reduced=function() return true end
	local n=0
	for k,v in SCREENS do
		bar=if v[3]=="touch" then 104 else 162
		for i,kit in KITS do
			-- (each stage of the way on each screen, three fighters a stage)
			local stages=if k==1 or k==4 then {1,2,3} else {(i+k)%3+1}
			for _,g in stages do
				fresh();STAGES[g](kit);tree(if kit=="Lion" then "Leaf" else "Lion",1,0)
				open(v[1],v[2],v[3],kit,.05)
				for roll=1,7 do
					page:look(roll);run(.02)
					-- (of the lines that say the same things at the foot, one; and in a long list the longest of what opens)
					local lines=page.wall.rolls[roll].lines
					local told,longest={},0
					for _,l in lines do longest=math.max(longest,#l.short) end
					for line=1,math.max(1,#lines) do
						local l=lines[line]
						local a=l and Scrolls.act(l,page.wall.free)
						local foot=if l then (l.other or "").."|"..(if a then a.words else l.right) else ""
						if not told[foot] or (#lines>4 and #l.short>=longest-1) then
							told[foot]=true;page:toLine(line);run(.02)
							check(string.format("%dx%d, %s %d, %s, line %d",v[1],v[2],kit,g,page.wall.rolls[roll].name,line));n+=1
						end
					end
				end
				page:close()
			end
		end
	end
	assert(n>900,tostring(n))
	-- and his arts, from nothing to all of them
	for _,v in SCREENS do
		bar=if v[3]=="touch" then 104 else 162
		for _,points in {0,20,400} do
			fresh(points);if points==0 then kits.ninja=Ninja.view(Ninja.new(),0) end
			tree("Lion",1,0);open(v[1],v[2],v[3],"Lion",.05);page:turn();run(.05)
			for row=0,2 do for i=1,if row==0 then 5 else 4 do
				page:toArt(row,i);run(.02);check(string.format("%dx%d, the arts, %d, %d",v[1],v[2],row,i))
				local list={};for _,w in words(page.root) do if not w:IsDescendantOf(page.sheet.box) and w.Rotation==0 then local up=false;for _,s in page.slips do if w:IsDescendantOf(s.box) then up=true end end;if not up then table.insert(list,rect(w)) end end end
				apart(list,"the arts, "..v[1])
			end end
			page:close()
		end
	end
	bar=0;K.reduced=reduced
end)
test("a name of two rows, a sentence of three: nothing on a leaf runs into the rest of it",function()
	local reduced=K.reduced;K.reduced=function() return true end
	local two,three=0,0
	for _,v in {{1600,900,"keys"},{844,390,"touch"}} do
		local function look(where)
			local s=page.sheet;local u,box=s.L.u,s.box.AbsolutePosition
			local top,foot=box.Y,0
			if #s.names>0 then
				local first,last=s.names[1].gui.AbsolutePosition.Y,s.names[#s.names].gui.AbsolutePosition.Y+s.cap*u
				assert(first>=box.Y+14*u,where..": its name is on the edge of the leaf, "..(first-box.Y)/u)
				for _,n in s.names do assert(n.gui.AbsolutePosition.X+n.width<=box.X+s.box.AbsoluteSize.X-8*u,where..": its name leaves the leaf") end
				if s.whats[1].Visible then assert(s.whats[1].AbsolutePosition.Y+s.whats[1].AbsoluteSize.Y*.2>=last,where..": its name is on what it does") end
				-- (the brush is above the name, or beside it)
				local b=s.brush
				local n=s.names[1].gui.AbsolutePosition.X
				if b.Visible and math.min(b.AbsolutePosition.X+b.AbsoluteSize.X,n+s.names[1].width)-math.max(b.AbsolutePosition.X,n)>12*u then assert(b.AbsolutePosition.Y+b.AbsoluteSize.Y<=first+1,where..": the brush is under its name") end
				if #s.names>1 then two+=1 end
			end
			if s.rule.Visible then
				for i,t in s.whats do if t.Visible then assert(t.AbsolutePosition.Y+t.AbsoluteSize.Y*.85<=s.rule.AbsolutePosition.Y,where..": the rule crosses what it does");if i==3 then three+=1 end end end
				if s.foot.Visible then assert(s.foot.AbsolutePosition.Y+s.foot.AbsoluteSize.Y*.15>=s.rule.AbsolutePosition.Y,where..": the rule crosses the line under it") end
			end
		end
		for _,kit in KITS do for g=1,2 do
			fresh();if g==1 then tree(kit,1,0) else local all={};for _,n in Trees[kit].Nodes do table.insert(all,n.Id) end;tree(kit,12,60,all) end
			tree(if kit=="Lion" then "Leaf" else "Lion",1,0);open(v[1],v[2],v[3],kit,.05)
			for roll=1,7 do page:look(roll);run(.02);look(v[1]..", "..page.wall.rolls[roll].name) end
			page:close()
		end end
		fresh();tree("Lion",1,0);open(v[1],v[2],v[3],"Lion",.05);page:turn();run(.05)
		for row=0,2 do for i=1,if row==0 then 5 else 4 do page:toArt(row,i);run(.02);look(v[1]..", art "..row.." "..i) end end;page:close()
	end
	assert(two>30 and three>=1,"it no longer tries anything: "..two.." "..three);K.reduced=reduced
end)
test("its smallest pieces: a sign that is an icon has its colour, a long word has its scroll's width, what waits is cut at a word",function()
	local Roll=H.load("Client/ScrollInk");local holder=Gui.new("Frame",screen)
	local m=Roll.mark(holder,3);m.show({icon="aura"});m.tint(C.red);assert(m.i.ImageColor3==C.red and m.g.ImageColor3==C.red and m.i.Visible and not m.g.Visible);m.show({sign="fire"});assert(m.g.Visible and not m.i.Visible)
	fresh();tree("Lion",1,0);open(1600,900,"keys","Lion",1);local r=page.rolls[2]
	local q=table.clone(page.wall.rolls[2]);q.name="Interminabilissimo";r:fill(q);page.laid=nil;run(.1)
	local w=nil;for _,t in r.rows do if t.Visible then w=t end end;assert(w.Text=="Interminabilissimo" and w.TextBounds.X<=r.cloth.body.AbsoluteSize.X and w.TextSize>=13,w.TextBounds.X.." in "..r.cloth.body.AbsoluteSize.X)
	page:close()
	local l=Roll.line(holder,3);l:fill({status="locked",name="A quite long name",short="It does this",right="First the Dancing Leaf",lines={}})
	local cuts={};for wide=460,150,-10 do
		l:lay(1,Roll.LINE.wide,0,0,wide,60,0);local t=l.wait.Text;cuts[t]=true
		assert(t=="First the Dancing Leaf" or t=="" or (string.sub(t,-3)=="…" and string.find(t," ",1,true)),wide..": "..t);assert(t=="" or l.wait.TextBounds.X<=wide-28-36-10-l.name.TextBounds.X,wide..": « "..t.." » is on its name")
	end
	assert(cuts["First the Dancing…"] and cuts["First the…"] and cuts[""] and cuts["First the Dancing Leaf"],"it is not cut word by word")
end)
test("a finger has its room everywhere: 44 px, and never on two things at once",function()
	local reduced=K.reduced;K.reduced=function() return true end
	for _,v in SCREENS do if v[3]=="touch" then
		bar=104
		local function wide(o,what,least) assert(o.AbsoluteSize.X>=44-.6 and o.AbsoluteSize.Y>=(least or 44)-1.01,string.format("%dx%d: %s is %.0f x %.0f",v[1],v[2],what,o.AbsoluteSize.X,o.AbsoluteSize.Y)) end
		fresh();tree("Copycat",6,6,{"Tanto"});tree("Lion",1,0)
		open(v[1],v[2],v[3],"Copycat",.05)
		for roll=1,7 do
			page:look(roll);run(.05)
			for _,r in page.rolls do if r.button.Visible and seen(r.box) then wide(r.button,"a scroll") end end
			local low=0
			for i,l in page.sheet.lines do if l.q then
				wide(l.button,"the line « "..l.q.name.." »")
				local y=l.button.AbsolutePosition.Y
				if page.leafNow.mode~="style" or i~=7 or not page.L.phone then assert(y>=low-1.01,"two lines under one finger");end
				low=y+l.button.AbsoluteSize.Y
			end end
			if page.sheet.button.Visible then wide(page.sheet.button,"the red") end
			for i,w in page.ways do if w.button.Visible then wide(w.button,"way "..i) end end
		end
		page:turn();run(.05)
		for _,n in page.natures do wide(n.button,"a nature") end
		for _,s in page.slips do wide(s.button,"an art") end
	end end
	bar=0;K.reduced=reduced
end)

-- ------------------------------------------------------------------ what he sees of each state
test("a line says how far he is with it: its diamond, its end, what the red does",function()
	fresh();tree("Copycat",6,4,{"Tanto","SharperEyes"},{"CutCancel"});open(1600,900,"keys","Copycat")
	page:look(6);run(.4)
	local function line(id) for i,l in page.wall.rolls[6].lines do if l.id==id then page:toLine(i);run(.4);return page.sheet.lines[i] end end error(id) end
	local s=page.sheet
	local l=line("Tanto")
	assert(l.dot.how=="on" and l.right.Text=="On" and l.name.TextTransparency<.01 and s.word.Text=="Turn it off" and s.ink.Visible and not s.red.Visible,"what puts out is ink, not red")
	l=line("CutCancel")
	assert(l.dot.how=="off" and l.dot.edge.Enabled and l.dot.f.BackgroundTransparency==1 and l.right.Text=="Off" and l.name.TextTransparency>.02 and l.name.TextColor3==P.SOFT,"one put out is pale, its diamond empty")
	assert(s.word.Text=="Turn it on" and s.red.Visible and s.red.ImageTransparency<.01)
	assert(s.notes[1].Text.." "..s.notes[2].Text=="Or Pack Call, not both","« "..s.notes[1].Text.." "..s.notes[2].Text.." »")
	l=line("KunaiFan")
	assert(l.dot.how=="no" and math.abs(l.dot.f.BackgroundTransparency-.78)<.01 and l.right.Text=="4 points" and s.word.Text=="Learn it, 4 points" and s.key.cap.Visible)
	l=line("LongerCopy")
	assert(l.right.Text=="5 points" and s.word.Text=="1 more point" and s.red.ImageTransparency>.5 and s.word.TextColor3==P.SOFT and not s.key.cap.Visible,"what a press cannot do yet does not burn")
	l=line("DoubleCopy")
	assert(l.waits and l.lock.Visible and l.wait.Text=="Level 9" and not l.right.Visible and not s.word.Visible and not s.button.Visible and s.wait.Visible and s.wait.Text=="Opens at level 9" and s.lock.Visible)
	-- only the one he looks at says what it does, under the brush
	for i,q in s.lines do if q.q then assert((q.sub.Visible and q.sub.TextTransparency<.5)==(i==page.line),q.q.name);assert(q.wash.Visible==(i==page.line)) end end
	-- what waits for another one
	fresh();tree("Copycat",9,40,{"Tanto"});page:close();run(.3);page:openAt("Copycat",kits);run(1);page:look(6);l=line("DoubleCopy")
	assert(l.wait.Text=="First Longer Copy" and s.wait.Text=="First Longer Copy")
end)
test("a scroll says how far he is with it: open or of night, its diamonds, its count, its price, its padlock",function()
	fresh();tree("Legion",5,7,{"LearnCloneRasengan","RasenganFocus","CloneCraft","KunaiChain"},{"RasenganEconomy"});open(1600,900,"keys","Legion")
	local function at(key) for i,q in page.wall.rolls do if q.key==key then return page.rolls[i] end end end
	local r=at("CloneRasengan");local n,full=0,0
	for _,d in r.dots do if d.f.Visible then n+=1;if d.how=="on" then full+=1 end end end
	assert(r.lit and n==4 and full==1 and r.dots[1].how=="on" and r.dots[2].how=="off" and r.dots[3].how=="no" and not r.foot.Visible and not r.lock.Visible,"one on, one put out, two to have: "..n.." "..full)
	assert(r.dots[2].edge.Enabled and r.dots[2].f.BackgroundTransparency>.99 and not r.dots[1].edge.Enabled and r.dots[1].f.BackgroundTransparency<.01 and r.dots[3].f.BackgroundTransparency>.7 and r.dots[3].f.BackgroundTransparency<.9)
	r=at("MassShadowClone");assert(not r.lit and r.lock.Visible and not r.foot.Visible and r.cloth.body.ImageColor3==P.DARK and r.rods[1].BackgroundColor3==P.ROD)
	assert(r.sign.g.ImageColor3==P.FAINT and r.rows[1].TextColor3==P.PALE,"ink on the night's linen")
	-- (its sign lights up while he looks at it, on a pebble only it has)
	local _,i=rollOf(r.q.name);page:look(i);run(.5);assert(r.sign.g.ImageColor3==P.PALE and r.pebble.ImageTransparency<.3 and r.pebble.ImageColor3==P.GLOW and at("CloneRasengan").pebble.ImageTransparency>.99);page:look(2);run(.5);assert(r.sign.g.ImageColor3==P.FAINT)
	-- one whose sign is an icon: the icon alone, of its own colour
	r=at("awaken");assert(r.sign.i and r.sign.i.Visible and not r.sign.g.Visible and r.sign.i.ImageColor3==(if r.lit then C.ink else P.FAINT) and r.sign.i.ImageTransparency<.01,"two signs on it")
	r=at("style");assert(r.foot.Visible and r.foot.Text=="1 of 6" and not r.dots[1].f.Visible,r.foot.Text)
	fresh();tree("Leaf",5,7);page:close();run(.3);page:openAt("Leaf",kits);run(1)
	r=at("PrimaryLotus");assert(r.lit and r.foot.Text=="6 points" and not r.dots[1].f.Visible,"open to him: its price")
	assert(page.wall.rolls[page.pick].key=="PrimaryLotus")
	-- a scroll that has nothing to add says nothing at its foot
	fresh();tree("Copycat",1,0);page:close();run(.3);page:openAt("Copycat",kits);run(1)
	r=at("LightningCut");assert(not r.foot.Visible and not r.lock.Visible and not r.dots[1].f.Visible)
end)

-- ------------------------------------------------------------------ his keys
test("another leaf: the line he comes to on it is open at once, none of the one before it is left open",function()
	fresh();tree("Copycat",6,6,{"LearnWaterDragon","Tanto","TantoReach"});tree("Lion",1,0);open(1600,900,"keys","Copycat",1)
	local style=nil;for i,q in page.wall.rolls do if q.kind=="style" then style=i end end
	page:look(style);page:toLine(8);run(1);assert(page.sheet.opens[8].x>.99 and page.sheet.opens[1].x<.01)
	page:look(1);run(1/60);page:look(style);run(1/60);local at=page.line;assert(at~=8 and page.sheet.opens[at].x==1 and page.sheet.opens[8].x==0,"line "..at..": "..page.sheet.opens[at].x..", the eighth: "..page.sheet.opens[8].x)
	page:close()
end)
test("left and right the scroll beside, up and down the line, Enter what the red says; nothing reaches the village",function()
	fresh();tree("Legion",9,9,{"LearnCloneRasengan","RasenganFocus"});tree("Lion",1,0);open(1600,900,"keys","Legion")
	assert(shows==1 and page:shown() and held.NinjaDojo.priority>3000)
	local names={};for _,k in held.NinjaDojo.keys do names[k.Name]=true end
	for _,k in {"Left","Right","Up","Down","A","D","W","S","Return","Space","Q","N","B","ButtonA","ButtonB","ButtonX","ButtonY","DPadLeft","DPadUp","Thumbstick1"} do assert(names[k],k.." is not the page's") end
	page:look(1);table.clear(sounds)
	assert(tap("Right") and page.pick==2);assert(sounds[#sounds]=="paper");tap("D");assert(page.pick==3);tap("Left");assert(page.pick==2)
	for _=1,9 do tap("Left") end;assert(page.pick==1,"it stops at the first");for _=1,9 do tap("Right") end;assert(page.pick==7,"it stops at the last")
	page:look(2)
	local first=page.line
	assert(page.wall.rolls[2].lines[first].status=="learn","a leaf opens on what he can buy")
	table.clear(sounds);tap("Down");assert(page.line==first+1 and sounds[1]=="brush");tap("Up");tap("W");assert(page.line==first-1);tap("S");assert(page.line==first)
	for _=1,9 do tap("Up") end;assert(page.line==1);for _=1,9 do tap("Down") end;assert(page.line==4)
	-- a key held says it once
	press("Right");press("Right");assert(page.pick==3);press("Right","End")
	assert(#sent==0)
	-- the keys go back to him when it closes
	tap("B");assert(not page:shown() and hides==1 and held.NinjaDojo==nil and page.root.Visible,"it goes at once")
	run(.3);assert(not page.root.Visible and not page.ground.Visible)
	page:openAt("Legion",kits);run(.3);H.frame();for _,fn in heard.InputBegan do fn({KeyCode=Enum.KeyCode.Escape,UserInputType={Name="Keyboard"}},true) end;assert(not page:shown(),"Escape closes it")
end)
test("a pad: the stick steps, goes on when it is held; A does it, X the other page, Y another of his fighters",function()
	fresh();tree("Legion",9,9);tree("Lion",1,0);open(1600,900,"pad","Legion")
	page:look(1)
	stick(.9,0);assert(page.pick==2);stick(.95,.05);assert(page.pick==2,"one push, one step");stick(0,0);stick(.9,0);assert(page.pick==3)
	run(.30);assert(page.pick==3);run(.14);assert(page.pick==4,"held, it goes on");run(.15);assert(page.pick==5);stick(0,0);run(.5);assert(page.pick==5)
	page:look(2);local line=page.line;stick(0,-.9);assert(page.line==line+1,"down");stick(0,0);stick(0,.9);assert(page.line==line)
	stick(0,0);stick(.3,.2);assert(page.pick==2,"a stick at rest says nothing")
	assert(page.ways[1].key.text.Text=="B" or page.ways[1].key.text.Text~="",page.ways[1].key.text.Text)
	tap("ButtonX");assert(page.face=="arts");tap("ButtonL1");assert(page.face=="scrolls")
	tap("ButtonY");run(.6);assert(page.kit=="Lion")
	tap("ButtonB");assert(not page:shown())
end)
test("Enter asks the game, once; nothing is his before its answer; then the knot is tied",function()
	fresh();tree("Legion",9,9,{"LearnCloneRasengan","RasenganFocus"});open(1600,900,"keys","Legion")
	page:look(2);run(.4)
	local l=page.wall.rolls[2].lines[page.line]
	tap("Return")
	assert(#sent==1 and sent[1][1]=="LearnNode" and sent[1][2].player=="Legion" and sent[1][2].node==l.id,"it asks for "..l.id)
	tap("Return");page:act();assert(#sent==1,"asked once")
	run(.2);assert(page.wall.rolls[2].lines[page.line].status=="learn" and page.sheet.red.ImageTransparency>.3,"it waits")
	table.clear(sounds)
	table.insert(kits.trees.Legion.unlocked,l.id);table.insert(kits.trees.Legion.active,l.id);kits.trees.Legion.free-=l.cost
	answer()
	assert(sounds[1]=="tie" and page.asked==nil)
	assert(page.wall.rolls[2].lines[page.line].id==l.id and page.wall.rolls[2].lines[page.line].status=="active","the line stays where it is")
	run(.1);assert(page.sheet.lines[page.line].dot.f.AbsoluteSize.X>P.SIDE*1.35*1.05,"its diamond grows");run(.4);assert(math.abs(page.sheet.lines[page.line].popped)<.01)
	assert(page.sheet.word.Text=="Turn it off" and page.points.Text==tostring(9-l.cost).." points to spend",page.points.Text)
	-- put out: another sound, and the numbers of the technique with it
	table.clear(sent);table.clear(sounds);tap("Return")
	assert(sent[1][1]=="SetNode" and sent[1][2].on==false and sent[1][2].node==l.id)
	table.remove(kits.trees.Legion.active,table.find(kits.trees.Legion.active,l.id));answer()
	assert(sounds[1]=="wood" and page.sheet.word.Text=="Turn it on")
	table.clear(sent);tap("Return");assert(sent[1][1]=="SetNode" and sent[1][2].on==true)
end)
test("a technique learned opens under his eyes: its numbers, its lines, the first he can add",function()
	fresh();tree("Legion",5,16);open(1600,900,"keys","Legion")
	assert(page.leafNow.mode=="new" and page.wall.rolls[page.pick].key=="CloneRasengan")
	tap("Return");assert(sent[1][1]=="LearnNode" and sent[1][2].node=="LearnCloneRasengan")
	kits.trees.Legion.unlocked={"LearnCloneRasengan"};kits.trees.Legion.active={"LearnCloneRasengan"};kits.trees.Legion.free=10
	answer();run(.6)
	assert(sounds[#sounds]=="tie" and page.leafNow.mode=="learned" and page.wall.rolls[page.pick].key=="CloneRasengan")
	assert(page.wall.rolls[page.pick].lines[page.line].status=="learn" and page.sheet.word.Text=="Learn it, 5 points",page.sheet.word.Text)
	assert(page.rolls[page.pick].dots[1].f.Visible and not page.rolls[page.pick].foot.Visible)
end)
test("two that cannot be on together: one lit, the other goes out under his eyes",function()
	fresh();tree("Copycat",6,6,{"Tanto","FangCancel"},{"CutCancel"});open(1600,900,"keys","Copycat")
	page:look(6)
	local at,other;for i,l in page.wall.rolls[6].lines do if l.id=="CutCancel" then at=i elseif l.id=="FangCancel" then other=i end end
	page:toLine(at);run(.3);tap("Return");assert(sent[1][2].node=="CutCancel" and sent[1][2].on)
	kits.trees.Copycat.active={"Tanto","CutCancel"};answer();run(.05)
	assert(page.sheet.lines[at].right.Text=="On" and page.sheet.lines[other].right.Text=="Off" and page.sheet.lines[other].popped>0,"both are seen to change")
end)
test("what the game says instead: a refusal on the leaf, silence after four seconds",function()
	fresh();tree("Legion",9,9,{"LearnCloneRasengan"});open(1600,900,"keys","Legion")
	page:look(2);run(.4);tap("Return")
	page:notice("NOT ENOUGH POINTS");run(.1)
	assert(page.asked==nil and page.sheet.notes[1].Visible and string.find(page.sheet.notes[1].Text,"^Not enough"),page.sheet.notes[1].Text)
	run(3.6);assert(not page.sheet.notes[1].Visible,"it stays there")
	table.clear(sent);tap("Return");assert(#sent==1);run(4.2)
	assert(page.asked==nil and page.sheet.notes[1].Visible and string.find(page.sheet.notes[1].Text.." "..page.sheet.notes[2].Text,"did not answer"))
	-- on a leaf without a list, in its foot
	fresh();tree("Leaf",5,7);page:close();run(.3);page:openAt("Leaf",kits);run(.5);page:notice("PROFILE NOT LOADED");run(.1);assert(string.find(page.sheet.foot.Text,"^Profile"),page.sheet.foot.Text)
	-- one he has not enough for is not asked
	fresh();tree("Leaf",5,1);page:close();run(.3);page:openAt("Leaf",kits);run(.5);table.clear(sent);table.clear(sounds);tap("Return");assert(#sent==0 and sounds[1]=="wood")
end)

-- ------------------------------------------------------------------ the other page, another fighter
test("the gesture between the two pages: 520 ms, the DESIGN's own times, and the way back at any moment",function()
	local T=D.TIME.turn
	assert(T==.52)
	for i=1,7 do
		local a=D.gesture(0,i);assert(a.open==1 and a.rod==1 and a.nature==0 and a.slip==0 and a.title==1 and not a.arts)
		local b=D.gesture(T,i);assert(b.open==0 and b.rod==0 and b.slip==1 and b.title==1 and b.arts and (i>5 or b.nature>.999))
	end
	assert(D.gesture(.03*6,7).open==1 and D.gesture(.03*6+.01,7).open<1,"30 ms from one to the next");assert(D.gesture(.24,1).open==0 and D.gesture(.23,1).open>0,"240 ms each")
	assert(D.gesture(.26,1).title==0,"its name is cut in the middle")
	fresh();tree("Legion",9,9);tree("Lion",1,0);open(1600,900,"keys","Legion")
	table.clear(sounds);tap("N");assert(sounds[1]=="paper" and page.face=="arts")
	assert(page.sheet.box.AbsolutePosition.X==1082 or math.abs(page.sheet.box.AbsolutePosition.X-1082)<1,"the leaf stays")
	run(.2);assert(page.rolls[1].k<.1 and page.rolls[7].k>.5 and page.turnS>.15)
	-- (one that rolls up: what is on it goes before its linen does, and its linen gets shorter from its foot)
	local half=nil;for _,r in page.rolls do if r.k>.15 and r.k<.55 and r.lit then half=r end end
	assert(half,"none is half rolled");assert(half.rows[1].TextTransparency>.99-math.max(0,(half.k-.55)*4) and half.cloth.body.ImageTransparency<.02 and half.rods[2].Position.Y.Offset<half.box.Size.Y.Offset*.62,"its name hangs under it")
	local thin=nil;for _,r in page.rolls do if r.k<.1 then thin=r end end;assert(thin.cloth.body.ImageTransparency>.15,"a strip of linen stays under its rod")
	tap("N");assert(page.face=="scrolls");local s=page.turnS;run(.05);assert(page.turnS<s,"it comes back from where it is");run(.4);assert(page.turnS==0 and page.rolls[1].k==1)
	tap("N");run(.6);assert(page.turnS==T)
	for _,r in page.rolls do assert(not r.box.Visible and not r.button.Visible) end
	assert(page.rolls[5].sign.i.ImageTransparency>.99 and page.rolls[7].sign.i.ImageTransparency>.99,"two icons stay in the air")
	for _,n in page.natures do assert(n.box.Visible and n.button.Visible) end
	assert(page.who.Text=="Yours, with every fighter" and page.points.Text=="15 ninja points" and page.titles[2].gui.Visible and not page.titles[1].gui.Visible)
	assert(not page.ways[2].button.Visible and page.ways[3].word.Text=="Techniques","his arts are the same with each of them")
	tap("Q");assert(page.kit=="Legion" and page.swap==nil)
	-- back on the scrolls, nothing of his arts is there, to be seen or to be pressed
	tap("N");run(.6);for _,list in {page.natures,page.slips} do for i,n in list do assert(not n.box.Visible and not n.button.Visible,"something of his arts is over the scrolls") end end
	assert(not D.gesture(.2,1).arts and D.gesture(.27,1).arts,"the name changes before the scrolls are up")
end)
test("his arts by the keys: along a row, from the natures to the slips; learned, lit, put out",function()
	assert(select(2,D.step_(0,5,1,0))==5 and select(2,D.step_(1,4,1,0))==4)
	local r,i=D.step_(0,5,0,1);assert(r==1 and i==4);r,i=D.step_(1,4,0,-1);assert(r==0 and i==5);r,i=D.step_(2,3,0,1);assert(r==2 and i==3);r,i=D.step_(1,1,0,-1);assert(r==0 and i==1)
	fresh(40);tree("Legion",9,9);open(1600,900,"keys","Legion");tap("N");run(.6)
	assert(page:artNow().status=="learn","it opens on one he can learn")
	local id=page:artNow().id
	tap("Return");assert(sent[1][1]=="NinjaLearn" and sent[1][2].node==id)
	table.insert(rec.learned,id);table.insert(rec.active,id);kits.ninja=Ninja.view(rec,40);table.clear(sounds);answer();assert(sounds[1]=="tie" and page.sheet.word.Text=="Turn it off")
	table.clear(sent);tap("Return");assert(sent[1][1]=="NinjaSet" and sent[1][2].on==false)
	table.remove(rec.active);kits.ninja=Ninja.view(rec,40);answer()
	page:toArt(0,3);run(.3);assert(page:artNow().id=="NatureLightning" and page.sheet.foot.Text=="One nature at a time" and page.sheet.word.Text=="Turn it off")
	-- (the one he keeps is the largest; the one he looks at is half way; a slip put out is pale, one that costs says its price)
	page:toArt(0,1);run(.6);assert(page.natures[1].grow.x>.5 and page.natures[1].grow.x<.6 and page.natures[3].grow.x>.99 and page.natures[5].grow.x<.01)
	local off,cost=nil,nil;for i,q in page.arts.arts do if q.status=="off" then off=page.slips[i] elseif q.status=="short" then cost=page.slips[i] end end
	assert(off and math.abs(1-off.sign.g.ImageTransparency-.55)<.01 and off.dot.how=="off" and not off.price.Visible,"what is put out looks lit")
	kits.ninja=Ninja.view(rec,1+(function() local n=0;for _,id in rec.learned do n+=Ninja.ById[id].Cost end;return n end)());answer();run(.2);assert(page.points.Text=="1 ninja point",page.points.Text)
	for i,q in page.arts.arts do if q.status=="short" then cost=page.slips[i];assert(cost.price.Visible and cost.price.Text==q.cost.." points" and not cost.lock.Visible,"no price on what he cannot pay yet") end end;assert(cost)
	kits.ninja=Ninja.view(rec,40);answer()
	page:toArt(0,1);run(.3);assert(page.natures[1].ring.ImageTransparency<.02 and page.natures[1].ring.ImageColor3==P.EYED and page.natures[3].ring.ImageColor3==C.ivory,"the one he looks at is not the one he keeps")
	table.clear(sent);tap("Return");assert(sent[1][1]=="NinjaLearn" and sent[1][2].node=="NatureFire")
end)
test("another of his fighters: his seven hang in the place of the others'; one who has one is not offered it",function()
	fresh();tree("Legion",9,9);tree("Lion",6,6);open(1600,900,"keys","Legion")
	assert(page.ways[2].button.Visible)
	table.clear(sounds);tap("Q");assert(sounds[1]=="paper");run(.10);assert(page.kit=="Legion" and page.rolls[1].k<.4,"they roll up first")
	run(.5);assert(page.kit=="Lion" and page.rolls[1].q.key=="PhoenixFlower" and page.rolls[7].k==1 and string.find(page.who.Text,"^The Avenger, level 6"),page.who.Text)
	tap("Q");run(.6);assert(page.kit=="Legion","and round again")
	fresh();tree("Legion",9,9);page:close();run(.3);page:openAt("Legion",kits);run(.5)
	assert(not page.ways[2].button.Visible and not page.ways[2].word.Visible);tap("Q");run(.5);assert(page.kit=="Legion")
end)

-- ------------------------------------------------------------------ a finger
test("a phone: three scrolls at a time; a swipe takes them along; a tap chooses; the way to the rest at its head",function()
	fresh();tree("Legion",9,9);tree("Lion",1,0);open(844,390,"touch","Legion")
	page:look(1);run(.5)
	local function hung() local out={};for i,r in page.rolls do if r.box.Visible then table.insert(out,i) end end return table.concat(out," ") end
	assert(hung()=="1 2 3",hung())
	assert(D.window(1)==0 and D.window(2)==0 and D.window(3)==1 and D.window(6)==4 and D.window(7)==4)
	local function touch(x,y) local q={UserInputType=Enum.UserInputType.Touch,KeyCode=Enum.KeyCode.Unknown,Position=roblox.Vector3.new(x,y,0)};for _,fn in heard.InputBegan do fn(q,true) end return q end
	local function to(q,x) q.Position=roblox.Vector3.new(x,q.Position.Y,0);for _,fn in heard.InputChanged do fn(q) end end
	local function up(q) for _,fn in heard.InputEnded do fn(q) end end
	local q=touch(200,200);to(q,150);run(.03);assert(page.rolls[2].box.AbsolutePosition.X<95,"it follows the finger");to(q,110);up(q)
	page.rolls[3].button.Activated:Fire();assert(page.pick==2,"the press at the end of a swipe is a choice: "..page.pick);run(.5);assert(page.pick==2)
	-- (a short flick is one; less than a quarter of a scroll is none)
	q=touch(200,200);to(q,170);up(q);assert(page.pick==3,"a flick does nothing");run(.2);q=touch(200,200);to(q,180);up(q);run(.2);assert(page.pick==3);page:look(2);run(.5)
	q=touch(200,200);to(q,192);up(q);page.rolls[3].button.Activated:Fire();assert(page.pick==3,"a tap is a choice");run(.5);assert(hung()=="2 3 4",hung())
	q=touch(100,200);to(q,320);run(.02);up(q);run(.5);assert(page.pick==1,"two at once, the other way: "..page.pick)
	q=touch(500,200);to(q,300);up(q);assert(page.pick==1,"not from the leaf")
	-- its long list has the width of the screen, one scroll left beside it
	page:look(6);run(.6);assert(hung()=="6" and page.leafNow.mode=="style" and page.titleWord.Text=="The style" and page.hint.Text=="Swipe" and page.sheet.box.AbsoluteSize.X>700)
	page.sheet.lines[4].button.Activated:Fire();assert(page.line==4)
	run(.2);assert(page.sheet.effect.Visible and page.sheet.effect.Text==page.wall.rolls[6].lines[4].short and not page.sheet.lines[4].sub.Visible)
	assert(page.ways[2].word.Text=="Another fighter" and page.ways[3].word.Text=="Ninja arts" and not page.ways[2].key.cap.Visible)
	page.ways[3].button.Activated:Fire();run(.7);assert(page.face=="arts" and page.titleWord.Text=="Ninja arts" and page.ways[3].word.Text=="Techniques" and not page.ways[2].word.Visible)
	page.slips[6].button.Activated:Fire();assert(page.art[1]==2 and page.art[2]==2);page.natures[5].button.Activated:Fire();assert(page.art[1]==0 and page.art[2]==5)
	page.ways[1].button.Activated:Fire();assert(not page:shown())
end)
test("at rest it writes nothing; asked to be calm, everything is there at once",function()
	fresh();tree("Legion",9,9);open(1600,900,"keys","Legion",2)
	assert(page.rested,"it never rests")
	local writes=0
	local lay=P.roll(page.root,3,function() end)
	local see=getmetatable(lay).__index.see;getmetatable(lay).__index.see=function(...) writes+=1;return see(...) end
	run(.5);assert(writes==0,"it writes "..writes.." times at rest");tap("Right");run(.05);assert(writes>0);getmetatable(lay).__index.see=see
	local reduced=K.reduced;K.reduced=function() return true end
	page:close();assert(not page.root.Visible);page:openAt("Legion",kits);run(.02)
	assert(page.rolls[7].k==1 and page.rolls[7].foot.TextTransparency<1.01 and page.sheet.word.TextTransparency<.01);tap("N");run(.02);assert(page.turnS==D.TIME.turn and page.slips[8].box.Visible)
	K.reduced=reduced
end)
test("a duel begins, or the page is asked twice: it is there once, and gone",function()
	fresh();tree("Legion",9,9);open(1600,900,"keys","Legion")
	page:openAt("Lion",kits);assert(page.kit=="Legion")
	page:hide();assert(hides==1);page:close();assert(hides==1);page:refresh(kits);run(.3)
	-- (told of his fighters while it is closed, it stays closed)
	assert(not page.root.Visible and page.kits==kits)
	-- without a word from the game yet, it opens all the same
	kits={state="ready",owned={Legion=true},trees={}};page:openAt("Legion",kits);run(.3);assert(page:shown() and page.wall.level==1)
end)
test("a name on one row or on two, what comes after in one line, a list as tall as fingers ask (without a screen)",function()
	-- one row when it holds, a little smaller when it nearly does, else two, cut where they are most alike
	local rows,cap=Sheet.rows("RASENGAN",33,240);assert(#rows==1 and cap==33)
	local Data=H.load("Client/InkData");local function wide(t) local _,w=I.line(t,Data.at,Data.kern);return w end
	local one=wide("GREAT FIREBALL");rows,cap=Sheet.rows("GREAT FIREBALL",33,one*33*.9);assert(#rows==1 and math.abs(cap-33*.9)<.01,#rows.." "..cap)
	rows,cap=Sheet.rows("GREAT FIREBALL",33,one*33*.7);assert(#rows==2 and rows[1]=="GREAT" and rows[2]=="FIREBALL" and cap<=33*.92 and wide("FIREBALL")*cap<=one*33*.7+.01)
	rows=Sheet.rows("A VERY LONG NAME",40,wide("A VERY LONG NAME")*40*.6);assert(rows[1]=="A VERY" and rows[2]=="LONG NAME",table.concat(rows,"/"));rows,cap=Sheet.rows("INTERMINABLE",33,100);assert(#rows==1 and cap<33 and math.abs(wide("INTERMINABLE")*cap-100)<.01)
	rows,cap=Sheet.rows("CLOUD STEP",24,204,true);assert(#rows==2 and cap==24,"a phone's arts are on two rows")
	-- « Then: … »
	assert(Sheet.after({},46)==nil and Sheet.after({"Wire Pin"},46)=="Then: Wire Pin" and Sheet.after({"Wire Pin","Wire Cancel"},46)=="Then: Wire Pin, Wire Cancel")
	assert(Sheet.after({"Rasengan Focus","Rasengan Economy","Rasengan Tempo","Thrown"},46)=="Then: Rasengan Focus and 3 more",Sheet.after({"Rasengan Focus","Rasengan Economy","Rasengan Tempo","Thrown"},46))
	for n=1,6 do local l={};for i=1,n do l[i]="Longer Copy "..i end;assert(#Sheet.after(l,46)<=46) end
	-- a line under a finger is 44 px; the leaf grows only when its lines ask for more than was drawn
	local M=Sheet.WIDE.style;local more,h=Sheet.taller(M,11,.64,true);assert(h*.64+M.lines.gap*.64>=43.9 and more>0);assert(select(1,Sheet.taller(M,6,.64,true))==0,"six lines have the room of eleven")
	more,h=Sheet.taller(M,11,1,false);assert(more==0 and h==38);more,h=Sheet.taller(Sheet.WIDE.learned,4,.5,false);assert(more==0 and h==76,"a mouse needs no more");more,h=Sheet.taller(Sheet.PHONE.learned,4,.79,true);assert(more>0 and h*.79>=43.9)
	assert(#K.even("",20)==0)
end)
test("the brush runs under the line he comes to; what he passes over rises; what he presses gives way; then all is still",function()
	fresh();tree("Legion",9,9,{"LearnCloneRasengan","RasenganFocus"},{"RasenganEconomy"});open(1600,900,"keys","Legion",2);local s=page.sheet
	page:look(2);page:toLine(1);run(.5);local r=page.rolls
	assert(r[2].box.ZIndex>r[1].box.ZIndex,"the one he looks at is behind another")
	tap("Down");run(.05);local l=s.lines[page.line];assert(page.line==2 and l.marked>.02 and l.marked<.9 and math.abs(l.wash.ImageRectSize.X/720-l.marked)<.01 and math.abs(l.wash.Size.X.Offset-(l.wide+40)*l.marked)<2,"it is under it at once: "..l.marked)
	run(.5);assert(l.marked==1 and l.wash.ImageRectSize.X==720)
	-- (put out, its words are pale; less so under his eyes)
	assert(l.q.status=="off" and math.abs(1-l.name.TextTransparency-.95)<.01,1-l.name.TextTransparency);tap("Down");run(.5);assert(math.abs(1-l.name.TextTransparency-.72)<.01,"pale as before")
	-- a mouse over another scroll: it rises, and comes back down
	local y=r[4].box.Position.Y.Offset;r[4].button.MouseEnter:Fire();run(.4);assert(y-r[4].box.Position.Y.Offset>3,"nothing answers the mouse");r[4].button.MouseLeave:Fire();run(.4);assert(math.abs(y-r[4].box.Position.Y.Offset)<.5)
	-- at rest: over the red it swells; pressed, it goes down and comes back; then it rests again
	run(1);assert(page.rested);local w=s.red.Size.X.Offset;s.button.MouseEnter:Fire();run(.4);assert(s.red.Size.X.Offset>w+3,"the red does not answer the mouse");s.button.MouseLeave:Fire();run(1);assert(page.rested and math.abs(s.red.Size.X.Offset-w)<.5)
	local top=s.red.Position.Y.Offset;s:press();run(.09);assert(s.red.Position.Y.Offset>top+1,"the red does not give way: at rest nothing moved it");run(1);assert(s.pressed==nil and page.rested,"it never rests again")
end)
test("the line he has just bought stays where it was; a new technique opens on what he can buy; only what changed is told",function()
	fresh();tree("Legion",9,40,{"LearnCloneRasengan"});open(1600,900,"keys","Legion");page:look(2);run(.4)
	local ids={};for i,l in page.wall.rolls[2].lines do ids[i]=l.id end
	page:toLine(#ids);local last=ids[#ids];table.insert(kits.trees.Legion.unlocked,last);table.insert(kits.trees.Legion.active,last);answer()
	for i,l in page.wall.rolls[2].lines do assert(l.id==ids[i],"the lines change places under his eyes") end;assert(page.line==#ids)
	run(1);kits.trees.Legion.free=22;answer();assert(next(page.sheet.pulses)==nil,"what has not changed is told again")
	assert(page.points.Text=="22 points to spend" and page.pointsSign.Position.X.Offset<page.points.Position.X.Offset-page.points.TextBounds.X,page.points.Text)
	-- a technique learned: the first line he can pay, not the first of all
	fresh();tree("Copycat",9,14,{"Tanto"});open(1600,900,"keys","Copycat");local _,wd=rollOf("Water Dragon");page:look(wd);run(.4);assert(page.leafNow.mode=="new" and page.pick==wd)
	local q=page.wall.rolls[wd];tap("Return");table.insert(kits.trees.Copycat.unlocked,"LearnWaterDragon");kits.trees.Copycat.free=8;local t=page.told_;run(.1);answer()
	q=page.wall.rolls[wd];assert(page.leafNow.mode=="learned" and page.line==Scrolls.line(q) and page.told_>t,"the leaf does not come again")
	-- what the game said is about the line it said it on
	page:look(2);run(.3);page:notice("NOT NOW");assert(page.said);if #page.wall.rolls[2].lines>1 then tap("Down");assert(page.said==nil,"it is said of another line") end
end)
test("larger, taller, under a finger: the scrolls spread, the middle stays in the middle, no key is told to a finger; right of Roblox's buttons",function()
	fresh();tree("Legion",9,9,{"LearnCloneRasengan"});tree("Lion",1,0)
	open(2560,1080,"keys","Legion");local u=1080/900;local a,b=page.rolls[3].box.Position.X.Offset,page.rolls[4].box.Position.X.Offset;assert(b-a>142*u+10,"they keep to the left: "..b-a)
	open(1024,768,"touch","Legion");u=.64;local mid=(768-900*u)/2;assert(mid>90);near("the leaf",page.sheet.box.AbsolutePosition.Y,130*u+mid,40);near("the first scroll's top",page.rolls[1].box.AbsolutePosition.Y,232*u+mid,30)
	assert(not page.sheet.key.cap.Visible,"a finger is told « Enter »");for _,w in page.ways do assert(not w.key.cap.Visible) end;assert(page.ways[1].word.Visible and page.ways[2].word.Visible)
	bar=140;open(844,390,"touch","Legion");assert(page.disc.AbsolutePosition.X>=bar and page.titleWord.AbsolutePosition.X>page.disc.AbsolutePosition.X+40,"the way back is under Roblox's buttons");bar=0
end)

-- ------------------------------------------------------------------ the village behind it (last: it takes the whole village in)
test("the village opens it from its menu and comes back to it, from a news, a master, the shop; a refusal is said on it; a duel closes it",function()
	local Hub=H.load("Client/HubClient")
	local Skin=H.load("Client/InkSkin")
	assert(Skin.OWN.DojoInk and Skin.OWN.DojoInkGround,"its keys and its linen would be painted over")
	fresh();tree("Legion",9,9);tree("Lion",6,6);kits.selected="Legion"
	make(1600,900)
	local done,panel={},{}
	local function note(what) return function() table.insert(done,what) end end
	local old={shown=function() return panel.on==true end,show=function(_,id) panel.on=true;panel.id=id end,hide=function() panel.on=false end,setTab=function(_,tab) panel.tab=tab end}
	local village={active=true,kits=kits,send=function(...) table.insert(sent,{...}) end,ui={gui=screen,treePanel=old},closePanels=note("close"),hideCard=note("card"),apply=note("apply"),toggleMenu=function(_,on) table.insert(done,"menu "..tostring(on)) end}
	local hub=setmetatable(village,{__index=Hub})
	local intro=Hub.inIntro;Hub.inIntro=function() return false end
	assert(hub:openTree(nil,nil,true)==true and hub.ui.dojo and hub.ui.dojo:shown() and hub.ui.dojo.kit=="Legion" and not panel.on,"it does not open")
	local page=hub.ui.dojo
	assert(hub:screenName()=="Dojo" and hub:anyPanel()==true);run(1)
	table.clear(done);page:close();assert(table.concat(done,", ")=="apply, menu true",table.concat(done,", "));run(.4)
	-- from a news: his arts at once; no menu when it closes
	hub:openTree(nil,"ninja");assert(page:shown() and page.face=="arts");table.clear(done);page:close();assert(table.concat(done,", ")=="apply",table.concat(done,", "));run(.4)
	hub:openTree(nil,"kit");assert(page.face=="scrolls");page:close();run(.4)
	-- a master's own tree, a fighter in the shop
	hub.actions={primary={tree="Lion"}};hub:press("primary");assert(page:shown() and page.kit=="Lion" and not panel.on);page:close();run(.4)
	-- what the game refuses is said on it, and in the street once it is closed
	hub:openTree();run(.5);local street=nil;local Say=H.load("Client/Say");local notice=Say.notice;Say.notice=function(t) street=t;return true end
	hub:say("NOT ENOUGH POINTS");assert(page.said=="Not enough points" and street==nil,tostring(page.said));page:close();run(.4);hub:say("NOT ENOUGH POINTS");assert(street=="NOT ENOUGH POINTS");Say.notice=notice
	-- the screens before, while the DESIGN's are off
	Config.UI4=false;table.clear(panel);assert(hub:openTree(nil,"ninja")==true and panel.on and panel.id=="Legion" and panel.tab=="ninja" and not page:shown());hub:press("primary");assert(panel.id=="Lion");Config.UI4=true
	Hub.inIntro=intro
	-- a duel begins under it; the shop asks for it
	local source=fs.readFile("src/Client/HubClient.luau")
	for _,line in {'for _,name in {"dojo","dressing","cupEntry","wardrobe"} do','if p and p:shown() then p.onHide=nil;pcall(if type(p.close)=="function" then p.close else p.hide,p) end',"ui.techniques=function(id) if not self.active then return false end;self:closePanels();return self:openDojo(id) end"} do assert(string.find(source,line,1,true),"gone: "..line) end
	assert(string.find(fs.readFile("src/Client/UI.luau"),"if self.techniques and self.techniques(kitId) then return end",1,true))
end)
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
print(string.format("NinjaDuel techniques page: %d PASS",passed))
