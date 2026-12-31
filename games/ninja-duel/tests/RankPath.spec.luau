-- (DEV 26/12, the DESIGN's V7) His path from rank to rank (Client/RankPath), the page the duels open on behind the switch:
-- made for real on stand-in screen objects (tools/ui/gui) and laid beside the mock-ups' own measures (mesures.json:
-- progression and its phone), then its rules: what it says at each rank, who it proposes, what it sends, when the other
-- page opens instead, what is left behind, what a frame costs once it is still.
-- How it looks is drawn by tools/ui/dessine.py chemin@1600x900 and seen in Studio.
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
local frames,keys={},{}
local before=env.game
local screens=Gui.new("PlayerGui")
local focus={}
local lighting=Gui.new("Frame")
local store=setmetatable({FindFirstChild=function() return nil end},{__index=before:GetService("ReplicatedStorage")})
local last="Keyboard"
env.workspace.CurrentCamera=Gui.new("Camera")
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer={DisplayName="ForgeStudio",UserId=1,WaitForChild=function() return screens end}} end
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end}} end
	if name=="UserInputService" then return {GamepadEnabled=true,TouchEnabled=false,InputBegan={Connect=function(_,fn) table.insert(keys,fn) end},GetLastInputType=function() return {Name=last} end} end
	if name=="Lighting" then return lighting end
	if name=="ReplicatedStorage" then return store end
	if name=="GuiService" then return setmetatable({TopbarInset=roblox.Rect.new(0,0,1600,58)},{__index=focus,__newindex=focus}) end
	if name=="AssetService" then return {CreateEditableImage=function(_,o) return {Size=o.Size,WritePixelsBuffer=function() end,Destroy=function() end} end} end
	if name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	return before:GetService(name)
end}
local Config=H.load("Shared/Config")
local R=H.load("Client/RankPath")
local F=H.load("Client/FightHud")
local UI=H.load("Client/UI")
local Board=H.load("Client/DuelBoard")
local Ranked=H.load("Shared/Ranked")
local Rivals=H.load("Shared/Rivals")
local Controls=H.load("Shared/Controls")
local FaceCam=H.load("Client/FaceCam")
local CF=roblox.CFrame

local function window(w,h) Gui.view={X=w,Y=h};env.workspace.CurrentCamera.ViewportSize=roblox.Vector2.new(w,h);return Gui.new("ScreenGui",screens) end
local function kits(points,peak)
	local r=Ranked.new();r.rating=points;r.peak=peak or points;r.games=40;r.wins=20
	return {owned={Lion=true},selected="Lion",ranked=Ranked.view(r),ladder=Rivals.view(1,nil,r,"ForgeStudio"),story={},ninja={}}
end
local function wait(seconds) for _=1,4 do clock+=seconds/4;for _,fn in frames do fn(1/60) end end end
local function press(code,typed) H.frame();for _,fn in keys do fn({KeyCode=Enum.KeyCode[code]},typed==true) end end
local function open(w,h,points)
	table.clear(frames);table.clear(keys)
	local fought,closed,others={},0,0
	local p=R.new(window(w,h),nil,{fight=function(id) table.insert(fought,id) end,close=function() closed+=1 end,others=function() others+=1 end})
	p:show(kits(points or 1390));wait(3)
	return p,fought,function() return closed,others end
end
local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local function layers(page,name)
	local out={}
	for _,l in measures[page].calques do if l.calque==name and l.dans==nil then table.insert(out,l) end end
	return out
end
local function said(page,words) for _,l in measures[page].calques do if l.mots==words then return l end end;error(page.." does not say « "..words.." »") end
local function near(what,got,want,slack)
	for k,v in want do assert(math.abs(got[k]-v)<=(slack or 1.5),string.format("%s: %s is %.1f, the mock-up has %.1f",what,k,got[k],v)) end
