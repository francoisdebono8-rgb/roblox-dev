-- (DEV 27/12, the DESIGN's V8) The market in the street (Client/MarketInk, MarketWall, MarketPoster, MarketTill; what it pastes:
-- Shared/Stall, tests/Stall). Made for real on stand-in screen objects (tools/ui/gui) and laid beside the mock-ups' own measures
-- (mesures.json: marche, achat, achat-fait and their phones); then its rules: what each poster shows, the one he presses comes to
-- him and the other takes its place, the colours, the walls, what is said of what he can buy and of what he cannot, the question,
-- the server's yes, its no and its silence, the receipt, keys, pad, wheel and finger, every window, and the counter that holds it.
-- How it looks: tools/ui/dessine.py marche@1600x900 (ND_UI_MOT, ND_UI_OBJET, ND_UI_MURS, ND_UI_CAS, ND_UI_ETAPE), and Studio.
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
do local o=Gui.new("Model",me);o.Name="NinjaOutfit";o:SetAttribute("NinjaOutfit","TopTunicNavy,BottomPantsDark,FeetSandals,HeadbandBlue") end
local player={DisplayName="ForgeStudio",UserId=1,Character=me,WaitForChild=function() return screens end,GetAttribute=function() return nil end}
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
local M=H.load("Client/MarketInk")
local W=H.load("Client/MarketWall")
local P=H.load("Client/MarketPoster")
local T=H.load("Client/MarketTill")
local Page=H.load("Client/DuelPage")
local Cast=H.load("Client/PageCast")
local F=H.load("Client/FightHud")
local Body=H.load("Client/FightBody")
local Ask=H.load("Client/PageAsk")
local Dressing=H.load("Client/Dressing")
local Shop=H.load("Shared/Shop")
local Stall=H.load("Shared/Stall")
local Controls=H.load("Shared/Controls")
local UIAssets=H.load("Shared/UIAssets")
local I=H.load("Client/Ink")
local C=I.C
Config.UI4=true
local sounds={};K.sound=function(what) table.insert(sounds,what) end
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
Body.new=function(holder,model,o)
	local b={holder=holder,model=model,o=o,posed=0,alive=true,at=clock,moves=o.moves}
	b.cf=o.lens and o.lens(model)
	function b:show(v) self.seen=v end
	function b:pose(t) self.posed+=1;self.t=t end
	function b:gone() assert(self.alive,"let go twice");self.alive=false end
	table.insert(bodies,b);return b
end
local dressed,wait,looks={},0,0
Cast.look=function(key,ids,paint,holder)
	assert(holder and holder.Name=="Closet" and holder.Visible,"he puts his clothes on where nothing is drawn")
	looks+=1
	local q=dressed[key]
	if not q then local m=person();m.Name=key;q={model=m,ids=ids,paint=paint,at=clock};dressed[key]=q end
	return if clock-q.at>=wait and player.Character then q.model else nil
end
local drops=0
Cast.drop=function() drops+=1 end
local asked={} -- (what the question of another page was asked)
Ask.show=function(q,acts) Ask.q=q;table.insert(asked,{q=q,acts=acts});return true end

local function window(w,h) Gui.view={X=w,Y=h};lens.ViewportSize=roblox.Vector2.new(w,h);return Gui.new("ScreenGui",screens) end
local function run(seconds) for _=1,math.ceil(seconds*60-1e-6) do clock+=1/60;for _,fn in frames do fn(1/60) end end;assert(#warned==0,table.concat(warned," / ")) end
local function press(code,typed) H.frame();for _,fn in keys do fn({KeyCode=Enum.KeyCode[code],UserInputType=Enum.UserInputType.Keyboard,Position=V3(0,0,0)},typed==true) end end
local function hand(what) last=if what=="touch" then Enum.UserInputType.Touch else {Name=if what=="pad" then "Gamepad1" else "Keyboard"} end
local function kits(ryo,owned,on) local s={owned={},equipped=on or {}};for _,id in owned or {} do s.owned[id]=true end;return {ryo=ryo or 1240,style=s,owned={Lion=true},selected="Lion"} end
local function clear() for _,l in {frames,keys,moves,ends,bodies,cams,dressed,sounds,asked} do table.clear(l) end;Ask.q=nil;looks=0 end
local function open(w,h,o)
	o=o or {};clear();hand(o.hand or (if h<560 then "touch" else "keys"))
	local got={sent={},back=0}
	local page
	page=M.new(window(w,h),nil,{back=function() got.back+=1;page:hide() end,send=function(a,p) table.insert(got.sent,{a,p.item}) end})
	page:show(o.kits or kits(o.ryo,o.owned,o.on),o.word,o.look or (if o.word then nil else "TopHaori"));run(2)
	return page,page.part,got
end
local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local function hex(c) return "#"..string.upper(c:ToHex()) end
local function seen(o,root) while o and o~=root do if o.Visible==false then return false end;o=o.Parent end return true end
local function text(t)
	local x=t.AbsolutePosition.X
	if t.TextXAlignment==Enum.TextXAlignment.Center then x+=(t.AbsoluteSize.X-t.TextBounds.X)/2 end
	return {x=x,y=t.AbsolutePosition.Y,w=t.TextBounds.X,h=t.AbsoluteSize.Y}
end
-- the middle of something, turned with what it lies on
local function middle(b,round,turn)
	local x,y=b.x+b.w/2,b.y+b.h/2
	if not round then return x,y end
	local a=math.rad(turn);local dx,dy=x-round.x,y-round.y
	return round.x+dx*math.cos(a)-dy*math.sin(a),round.y+dx*math.sin(a)+dy*math.cos(a)
end
local function centre(o) local b=Gui.box(o);return {x=b.x+b.w/2,y=b.y+b.h/2} end
local function names(w) local out={};for k=0,#w.M.tilts do local p=w.at[k];if p and p.poster and p.box.Visible then table.insert(out,p.name.Text) end end return table.concat(out,", ") end
local function red(w) return w.redWord.Text end
local function linen(q) return hex((q.linen.pieces and q.linen.pieces[1] or q.linen.body).ImageColor3) end

-- ------------------------------------------------------------------ the mock-ups
-- what the drawing says and the catalogue says otherwise
local SAME={["Yours for good, in indigo"]="Yours for good, in sky blue",["Short Haori, indigo"]="Short Haori, sky blue",["Indigo, three more colours"]="Sky blue",["A"]="Enter"}
test("the three mock-ups and their phones: every word, where it is, how large, what colour; its red, its coins, its keys",function()
	for _,s in {{"marche","wall"},{"achat","ask"},{"achat-fait","done"}} do for _,phone in {false,true} do
		local name=s[1]..(if phone then "-telephone" else "")
		local p,w,got=open(if phone then 844 else 1600,if phone then 390 else 900)
		if s[2]~="wall" then w:go();run(1.5) end
		if s[2]=="done" then w:go();run(.3);p:refresh(kits(640,{"TopHaori"}));run(2) end
		assert(w.scene==s[2],name..": it is at "..w.scene)
		-- the street under the night, darker on the wall's side; nothing but the night under the question
		local veil=1-(if s[2]=="wall" then M.VEIL else .80)
		assert(math.abs(p.ground.BackgroundTransparency-veil)<.01,name..": the night is "..p.ground.BackgroundTransparency)
		local fade=p.edge.Transparency.Keypoints;assert(fade[1].Value==1 and math.abs(fade[#fade].Value-(if s[2]=="wall" then .45 else 1))<.02,name..": the wall's shadow is "..fade[#fade].Value)
		local rows=measures[name].calques
		local n=0
		for _,l in rows do
			if l.genre=="text" and not string.find(l.dans or "","affiche",1,true) then
				local want=SAME[l.mots] or l.mots
				local best,far=nil,math.huge
				for _,o in p.root:GetDescendants() do if o:IsA("TextLabel") and o.Text==want and o.TextTransparency<.6 and seen(o,p.root) then
					local tilt=o:IsDescendantOf(w.till.said)
					local x,y=middle(text(o),if tilt then {x=w.till.said.AbsolutePosition.X,y=w.till.said.AbsolutePosition.Y} else nil,T.LEAN)
					-- (a word held by its left or its right is as long as it is)
					local lx,ly=l.x+l.l/2,l.y+l.h/2
					if want~=l.mots and l.cale=="gauche" and not tilt then x=text(o).x;lx=l.x end
					local d=math.sqrt((x-lx)^2+(y-ly)^2)
					if d<far then best,far=o,d end
				end end
				assert(best,name.." does not say « "..want.." »")
				-- (« Enter » is wider than « A »; his purse is held by its right, as on the wall; another colour is a longer word)
				-- (a phone's seven words stand closer than the drawing's six: as high, not as far)
				local tab=false;for _,q in p.tabWords do if q.word==best then tab=true end end
				local slack=if want=="Enter" then 28 elseif tab and phone and want~="Outfits" then 14 elseif s[2]=="done" and want=="640" then 14 elseif want~=l.mots then 26 elseif want=="Back to the market" then 6 else 3
				assert(far<=slack,string.format("%s: « %s » is %.1f px away",name,want,far))
				if want~="Enter" then
					assert(math.abs(best.TextSize-math.max(l.corps*F.EM,13))<=1.1,name..": "..want.." is "..best.TextSize..", not "..l.corps*F.EM)
					assert(hex(best.TextColor3)==(if #l.couleur==4 then "#FFFFFF" else l.couleur),name..": "..want.." is "..hex(best.TextColor3))
				end
				n+=1
			end
		end
		assert(n>=(if s[2]=="wall" then (if phone then 10 else 13) elseif s[2]=="ask" then (if phone then 8 else 10) else (if phone then 5 else 6)),name..": "..n.." words")
		-- the red, the purse's coin, the disc of its colour
		local ink=if s[2]=="wall" then w.red elseif s[2]=="ask" then w.till.yes.ink else w.till.wear.ink
		for _,l in rows do if l.calque=="trait" and l.couleur=="#E84B3C" then
			local b=Gui.box(ink)
			assert(math.abs(b.x-l.x)<=3 and math.abs(b.y+b.h/2-(l.y+l.h/2))<=3 and math.abs(b.w-l.l)<=14,string.format("%s: the red is at %.0f %.0f, %.0f long",name,b.x,b.y,b.w))
			assert(hex(ink.ImageColor3)=="#E84B3C" and ink.ImageTransparency<.02)
		end end
		if s[2]=="wall" then
			local disc,coins=nil,{}
			for _,l in rows do if l.calque=="teinte" then disc=disc or l elseif l.calque=="icone shop" and not l.dans then table.insert(coins,l) end end
			local b=Gui.box(w.dyes[1].ring);assert(math.abs(b.x-disc.x)<=1 and math.abs(b.y-disc.y)<=1 and math.abs(b.w-disc.l)<=1)
			local spot=Gui.box(w.dyes[1].spot);assert(math.abs(spot.x+spot.w/2-b.x-b.w/2)<=.6 and math.abs(spot.w-(if phone then 24 else 30))<=.6 and hex(w.dyes[1].spot.BackgroundColor3)~=hex(w.dyes[1].ring.ImageColor3))
			for i,g in {p.purse.coin,w.coin} do local x,y=middle(Gui.box(g));local l=coins[i];assert(math.abs(x-l.x-l.l/2)<=5 and math.abs(y-l.y-l.h/2)<=3,string.format("%s: coin %d at %.1f %.1f, not %.1f %.1f",name,i,x,y,l.x+l.l/2,l.y+l.h/2)) end
			-- its name in two rows, the drawing's own letters
			local lames={};for _,l in rows do if string.sub(l.calque,1,5)=="Lame " and l.calque~="Lame MARKET" then table.insert(lames,l) end end
			for i,l in lames do local q=w.rows[i];assert(q.on and math.abs(q.home.X-l.x)<=3 and math.abs(q.width-l.l)<=8 and math.abs(q.home.Y-l.y)<=7,string.format("%s: row %d at %.0f %.0f, %.0f long",name,i,q.home.X,q.home.Y,q.width)) end
			assert(not w.rows[3] or not w.rows[3].on)
		end
		p:hide()
	end end
end)
test("the posters hang where they are drawn: the linen, how it leans, its nails, its breath of ink, its two lines; the question's own",function()
	for _,phone in {false,true} do
		local rows=measures[if phone then "marche-telephone" else "marche"].calques
		local by,order={},{}
		for _,l in rows do if l.dans and string.find(l.dans,"affiche",1,true) then if not by[l.dans] then by[l.dans]={nails={}};table.insert(order,l.dans) end;local q=by[l.dans]
			if l.calque=="clou" then table.insert(q.nails,l) elseif l.genre=="text" then q[#q+1]=l elseif l.calque=="coup de pinceau" then q.wash=l elseif l.calque=="pan de lin" then q.linen=l elseif l.calque=="ombre" then q.shade=l end end end
		local M_=if phone then W.PHONE else W.WIDE
		assert(#order==#M_.tilts+1)
		for k,key in order do
			local l=by[key].linen
			local r=W.place(M_,k-1,#M_.tilts)
			assert(math.abs(r[1]-l.x-l.l/2)<=2.5 and math.abs(r[2]-l.y-l.h/2)<=2.5,string.format("%s hangs at %.1f %.1f, drawn at %.1f %.1f",key,r[1],r[2],l.x+l.l/2,l.y+l.h/2))
			if l.angle then assert(math.abs(r[5]-l.angle)<=.11,key.." leans "..r[5]) end
		end
		-- a full wall, for real (a computer's)
		local p,w=open(if phone then 844 else 1600,if phone then 390 else 900)
		if not phone then
			for k=0,6 do
				local q=w.at[k];local d=by[order[k+1]]
				local round=centre(q.box);local turn=q.box.Rotation
				assert(math.abs(turn-d.linen.angle)<=.11 and math.abs(round.x-d.linen.x-d.linen.l/2)<=2.5 and math.abs(round.y-d.linen.y-d.linen.h/2)<=2.5,k..": "..round.x.." "..round.y)
				-- (the linen's own box, turned: what the drawing measured)
				local b=Gui.box(q.box);local a=math.rad(math.abs(turn));local wide=b.w*math.cos(a)+b.h*math.sin(a)
				assert(math.abs(wide-d.linen.l)<=4,k..": "..wide.." wide, not "..d.linen.l)
				for i,nail in q.nails do local x,y=middle(Gui.box(nail),round,turn);local want=d.nails[i];assert(math.abs(x-want.x-want.l/2)<=2.5 and math.abs(y-want.y-want.h/2)<=3,string.format("%d: nail %d at %.1f %.1f, not %.1f %.1f",k,i,x,y,want.x+want.l/2,want.y+want.h/2));assert(math.abs(Gui.box(nail).w-10)<=1,"a nail of "..Gui.box(nail).w) end
				local x,y=middle(Gui.box(q.wash),round,turn);assert(math.abs(x-d.wash.x-d.wash.l/2)<=6 and math.abs(y-d.wash.y-d.wash.h/2)<=8,k..": its ink at "..x.." "..y)
				if k>0 and d[1] and d[2] then
					local nx,ny=middle(text(q.name),round,turn);assert(math.abs(ny-(d[1].y+d[1].h/2))<=4 and math.abs(nx-round.x)<=3+math.abs(math.sin(math.rad(turn)))*130,k..": its name at "..ny)
					assert(math.abs(q.name.TextSize-18*F.EM)<=1 and hex(q.name.TextColor3)=="#17181C" and hex(q.price.TextColor3)=="#3A332D")
					local _,py=middle(text(q.price),round,turn);assert(math.abs(py-(d[2].y+d[2].h/2))<=4,k..": its price at "..py..", not "..d[2].y+d[2].h/2)
				end
			end
			-- the shadow falls down and right, as long for the one before him as for the others
			for _,k in {0,3} do local q=w.at[k];local sx=q.scale.Scale;local d=q.shade;assert(sx>0 and d~=nil) end
		end
		-- the question's
		w:go();run(1.5)
		local l=nil;for _,x in measures[if phone then "achat-telephone" else "achat"].calques do if x.calque=="pan de lin" then l=x end end
		local round=centre(w.at[0].box);assert(math.abs(round.x-l.x-l.l/2)<=3 and math.abs(round.y-l.y-l.h/2)<=4 and math.abs(w.at[0].box.Rotation-l.angle)<=.11,"the question's poster is at "..round.x.." "..round.y)
		-- the receipt's linen: its two edges
		w:go();run(.3);p:refresh(kits(640,{"TopHaori"}));run(2)
		local view=p.gui.AbsoluteSize
		for i,g in w.till.sheets do
			local a=math.rad(g.Rotation);local side=if i==1 then -1 else 1
			local mx,my=g.Position.X.Offset+math.sin(a)*-side*g.Size.Y.Offset/2,g.Position.Y.Offset+math.cos(a)*side*g.Size.Y.Offset/2
			for j,x in {0,view.X} do local y=my+(x-mx)*math.tan(a);assert(math.abs(y-T.BAND[i][j]*view.Y)<=1.5,string.format("linen %d at x %d: %.1f, not %.1f",i,x,y,T.BAND[i][j]*view.Y)) end
		end
		-- (nothing is seen between the two sheets, nor past their ends)
		for x=0,view.X,view.X/8 do local top,foot=T.BAND[1][1]+(T.BAND[1][2]-T.BAND[1][1])*x/view.X,T.BAND[2][1]+(T.BAND[2][2]-T.BAND[2][1])*x/view.X;assert(foot-top<=.92*1.02,"a hole in the linen at "..x) end
		for _,g in w.till.sheets do assert(g.Size.X.Offset>=view.X*1.2) end
		p:hide()
	end
end)

-- ------------------------------------------------------------------ the wall
test("fewer than a full wall hang in the middle of it, a row above the other, none on another; arrows go to the nearest",function()
	for _,M_ in {W.WIDE,W.PHONE} do
		local w=M_.wall
		local full=#M_.tilts
		local left,right=w[1],w[1]+(w[7]-1)*w[3]+w[5]
		for n=1,full do
			local rows=W.hung(M_,n);local sum=0;for _,r in rows do sum+=r;assert(r<=w[7] and r>=1) end;assert(sum==n and #rows<=2)
			local lo,hi,top,foot=math.huge,-math.huge,math.huge,-math.huge
			local at={}
			for k=1,n do local r=W.place(M_,k,n);at[k]=r;lo=math.min(lo,r[1]-r[3]/2);hi=math.max(hi,r[1]+r[3]/2);top=math.min(top,r[2]-r[4]/2);foot=math.max(foot,r[2]+r[4]/2)
				for j=1,k-1 do assert(math.abs(at[j][1]-r[1])>=w[5]-12 or math.abs(at[j][2]-r[2])>=w[6]-4,n..": "..j.." and "..k.." are one on the other") end end
			-- (each leans from its corner: its middle is a little aside)
			local lean=w[6]*.02+2
			assert(math.abs((lo+hi)/2-(left+right)/2)<=lean and math.abs((top+foot)/2-(w[2]+w[2]+w[4]+w[6])/2)<=lean,string.format("%d of them are not in the middle: %.1f, not %.1f; %.1f, not %.1f",n,(lo+hi)/2,(left+right)/2,(top+foot)/2,(w[2]+w[2]+w[4]+w[6])/2))
			assert(lo>=left-lean and hi<=right+lean)
			local function level(a,b) return math.abs(a[2]-b[2])<w[6]/2 end
			-- from any of them, an arrow goes where it points, to the nearest; from the edge it stays
			for k=1,n do
				for _,d in {{1,0},{-1,0},{0,1},{0,-1}} do
					local to=W.beside(M_,k,d[1],d[2],n)
					assert(to>=1 and to<=n)
					if to~=k then
						local a,b=at[k],at[to]
						if d[1]~=0 then assert(level(a,b) and (b[1]-a[1])*d[1]>0) else assert(not level(a,b) and (b[2]-a[2])*d[2]>0);for j=1,n do if level(at[j],b) then assert(math.abs(at[j][1]-a[1])>=math.abs(b[1]-a[1])-lean*2,"not the nearest") end end end
					end
				end
				-- (every one is within reach)
			end
			assert(W.beside(M_,0,1,0,n)==1 and W.beside(M_,0,-1,0,n)==0 and W.beside(M_,0,0,1,n)==0)
		end
		assert(W.beside(M_,0,1,0,0)==0)
	end
	-- the full wall of the drawing: three and three, two and two
	assert(table.concat(W.hung(W.WIDE,6)," ")=="3 3" and table.concat(W.hung(W.PHONE,4)," ")=="2 2" and table.concat(W.hung(W.WIDE,5)," ")=="3 2" and table.concat(W.hung(W.WIDE,4)," ")=="2 2" and table.concat(W.hung(W.PHONE,3)," ")=="2 1")
end)
test("what each word pastes: its posters, their prices, who is on them; what he wants to see is before him, in its colour",function()
	local p,w=open(1600,900,{word="Outfit"})
	assert(w.word=="Outfit" and p.tab=="Outfit" and #w.walls>=6,"walls: "..#w.walls)
	assert(names(w)=="Track Jacket, Mesh Shirt, Short Haori, Chunin Vest, Training Gi, Turtleneck, Sash Top",names(w))
	for k=0,6 do local q=w.at[k];assert(q.price.Text=="600" and q.coin.Visible);assert(q.name.TextTransparency<.02==(k>0) and q.price.TextTransparency<.02==(k>0),"the one before him keeps its two lines, the others lose theirs: "..k) end
	-- him in it on each of them, dressed in what it sells over what he wears; one body more, before him, alive
	local worn={};for _,b in bodies do if b.alive then worn[b.model.Name]=b end end
	local n=0;for key,b in worn do n+=1;assert(string.find(key,"BottomPantsDark",1,true) and string.find(key,"HeadbandBlue",1,true),key);assert(not string.find(key,"TopTunicNavy",1,true),key.." has two tops") end
	assert(n==7,n.." of them")
	p:hide()
	-- a word that is nothing's, and a look that is not sold: the first wall; what is sold: its own poster, its own colour
	p,w=open(1600,900,{word="Outfit",look="CapeVIP"});assert(w.wall==1 and w.at[0].item.id=="TopTrackJacketOrange");p:hide()
	p,w=open(1600,900,{word="Outfit",look="TopTrackJacketRed"});assert(w.at[0].item.id=="TopTrackJacketRed" and w.at[0].colour==2 and w.line.Text=="Crimson, one more colour",w.line.Text);p:hide()
	p,w=open(1600,900,{word="Outfit",look="MaskFox"});assert(w.at[0].item.id=="MaskFox" and w.wall>1 and Shop.item("MaskFox").slot=="mask");p:hide()
	p,w=open(1600,900,{word="nothing"});assert(p.tab=="Outfit");p:hide()
	-- another word, pressed: its own wall, the first; and back: the first again, not the one he had asked for
	p,w=open(1600,900,{word="Outfit",look="MaskFox"});p.tabWords[2].button.Activated:Fire();run(1.5);assert(p.tab=="Hair" and w.word=="Hair" and w.wall==1 and w.item.slot=="hair" and w.line.Text=="Any hair colour goes with it",w.item.id)
	p.tabWords[1].button.Activated:Fire();run(1.5);assert(w.wall==1 and w.item.slot=="top",w.item.id.." again");p:hide()
	-- every word: all its walls, and nothing else
	for _,word in Stall.WORDS do
		p,w=open(1600,900,{word=word.id})
		local got,order={},{}
		for i=1,#w.walls do
			assert(w.wall==i);for k=0,6 do local q=w.at[k];if q.poster then assert(not got[q.poster.key],q.poster.key.." twice");got[q.poster.key]=true;table.insert(order,q.poster.key) end end
			w:second();run(1.2)
		end
		assert(w.wall==1)
		for _,poster in Stall.posters(word,nil) do assert(got[poster.key],word.id..": "..poster.key.." is on no wall");got[poster.key]=nil end
		assert(next(got)==nil)
		p:hide()
	end
end)
test("what is on a poster: him, near what is looked at; in its gesture; in its flame; his face in its frame; a weapon as it is",function()
	assert(P.kind("top")=="him" and P.kind("victory")=="him" and P.kind("aura")=="him" and P.kind("chakra")=="him" and P.kind("frame")=="face")
	for slot in Stall.KEPT do assert(P.kind(slot)=="thing") end
	local function small(word,walls)
		local p,w=open(1600,900,{word=word});for _=1,walls or 0 do w:second();run(1.6) end
		local out={};for k=1,6 do local q=w.at[k];if q.poster then out[q.item.id]=q end end
		return p,w,out
	end
	local function of(id) for _,b in bodies do if b.alive and b.holder.Parent and b.holder.Parent.Name=="Picture" and b.for_==id then return b end end return nil end
	-- legs: his feet are in it, his head is not, and nothing of a face is asked for
	local p,w,all=small("Outfit",1)
	local low,top=Cast.stature(me)
	local whole=Cast.whole(low,top,0).Position.Magnitude
	for id,q in all do assert(q.item.slot=="bottom");local b=q.pic.body;assert(b.o.face==false and b.o.rise and not b.o.foot and not b.o.clip,id);assert(b.cf.Position.Magnitude<whole*.8,id.." is looked at from too far") end
	p:hide()
	-- a hair's colour is on his own hair
	p,w,all=small("Hair",0);while w.at[0].item.slot~="hairColor" do w:second();run(1.6) end
	local paints={};for k=0,6 do local q=w.at[k];if q.poster then assert(q.item.slot=="hairColor");local d=dressed[q.pic.body.model.Name];local h=q.item.colors.Hair;assert(d.paint and d.paint:ToHex()==roblox.Color3.fromRGB(h[1],h[2],h[3]):ToHex(),q.item.id.." is not on his hair");assert(not paints[d.paint:ToHex()]);paints[d.paint:ToHex()]=true end end;p:hide()
	p,w,all=small("Outfit",5);local heads=0
	for id,q in all do local s=q.item.slot;assert(s=="headband" or s=="mask",id.." is on the heads' wall");heads+=1;local b=q.pic.body;assert(type(b.o.face)=="string" and b.o.foot and not b.o.rise,id) end;assert(heads>=4);p:hide()
	p,w,all=small("Outfit",6);local backs=0
	for id,q in all do local b=q.pic.body;backs+=1;assert(q.item.slot=="cape" or q.item.slot=="back");assert(b.cf.Position.Z>0,id.." is not seen from behind") end;assert(backs>=2);p:hide()
	p,w,all=small("Outfit",0);for id,q in all do assert(q.pic.body.cf.Position.Z<0,id.." turns his back");assert(q.pic.body.o.around==P.AROUND and P.AROUND<8,"a small one is as dear as the large one") end;p:hide()
	-- a gesture: he is in it, at its best moment, and he takes no more than the linen
	p,w,all=small("Victory",0)
	for id,q in all do local b=q.pic.body;assert(b.o.clip==q.item.clip and b.o.at and b.o.room==P.ROOM and q.pic.gui:FindFirstChild("Flare")==nil,id) end
	assert(all.VictoryCalmSeal);p:hide()
	-- an aura, a chakra: he stands in it, as he is dressed
	for _,word in {"Aura","Chakra"} do
		p,w,all=small(word,0)
		local colours={}
		for id,q in all do
			local g=q.pic.gui:FindFirstChild("Flare");assert(g and q.pic.body and not q.pic.body.o.clip,id.." has no flame")
			assert(g.ZIndex<q.pic.body.o.z and g.ImageTransparency<.02 and string.find(q.pic.body.model.Name,"TopTunicNavy",1,true),id)
			assert(linen(q)==hex(C.linen),id.." hangs on the night")
			if word=="Chakra" then assert(not colours[hex(g.ImageColor3)],id.." has another's colour");colours[hex(g.ImageColor3)]=true end
		end
		p:hide()
	end
	-- the one before him is on the night, but for what is dark; a piece of clothing never
	p,w=open(1600,900,{word="Aura",look="AuraSakura"});assert(linen(w.at[0])==hex(P.NIGHT) and w.flare and w.flares[1].Visible,linen(w.at[0]));assert(math.abs(w.at[0].wash.ImageTransparency-.70)<.02 and math.abs(w.at[1].wash.ImageTransparency-.25)<.02,"the breath of ink is as strong on the night")
	-- (a drawn film: one drawing, then the same turned over, never both)
	local turns,was=0,nil;for _=1,90 do run(1/60);local a,b=w.flares[1].ImageTransparency<.05,w.flares[2].ImageTransparency<.05;assert(a~=b,"two flames at once, or none");if was~=nil and a~=was then turns+=1 end;was=a end
	assert(if w.flare.beat then turns>=2 else turns==0,turns.." turns");w:take(1);run(1/60);assert(not w.flares[1].Visible and not w.flares[2].Visible,"his flame burns without him");p:hide()
	p,w=open(1600,900,{word="Chakra"});turns,was=0,nil;for _=1,90 do run(1/60);local a,b=w.flares[1].ImageTransparency<.05,w.flares[2].ImageTransparency<.05;assert(a~=b);if was~=nil and a~=was then turns+=1 end;was=a end;assert(turns>=3,"his chakra is a picture: "..turns);p:hide()
	p,w=open(1600,900,{word="Aura",look="AuraInk"});assert(linen(w.at[0])==hex(C.linen),"ink on the night");p:hide()
	p,w=open(1600,900);assert(linen(w.at[0])==hex(C.linen) and not w.flares[1].Visible);p:hide()
	-- and himself, before him: in the gesture, which is played; from the waist up for what goes on his head; from behind for a cape
	p,w=open(1600,900,{word="Victory",look="VictoryTooEasy"});local b=w.him.body;assert(b.o.clip=="Victory.TooEasy" and b.o.room==P.ROOM and b.o.foot==nil and b.t<90 and b.t>.5,tostring(b.o.clip));p:hide()
	p,w=open(1600,900,{word="Outfit",look="MaskFox"});b=w.him.body;assert(b.o.foot and b.o.clip==nil and (b.cf.Position-Cast.near(W.BUST,low,top-low).Position).Magnitude<.01,"his head is seen from afar")
	local face=Gui.box(w.stage);local on=Gui.box(w.at[0].box);assert(math.abs(face.y+face.h/2-on.y-on.h/2)<12 and face.h<=on.h,"his face is not in the middle of the linen");p:hide()
	p,w=open(1600,900,{word="Outfit",look="CapeShortRed"});b=w.him.body;assert(b.cf.Position.Z>0 and b.o.foot==nil,"his cape is seen from the front");p:hide()
	p,w=open(1600,900);b=w.him.body;assert(b.cf.Position.Z<0 and #b.o.moves>=2 and b.o.clip==nil and not b.o.room)
	-- (a little aside: the hand he holds out stays on the linen)
	face,on=Gui.box(w.stage),Gui.box(w.at[0].box);assert(math.abs(face.x+face.w/2-on.x-on.w/2-W.ASIDE*on.w)<14 and face.x+face.w/2>on.x+on.w/2+8,"he stands in the middle: "..face.x+face.w/2-on.x-on.w/2);assert(math.abs(face.y+face.h*Cast.SOLE-(on.y+on.h*.97))<6,"his soles are at "..face.y+face.h*Cast.SOLE..", the poster ends at "..on.y+on.h);p:hide()
	-- a weapon: its picture, nobody; a frame: his face, live, in its colour
	p,w,all=small("Weapons",0)
	for id,q in all do assert(q.pic.body==nil and q.pic.gui.Image==UIAssets.item(id) and q.pic.gui.Image~="" and q.pic.gui.ImageTransparency<.02,id) end
	assert(w.wants==nil and w.him==nil and w.at[0].pic.gui.ImageTransparency<.02,"nothing is seen of the one before him")
	p:hide()
	p,w,all=small("Frames",0)
	for id,q in all do local c=q.item.colors.Frame;assert(hex(q.pic.head.ring.ImageColor3)==hex(roblox.Color3.fromRGB(c[1],c[2],c[3])) and q.pic.head.ring.Visible,id) end
	assert(#cams>=3 and cams[1].model==me)
	p:hide()
end)
test("the one he presses comes to him, the other takes its place; their pictures are not made again; he is in it a moment later",function()
	local p,w=open(1600,900)
	local a,b=w.at[0],w.at[2]
	assert(a.item.id=="TopHaori" and b.item.id=="TopMeshShirt",a.item.id.." "..b.item.id)
	assert(w.him and w.him.body.alive and w.live.x>.98 and a.pic.body.seen<.05 and b.pic.body.seen>.95,"he is on it twice")
	local pa,pb,made,from=a.pic,b.pic,#bodies,centre(b.box)
	local live=w.him
	local from_=clock
	w.spots[2].Activated:Fire()
	assert(w.at[0]==b and w.at[2]==a and not live.body.alive and w.him==nil and w.live.x==0,"nobody moved")
	run(1/60);assert(w.item.id=="TopMeshShirt" and red(w)=="Buy it")
	-- (on its way, over the others)
	run(.05);local now=centre(b.box);assert(now.x<from.x-5 and now.x>W.WIDE.big[1]+W.WIDE.big[3]*.6,"it jumps");assert(b.box.ZIndex>a.box.ZIndex and a.box.ZIndex>w.at[1].box.ZIndex)
	-- (what does not move is not written again while the others fly)
	local one=roblox.UDim2.fromOffset(1,1);w.at[5].name.Position=one
	run(.08);assert(w.him==nil and pb.body.seen>.95,"an empty poster comes");assert(w.at[5].name.Position==one,"every poster is laid again in every frame");w.at[5].laid=nil
	run(1.2)
	local r=W.place(W.WIDE,0,6);now=centre(b.box);assert(math.abs(now.x-r[1])<1 and math.abs(now.y-r[2])<1 and math.abs(b.box.Rotation+2.2)<.02)
	r=W.place(W.WIDE,2,6);now=centre(a.box);assert(math.abs(now.x-r[1])<1 and math.abs(now.y-r[2])<1 and math.abs(a.box.Rotation-W.WIDE.tilts[2])<.02)
	assert(a.pic==pa and b.pic==pb and a.pic.body.seen>.95 and a.name.TextTransparency<.02 and b.name.TextTransparency>.98,"a picture was made again")
	assert(#bodies==made+1 and w.him and w.him.body.alive and w.him.body.seen>.98 and b.pic.body.seen<.02,string.format("he does not come: %d bodies, %s, %s, %s, his picture %s",#bodies-made,tostring(w.him~=nil),tostring(w.him and w.him.body.alive),tostring(w.him and w.him.body.seen),tostring(b.pic.body.seen)))
	assert(w.him.body.model.Name==b.pic.body.model.Name,"he wears something else")
	-- (he had stopped, his clothes had sat, his poster was there: only then is he copied)
	local at=w.him.body.at-from_;assert(at>=W.PAUSE+W.SIT-.02 and at>=.28 and at<.6,"he is copied "..at.." s after")
	-- the same place again: they change back; one is never on two places
	w:take(2);run(1.5);assert(w.at[0]==a and w.at[2]==b)
	-- quickly, one after the other: only the last one is worn
	made=#bodies;w:take(5);local far=clock;for _=1,40 do run(1/60);if #bodies>made then break end end;local q=w.at[0];assert(#bodies>made and math.abs(q.q.x.x-q.goal.x)<=5,"he is copied while his poster flies");run(1)
	made=#bodies;w:take(1);run(.05);w:take(3);run(.05);w:take(4);run(1.5)
	assert(#bodies==made+1,(#bodies-made).." bodies were made");local seen_={};for k=0,6 do assert(not seen_[w.at[k].poster.key]);seen_[w.at[k].poster.key]=true end
	-- a place where nothing hangs, the one before him: nothing
	local before_=names(w);w:take(0);w:take(9);assert(names(w)==before_)
	w:leaf(1);run(1.5);assert(w.n<6 and w.at[6].poster==nil);before_=names(w);w:take(6);run(.3);assert(names(w)==before_ and w.item,"he looks at an empty place")
	p:hide();assert(p.stay==1 and p.deep==0 and p.paid==0)
	local alive=0;for _,q in bodies do if q.alive then alive+=1 end end;assert(alive==0,alive.." are left");assert(drops>0)
end)
test("he is dressed once he has stopped choosing, one picture in a frame, the one before him first; nobody waits for a body",function()
	clear();hand("keys")
	local p=M.new(window(1600,900),nil,{});p:show(kits(),nil,"TopHaori")
	local t0,half=clock,0
	run(1/60);for k=0,6 do local q=p.part.at[k];assert(math.abs(q.box.Position.X.Offset-q.goal.x)<1,"they fly in from a corner: "..k) end
	-- all of it is there at once but them: they come one a frame
	local seen_=0
	for _=1,60 do local n=#bodies;run(1/60);assert(#bodies-n<=2,(#bodies-n).." bodies in one frame");seen_=math.max(seen_,#bodies-n);for k=1,6 do local q=p.part.at[k].next;if q and q.body and q.body.seen and q.body.seen>.1 and q.body.seen<.9 then half+=1 end end end
	assert(half>0,"they come all at once, whole")
	run(1.5);assert(#bodies==8,#bodies.." bodies")
	-- (his clothes sit before he is copied, and he is drawn unseen a moment before he is shown)
	local w=p.part
	for _,b in bodies do assert(b.at-t0>=P.SIT-.02,"he is copied before his clothes sit: "..b.at-t0) end
	p:hide()
	-- his clothes come late: the page goes on, the pictures wait, each comes when it can
	clear();wait=.8;p=M.new(window(1600,900),nil,{});p:show(kits(),nil,"TopHaori");run(.5);w=p.part
	assert(#bodies==0 and w.line.TextTransparency<.02 and red(w)=="Buy it" and w.at[1].linen~=nil);run(3);assert(#bodies>=8 and w.him,"nobody came: "..#bodies);assert(w.him.body.seen>.98 and w.at[0].pic.body.seen<.02,"his picture is still under him: "..w.at[0].pic.body.seen);wait=0;p:hide()
	-- he has no body (he comes back to life): no picture, no warning; then he comes
	clear();player.Character=nil;p=M.new(window(1600,900),nil,{});p:show(kits(),nil,"TopHaori");run(1.5);assert(#bodies==0);player.Character=me;run(2.5);assert(#bodies>=8 and p.part.him);p:hide()
end)
test("its colours: a disc each, the one shown ringed; the cloth changes in the poster, its picture waits for the new one",function()
	local p,w=open(1600,900,{word="Outfit"})
	local q=w.at[0];assert(q.poster.key=="top:TRACK JACKET" and w.line.Text=="Orange, one more colour")
	local two=w.dyes;assert(two[1].button.Visible and two[2].button.Visible and hex(two[1].ring.ImageColor3)=="#F3EAD8" and hex(two[2].ring.ImageColor3)==hex(C.night))
	local pic,live=q.pic,w.him
	two[2].button.Activated:Fire();run(.05)
	assert(q.item.id=="TopTrackJacketRed" and w.item==q.item and q.pic==pic and pic.body.alive and w.him==live and live.body.alive,"he is gone before the other colour is there")
	run(1.5);assert(q.pic~=pic and not pic.body.alive and w.him~=live and not live.body.alive and w.him.body.alive,"the first colour is still on it")
	assert(string.find(w.him.body.model.Name,"TopTrackJacketRed",1,true) and w.line.Text=="Crimson, one more colour" and hex(two[2].ring.ImageColor3)=="#F3EAD8")
	-- under the question it cannot be changed
	w:go();run(.6);assert(not two[1].button.Visible and not two[2].button.Visible);w:paint(1);run(.1);assert(q.item.id=="TopTrackJacketRed","it changes colour under the question");p:back();run(.8)
	-- the same one again, one that is not there: nothing
	local n=#bodies;two[2].button.Activated:Fire();w:paint(3);run(.8);assert(#bodies==n)
	-- it keeps its colour on the wall; what has one colour has a disc and nothing to press, what has none has no disc
	w:take(1);run(1.2);assert(w.at[1]==q and q.item.id=="TopTrackJacketRed" and w.dyes[1].ring.Visible and not w.dyes[1].button.Visible and not w.dyes[2].ring.Visible)
	p:hide()
	p,w=open(1600,900,{word="Victory"});assert(not w.dyes[1] or not w.dyes[1].ring.Visible);assert(w.line.Text=="For when you win")
	assert(w.button.Selectable==true and w.button.Active==true)
	-- (three short words: three rows, where there is the room)
	local tired=open(1600,900,{word="Victory",look="VictoryNotTired",ryo=9000});local r3=tired.part.rows;assert(r3[3] and r3[3].on and r3[3].cap>=W.WIDE.cap[3]*.95,"« Not even tired » is written small");tired:hide()
	p,w=open(1600,900,{word="Victory"})
	-- (its name comes down to its price: nothing is left empty between them)
	local below=w.rows[2] and w.rows[2].on and w.rows[2] or w.rows[1];p:hide()
	p,w=open(1600,900,{word="Outfit"});local with=w.rows[2];assert(below.home.Y>with.home.Y+40,"a hole where its colours would be");p:hide()
end)
test("another wall: Q, a wheel, a finger that slides, the word of a phone; what comes next is told; a tap after a slide presses nothing",function()
	local p,w=open(1600,900,{word="Outfit"})
	assert(p.otherWord.Text=="Legs" and p.otherWord.Visible and w.marks[1].Visible)
	local n=#w.walls;local m=0;for _,d in w.marks do if d.Visible then m+=1 end end;assert(m==n,m.." marks for "..n.." walls")
	assert(w.marks[1].BackgroundTransparency<.02 and w.marks[2].BackgroundTransparency>.5)
	local old=w.at[0].pic
	press("Q");run(.05);assert(w.wall==2 and w.item.slot=="bottom" and not old.body.alive,"wall "..w.wall);run(1);assert(w.marks[2].BackgroundTransparency<.02 and w.marks[1].BackgroundTransparency>.5)
	press("Q",true);assert(w.wall==2,"typed in the chat")
	-- the wheel: a turn, not a storm of them; the other way comes back
	local function wheel(z) for _,fn in moves do fn({UserInputType=Enum.UserInputType.MouseWheel,Position=V3(0,0,z)}) end end
	wheel(-1);wheel(-1);wheel(-1);assert(w.wall==3);run(.3);wheel(1);assert(w.wall==2);run(.3);wheel(1);run(.3);wheel(1);assert(w.wall==n,"it goes round");run(.3);wheel(-1);assert(w.wall==1)
	p:hide();run(.3);wheel(-1);assert(w.wall==1,"it is turned while it is shut")
	-- eight walls, then two: six marks are put away
	p=open(1600,900,{word="Outfit"});w=p.part;local many=#w.walls;p:turnTo("Victory");run(1.2);m=0;for _,d in w.marks do if d.Visible then m+=1 end end;assert(#w.walls<many and m==#w.walls,m.." marks for "..#w.walls);p:hide()
	-- a phone: a word under the red, and the finger
	p,w=open(844,390)
	assert(w.more.Visible and w.more.Text=="More tops" and not p.otherWord.Visible and (not w.marks[1] or not w.marks[1].Visible))
	w.moreButton.Activated:Fire();run(1);assert(w.wall==2 and w.item.slot=="top");w:leaf(-1);run(1)
	w:go();run(.6);for _,b in {w.moreButton,p.backButton,w.spots[1],w.button} do assert(not b.Visible,b.Name.." can be pressed under the question") end;p:back();run(.8)
	local function touch(x,y) return {UserInputType=Enum.UserInputType.Touch,KeyCode=Enum.KeyCode.Unknown,Position=V3(x,y,0)} end
	local b=w.spots[1];local item=w.item
	b.InputBegan:Fire(touch(560,150));for _,fn in moves do fn(touch(553,151)) end;for _,fn in ends do fn(touch(553,151)) end;b.Activated:Fire();run(.8);assert(w.wall==1 and w.item~=item,"a tap that trembles is a tap")
	item=w.item
	b.InputBegan:Fire(touch(560,150));for _,x in {540,512,480} do for _,fn in moves do fn(touch(x,152)) end end;for _,fn in ends do fn(touch(480,152)) end;b.Activated:Fire();run(.8)
	assert(w.wall==2 and w.item==w.at[0].item and w.hand==0,"a slide is one wall, and presses nothing")
	p.root.InputBegan:Fire(touch(300,200));for _,fn in moves do fn(touch(380,200)) end;for _,fn in ends do fn(touch(380,200)) end;run(.8);assert(w.wall==1,"the other way comes back")
	b.InputBegan:Fire(touch(560,150));for _,fn in ends do fn(touch(560,150)) end;b.Activated:Fire();run(.5);assert(w.hand==1,"after a slide, no tap is heard")
	p:hide()
	-- a word with one wall has no other: nothing is offered
	p,w=open(1600,900,{word="Frames"});assert(#w.walls==1 and w.other==nil and not p.otherWord.Visible and not p.otherButton.Visible);for _,d in w.marks do assert(not d.Visible) end;press("Q");run(.2);assert(w.wall==1);p:hide()
end)

-- ------------------------------------------------------------------ what is said of it
test("what it costs and what that is for him: he can, he is short of it, one more win, he has it, he has it on",function()
	local haori=Shop.item("TopHaori")
	local function says(kind,price,ryo) return W.says(haori,{kind=kind,price=price,afford=price and ryo>=price},ryo or 0) end
	local s=says("ryo",600,1240);assert(s.price==600 and s.sub=="Stays yours, a look only" and s.small=="Stays yours" and s.red=="Buy it" and s.act=="buy")
	s=says("ryo",600,600);assert(s.act=="buy")
	s=says("ryo",600,599);assert(s.act==nil and s.red=="1 Ryō short" and s.sub=="One more win and it is yours" and s.small=="One more win",s.red.." / "..s.sub)
	s=says("ryo",6000,1240);assert(s.red=="4,760 Ryō short" and s.sub==Stall.wins(4760).." more wins and it is yours" and s.act==nil)
	s=says("owned");assert(s.price=="Yours" and s.sub=="It hangs with your clothes" and s.red=="Wear it" and s.act=="wear")
	s=says("equipped");assert(s.price=="On you" and s.red==nil and s.act==nil)
	local aura=Shop.item("AuraInk") or Shop.item("AuraSakura")
	s=W.says(aura,{kind="owned"},0);assert(s.red=="Use it" and s.sub=="Yours to use");s=W.says(aura,{kind="equipped"},0);assert(s.price=="In use")
	-- on the small ones
	local t,coin=W.tag(haori,{kind="ryo",price=1200});assert(t=="1,200" and coin);t,coin=W.tag(haori,{kind="owned"});assert(t=="Yours" and not coin);t=W.tag(haori,{kind="equipped"});assert(t=="On you");t=W.tag(aura,{kind="equipped"});assert(t=="In use")
	-- on the page: the dim red cannot be pressed, and says no with a knock
	local p,w,got=open(1600,900,{ryo=240})
	assert(red(w)=="360 Ryō short" and w.red.ImageTransparency>.45 and not w.redKey.cap.Visible and w.button.Selectable==false and w.sub.Text==Stall.wins(360).." more wins and it is yours",w.sub.Text)
	table.clear(sounds);press("Return");w.button.Activated:Fire();assert(#got.sent==0 and w.scene=="wall" and table.concat(sounds," ")=="wood wood",table.concat(sounds," "));p:hide()
	-- what he has goes last on its wall; it is worn at once, for nothing
	p,w,got=open(1600,900,{owned={"TopHaori"}});assert(w.price.Text=="Yours" and not w.coin.Visible and red(w)=="Wear it" and w.redKey.cap.Visible)
	press("Return");run(.1);assert(#got.sent==1 and got.sent[1][1]=="EquipItem" and got.sent[1][2]=="TopHaori" and w.scene=="wall")
	p:refresh(kits(1240,{"TopHaori"},{top="TopHaori"}));run(.5);assert(w.price.Text=="On you" and w.sub.Text=="You are wearing it" and not w.red.Visible and not w.button.Visible and w.at[0].price.Text=="On you",w.price.Text)
	press("Return");assert(#got.sent==1);p:hide()
	-- a price that comes within his reach while he looks (a win, a chest): it is told at once
	p,w=open(1600,900,{ryo=500});assert(red(w)=="100 Ryō short");p:refresh(kits(700));run(.6);assert(red(w)=="Buy it" and w.red.ImageTransparency<.02 and p.purse.word.Text=="700");p:hide()
end)

-- ------------------------------------------------------------------ buying
test("the question: his purse before and after; the page's own words leave; « Not now », B and Escape close it, the poster goes back",function()
	local p,w,got=open(1600,900)
	press("Return");assert(w.scene=="ask" and #got.sent==0,"it is bought at once")
	local t=w.till
	run(2/60);assert(t.lines[1].TextTransparency>.5 and t.yes.ink.ImageTransparency>.8,"the question is there before its poster");run(1.2)
	assert(t.lines[1].Text=="Yours for good, in sky blue" and t.before.sum.Text=="1,240" and t.after.sum.Text=="640" and t.yes.word.Text=="Buy it for 600 Ryō")
	assert(p.stay<.02 and p.name.gui.Visible==false and p.tabWords[1].word.TextTransparency>.98 and p.backWord.TextTransparency>.98 and p.purse.word.TextTransparency>.98,"the page's words are still there")
	assert(w.line.TextTransparency>.98 and w.redWord.TextTransparency>.98 and not w.rows[1].gui.Visible and w.at[1].linen~=nil and w.at[1].name.TextTransparency>.98)
	-- nothing of the wall is pressed under it
	for _,b in {w.button,w.spots[1],w.dyes[1].button,p.tabWords[2].button,p.backButton,p.otherButton,w.moreButton} do assert(not b.Visible,b.Name.." can be pressed under the question") end
	local before_,wall=w.item,w.wall;press("Right");press("Q");p:turn(1);p:turnTo("Hair");w:take(2);w:paint(2);w:leaf(1);run(.2);assert(w.item==before_ and w.wall==wall and p.tab=="Outfit","the wall changes under the question")
	assert(t.yesButton.Visible and t.noButton.Visible and not t.wearButton.Visible and not t.homeButton.Visible)
	-- he is on the larger poster, alive
	local r=Gui.box(w.at[0].box);assert(math.abs(r.w-470)<2 and math.abs(r.h-660)<3,"its poster is "..r.w.." by "..r.h);assert(w.him.body.alive and w.live.x>.98)
	press("B");assert(w.scene=="ask","the page's own ear is the village's: Client/HubClient");p:back();assert(w.scene=="wall" and got.back==0);run(1.2)
	assert(p.stay>.98 and p.tabWords[1].button.Visible and p.backButton.Visible and p.purse.word.TextTransparency<.02 and w.spots[1].Visible and not t.yesButton.Visible and w.at[1].name.TextTransparency<.02 and not t.cap.gui.Visible)
	r=centre(w.at[0].box);local home=W.place(W.WIDE,0,6);assert(math.abs(r.x-home[1])<1)
	w:go();run(.5);t.noButton.Activated:Fire();assert(w.scene=="wall");w:go();run(.5);press("Escape");assert(w.scene=="wall" and got.back==0);run(.6)
	press("Escape");assert(got.back==1 and not p.open,"then the page itself")
	-- what is said of it, whatever it is
	local all={}
	for _,word in Stall.WORDS do for _,poster in Stall.posters(word,nil) do for _,item in poster.items do
		local q=T.words(item,item.ryo or 0);assert(#q.cap>1 and I.spell(q.cap)==q.cap,item.id..": « "..q.cap.." »")
		assert(string.sub(q.first,1,14)=="Yours for good" and #q.kept>10 and (q.wear=="Wear it now" or q.wear=="Use it now"));assert(not string.find(q.got,"%u%u"),q.got.." is shouted")
		all[item.slot]=q
	end end end
	assert(all.aura.first=="Yours for good" and all.chakra.first=="Yours for good" and all.kunai.first=="Yours for good" and string.find(all.top.first,"^Yours for good, in %l"),all.aura.first)
	assert(all.top.wear=="Wear it now" and all.aura.wear=="Use it now" and all.kunai.kept=="It is in your pouch" and all.top.kept=="The tailor keeps it with your clothes" and all.victory.first=="Yours for good" and all.kunai.wear=="Use it now")
end)
test("the server's yes: it is asked for once, his Ryō go down, the linen crosses, he is out of the poster; worn, or kept",function()
	local p,w,got=open(1600,900)
	w:go();run(1);local t=w.till
	press("Return");press("Return");t.yesButton.Activated:Fire();assert(#got.sent==1 and got.sent[1][1]=="BuyItem" and got.sent[1][2]=="TopHaori",#got.sent.." orders")
	run(.1);assert(w.scene=="ask" and t.yes.ink.ImageTransparency>.5,"it does not show that it waits")
	-- (asked and not answered yet: neither closed nor left)
	p:back();assert(w.scene=="ask");t.noButton.Activated:Fire();assert(w.scene=="ask")
	-- a view of his profile that was on its way already is not the answer
	table.clear(sounds);p:refresh(kits(1240));assert(w.scene=="ask","an older view is taken for a no");run(.2)
	p:refresh(kits(640,{"TopHaori"}));assert(w.scene=="done" and t.pending==nil and table.find(sounds,"tie"))
	-- his purse goes down before his eyes
	run(.25);assert(p.purse.word.TextTransparency<.5 and p.purse.word.Text~="640" and p.purse.word.Text~="1,240",p.purse.word.Text);run(2);assert(p.purse.word.Text=="640" and p.purse.word.TextTransparency<.02)
	assert(t.got[1].Text=="Short Haori, sky blue" and t.got[2].Text=="The tailor keeps it with your clothes" and t.wear.word.Text=="Wear it now" and t.word.gui.Parent==t.said and t.said.Visible)
	for _,g in t.sheets do assert(g.Visible and g.BackgroundTransparency<.02) end
	assert(t.yes.ink.ImageTransparency>.98 and not t.cap.gui.Visible and t.lines[1].TextTransparency>.98 and t.before.sum.TextTransparency>.98,"the question is still there")
	-- him: out of it, in front of the linen, taller than the screen's half; he is glad of it; the poster is gone
	local stage=Gui.box(w.stage);assert(stage.h*P.WHOLE>=900*.9 and math.abs(stage.x+stage.w/2-1600*T.HIM[1])<2 and math.abs(w.stage.Rotation)<.02,"he is "..stage.h*P.WHOLE.." tall");assert(w.at[0].name.TextTransparency>.98 and w.at[0].seen<.02 and w.him.body.moves==T.WIN)
	-- his feet: under the linen's foot, on the screen's edge as it is drawn
	assert(not t.yesButton.Visible and not t.noButton.Visible and t.wearButton.Visible and t.homeButton.Visible)
	press("Return");assert(#got.sent==2 and got.sent[2][1]=="EquipItem" and got.sent[2][2]=="TopHaori" and w.scene=="wall")
	p:refresh(kits(640,{"TopHaori"},{top="TopHaori"}));run(1.5);assert(w.at[0].item.id=="TopHaori" and w.price.Text=="On you" and w.at[0].seen>.98 and not t.said.Visible and not t.sheets[1].Visible,"the receipt is still there")
	-- it kept its place on the wall while he is here; he comes back another day: with what he has, at the end
	assert(w.wall==1);p:hide()
	-- kept: back to the market, nothing more is sent
	p,w,got=open(1600,900);t=w.till;w:go();run(.5);w:go();run(.2);p:refresh(kits(640,{"TopHaori"}));run(1);t.homeButton.Activated:Fire();assert(w.scene=="wall" and #got.sent==1);run(1.2);assert(w.price.Text=="Yours" and red(w)=="Wear it");p:hide()
	-- what nobody wears stays on its poster, on the receipt too
	p,w,got=open(1600,900,{word="Weapons",look="KunaiBlack",ryo=5000});t=w.till;assert(w.item.id=="KunaiBlack");w:go();run(1);w:go();run(.2);p:refresh(kits(3500,{"KunaiBlack"}));run(1.5)
	assert(w.scene=="done" and w.at[0].seen>.98 and math.abs(centre(w.at[0].box).x-1600*T.HIM[1])<2 and t.wear.word.Text=="Use it now",tostring(w.at[0].seen));p:hide()
end)
test("the server's no: the market again, nothing lost; its silence: he is told so, asks again or goes back",function()
	local p,w,got=open(1600,900);local t=w.till
	w:go();run(1);w:go();table.clear(sounds);run(.3);p:refresh(kits(1240));assert(w.scene=="wall" and t.pending==nil and table.find(sounds,"wood"),"no is not heard");run(1);assert(w.price.Text=="600" and red(w)=="Buy it" and p.purse.word.Text=="1,240")
	w:go();run(1);w:go();assert(#got.sent==2)
	run(T.WAIT-.3);assert(#asked==0,"he is told too soon");run(.5);assert(#asked==1,"he is never told")
	local q=asked[1];assert(q.q.word=="NO ANSWER" and #q.q.lines==2 and string.find(q.q.lines[1],"Nothing was paid",1,true) and q.q.page==true and q.q.alive())
	-- (over it, the page hears nothing)
	press("Return");p:back();press("Q");assert(#got.sent==2 and w.scene=="ask","the page is pressed under the question")
	Ask.q=nil;q.acts.yes();assert(#got.sent==3 and t.pending~=nil);run(T.WAIT+.2);assert(#asked==2);Ask.q=nil;asked[2].acts.no();assert(w.scene=="wall" and t.pending==nil);run(1);assert(not asked[2].q.alive())
	-- the answer that comes after all: the wall simply shows it
	p:refresh(kits(640,{"TopHaori"}));run(1);assert(w.scene=="wall" and w.price.Text=="Yours");p:hide()
	-- he leaves the page while it is asked: nothing is told to him later, and the next time it is a market
	p,w,got=open(1600,900);w:go();run(.5);w:go();run(.1);p:hide();assert(w.till.ask.x==0 and w.till.done.x==0 and w.scene=="wall");run(T.WAIT+1);assert(#asked==0);p:show(kits(640,{"TopHaori"}),"Outfit");run(1.5);assert(w.scene=="wall" and p.stay>.98 and p.tabWords[1].button.Visible and p.purse.word.TextTransparency<.02 and w.at[0].seen>.98);p:hide()
	-- the question cannot be shown (another one is there): the market, not a page that waits for ever
	local show=Ask.show;Ask.show=function() return false end
	p,w,got=open(1600,900);w:go();run(.5);w:go();run(T.WAIT+.3);assert(w.scene=="wall");Ask.show=show;p:hide()
end)

-- ------------------------------------------------------------------ keys, pad
test("keys and pad: arrows along the wall, Enter, the letters of what is in his hand; where a pad starts in each of the three",function()
	local p,w,got=open(1600,900,{word="Outfit"})
	assert(w.redKey.text.Text=="Enter" and p.backKey.text.Text=="B" and p.otherKey.text.Text=="Q")
	local first=w.item;press("Right");run(.4);assert(w.hand==1 and w.item~=first);press("Right");run(.4);assert(w.hand==2);press("Down");run(.4);assert(w.hand==5);press("Left");run(.4);assert(w.hand==4);press("Left");run(.4);assert(w.hand==4,"it leaves the wall");press("Up");run(.4);assert(w.hand==1)
	press("Right",true);run(.2);assert(w.hand==1,"typed in the chat");p:hide()
	p,w,got=open(1600,900,{hand="pad"})
	assert(w.redKey.text.Text==Controls.face("A") and p.backKey.text.Text==Controls.face("B") and p.otherKey.text.Text==Controls.face("Y"))
	assert(p:first()==w.button);press("ButtonY");run(1);assert(w.wall==2);w:leaf(-1);run(1)
	-- a pad goes from poster to poster: the one it stands on comes to him
	w.spots[3].SelectionGained:Fire();run(.4);assert(w.hand==3)
	w:go();run(1);assert(p:first()==w.till.yesButton and w.till.yesKey.text.Text==Controls.face("A") and w.till.noKey.text.Text==Controls.face("B"))
	w.spots[2].SelectionGained:Fire();run(.2);assert(w.hand==3)
	w:go();run(.2);p:refresh(kits(640,{w.item.id}));run(1);assert(p:first()==w.till.wearButton);p:hide()
	-- nothing to do on the red: it starts on the wall
	p,w=open(1600,900,{hand="pad",ryo=0});assert(p:first()==w.spots[1]);p:turn(1);run(1);assert(p.tab=="Hair");p:turn(-1);p:turn(-1);run(1);assert(p.tab=="Frames");p:hide()
	-- the mouse over one: it lifts, and comes down again
	p,w=open(1600,900);local q=w.at[3];local y,s=q.box.Position.Y.Offset,q.scale.Scale
	w.spots[3].MouseEnter:Fire();run(.8);assert(q.scale.Scale>s*1.03 and q.box.Position.Y.Offset<y-3);w.spots[3].MouseLeave:Fire();run(.8);assert(math.abs(q.scale.Scale-s)<.002 and math.abs(q.box.Position.Y.Offset-y)<.6);p:hide()
end)

-- ------------------------------------------------------------------ windows
local WINDOWS={{1600,900,0},{800,600,140},{1280,720,162},{1920,1080,162},{2560,1080,162},{1292,860,162},{1024,768,140},{1194,834,140},{844,390,0},{844,390,104},{932,430,104},{667,375,104},{568,320,104}}
test("at every window, every wall: all inside, apart, readable, under a thumb",function()
	for _,s in WINDOWS do
		bar=s[3]
		local p,w=open(s[1],s[2],{ryo=1240,owned={"TopHaori","HairBowl"}})
		local where=s[1].."x"..s[2]
		assert((w.M==W.PHONE)==(s[2]<560))
		for _,word in Stall.WORDS do
			p:turnTo(word.id);run(1.2)
			for wall=1,#w.walls do
				if wall>1 then w:second();run(1.1) end
				local at=where.." "..word.id.." "..wall
				local boxes={}
				local function add(what,t) if seen(t,p.root) and t.Text~="" and t.TextTransparency<.6 then local q=text(t);assert(t.TextSize>=13,at..": « "..what.." » is "..t.TextSize);table.insert(boxes,{what,q.x,q.y+q.h*.14,q.x+q.w,q.y+q.h*.9}) end end
				local function box(what,o,slack) if seen(o,p.root) then local b=Gui.box(o);local k=slack or 0;table.insert(boxes,{what,b.x+k,b.y+k,b.x+b.w-k,b.y+b.h-k}) end end
				for _,q in p.tabWords do add(q.word.Text,q.word) end
				add("purse",p.purse.word);box("purse's coin",p.purse.coin);add("back",p.backWord);add("other",p.otherWord);box("B",p.backKey.cap);box("Q",p.otherKey.cap);box("disc",p.backDisc)
				add("line",w.line);add("price",w.price);box("coin",w.coin);add("sub",w.sub);add("red word",w.redWord);box("Enter",w.redKey.cap);add("more",w.more)
				for i,q in w.dyes do box("dye "..i,q.ring) end
				if not p.unnamed then local b=Gui.box(p.name.gui);table.insert(boxes,{"title",b.x,b.y+2,b.x+p.name.width,b.y+p.name.cap}) end
				for i,q in w.rows do if q.on then table.insert(boxes,{"name "..i,q.home.X,q.home.Y+q.cap*.08,q.home.X+q.width,q.home.Y+q.cap*.96}) end end
				for k,b in boxes do
					assert(b[2]>=0 and b[4]<=s[1]+.5 and b[3]>=0 and b[5]<=s[2]+.5,string.format("%s: « %s » leaves the screen (%.0f %.0f %.0f %.0f)",at,b[1],b[2],b[3],b[4],b[5]))
					for j=k+1,#boxes do local n=boxes[j]
						-- (what stands on the red, what is in a key)
						assert(b[4]<=n[2]+.5 or n[4]<=b[2]+.5 or b[5]<=n[3]+.5 or n[5]<=b[3]+.5,string.format("%s: « %s » (%.0f %.0f %.0f %.0f) on « %s » (%.0f %.0f %.0f %.0f)",at,b[1],b[2],b[3],b[4],b[5],n[1],n[2],n[3],n[4],n[5]))
					end
				end
				-- the posters: on the screen, not on what is said of the one before him, their two lines on their linen
				local right=0;for _,b in boxes do if b[1]=="line" or b[1]=="price" or b[1]=="sub" or string.sub(b[1],1,5)=="name " then right=math.max(right,b[4]) end end
				for k=0,#w.M.tilts do local q=w.at[k];if q and q.poster then
					local b=Gui.box(q.box)
					assert(b.x>=-2 and b.y>=-2 and b.x+b.w<=s[1]+2 and b.y+b.h<=s[2]+6,string.format("%s: poster %d leaves the screen (%.0f %.0f %.0f %.0f)",at,k,b.x,b.y,b.x+b.w,b.y+b.h))
					if k>0 then
						assert(b.x>=right-6,string.format("%s: poster %d begins at %.0f, what is said ends at %.0f",at,k,b.x,right))
						for _,t in {q.name,q.price} do local r=text(t);assert(t.TextSize>=13 and r.x>=b.x-1 and r.x+r.w<=b.x+b.w+1 and r.y+r.h<=b.y+b.h+1,string.format("%s: « %s » (%d) is wider than its poster: %.0f to %.0f, it is %.0f to %.0f",at,t.Text,t.TextSize,r.x,r.x+r.w,b.x,b.x+b.w)) end
						local n,r=text(q.name),text(q.price);assert(n.y+n.h*.8<=r.y+r.h*.2,at..": its price is on its name")
						assert(w.spots[k].AbsoluteSize.X>=44 and w.spots[k].AbsoluteSize.Y>=44)
					end
				end end
				for _,b in {w.button,p.backButton,w.moreButton,p.otherButton,p.tabWords[1].button,p.tabWords[7].button} do if b.Visible then assert(b.AbsoluteSize.X>=40 and b.AbsoluteSize.Y>=44,at..": "..b.Name.." is "..tostring(b.AbsoluteSize)) end end
				for i,q in w.dyes do if q.button.Visible then assert(q.button.AbsoluteSize.X>=40*math.min(1,p.L.u) and q.button.AbsoluteSize.Y>=44,at..": dye "..i.." "..tostring(q.button.AbsoluteSize)) end end
			end
		end
		p:hide()
	end
	bar=0
end)
test("a name longer than its poster is written smaller; a price and its coin are in the middle of it",function()
	local item=Shop.item("TopMeshShirt");local was=item.name
	item.name="THE VERY LONG MESH SHIRT OF THE VILLAGE"
	local ok,err=pcall(function()
		for _,s in {{1600,900},{844,390}} do
			local p,w=open(s[1],s[2],{word="Outfit"});local found=nil
			for k=1,#w.M.tilts do local q=w.at[k];if q.poster then
				local b=Gui.box(q.box)
				if q.item==item then found=q;local r=text(q.name);assert(r.x>=b.x-(if s[2]<560 then 60 else 0) and (s[2]<560 or r.x+r.w<=b.x+b.w) and q.name.TextSize<=w.at[if k==1 then 2 else 1].name.TextSize,"« "..q.name.Text.." » is "..r.w.." long on "..b.w) end
				local r,c=text(q.price),Gui.box(q.coin);local mid=(c.x+r.x+r.w)/2;assert(c.x+c.w<=r.x+1,"its coin is on its price");assert(math.abs(mid-b.x-b.w/2)<=3,string.format("its price is at %.1f, its middle at %.1f",mid,b.x+b.w/2))
			end end
			assert(found)
			-- (what a line measures is true a frame after it is written: laid again then)
			local q=w.at[2];local words=q.name.Text;q.name.Text="Mesh";run(.1);assert(q.name.Text==words,"it is never measured again");p:hide()
		end
	end)
	item.name=was;assert(ok,err)
end)
test("his purse opens the shop on its Ryō, from any window; not while a question is asked",function()
	for _,s in {{1600,900},{1920,1080},{1024,768},{1280,720},{844,390},{932,430},{667,375},{568,320}} do for _,sum in {0,1240,98765432} do
		clear();hand(if s[2]<560 then "touch" else "keys");local opened=0
		local k=kits();k.ryo=sum
		local p=M.new(window(s[1],s[2]),nil,{purse=function() opened+=1 end});p:show(k);run(1.2)
		local b=Gui.box(p.purse.button);local at=s[1].."x"..s[2]..", "..sum
		assert(b.w>=44 and b.h>=43.5 and b.y>=0 and b.x+b.w<=s[1]+1,at..": "..b.x.." "..b.y.." "..b.w.." "..b.h)
		local w=p.purse.word;assert(b.x<=p.purse.coin.AbsolutePosition.X and b.x+b.w>=w.AbsolutePosition.X+w.TextBounds.X-1,at..": it does not cover what is written")
		for _,q in p.tabWords do local a=Gui.box(q.button);assert(a.x+a.w<=b.x+2.5 or a.y+a.h<=b.y+2.5,at..": « "..q.word.Text.." » is under his purse") end
		w=p.purse.button;w.Activated:Fire();assert(opened==1,at)
		p:hush(true);run(.1);assert(not w.Visible);w.Activated:Fire();assert(opened==1,"over a question");p:hush(false);p:hide()
	end end
	-- (the shop has it on its own page: no purse to press there)
	clear();hand("keys");local p=M.new(window(1600,900),nil,{});p:show(kits());run(.6);assert(not p.purse.button.Visible);p:hide()
end)
test("at every window, the question and the receipt, with the longest of names and the largest of sums: inside, apart, readable",function()
	-- the ones whose words are the longest
	local long={TopHaori=true}
	do
		local best={}
		for _,word in Stall.WORDS do for _,poster in Stall.posters(word,nil) do for _,item in poster.items do local q=T.words(item,item.ryo or 0);for _,k in {"cap","first","got","kept"} do if #q[k]>#(best[k] and best[k][2] or "") then best[k]={item.id,q[k]} end end end end end
		for _,b in best do long[b[1]]=true end
	end
	for _,s in WINDOWS do
		bar=s[3]
		for id in long do
			local item=Shop.item(id)
			for _,ryo in {(item.ryo or 0),1234567} do
				-- (and what stands on the two reds, longer than anything it says today)
				local words=T.words
				if ryo==1234567 and id=="TopHaori" then T.words=function(...) local q=words(...);q.yes="Buy it for 1,234,567 Ryō now";q.wear="Wear it now, in the street";return q end end
				local p,w=open(s[1],s[2],{word=Stall.wordOf(item.slot),look=id,ryo=ryo})
				assert(w.item.id==id,id.." is not before him")
				local where=s[1].."x"..s[2].." "..id.." "..ryo
				local t=w.till
				w:go();run(1.4)
				local function check(what,words,more)
					local boxes={}
					for name,o in words do if seen(o,p.root) and o.TextTransparency<.6 and o.Text~="" then local q=text(o);assert(o.TextSize>=13,where..": « "..name.." » is "..o.TextSize);table.insert(boxes,{name,q.x,q.y+q.h*.14,q.x+q.w,q.y+q.h*.9}) end end
					for _,b in more do table.insert(boxes,b) end
					for k,b in boxes do
						assert(b[2]>=0 and b[4]<=s[1]+.5 and b[3]>=0 and b[5]<=s[2]+.5,string.format("%s, %s: « %s » leaves the screen (%.0f %.0f %.0f %.0f)",where,what,b[1],b[2],b[3],b[4],b[5]))
						for j=k+1,#boxes do local n=boxes[j];assert(b[4]<=n[2]+.5 or n[4]<=b[2]+.5 or b[5]<=n[3]+.5 or n[5]<=b[3]+.5,string.format("%s, %s: « %s » (%.0f %.0f %.0f %.0f) on « %s » (%.0f %.0f %.0f %.0f)",where,what,b[1],b[2],b[3],b[4],b[5],n[1],n[2],n[3],n[4],n[5])) end
					end
				end
				local function box(name,o) local b=Gui.box(o);return {name,b.x,b.y,b.x+b.w,b.y+b.h} end
				local more={{"cap",t.capAt.X,t.capAt.Y,t.capAt.X+t.cap.width,t.capAt.Y+t.cap.cap}}
				for name,k in {["yes key"]=t.yesKey,["no key"]=t.noKey} do if k.cap.Visible then table.insert(more,box(name,k.cap)) end end
				table.insert(more,box("coin",t.before.coin));table.insert(more,box("coin after",t.after.coin));table.insert(more,box("what goes",t.part))
				-- (the red's own ink: « Not now » is not written on it)
				local ink=Gui.box(t.yes.ink);local no=text(t.no);assert(no.x>=ink.x+ink.w*.93 or no.y>=ink.y+ink.h-2,where..": « Not now » is on the red")
				check("the question",{first=t.lines[1],second=t.lines[2],before=t.before.word,sum=t.before.sum,after=t.after.word,rest=t.after.sum,yes=t.yes.word,no=t.no},more)
				local poster=Gui.box(w.at[0].box);assert(poster.x>=-4 and poster.y>=-4 and poster.y+poster.h<=s[2]+4 and poster.x+poster.w<=math.min(t.capAt.X,t.lines[1].AbsolutePosition.X)+8,where..": its poster ends at "..poster.x+poster.w)
				for _,b in {t.yesButton,t.noButton} do assert(b.AbsoluteSize.X>=44 and b.AbsoluteSize.Y>=44) end
				local a,b=Gui.box(t.yesButton),Gui.box(t.noButton);assert(a.x+a.w<=b.x+.5 or b.x+b.w<=a.x+.5 or a.y+a.h<=b.y+.5 or b.y+b.h<=a.y+.5,where..": yes and no are one on the other")
				w:go();run(.2);p:refresh(kits(ryo-(item.ryo or 0),{id}));run(1.6);assert(w.scene=="done")
				more={}
				if t.wearKey.cap.Visible then table.insert(more,box("wear key",t.wearKey.cap)) end
				table.insert(more,box("purse's coin",p.purse.coin))
				ink=Gui.box(t.wear.ink);local home=text(t.home);assert(home.x>=ink.x+ink.w*.93,where..": the way back is on the red")
				check("the receipt",{wear=t.wear.word,home=t.home,purse=p.purse.word},more)
				-- what is on the linen leans with it: under one another, none on him, all on the linen
				local big=t.word.width;assert(t.said.AbsolutePosition.X+big*math.cos(math.rad(T.LEAN))<=s[1]*.62,where..": what is written goes on him")
				for i,o in t.got do assert(o.TextSize>=13 and o.TextBounds.X<=s[1]*.42+1,where..": line "..i.." is "..o.TextBounds.X.." long at "..o.TextSize) end
				assert(t.got[1].AbsolutePosition.Y>=t.said.AbsolutePosition.Y+t.word.cap*.5 and t.got[2].AbsolutePosition.Y>=t.got[1].AbsolutePosition.Y+t.got[1].TextSize*.7)
				for _,g in {t.wearButton,t.homeButton} do assert(g.AbsoluteSize.X>=44 and g.AbsoluteSize.Y>=44) end
				p:hide();T.words=words
			end
		end
	end
	bar=0
end)
test("turned on its side or made small while it is open: its other places, the same poster's wall; Roblox's own buttons move its words",function()
	local p,w=open(1600,900);assert(#w.M.tilts==6)
	Gui.view={X=844,Y=390};lens.ViewportSize=roblox.Vector2.new(844,390);run(1.5);assert(w.M==W.PHONE and w.at[5].box.Visible==false and w.at[6].box.Visible==false and not w.spots[5].Visible,"posters of the computer are left on a phone")
	Gui.view={X=1600,Y=900};lens.ViewportSize=roblox.Vector2.new(1600,900);run(1.5);assert(w.M==W.WIDE and w.at[6].box.Visible);p:hide()
	bar=162;p=open(1280,720);local x=p.name.gui.Position.X.Offset;assert(x>=162+10 or p.name.gui.Position.Y.Offset>=58,"its name is under Roblox's buttons");p:hide()
	-- no room for its name between them and his purse: the words take its place, the last one ends before the purse
	bar=104;p=open(667,375);assert(p.unnamed and not p.name.gui.Visible);local l=p.tabWords[7].word;assert(text(l).x+text(l).w<=Gui.box(p.purse.coin).x-2);p:hide();bar=0
end)

-- ------------------------------------------------------------------ at rest, and again
test("still, a frame writes nothing but him; opened again it makes nothing more; reduced motion: all at once",function()
	local p,w=open(1600,900);run(1.5)
	local one=roblox.UDim2.fromOffset(1,1)
	local posed={};for _,b in bodies do if b.alive then posed[b]=b.posed end end
	w.line.TextTransparency=.5;w.price.Position=one;w.at[2].box.Size=one;w.at[0].wash.Size=one;w.marks[1].Size=one;p.purse.word.TextTransparency=.5;w.stage.Position=one;w.dyes[1].ring.Size=one
	run(1)
	assert(w.line.TextTransparency==.5 and w.price.Position==one and w.at[2].box.Size==one and w.at[0].wash.Size==one and w.marks[1].Size==one and p.purse.word.TextTransparency==.5 and w.stage.Position==one and w.dyes[1].ring.Size==one,"it writes the same thing again every frame")
	press("Right");run(1.5);w:go();run(2);w.till.lines[1].TextTransparency=.5;w.till.brush.ImageTransparency=.3;w.till.part.Size=one;run(1);assert(w.till.lines[1].TextTransparency==.5 and w.till.brush.ImageTransparency==.3 and w.till.part.Size==one,"the question is written again every frame");p:back();run(1.5);press("Left");run(1.5)
	posed={};for _,b in bodies do if b.alive then posed[b]=b.posed end end;run(1)
	-- (on the wall they are pictures; only the one before him goes on)
	for b,n in posed do if b==w.him.body then assert(b.posed>=n+55) else assert(b.posed==n,"a picture on the wall is drawn again and again") end end
	local asks=looks;run(1);assert(looks==asks,"his clothes are asked for every frame")
	press("Right");run(1);assert(w.price.Position~=one and w.stage.Position~=one)
	local function count() local n=0;local function all(o) for _,c in o:GetChildren() do n+=1;all(c) end end;all(p.root);all(p.ground);return n end
	p:hide();p:show(kits(),"Outfit");run(2);local n=count()
	for _=1,5 do w:second();run(.7);p:hide();run(.1);p:show(kits(),"Outfit");run(2) end
	assert(count()<=n+6,"it grows: "..n.." then "..count())
	-- all the words, there and back: no more posters than places
	for _,word in Stall.WORDS do p:turnTo(word.id);run(1) end;p:turnTo("Outfit");run(2);assert(count()<=n+12,"it grows with its words: "..n.." then "..count());p:hide()
	-- the blur of the street is its own, and leaves with it
	local blur=p.blur;assert(blur and blur.Parent==lighting and blur.Enabled==false);p:show(kits());run(1);assert(blur.Enabled and blur.Size>=M.BLUR-.1);p:hide();assert(not blur.Enabled)
	player.GetAttribute=function(_,k) return if k=="NinjaReducedMotion" then true else nil end
	clear();hand("keys");p=M.new(window(1600,900),nil,{});p:show(kits(),nil,"TopHaori");run(2/60);w=p.part
	assert(w.line.TextTransparency<.01 and w.red.ImageTransparency<.01 and p.name.gui.Visible and w.at[3].seen>.99 and p.purse.word.TextTransparency<.01,"it comes in steps")
	run(1.5);assert(w.him.body.t==99,"he moves");w:take(3);run(1/60);local r=W.place(W.WIDE,0,6);assert(math.abs(centre(w.at[0].box).x-r[1])<1,"it flies")
	w:go();run(2/60);assert(w.till.ask.x==1 and w.till.lines[1].TextTransparency<.01);w:go();run(.2);p:refresh(kits(640,{w.item.id}));run(2/60);assert(w.till.done.x==1 and p.purse.word.Text=="640" and w.till.got[1].TextTransparency<.01)
	p:hide();player.GetAttribute=function() return nil end
end)

-- ------------------------------------------------------------------ pure
test("a name on the left: the rows that let it be the largest, never more than it has words; a sum with its commas",function()
	local wide=function(t) return #t*.6 end
	local rows,z=W.named("SHORT HAORI",60,284,3,wide);assert(#rows==2 and rows[1]=="SHORT" and rows[2]=="HAORI" and z==60)
	rows,z=W.named("HAKAMA",60,284,3,wide);assert(#rows==1 and z==60)
	rows=W.named("NOT EVEN TIRED",60,200,3,wide);assert(#rows==3);rows=W.named("NOT EVEN TIRED",60,200,2,wide);assert(#rows==2 and table.concat(rows," ")=="NOT EVEN TIRED")
	rows,z=W.named("RESPIRATORSSSSSSSSSSS",60,200,3,wide);assert(#rows==1 and math.abs(z*21*.6-200)<.01)
	rows=W.named("A B",60,284,3,wide);assert(#rows==1,"two rows for nothing")
	local best,least=K.split("THE LONG COAT OF RAIN",2,wide);assert(best and #best==2 and math.abs(least-#"THE LONG COAT"*.6)<.01 or best[1]=="THE LONG",best[1])
	assert(K.split("ONE",2,wide)==nil)
	assert(M.amount(0)=="0" and M.amount(640)=="640" and M.amount(1240)=="1,240" and M.amount(1234567)=="1,234,567" and M.amount(nil)=="0" and M.amount(999.6)=="1,000")
	assert(M.rolled(1240,640,0)==1240 and M.rolled(1240,640,M.ROLL)==640 and M.rolled(1240,640,99)==640);local l=1241;for i=0,10 do local v=M.rolled(1240,640,M.ROLL*i/10);assert(v<=l and v>=640);l=v end
	-- the breath of ink: the thing's own colour, paler; what has none, or is grey, has the page's
	assert(P.pale(nil)==P.PLAIN and P.pale({240,240,242})==P.PLAIN and P.pale({12,12,16})==P.PLAIN);local h,s=P.pale({220,60,40}):ToHSV();assert((h<.06 or h>.96) and s<.4)
end)
test("a gesture's picture: the side where his face is seen; further back when he is wider than the linen, never under his ground",function()
	-- (real functions: Client/FightBody, B.wide; Client/Dressing, D.best)
	local half=math.tan(math.rad(Body.FOV)/2)
	local cam=lookAt(V3(0,0,-20),V3(0,0,0))
	local function seenAt(c,pt) local q=c:PointToObjectSpace(pt);return q.X/-q.Z/half,q.Y/-q.Z/half end
	local ground=-2*Body.GROUND
	assert(math.abs(Body.GROUND-(Cast.SOLE-.5))<.001,"the ground is not where he stands")
	-- he fits: the lens does not move
	local thin={V3(-1,-2.5,0),V3(1,2,0)};assert(Body.wide(cam,thin,.7)==cam)
	-- too wide, and to one side: between the two edges, his ground where it was
	for _,q in {{V3(-1,-2,0),V3(5,.5,0)},{V3(-4,-2.6,.4),V3(4,-1,-.4)},{V3(-6,-1,0),V3(1,1,0)}} do
		local c=Body.wide(cam,q,.7)
		local lo,hi,low=math.huge,-math.huge,math.huge;for _,pt in q do local x,y=seenAt(c,pt);lo=math.min(lo,x);hi=math.max(hi,x);low=math.min(low,y) end
		assert(lo>=-.73 and hi<=.73 and math.abs(lo+hi)<.05,string.format("%.2f to %.2f",lo,hi))
		local first=math.huge;for _,pt in q do local _,y=seenAt(cam,pt);first=math.min(first,y) end
		assert(math.abs(low-math.max(first,ground))<.03,string.format("his ground was at %.2f and is at %.2f",first,low))
		assert((c.Position-cam.Position).Magnitude>.1 and math.abs(c.LookVector.Z-cam.LookVector.Z)<.001,"the lens turns")
	end
	-- lower than the ground (his hands before him): lifted to it
	local c=Body.wide(cam,{V3(-5,-3.4,-1),V3(5,0,0)},.7);local _,y=seenAt(c,V3(-5,-3.4,-1));assert(math.abs(y-ground)<.03,"his hands are at "..y)
	assert(Body.wide(cam,{},.7)==cam)
	-- where his face is, in every gesture that is sold (a jointed stand-in of him, the real clips)
	local sides={};for _,a in Dressing.ROUND do sides[a]=true end;for _,a in Dressing.SIDES do assert(sides[a],a.." is not looked at") end
	local m=Gui.new("Model");local parts={}
	local function part(name,size) local p=Gui.new("Part",m);p.Name=name;p.Size=V3(table.unpack(size));p.CFrame=CF.new();parts[name]=p end
	local function joint(name,a,b,c0,c1) local j=Gui.new("Motor6D",parts[b]);j.Name=name;j.Part0=parts[a];j.Part1=parts[b];j.C0=CF.new(table.unpack(c0));j.C1=CF.new(table.unpack(c1)) end
	part("HumanoidRootPart",{2,2,1});part("LowerTorso",{2,.4,1});part("UpperTorso",{2,1.6,1});part("Head",{1.2,1.2,1.2})
	for _,s in {"Left","Right"} do part(s.."UpperArm",{1,1.17,1});part(s.."LowerArm",{1,1.05,1});part(s.."Hand",{1,.3,1});part(s.."UpperLeg",{1,1.22,1});part(s.."LowerLeg",{1,1.19,1});part(s.."Foot",{1,.3,1}) end
	joint("Root","HumanoidRootPart","LowerTorso",{0,-1,0},{0,-.2,0});joint("Waist","LowerTorso","UpperTorso",{0,.2,0},{0,-.8,0});joint("Neck","UpperTorso","Head",{0,.8,0},{0,-.6,0})
	for _,e in {{"Left",-1},{"Right",1}} do local s,k=e[1],e[2]
		joint(s.."Shoulder","UpperTorso",s.."UpperArm",{k,.563,0},{-.5*k,.394,0});joint(s.."Elbow",s.."UpperArm",s.."LowerArm",{0,-.334,0},{0,.259,0});joint(s.."Wrist",s.."LowerArm",s.."Hand",{0,-.501,0},{0,.125,0})
		joint(s.."Hip","LowerTorso",s.."UpperLeg",{.5*k,-.2,0},{0,.421,0});joint(s.."Knee",s.."UpperLeg",s.."LowerLeg",{0,-.401,0},{0,.379,0});joint(s.."Ankle",s.."LowerLeg",s.."Foot",{0,-.547,0},{0,.101,0})
	end
	local Move=H.load("Client/MovePreview")
	local f={model=m,root=parts.HumanoidRootPart,home=CF.new(),order=Move.links(m)}
	local n=0
	for _,item in Shop.Items do if item.clip and item.ryo then
		local best=Dressing.best(m,item.clip,true);n+=1
		local pose={};for name,cf in Move.Authored.sample(item.clip,best.at) do pose[Move.NAME[name] or name]=if name=="Root" then cf.Rotation else cf end
		Move.place(f,pose)
		local seen_=-(roblox.CFrame.Angles(0,math.rad(best.turn),0)*parts.Head.CFrame.LookVector).Z
		assert(seen_>(if Dressing.SIDE[item.clip] then .1 else .3),string.format("%s: his face is seen at %.2f from %d",item.id,seen_,best.turn))
		Move.place(f,{})
	end end
	assert(n>=11,n.." gestures");assert(math.abs(Dressing.best(m,"Victory.NotTired",true).turn)==82,"he turns his back, and is seen from behind")
	-- (the lens goes round him: the other way than he is turned)
	P.shots={};local shot=P.shot(m,"Victory.NotTired");assert(shot.turn==-Dressing.best(m,"Victory.NotTired",true).turn and P.shot(m,"Victory.NotTired")==shot)
end)

-- ------------------------------------------------------------------ who holds it
test("behind the switch: the counter opens this page for the market and its own card for Robux; off, the card he knew",function()
	local UI=H.load("Client/UI")
	local Panel=H.load("Client/ShopPanel")
	for _,t in Shop.Tabs do assert(Panel.WORD[t.name]==t.id) end
	for _,w in Stall.WORDS do local found=false;for _,t in Shop.Tabs do if t.id==w.id then found=true end end;assert(found,w.id.." is no tab of the counter") end
	clear();hand("keys")
	local sent={}
	local gui=window(1600,900)
	local panel=Panel.new(UI.kit,gui,function(a,p) table.insert(sent,{a,p.item}) end)
	assert(panel.market==nil and not panel:shown())
	panel:show(kits(),"HAIR","market","HairBowl");run(1.5)
	local page=panel.market;assert(page and page:shown() and panel:shown() and not panel.root.Visible and page.tab=="Hair" and page.part.item.id=="HairBowl")
	page.part:go();run(.6);page.part:go();assert(#sent==1 and sent[1][1]=="BuyItem" and sent[1][2]=="HairBowl")
	run(.2);panel:refresh(kits(540,{"HairBowl"}));assert(page.part.scene=="done","the counter does not tell the page what comes from the server")
	-- a pad's B: the receipt first, then the market
	press("ButtonB");assert(page.part.scene=="wall" and panel:shown());run(.5);press("ButtonB");assert(not panel:shown() and not page.open)
	panel:show(kits(),"AURAS","market");run(1);panel:turn(1);assert(page.tab=="Weapons");panel:turn(-1)
	-- the Robux shop: another page (tests/ShopInk), the market is shut; never the two at once
	panel:show(kits(),nil,"shop");assert(not panel.root.Visible and not page.open and panel.shop:shown() and panel:shown());panel:show(kits(),nil,"market");assert(not panel.root.Visible and page.open and not panel.shop:shown());panel:hide();assert(not panel:shown() and not page.open)
	-- off: the card he knew
	Config.UI4=false
	-- (F3, where he compares: the same counter, its old card again)
	panel:show(kits(),"OUTFIT","market");assert(panel.root.Visible and not page.open,"the new page stays on with his screens off");panel:hide()
	local ok,err=pcall(function() local old=Panel.new(UI.kit,window(1600,900),function() end);old:show(kits(),"OUTFIT","market");assert(old.root.Visible and not old.market and old:shown());old:back();assert(not old:shown()) end)
	Config.UI4=true;assert(ok,err)
	-- who asks for it: the merchant and « You can buy… » (which names the look)
	local hub=fs.readFile("src/Client/HubClient.luau")
	assert(string.find(hub,"self:openMarket(news and news.slot and require(Shared.Shop).tabOf(news.slot),news and news.id)",1,true) and string.find(hub,'self.ui.shopPanel:show(self.kits,tab or "OUTFIT","market",look)',1,true))
	assert(string.find(hub,"if market then market:back() return true end",1,true))
	local main=(fs.readFile("src/Client/Main.client.luau")..fs.readFile("src/Client/PadPages.luau"));assert(string.find(main,"ui.shopPanel.market:first()",1,true),"a pad has nowhere to start")
	local Skin=H.load("Client/InkSkin");assert(Skin.OWN.MarketPage and Skin.OWN.MarketPageGround,"the old skin is laid over it")
end)
assert(next(Gui.refused)==nil,"a property Roblox does not have was written")
-- (01/01/2027, seen in Studio: « You » on the tournament's table, after a match, was a drawn face with no head)
test("himself on a page: his body; where he has none, or a master's in a match he watches, the last of his own",function()
	local was=player.Character
	local function his(name,avatar)
		local head={Name="Head",LocalTransparencyModifier=1,IsA=function(_,q) return q=="BasePart" end}
		local m={Name=name,Archivable=false,FindFirstChild=function(_,k) return if k=="Head" then head else nil end,
			GetAttribute=function(_,k) return if k=="Avatar" then avatar else nil end,GetDescendants=function() return {head} end,Destroy=function(s) s.gone=true end}
		m.Clone=function(s) assert(s.Archivable,"Roblox copies nothing of him");local c=his("a copy of "..name,avatar);c.head=c:GetDescendants()[1];return c end
		return m
	end
	Cast.double,Cast.doubleOf=nil,nil
	player.Character=nil;assert(Cast.mine()==nil,"somebody, and he has never been seen")
	local street=his("ForgeStudio");player.Character=street
	assert(Cast.mine()==street and street.Archivable==false,"his own body, and not that one")
	local copy=Cast.double
	assert(copy and copy.Name=="a copy of ForgeStudio" and copy.head.LocalTransparencyModifier==0 and Cast.mine()==street and Cast.double==copy,"a copy at every look, or one that cannot be seen")
	player.Character=nil;assert(Cast.mine()==copy,"nobody between two matches")
	player.Character={Name="PlayerFighter",FindFirstChild=function() return nil end};assert(Cast.mine()==copy,"a body that is gone: a face without a head")
	player.Character=his("PlayerFighter");assert(Cast.mine()==copy,"the master of a match he watches, for himself")
	local fighter=his("PlayerFighter",1);player.Character=fighter
	assert(Cast.mine()==fighter and Cast.double~=copy and copy.gone,"his own, in his duel")
	player.Character=was;Cast.double,Cast.doubleOf=nil,nil
end)
print("PASS "..passed.." checks of the market in the street")