end
-- The middle of the mock-up's own way at `x`: its outline, read in the drawing.
local function drawn(page)
	local d=string.match(fs.readFile("docs/design/systeme/maquettes/a-integrer/"..page..".svg"),'<path id="le chemin"[^>]- d="([^"]+)"') or string.match(fs.readFile("docs/design/systeme/maquettes/a-integrer/"..page..".svg"),'id="le chemin".- d="([^"]+)"')
	local n={};for v in string.gmatch(d,"%-?%d+%.?%d*") do table.insert(n,tonumber(v)) end
	return function(x)
		local lo,hi=math.huge,-math.huge
		for i=1,#n-1,2 do
			local j=if i+2>#n then 1 else i+2
			if (n[i]-x)*(n[j]-x)<0 then local y=n[i+1]+(n[j+1]-n[i+1])*(x-n[i])/(n[j]-n[i]);lo,hi=math.min(lo,y),math.max(hi,y) end
		end
		return (lo+hi)/2
	end
end
local function hex(c) return "#"..string.upper(c:ToHex()) end
local function all(root,fn) for _,d in root:GetDescendants() do fn(d) end end

for _,s in {{"progression",1600,900},{"progression-telephone",844,390}} do
	local page,w,h=s[1],s[2],s[3]
	local phone=w<1000
	test("« "..page.." »: everything stands where the mock-up has it, in its colours",function()
		local p=open(w,h)
		assert(hex(p.ground.BackgroundColor3)==layers(page,"rect")[1].couleur and p.ground.BackgroundTransparency==0)
		for _,g in {{p.ridges,"les cretes"},{p.brush,"coup de pinceau"},{p.gate,"la Porte, en haut du chemin"}} do
			local l,b=layers(page,g[2])[1],Gui.box(g[1])
			near(g[2],b,{x=l.x,y=l.y,w=l.l,h=l.h},2)
			assert(math.abs(g[1].ImageTransparency-(1-(l.opacite or 1)))<.001,g[2].." "..g[1].ImageTransparency)
		end
		-- the way: from the first plate to the last, a brush's thickness, ivory up to where he is
		local function reach(from,to)
			local x0,y0,x1,y1=math.huge,math.huge,-math.huge,-math.huge
			for i=from,to do for _,q in {p.line_[i],p.line_[i+1]} do x0,y0,x1,y1=math.min(x0,q.X),math.min(y0,q.Y),math.max(x1,q.X),math.max(y1,q.Y) end end
			return {x=x0,y=y0,w=x1-x0,h=y1-y0}
		end
		local l=layers(page,"le chemin")[1]
		near("the way",reach(1,#p.way),{x=l.x+2,y=l.y+3,w=l.l-3,h=l.h-6},4)
		assert(hex(p.way[#p.way].BackgroundColor3)==l.couleur)
		local at=drawn(page)
		for k=1,20 do
			local x=w*(.09+.6*k/20)
			for i=1,#p.way do local a,b=p.line_[i],p.line_[i+1]
				if a.X<=x and b.X>x then local y=a.Y+(b.Y-a.Y)*(x-a.X)/(b.X-a.X);assert(math.abs(y-at(x))<(if phone then 1.3 else 2),string.format("at %.0f the way is at %.1f, %.1f in the drawing",x,y,at(x))) end
			end
		end
		l=layers(page,"ce qu'il a fait")[1]
		local tip=Gui.box(p.tip)
		assert(p.tip.Visible and hex(p.tip.BackgroundColor3)==l.couleur and hex(p.way[1].BackgroundColor3)==l.couleur)
		-- (70 % of this rank is done in the game's own points, 62 in the drawing)
		assert(math.abs(tip.x+tip.w-(l.x+l.l))<(if phone then 14 else 26),string.format("he has come to %.0f, %.0f in the mock-up",tip.x+tip.w,l.x+l.l))
		for i,f in p.way do assert(math.abs(f.Size.Y.Offset-(if i<=math.floor(p.goal) then (if phone then 5.6 else 8.8) else (if phone then 4.3 else 7.2)))<=.8,i.." is "..f.Size.Y.Offset.." thick") end
		-- the six plates and their names
		for i,r in Ranked.Ranks do
			local name=F.named(r.name)
			local st=p.stops[i]
			local plate=layers(page,"plaque "..name)[1]
			local b=Gui.box(st.plate.layers[1])
			near("the plate "..name,{x=b.x+b.w/2,y=b.y+b.h/2},{x=plate.x+plate.l/2,y=plate.y+plate.h/2},2)
			assert(math.abs(b.w/plate.l-1)<.04 and math.abs(b.h/plate.h-1)<.1,string.format("%s: %.0f x %.0f, %.0f x %.0f in the mock-up",name,b.w,b.h,plate.l,plate.h))
			local t=said(page,name)
			b=Gui.box(st.name)
			near(name,{x=b.x+(if b.w==0 then 0 else b.w/2),y=b.y+b.h/2,size=st.name.TextSize},{x=t.x+t.l/2,y=t.y+t.h/2,size=t.corps*1.21},2)
			assert(hex(st.name.TextColor3)==t.couleur,name.." "..hex(st.name.TextColor3))
		end
		-- him
		-- (a head 1.2 wide, as the lens of his case sees it: over the plate, its chin where the drawing's is)
		l=layers(page,"lui, sur le chemin")[1]
		b=Gui.box(p.head)
		local lens=FaceCam.lens({CFrame=CF.new()},nil,-24)
		local x0,x1,y1=math.huge,-math.huge,-math.huge
		for _,c in {{-1,-1},{1,-1},{-1,1},{1,1}} do for _,up in {-1,1} do
			local x,y=FaceCam.project(lens,FaceCam.FOV,{X=b.w,Y=b.h},roblox.Vector3.new(c[1]*.6,up*.6,c[2]*.6))
			x0,x1,y1=math.min(x0,b.x+x),math.max(x1,b.x+x),math.max(y1,b.y+y)
		end end
		near("his head",{x=(x0+x1)/2,chin=y1},{x=l.x+l.l/2,chin=l.y+l.h*.95},if phone then 5 else 9)
		assert((x1-x0)/l.l>.68 and (x1-x0)/l.l<.92,"his head is "..(x1-x0).." wide in a drawing of "..l.l)
		-- what it says
		for _,q in {{p.need,"60 more to Jonin"},{p.wait,"Waiting for you there"},{p.items[1].word,"The silver plate"},{p.items[2].word,"700 Ryō"},{p.items[3].word,if phone then "55 Ryō a win" else "55 Ryō a win, not 35"}} do
			if q[1].Visible then
				local t=said(page,q[2]);local b=Gui.box(q[1])
				assert(q[1].Text==q[2],q[1].Text.." / "..q[2])
				near(q[2],{x=b.x,y=b.y+b.h/2,size=q[1].TextSize},{x=t.x,y=t.y+t.h/2,size=t.corps*1.21},1.6)
				assert(hex(q[1].TextColor3)==t.couleur,q[2].." "..hex(q[1].TextColor3))
			else assert(phone and q[1]==p.wait,q[2].." is not there") end
		end
		-- (the mock-up counts two wins, the game's own points ask four)
		local t=said(page,"Two wins, if they are your rank");local b=Gui.box(p.wins)
		assert(p.wins.Text=="Four wins, if they are your rank",p.wins.Text)
		near("the wins",{x=b.x,y=b.y+b.h/2,size=p.wins.TextSize},{x=t.x,y=t.y+t.h/2,size=math.max(t.corps*1.21,if phone then 13 else 14)},1.6)
		-- his rank, and what he can do
		l=layers(page,"Lame CHUNIN")[1]
		local x0,y0,x1,y1=math.huge,math.huge,-math.huge,-math.huge
		all(p.word.gui,function(d) if d:IsA("ImageLabel") then local q=Gui.box(d);x0,y0,x1,y1=math.min(x0,q.x),math.min(y0,q.y),math.max(x1,q.x+q.w),math.max(y1,q.y+q.h) end end)
		near("CHUNIN",{x=x0,y=y0,w=x1-x0,h=y1-y0},{x=l.x,y=l.y,w=l.l,h=l.h},if phone then 8 else 14)
		l=layers(page,"trait");l=l[#l];b=Gui.box(p.go)
		-- (the mock-up measures the ink, the game the picture around it)
		assert(b.x<=l.x+1 and b.y<=l.y+2 and b.x+b.w>=l.x+l.l-2 and b.y+b.h>=l.y+l.h-3 and b.w-l.l<14 and b.h-l.h<14,string.format("the stroke %.0f %.0f %.0f %.0f / %.0f %.0f %.0f %.0f",b.x,b.y,b.w,b.h,l.x,l.y,l.l,l.h))
		t=said(page,if phone then "Ranked duel" else "Find a ranked duel");b=Gui.box(p.goWord)
		near("its words",{x=b.x+b.w/2,y=b.y+b.h/2,size=p.goWord.TextSize},{x=t.x+t.l/2,y=t.y+t.h/2,size=t.corps*1.21},2.5)
		if not phone then
			t=said(page,"Back");b=Gui.box(p.backWord);near("Back",{x=b.x,y=b.y+b.h/2,size=p.backWord.TextSize},{x=t.x,y=t.y+t.h/2,size=t.corps*1.21},1.6)
			near("its key",Gui.box(p.backKey.cap),{x=24,y=840,w=28,h=28});assert(p.backKey.text.Text=="B")
		else assert(p.chevron.Visible and not p.backWord.Visible and not p.backKey.cap.Visible) end
	end)
end
test("what it says at each rank is the game's own points, purse and pay, and the last one has nothing after it",function()
	for i,r in Ranked.Ranks do
		local after=Ranked.Ranks[i+1]
		local v=kits(math.max(r.from,Ranked.START)).ranked
		local s=R.read(v)
		assert(s.index==i and s.name==r.name)
		if after then
			assert(s.need==string.format("%d more to %s",after.from-math.max(r.from,Ranked.START),F.named(after.name)),s.need)
			assert(s.share==0,"he has just got there: "..s.share)
			assert(s.waits[2][2]==after.ryo.." Ryō" and s.waits[3][2]==after.win.." Ryō a win, not "..r.win,s.waits[3][2])
			-- (its purse is paid once)
			v.peak=after.from;assert(#R.read(v).waits==2 and not string.find(R.read(v).waits[2][2],after.ryo.." Ryō$"),"a purse already paid is promised again")
		else assert(s.next==nil and s.need=="The highest rank there is" and s.share==0 and #s.waits==2,"after the last one") end
	end
	-- the wins it counts are those it takes
	for _,at in {1000,1090,1240,1390,1750} do
		local after=nil;for _,r in Ranked.Ranks do if r.from>at then after=r;break end end
		local n=R.winsTo(at,after.from,40);local r=at
		for _=1,n-1 do r=Ranked.after(r,r,true,60);assert(r<after.from,at..": "..n.." wins are too many") end
		assert(Ranked.after(r,r,true,60)>=after.from,at..": "..n.." wins are not enough")
	end
	assert(R.read(kits(1090).ranked).wins=="One win, if they are your rank",R.read(kits(1090).ranked).wins)
	assert(R.read(nil).index==1 and R.read({}).share==0,"no profile yet")
end)
test("it proposes who is next on the ladder and says why; nobody while the ladder is not there",function()
	local k=kits(1390)
	local n=R.next(k.ladder);assert(n and n.id==k.ladder.next and string.find(n.stake,"^Just above you%. %+%d+ or %-%d+$"),n and n.stake)
	k.ladder.why="revenge";assert(string.find(R.next(k.ladder).stake,"^You lost to them last time%. "))
	k.ladder.why="hold";assert(string.find(R.next(k.ladder).stake,"^Right behind you%. "))
	for _,r in k.ladder.rows do if r.id==k.ladder.next then r.can=false end end
	assert(R.next(k.ladder)==nil,"out of reach, and proposed")
	assert(R.next(nil)==nil and R.next({})==nil)
	local p,fought=open(1600,900);k.ladder=nil;p:refresh(k);wait(2)
	p.button.Activated:Fire();assert(#fought==0 and not p.button.Active and p.go.ImageTransparency>.4,"a fight with nobody")
	p:refresh(kits(1390));wait(.1);p.button.Activated:Fire();assert(#fought==1 and fought[1]==kits(1390).ladder.next)
end)
test("its keys: B and the arrow go back, Q and Y to the other duels, a pad reads its own names",function()
	local p,_,count=open(1600,900)
	press("Q",true);local _,o=count();assert(o==0,"he was typing");press("Q");_,o=count();assert(o==1);press("ButtonY");_,o=count();assert(o==2)
	p.backButton.Activated:Fire();local c=count();assert(c==1);press("Escape");c=count();assert(c==2)
	last="Gamepad1";wait(.1);assert(p.backKey.text.Text==Controls.face("B") and p.otherKey.text.Text==Controls.face("Y"),p.otherKey.text.Text)
	last="Keyboard";wait(.1);assert(p.otherKey.text.Text=="Q")
	p:hide();press("Q");_,o=count();assert(o==2,"it answers closed")
end)
local WINDOWS={{1600,900},{1280,720},{1024,768},{1920,1080},{2560,1080},{1366,768},{844,390},{749,388},{932,430},{667,375}}
test("at every window and every rank nothing read leaves the screen or lies on something else",function()
	for _,s in WINDOWS do for _,r in Ranked.Ranks do
		local p=open(s[1],s[2],math.max(r.from,Ranked.START)+20)
		local where=s[1].."x"..s[2].." "..r.name
		local boxes={}
		local function add(name,g) if g.Visible and g.Text~="" then
			local b,t=Gui.box(g),g.TextBounds
			local x=if g.TextXAlignment==Enum.TextXAlignment.Center then b.x+b.w/2-t.X/2 elseif g.TextXAlignment==Enum.TextXAlignment.Right then b.x+b.w-t.X else b.x
			local q={name=name,x0=x,x1=x+t.X,y0=b.y+b.h/2-g.TextSize*.36,y1=b.y+b.h/2+g.TextSize*.36}
			assert(q.x0>=0 and q.x1<=s[1] and q.y0>=0 and q.y1<=s[2],string.format("%s: %s leaves the screen (%.0f %.0f %.0f %.0f)",where,name,q.x0,q.y0,q.x1,q.y1))
			assert(g.TextSize>=(if s[2]<560 then 13 else 14)-.01,where..": "..name.." is "..g.TextSize)
			table.insert(boxes,q)
		end end
		add("need",p.need);add("wins",p.wins);add("wait",p.wait);add("stake",p.stake);add("fight",p.goWord);add("back",p.backWord);add("other",p.otherWord)
		for i,q in p.items do
			add("item "..i,q.word)
			if q.sign.Visible then local g=Gui.box(q.sign);table.insert(boxes,{name="sign "..i,x0=g.x-4,x1=g.x+g.w,y0=g.y,y1=g.y+g.h}) end
		end
		for i,q in p.stops do add(Ranked.Ranks[i].name.."'s name",q.name) end
		local x1=0;all(p.word.gui,function(d) if d:IsA("ImageLabel") then local q=Gui.box(d);x1=math.max(x1,q.x+q.w) end end)
		local w=Gui.box(p.word.gui);table.insert(boxes,{name="the rank",x0=w.x,x1=x1-2,y0=w.y+4,y1=w.y+p.M.title[3]*p.u-4})
		for i=1,#boxes do for j=i+1,#boxes do local a,b=boxes[i],boxes[j]
			assert(a.x1<=b.x0 or b.x1<=a.x0 or a.y1<=b.y0 or b.y1<=a.y0,string.format("%s: « %s » lies on « %s »",where,a.name,b.name)) end end
		-- what is pressed can be, by a thumb too
		for _,b in {p.button,p.backButton,p.otherButton} do local q=Gui.box(b);assert(q.w>=44 and q.h>=44,where..": "..b.Name.." is "..q.w.." x "..q.h) end
		-- his head is over his plate, on the screen but for a hair, and never on what is written
		local q=Gui.box(p.head);assert(q.x>=-q.w*.1 and q.x+q.w<=s[1]+q.w*.1 and q.y>=0,where..": his head leaves the screen")
		local face={x0=q.x+q.w*.1,x1=q.x+q.w*.9,y0=q.y+q.h*.02-12*p.u,y1=q.y+q.h*.84}
		for _,b in boxes do assert(face.x1<=b.x0 or b.x1<=face.x0 or face.y1<=b.y0 or b.y1<=face.y0,where..": his head lies on « "..b.name.." »") end
	end end
end)
test("the duels open on it with the switch on, and one page speaks for both",function()
	table.clear(frames);table.clear(keys)
	Config.UI4=true
	local sent={}
	local gui=window(1600,900)
	local ui=setmetatable({gui=gui},{__index=UI})
	local b=Board.new(UI.kit,gui,function(a,d) table.insert(sent,{a,d}) end,ui)
	assert(b.path==nil and not b:shown(),"it is made before it is asked for")
	b:show(kits(1390));wait(2)
	assert(b.path and b.path:shown() and b:shown() and not b.root.Visible,"the old page opened: "..table.concat(warned," "))
	-- the other duels: the DESIGN's page (Client/DuelPage), on its ladder; and back to where he came from
	b.path.otherButton.Activated:Fire()
	assert(not b.path:shown() and not b.root.Visible and b.leaf and b.leaf:shown() and b.leaf.tab=="ladder" and b:shown(),table.concat(warned," "))
	press("ButtonB");assert(b.path:shown() and not b.leaf:shown() and b:shown(),"back from the other duels")
	b:hide();assert(not b:shown() and not b.path:shown())
	-- a tab asked for by name opens that page at once (31/12: the tournament's is the entry's own, nothing of the board before)
	b:show(kits(1390),"players");assert(b.leaf:shown() and not b.path:shown() and not b.root.Visible and b.leaf.tab=="players");b:hide()
	local entered;ui.cupEntry={show=function(_,kit) entered=kit end};b:show(kits(1390),"cup");assert(entered~=nil and not b.root.Visible and not b.path:shown() and not b.leaf:shown(),tostring(entered));b:hide();ui.cupEntry=nil
	-- what the server sends while it is open, and the way out by the pad
	b:show(kits(1390));b:refresh(kits(1410));wait(.1);assert(b.path.said.need=="40 more to Jonin",b.path.said.need)
	press("ButtonB");assert(not b:shown() and not b.path.root.Visible and not b.path.ground.Visible)
	-- the fight: what the old page's button sends, once, and the page goes
	b:show(kits(1390));wait(2);b.path.button.Activated:Fire()
	assert(#sent==1 and sent[1][1]=="Rival" and sent[1][2].id==kits(1390).ladder.next and not b:shown(),"sent "..#sent)
	-- before his first ninja, or his first duel (31/12: no board of before any more): the eight, where he chooses
	local k=kits(1000);k.owned={};k.selected=nil;b:show(k);assert(not b.root.Visible and not b.path:shown() and b.leaf:shown() and b.leaf.tab=="rivals");b:hide()
	Config.UI4=nil
	local old=Board.new(UI.kit,window(1600,900),function() end,ui);old:show(kits(1390));assert(old.root.Visible and old.path==nil,"behind the switch, and there")
	Config.UI4=true
end)
test("still, a frame writes nothing on the screen; opened again and again it makes nothing more",function()
	local p=open(1600,900)
	local function count() local n=0;all(p.root,function() n+=1 end);all(p.ground,function() n+=1 end);return n end
	local n=count()
	for i=1,12 do p:refresh(kits(1390+i));wait(.05);p:hide();p:show(kits(1390));wait(2) end
	assert(count()==n,n.." things, then "..count())
	assert(n<170,n.." things on one page")
	local place=p.way[3].Position;p.way[3].Position=roblox.UDim2.fromOffset(1,1);p.goWord.TextTransparency=.5
	wait(1);assert(p.way[3].Position==roblox.UDim2.fromOffset(1,1) and p.goWord.TextTransparency==.5,"it writes the same thing again every frame")
	p:refresh(kits(1390));wait(.1);assert(p.way[3].Position==place and p.goWord.TextTransparency==0,"it does not come back right")
end)
test("he sees it at once when he asks for less movement, and it comes in under a second otherwise",function()
	local p=open(1600,900);p:hide()
	p:show(kits(1390));clock+=1/60;for _,fn in frames do fn(1/60) end
	assert(p.goWord.TextTransparency>.9 and p.items[3].word.TextTransparency>.9)
	clock+=.95;for _,fn in frames do fn(1/60) end
	assert(p.goWord.TextTransparency<.02 and p.items[3].word.TextTransparency<.02 and p.stops[6].name.TextTransparency<.02 and p.head.Visible and math.abs(p.gone-p.goal)<.01,"after a second it is still coming")
	p:hide();p:show(kits(1390));p.still=true;clock+=1/60;for _,fn in frames do fn(1/60) end
	assert(p.goWord.TextTransparency==0 and p.gone==p.goal and p.ground.BackgroundTransparency==0)
end)
print("PASS "..passed.." checks of the path of ranks")
