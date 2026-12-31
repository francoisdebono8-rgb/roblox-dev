-- (DEV 27/12, the DESIGN's V8) The shop, for Robux (Client/ShopInk, ShopPurses, ShopGoods, RobuxPrice), held by Client/ShopPanel: made
-- for real on stand-in screen objects (tools/ui/gui), the purses laid beside the mock-ups' own measures (mesures.json: boutique and
-- its phone); then what hangs on its walls, what is said of each fighter, each outfit, each pass, on sale or not, whose it is, what
-- the red asks for, a price read on Roblox's side and never written here, a code typed, keys, pad and finger, every window.
-- The wall itself is the market's: tests/MarketInk. How it looks: tools/ui/dessine.py boutique@1600x900 (ND_UI_MOT, ND_UI_CAS), and Studio.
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
local M=H.load("Client/MarketInk")
local S=H.load("Client/ShopInk")
local G=H.load("Client/ShopGoods")
local Q=H.load("Client/ShopPurses")
local Price=H.load("Client/RobuxPrice")
local Panel=H.load("Client/ShopPanel")
local UI=H.load("Client/UI")
local Masters=H.load("Shared/Masters")
local Ranked=H.load("Shared/Ranked")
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


-- (what is asked of Roblox is answered at once; the pictures are not read here, as in the other tests)
env.task=setmetatable({spawn=function(fn,...) if string.find(debug.info(2,"s") or "","RobuxPrice",1,true) then fn(...) end end,defer=function() end,delay=function() end},{__index=env.task})
-- the eight, where they stand in the village
local village,masters=Gui.new("Folder"),Gui.new("Folder");village.Name="NinjaDuelHub";masters.Name="Masters";masters.Parent=village
for i,id in Masters.Kits do local m=person();m.Name=id;m.Parent=masters end
env.workspace.FindFirstChild=function(_,n) return if n=="NinjaDuelHub" then village else nil end
-- What is on sale: every offer, a product each (`sell(true)`), or nothing, as today.
-- (31/12) With nothing on sale the walls hang everything all the same, « Not on sale yet », only when Config.Shop.Unsold says so; the
-- game as it is shows nothing that has no product: its own test, further down.
Config.Shop.Unsold=true
local EVERY={}
local function sell(on)
	local n=1000
	table.clear(market.prices);table.clear(market.asked);table.clear(EVERY)
	table.clear(Price.known);table.clear(Price.asked);table.clear(Price.missed)
	local function put(t,k,name) n+=1;t[k]=if on then n else 0;if on then market.prices[n]=n-900;EVERY[name]=n end end
	local names={};for k in Config.Shop.Products do table.insert(names,k) end;table.sort(names)
	for _,k in names do put(Config.Shop.Products,k,k) end
	for i,p in Config.Shop.RyoPacks do put(p,"product","Ryo"..i) end
	put(Config.Shop.Passes,"VIP","VIP");put(Config.Progression,"MasteryPass","MasteryPass")
	for _,id in Masters.Kits do put(Config.Progression.Products,id,id);if not on then Config.Progression.Products[id]=nil end end
end
local TAB={Fighters="KITS",Sets="OUTFIT",Rare="HAIR",VIP="PASSES",Ryo="RYŌ"}
-- `o`: word, hand, kits, look
local function open(w,h,o)
	o=o or {};clear();hand(o.hand or (if h<560 then "touch" else "keys"))
	local got={sent={},tree={}}
	local panel=Panel.new(UI.kit,window(w,h),function(a,p) table.insert(got.sent,{a,p}) end,function(id) table.insert(got.tree,id) end)
	panel:show(o.kits or kits(o.ryo,o.owned,o.on),TAB[o.word or "Ryo"],"shop",o.look);run(o.wait or 2)
	local page=panel.shop
	return page,page.part,got,panel
end
local function said(p) local out={};for _,o in p.root:GetDescendants() do if (o:IsA("TextLabel") or o:IsA("TextBox")) and o.Text~="" and o.TextTransparency<.6 and seen(o,p.root) then table.insert(out,o) end end return out end

-- ------------------------------------------------------------------ the mock-ups
test("the mock-up and its phone: the three purses, their coins, their sums, what playing pays, the red, the keys, every word",function()
	sell(true)
	local words=Price.words;Price.words=function() return "000 Robux" end
	local earned=Q.earned;Q.earned=function(k) local out=earned(k);for i,v in {40,120,300,700} do out[i][3]=v end;return out end
	for _,m in {{"boutique",1600,900},{"boutique-telephone",844,390}} do
		local p,w=open(m[2],m[3]);local wide=m[2]==1600
		local n,k=0,0
		assert(p.tab=="Ryo" and w.at==2 and math.abs(1-p.ground.BackgroundTransparency-.74)<.01 and p.edge.Transparency.Keypoints[3].Value>.99,"a wall stands behind his purses")
		for _,l in measures[m[1]].calques do
			local say=m[1].." "..l.calque.." "..tostring(l.mots or l.x)
			local i=if l.dans and string.sub(l.dans,1,6)=="bourse" then ({["bourse 1,000"]=1,["bourse 3,000"]=2,["bourse 8,000"]=3})[l.dans] else nil
			local q=i and w.hung[i];local turn=i and w.M.Ryo[i][5];local round=q and centre(q.box)
			local function there(o,t,big) local x,y=middle(Gui.box(o),round,turn or 0);local b=Gui.box(o);return math.abs(x-l.x-l.l/2)<=t and math.abs(y-l.y-l.h/2)<=t,string.format("%s is at %.1f %.1f, %.1f by %.1f",say,x-b.w/2,y-b.h/2,b.w,b.h) end
			if l.genre=="text" then
				if l.mots=="A" then continue end
				local best,far=nil,math.huge
				for _,o in said(p) do if o.Text==l.mots then
					local b=text(o);local x,y=middle(b,if o:IsDescendantOf(q and q.box or p.name.gui) then round else nil,turn or 0)
					local d=math.max(math.abs(if l.cale=="droite" then x+b.w/2-l.x-l.l elseif l.cale=="milieu" then x-l.x-l.l/2 else x-b.w/2-l.x),math.abs(y-l.y-l.h/2));if d<far then best,far=o,d end
				end end
				assert(best,"it does not say « "..l.mots.." »");assert(far<=2.8,string.format("%s is %.1f px away",say,far))
				if #l.mots>1 then assert(math.abs(best.TextSize-l.corps*F.EM)<=1.1 and hex(best.TextColor3)==(if l.couleur=="#fff" then "#FFFFFF" else l.couleur),say.." is "..best.TextSize.." "..hex(best.TextColor3)) end
				n+=1
			elseif l.calque=="pan de lin" then
				local a=w.M.Ryo[i];local b=Gui.box(q.box);assert(math.abs(b.w-a[3]*(if wide then 1 else 1))<=1 and math.abs(b.h-a[4])<=1 and hex(q.linen.body.ImageColor3)==l.couleur and q.linen.body.ImageTransparency<.02 and q.box.Rotation==a[5],say.." "..hex(q.linen.body.ImageColor3))
				-- (the corner it turns round: where the drawing hangs it)
				local x,y=middle({x=b.x,y=b.y,w=0,h=0},round,turn);assert(math.abs(x-a[1])<=1.2 and math.abs(y-a[2])<=1.2,say.." hangs at "..x.." "..y);k+=1
			elseif l.calque=="ombre" and q then assert(hex(q.shade.body.ImageColor3)==l.couleur and q.shade.body.ImageTransparency<.02);k+=1
			elseif l.calque=="coup de pinceau" then local ok,why=there(q.wash,2.5);assert(ok and math.abs(q.wash.ImageTransparency-.3)<.02,why);k+=1
			elseif l.calque=="les pieces" then local ok,why=there(q.coins,2.5);assert(ok and math.abs(Gui.box(q.coins).w-({.62,.80,1})[i]*.92*w.M.Ryo[i][3])<=1,why);k+=1
			elseif string.sub(l.calque,1,5)=="Lame " and q then
				local g=q.sum.gui.AbsolutePosition;local x,y=middle({x=g.X,y=g.Y,w=q.sum.width,h=q.sum.cap},round,turn)
				-- (its cut goes a little further than its letters)
				assert(math.abs(x-l.x-l.l/2)<=(if i==2 then 5 else 3) and math.abs(y-l.y-l.h/2)<=5 and math.abs(q.sum.cap-w.M.sum[2])<=1,string.format("%s at %.1f %.1f",say,x,y));assert(q.cut==(i==2),"which one is cut");k+=1
			elseif l.calque=="trait" and l.couleur=="#E84B3C" then local b=Gui.box(w.red);assert(math.abs(b.x-l.x)<=3 and math.abs(b.y+b.h/2-l.y-l.h/2)<=4 and math.abs(b.w-l.l)<=14,say.." "..b.x.." "..b.w);k+=1
			elseif string.sub(l.calque,1,6)=="icone " and l.calque~="icone chevron" then
				local name=string.sub(l.calque,7);local found=false
				for _,r in w.rows do local b=Gui.box(r.sign);local at=I.make and nil;if r.sign.Visible and math.abs(b.x+b.w/2-l.x-l.l/2)<=2.5 and math.abs(b.y+b.h/2-l.y-l.h/2)<=3 then found=true end end
				local b=Gui.box(p.purse.coin);if name=="shop" then found=math.abs(b.x+b.w/2-l.x-l.l/2)<=5 end
				assert(found,say.." is elsewhere");k+=1
			elseif l.calque=="touche" then
				local found=false;for _,c in {p.backKey.cap,w.redKey.cap} do local b=Gui.box(c);found=found or ((if c==w.redKey.cap then math.abs(b.x+b.w-l.x-l.l)<=3 else math.abs(b.x-l.x)<=2) and math.abs(b.y-l.y)<=2 and math.abs(b.h-l.h)<=1) end;assert(found,say.." is elsewhere");k+=1
			elseif l.calque=="retour" then local b=Gui.box(p.backDisc);assert(math.abs(b.x-l.x)<=1 and math.abs(b.y-l.y)<=1 and math.abs(b.w-l.l)<=1);k+=1 end
		end
		assert(n==(if wide then 23 else 20) and k==(if wide then 23 else 22),m[1]..": "..n.." words, "..k.." things")
		if wide then assert(p.otherWord.Text=="I have a code" and p.otherKey.text.Text=="Q" and not w.ask.Visible) else assert(w.ask.Visible and w.ask.Text=="I have a code") end
	end
	Price.words=words;Q.earned=earned
end)

-- ------------------------------------------------------------------ prices
test("a price is Roblox's own: asked once for each thing, written when it comes, asked again when it did not; nothing is written here",function()
	sell(true);local n=EVERY.Ryo2;market.prices[n]=1299;market.prices[EVERY.Ryo3]=nil
	local p,w=open(1600,900)
	assert(w.hung[1].price.Text==(EVERY.Ryo1-900).." Robux" and w.hung[2].price.Text=="1,299 Robux" and w.hung[3].price.Text=="In Robux",w.hung[2].price.Text.." "..w.hung[3].price.Text)
	local function times(id) local k=0;for _,a in market.asked do if a[1]==id then k+=1 end end return k end
	assert(times(n)==1 and times(EVERY.Ryo3)==1 and market.asked[1][2]==Enum.InfoType.Product)
	run(3);assert(times(EVERY.Ryo3)==1,"asked every frame");market.prices[EVERY.Ryo3]=2400;clock+=12;p:refresh(p.kits);run(.2);assert(times(EVERY.Ryo3)==2 and w.hung[3].price.Text=="2,400 Robux" and times(n)==1,w.hung[3].price.Text)
	-- a pass is asked for as a pass
	p:turnTo("VIP");run(1);local pass=false;for _,a in market.asked do if a[1]==EVERY.VIP then pass=a[2]==Enum.InfoType.GamePass end end;assert(pass and w.hung[2].price.Text==(EVERY.VIP-900).." Robux",w.hung[2].price.Text)
	-- (not answered yet)
	Price.known["product"..n]=nil;Price.missed["product"..n]=nil;Price.asked["product"..n]=clock;assert(Price.words(n)=="…")
	local k=#market.asked;assert(Price.of(0)==nil and Price.of(nil)==nil and #market.asked==k,"what is not on sale is asked for")
	-- (the answer comes while he looks: it is written, nobody refreshes the page)
	p:turnTo("Ryo");run(1);assert(w.hung[2].price.Text=="…");Price.known["product"..n]=55;local c=Price.count;Price.count+=1;run(.2);assert(w.hung[2].price.Text=="55 Robux",w.hung[2].price.Text);market.prices[7]=9;Price.of(7);assert(Price.count==c+2 and Price.known.product7==9)
	for _,f in {"ShopInk","ShopPurses","ShopGoods","RobuxPrice"} do assert(not string.find(fs.readFile("src/Client/"..f..".luau"),"%d+ Robux\""),f.." writes a price") end
end)
test("the purses: pressed, in the light, the red gets that one; not on sale, it is said and there is nothing to press; what playing pays is the game's own",function()
	sell(true);local p,w,got=open(1600,900)
	assert(w.redWord.Text=="Get 3,000 Ryō" and w.rows[1].sum.Text==tostring(Shop.duelRyo({won=true})) and w.rows[2].sum.Text==tostring(Shop.duelRyo({won=true,firstWinToday=true})) and w.rows[3].sum.Text==tostring(Shop.Ryo.Champion) and w.rows[4].sum.Text==tostring(Ranked.Ranks[2].ryo))
	table.clear(sounds);w.hung[3].button.Activated:Fire();run(1.3);assert(w.at==3 and w.redWord.Text=="Get 8,000 Ryō" and hex(w.hung[3].linen.body.ImageColor3)=="#EEE4CE" and hex(w.hung[2].linen.body.ImageColor3)=="#D9CFBB" and w.hung[3].cut and not w.hung[2].cut and sounds[1]=="paper")
	w.hung[3].button.Activated:Fire();assert(#sounds==1);table.clear(sounds);w.button.Activated:Fire();assert(#got.sent==1 and got.sent[1][1]=="BuyRobux" and got.sent[1][2].product==EVERY.Ryo3 and sounds[1]=="brush" and p:shown())
	press("Left");press("Left");press("Left");assert(w.at==1);press("Return");assert(got.sent[2][2].product==EVERY.Ryo1);press("Right");press("Right");press("Right");assert(w.at==3);press("Up");press("Down");assert(w.at==3)
	-- his next rank; at the top, what is left to win
	for i,r in Ranked.Ranks do local k=kits();k.ranked={rank={id=r.id,index=i}};local e=Q.earned(k)[4];if i<#Ranked.Ranks then assert(e[2]=="The next rank" and e[3]==Ranked.Ranks[i+1].ryo,r.id) else assert(e[2]=="The Ōtsutsuki, once a week" and e[3]==Shop.Ryo.Host) end end
	-- today: nothing is on sale
	sell(false);p,w,got=open(1600,900)
	for i=1,3 do assert(w.hung[i].price.Text=="Not on sale yet") end;assert(not w.red.Visible and not w.button.Visible and not w.redKey.cap.Visible and string.find(w.says[1].Text,"Win duels",1,true) and not w.says[2].Visible and #market.asked==0)
	table.clear(sounds);press("Return");assert(#got.sent==0 and sounds[1]=="wood")
end)
test("the passes: what each brings, his or not; bought, it is his",function()
	sell(true);local p,w,got=open(1600,900,{word="VIP"})
	assert(#w.list==2 and w.at==2 and w.item.id=="VIP" and w.title.Text=="What it brings you" and w.rows[1].word.Text=="A golden name, here and in duels" and w.rows[3].word.Visible and not w.rows[4].word.Visible and not w.rows[1].sum.Visible and not w.hung[3] or not w.hung[3].box.Visible)
	assert(p.otherWord.Text=="" or not p.otherWord.Visible);press("Return");assert(got.sent[1][1]=="BuyPass" and got.sent[1][2].pass=="VIP");press("Left");run(.3);assert(w.redWord.Text=="Get twice the XP" and w.title.Text=="For good, in every duel");press("Return");assert(got.sent[2][2].pass=="MasteryPass")
	local k=kits();k.vip=true;p:refresh(k);press("Right");run(.4);assert(w.hung[2].price.Text=="Yours" and not w.red.Visible and w.says[1].Text=="Yours for good. It never wins a duel for you" and w.hung[1].price.Text~="Yours");k=kits();k.boost=true;p:refresh(k);press("Left");run(.4);assert(w.hung[1].price.Text=="Yours" and not w.red.Visible)
	sell(false);p,w=open(1600,900,{word="VIP"});assert(w.hung[1].price.Text=="Not on sale yet" and w.hung[2].price.Text=="Not on sale yet" and not w.red.Visible)
	-- (from the purses to the passes and back: two hang, then three)
	assert(drawn[w.hung[1].coins]=="techniques" and drawn[w.hung[2].coins]=="dressing" and drawn[w.hung[2].wash]=="sp_dressing")
	p:turnTo("Ryo");run(1);assert(drawn[w.hung[1].coins]=="shop" and drawn[w.hung[2].coins]=="shop" and drawn[w.hung[2].wash]=="sp_shop","the pictures of the passes stay on the purses");assert(w.hung[3].box.Visible and w.hung[3].button.Visible and w.at==2);p:turnTo("VIP");run(1);assert(not w.hung[3].box.Visible and not w.hung[3].button.Visible)
end)

-- (31/12, François: « pour les produits Roblox de la boutique. On va les créer plus tard »)
test("nothing on sale: no word, no wall, no purse of what has no product; the fighters, his own purse and the code are there; one product made, it comes by itself",function()
	Config.Shop.Unsold=false
	local ok,err=pcall(function()
		sell(false)
		local function words(p) local out={};for i,q in p.spec.tabs do out[i]=q.name end;return table.concat(out,", ") end
		for _,at in {{1600,900},{844,390},{568,320}} do
			local p,w,got=open(at[1],at[2])
			assert(words(p)=="Fighters, Ryō",words(p));assert(p.tab=="Ryo" and #w.list==1 and w.list[1].id=="Mine")
			assert(w.list[1].sum=="1,240" and w.hung[1].box.Visible and w.hung[1].price.Text=="In your purse" and w.hung[2]==nil,"the purses nobody sells")
			assert(not w.red.Visible and not w.button.Visible and w.rows[1].word.Visible and string.find(w.says[1].Text,"Win duels",1,true))
			press("Return");press("Left");press("Right");assert(#got.sent==0 and w.at==1)
			for _,t in {"Fighters","Ryo"} do p:turnTo(t);run(1);for _=1,3 do for _,o in said(p) do local x=string.lower(o.Text);assert(not string.find(x,"on sale",1,true) and not string.find(x,"robux",1,true) and not string.find(x,"soon",1,true) and not string.find(x,"vip",1,true),t..": "..o.Text) end;if p.part.second then p.part:second() end;run(1) end end
			p:turn(1);p:turn(1);assert(p.tab=="Fighters" or p.tab=="Ryo")
		end
		-- the looks nobody can buy are asked for from elsewhere: he comes to the first word, and nothing breaks
		local p=open(1600,900,{word="Sets",look="SetNaruto"});assert(p.tab=="Fighters",p.tab)
		-- a code of ours is still typed there
		local w,got;p,w,got=open(1600,900);press("Q");run(1);assert(w.typing);w.field.Text="NINJADUEL";press("Return");run(.3);assert(got.sent[1] and got.sent[1][1]=="RedeemCode" and got.sent[1][2].code=="NINJADUEL",got.sent[1] and got.sent[1][1])
		-- one of each is made: its word comes, with that one alone
		Config.Shop.Products.SetLee=77;Config.Shop.RyoPacks[2].product=78;Config.Shop.Passes.VIP=79;market.prices[77]=300;market.prices[78]=200;market.prices[79]=400
		p,w=open(1600,900);assert(words(p)=="Fighters, Outfits, VIP, Ryō",words(p));assert(#w.list==1 and w.list[1].id=="Ryo2" and w.redWord.Text=="Get 3,000 Ryō",w.redWord.Text)
		p:turnTo("VIP");run(1);w=p.part;assert(#w.list==1 and w.list[1].id=="VIP" and w.redWord.Visible);p:turnTo("Sets");run(1);w=p.part;assert(w.item.id=="SetLee" and w.n==0,w.item.id.." "..tostring(w.n))
	end)
	Config.Shop.Unsold=true;sell(false);assert(ok,err)
end)

-- ------------------------------------------------------------------ the walls
test("every look sold for Robux hangs there once, by its short name, and none sold for Ryō; what each says, on sale, his, or not yet",function()
	sell(true)
	local got_={}
	for _,word in Stall.SHOP do for _,poster in G.posters(G.word(word.id),nil) do assert(#poster.items==1 and #poster.name<=18 and not string.find(poster.name,"'S ",1,true),poster.name);for _,item in poster.items do assert(item.robux and not item.ryo and not got_[item.id],item.id);got_[item.id]=word.id
		local words_=G.line(poster,1);assert(words_~="" and #words_<=36,item.id..": "..words_) end end end
	for _,item in Shop.Items do if item.robux and not item.hidden then assert(got_[item.id]==(if item.slot=="set" then "Sets" else "Rare"),item.id.." is on no wall") end end
	for _,word in Stall.WORDS do for _,poster in Stall.posters(word,nil) do for _,item in poster.items do assert(not item.robux,item.id.." is at the market") end end end
	local p,w,got=open(1600,900,{word="Sets"})
	assert(p.tab=="Sets" and w.price.Text==(EVERY.SetNaruto-900).." Robux" and not w.coin.Visible and w.sub.Text=="Stays yours, a look only" and w.redWord.Text=="Get it" and w.line.Text=="The Loudmouth's, head to toe" and #w.walls==2,w.line.Text)
	assert(not string.find(names(w),"'s ",1,true),names(w));for k=1,6 do assert(string.find(w.at[k].price.Text," Robux$") and not w.at[k].coin.Visible,w.at[k].price.Text) end
	press("Return");assert(got.sent[1][1]=="BuyRobux" and got.sent[1][2].product==EVERY.SetNaruto and w.scene=="wall","it asks twice");local id=w.at[2].item.id;w:take(2);run(1);press("Return");assert(got.sent[2][2].product==EVERY[id])
	press("Q");run(1);assert(w.wall==2 and w.item.slot=="set");press("Q");run(1)
	-- bought: it is his, he wears it from there
	local k=kits(1240,{w.item.id});p:refresh(k);run(.5);assert(w.price.Text=="Yours" and w.redWord.Text=="Wear it");press("Return");assert(got.sent[3][1]=="EquipItem" and got.sent[3][2].item==w.item.id);k=kits(1240,{w.item.id},{set=w.item.id});p:refresh(k);run(.5);assert(w.price.Text=="On you" and not w.red.Visible)
	-- rare looks: one wall; not on sale, no red
	sell(false);p,w,got=open(1600,900,{word="Rare"});assert(#w.walls==1 and w.n==6 and w.price.Text=="Not on sale yet" and not w.red.Visible and not w.button.Visible and w.at[1].price.Text=="Not on sale yet" and p.other==nil and not p.otherWord.Visible);press("Return");assert(#got.sent==0)
	p:turnTo("Sets");run(1);assert(w.item.slot=="set" and w.price.Text=="Not on sale yet")
end)
test("the eight fighters, all on one wall, themselves as the village has them: his, waiting for him, still closed, sold; try him, take him, learn him, his techniques",function()
	sell(false)
	local k=kits();k.owned={Lion=true,Copycat=true};k.mastery={Lion=140,Copycat=620};k.trees={Lion={free=3},Copycat={free=1}};k.masters={Legion={ready=true,via="Lion"}};k.state="ready"
	local p,w,got,panel=open(1600,900,{word="Fighters",kits=k})
	assert(#w.walls==1 and w.n==7 and w.M==G.EIGHT and w.M~=W.WIDE and #w.M.tilts==7 and not p.otherWord.Visible)
	local seen_={};for i=0,7 do local q=w.at[i];assert(q.poster and not seen_[q.item.fighter] and q.box.Visible);seen_[q.item.fighter]=true end
	-- (the village's own: neither a drawing of theirs, nor one of our faces on them)
	run(2);local his=0;for _,b in bodies do if b.model.Parent==masters then his+=1;assert(b.o.face==nil,b.model.Name.." has another face") end end;assert(his>=8 and w.him.body.model.Parent==masters and w.him.body.model.Name==w.item.fighter,his.." of them")
	local function at(id) for i=0,7 do if w.at[i].item.fighter==id then if i>0 then w:take(i);run(1.2) end end end;assert(w.item.fighter==id);return w.price.Text,w.sub.Text,w.redWord.Text end
	local function shows(id,a,b,c) local x,y,z=at(id);assert(x==a and y==b and z==c,id..": "..x.." / "..y.." / "..z) end
	assert(not w.dyes[1] or not w.dyes[1].ring.Visible,"he has a colour to choose")
	shows("Lion","Yours","Level "..Masters.level(140)..", 3 points to spend","His techniques");assert(w.line.Text=="Lightning in hand");press("Return");assert(got.tree[1]=="Lion" and #got.sent==0)
	for i=1,7 do local q=w.at[i];local id=q.item.fighter;assert(q.price.Text==(if k.owned[id] then "Yours" elseif id=="Legion" then "He waits for you" else "Not yours yet"),id.." "..q.price.Text) end
	shows("Copycat","Yours","Level "..Masters.level(620)..", 1 point to spend","His techniques")
	shows("Legion","He waits for you","Beat him at his home and he is yours","Try him");assert(w.at[1].price.Text~="" and p:shown());press("Return");assert(got.sent[1][1]=="Tutorial" and got.sent[1][2].player=="Legion" and got.sent[1][2].bot and not p:shown() and not panel:shown(),"he stays before the shop")
	panel:show(k,"KITS","shop");run(1.5)
	-- (each has come to him and gone back to the wall: their names are as large there as they were)
	for i=0,7 do at(w.at[i].item.fighter) end;run(1);for i=1,7 do local q=w.at[i];assert(q.name.Text==H.load("Client/PageMenu").words(q.poster.name) and q.name.TextSize>=15,"« "..q.name.Text.." » is "..q.name.TextSize) end
	-- (closed: whoever he goes the furthest with, of those who lead to him)
	shows("Mirage","Not yours yet","Level "..Masters.levelFor(Masters.Need).." with the Copycat","Try him");shows("Leaf","Not yours yet","Level "..Masters.levelFor(Masters.Need).." with the Fated Genius","Try him")
	assert(G.via(k,"Mirage")=="the Copycat" and G.via({owned={Lion=true},mastery={Lion=5}},"Mirage")=="the Avenger" and G.via(nil,"Flashstep")=="the Copycat")
	-- on sale
	sell(true);panel:show(k,"KITS","shop");run(1.5);shows("Mirage",(EVERY.Mirage-900).." Robux","Or level "..Masters.levelFor(Masters.Need).." with the Copycat","Learn him now");press("Return");local a=got.sent[#got.sent];assert(a[1]=="BuyKit" and a[2].player=="Mirage");shows("Legion","He waits for you","Beat him at his home and he is yours","Try him")
	-- his first one, not chosen yet; his profile not there yet
	local new={state="ready",needStarter=true,owned={},style={owned={},equipped={}},ryo=0};panel:show(new,"KITS","shop");run(1.5)
	for _,id in Masters.Starters do shows(id,"Free","One of the first three","Take him") end;press("Return");a=got.sent[#got.sent];assert(a[1]=="ChooseStarter" and Masters.isStarter(a[2].player));at("Flashstep");assert(w.price.Text=="Not yours yet" and w.redWord.Text=="Try him")
	panel:show({state="loading"},"KITS","shop");run(1.5);assert(w.price.Text=="…" and not w.red.Visible)
	-- a phone: two walls of them
	sell(false);p,w=open(844,390,{word="Fighters",kits=k});assert(#w.walls==2 and w.n==3 and w.phone and w.M==W.PHONE);p:turn(1);assert(p.tab=="Sets");p:turnTo("Fighters");run(1);w:second();run(1);assert(w.wall==2 and w.item.fighter)
end)

-- ------------------------------------------------------------------ a code
test("a code of ours: typed where the list was, sent once, what the server says of it is written; back closes it before the shop",function()
	sell(false);local p,w,got,panel=open(1600,900)
	press("Q");run(.4);assert(w.typing and w.note.Visible and w.title.Text=="A code of ours?" and not w.rows[1].word.Visible and w.redWord.Text=="Use it" and w.red.Visible and not p.otherWord.Visible and not w.says[1].Visible and not w.hung[1].button.Visible)
	table.clear(sounds);press("Return");assert(#got.sent==0 and sounds[1]=="wood","nothing is sent");w.field.Text="  konoha ";w.field.FocusLost:Fire(true);assert(#got.sent==1 and got.sent[1][1]=="RedeemCode" and got.sent[1][2].code=="konoha")
	press("Return");assert(#got.sent==1,"sent twice: the server hears one every two seconds");run(1/60);assert(w.redWord.TextTransparency>.4);run(.3)
	-- what the server says, through the panel
	panel.codeNotice={text="CODE NOT FOUND",ok=false};panel:heard();run(.3);assert(w.told.Visible and w.told.Text~="" and w.field.Text=="  konoha " and w.typing and w.redWord.TextTransparency<.02,w.told.Text);run(2)
	press("Return");assert(#got.sent==2);panel.codeNotice={text="CODE KONOHA: +200 RYŌ",ok=true};panel:heard();run(.3);assert(w.told.Text=="Code KONOHA: 200 Ryō for you" and w.field.Text=="" and hex(w.told.TextColor3)=="#F3EAD8",w.told.Text)
	press("Left");assert(w.at==2);w.hung[1].button.Activated:Fire();assert(w.at==2)
	press("Escape");run(.4);assert(not w.typing and p:shown() and not w.note.Visible and w.rows[1].word.Visible and p.otherWord.Visible);press("Q");run(.2);panel:back();assert(p:shown() and not w.typing);panel:back();assert(not p:shown() and not panel:shown())
	-- (closed in the middle of it: the next time it is the list; another word has no code)
	panel:show(kits(),"RYŌ","shop");run(.5);press("Q");panel:hide();assert(not w.typing,"what he types on keeps his keys");panel:show(kits(),"RYŌ","shop");run(.5);assert(not w.typing);p:turnTo("VIP");run(.5);press("Q");assert(not w.typing and not w.ask.Visible)
	table.clear(sounds);panel.codeNotice={text="CODE NOT FOUND",ok=false};panel:heard();assert(not w.told.Visible and #sounds==0,"it is answered where nothing was asked")
	-- (nothing comes back: after a while the red can be pressed again)
	p:turnTo("Ryo");run(1);press("Q");w.field.Text="Y";press("Return");run(1.5);assert(w.redWord.TextTransparency>.4);run(1);assert(w.redWord.TextTransparency<.02,"it waits for ever")
	-- a phone: a word at the foot
	p,w,got=open(844,390);w.askButton.Activated:Fire();run(.4);assert(w.typing and not w.ask.Visible and not w.redKey.cap.Visible);w.field.Text="X";w.button.Activated:Fire();assert(got.sent[1][2].code=="X");p.backButton.Activated:Fire();assert(not w.typing and p:shown())
end)

-- ------------------------------------------------------------------ hands, windows
test("a pad: its signs, what it starts on, R1 from word to word, B; typed in the chat, nothing",function()
	sell(true);local p,w,got,panel=open(1600,900,{hand="pad"})
	assert(w.redKey.text.Text==Controls.face("A") and p.backKey.text.Text==Controls.face("B") and p.otherKey.text.Text==Controls.face("Y") and p:first()==w.button)
	w.hung[1].button.SelectionGained:Fire();run(.2);assert(w.at==1 and w.redWord.Text=="Get 1,000 Ryō");panel:turn(1);run(.5);assert(p.tab=="Fighters" and p:first()~=nil);panel:turn(-1);run(.5);assert(p.tab=="Ryo")
	press("ButtonY");run(.2);assert(w.typing and p:first()==w.field and focus.SelectedObject==w.field);press("ButtonB");run(.2);assert(not w.typing and p:shown());press("ButtonB");assert(not p:shown())
	sell(false);p,w,got,panel=open(1600,900,{hand="pad"});assert(p:first()==w.hung[2].button,"a pad has nowhere to start when nothing is sold")
	for _,k in {"Return","Q","Left"} do press(k,true) end;assert(#got.sent==0 and not w.typing and w.at==2)
end)
test("at every window, every word, on sale and not: all inside, apart, readable, under a thumb",function()
	local k=kits(1240);k.owned={Lion=true};k.mastery={Lion=140};k.trees={Lion={free=12}};k.masters={Legion={ready=true,via="Lion"}};k.state="ready"
	for _,s in {{1600,900,0},{800,600,140},{1280,720,162},{1920,1080,162},{2560,1080,162},{1292,860,162},{1024,768,140},{1194,834,140},{844,390,0},{844,390,104},{932,430,104},{667,375,104},{693,320,104},{568,320,104}} do
		for _,what in {"keys","touch"} do if s[2]>=560 or what=="touch" then
			bar=s[3];sell(what=="keys" or s[1]%2==0)
			local p,w,_,panel=open(s[1],s[2],{hand=what,kits=k,wait=.3})
			for _,word in {"Ryo","VIP","Fighters","Sets","Rare","code"} do
				p:turnTo(if word=="code" then "Ryo" else word);run(1.5);w=p.part
				if word=="code" then w:second();w.field.Text="KONOHA";w:go();panel.codeNotice={text="CODE KONOHA: +2000 RYŌ",ok=true};panel:heard();run(1.3) end
				local at=s[1].."x"..s[2].." "..what.." "..word
				local boxes={}
				local purses=if w.name=="Purses" then w.hung else nil
				for _,o in said(p) do
					if o:IsA("TextBox") then continue end
					assert(o.TextSize>=13,at..": « "..o.Text.." » is "..o.TextSize)
					-- (what is written on a linen is looked at on its linen)
					local on=nil;for _,q in purses or {} do if o:IsDescendantOf(q.box) then on=q.box end end;for _,q in if purses then {} else w.at do if o:IsDescendantOf(q.box) then on=q.box end end
					local b=text(o)
					if on then local f=Gui.box(on);assert(b.x>=f.x-1 and b.x+b.w<=f.x+f.w+1 and b.y+b.h*.86<=f.y+f.h+1,at..": « "..o.Text.." » leaves its linen")
					elseif o.Parent.Name~="Key" then table.insert(boxes,{o.Text,b.x,b.y+b.h*.14,b.x+b.w,b.y+b.h*.86}) end
				end
				local function box(name,o) if o and seen(o,p.root) then local b=Gui.box(o);table.insert(boxes,{name,b.x,b.y,b.x+b.w,b.y+b.h}) end end
				for _,c in {{"key B",p.backKey},{"key Q",p.otherKey},{"key",w.redKey}} do box(c[1],c[2].cap) end
				if s[2]<560 then box("back",p.backDisc) end
				box("purse",p.purse.coin)
				if purses and w.ask.Visible then assert(text(w.ask).x-text(w.says[1]).x-text(w.says[1]).w>=12,at..": the code's word is against what is said") end
				if word=="code" then assert(Gui.box(w.note).h>=43.5 and Gui.box(w.field).h>=36,at..": the linen he types on is too thin") end
				if purses then
					for i,q in purses do if q.box.Visible then local b=Gui.box(q.box);table.insert(boxes,{"linen "..i,b.x+4,b.y+4,b.x+b.w-4,b.y+b.h-4}) end end
					for i,q in w.rows do box("sign "..i,q.sign) end;if w.typing then box("the linen he types on",w.note) end
				else for i=0,#w.M.tilts do local q=w.at[i];if q.poster then local b=Gui.box(q.box);local c=q.scale.Scale;table.insert(boxes,{"poster "..i,b.x+5,b.y+6,b.x+b.w-5,b.y+b.h-6}) end end end
				if p.name.gui.Visible then local b=Gui.box(p.name.gui);table.insert(boxes,{"title",b.x,b.y+1,b.x+p.name.width,b.y+p.name.cap}) end
				for i,m in boxes do
					assert(m[2]>=0 and m[4]<=s[1]+.5 and m[3]>=-2 and m[5]<=s[2]+.5,string.format("%s: « %s » leaves the screen (%.0f %.0f %.0f %.0f)",at,m[1],m[2],m[3],m[4],m[5]))
					for j=i+1,#boxes do local o=boxes[j]
						assert(m[4]<=o[2]+1.5 or o[4]<=m[2]+1.5 or m[5]<=o[3]+1.5 or o[5]<=m[3]+1.5,string.format("%s: « %s » (%.0f %.0f %.0f %.0f) on « %s » (%.0f %.0f %.0f %.0f)",at,m[1],m[2],m[3],m[4],m[5],o[1],o[2],o[3],o[4],o[5])) end
				end
				local pressed={}
				for _,o in p.root:GetDescendants() do if o:IsA("TextButton") and seen(o,p.root) then local q=Gui.box(o);assert(q.w>=(if s[2]<560 and string.sub(o.Name,1,3)=="Go_" then 40 else 43.5) and q.h>=43.5,at..": "..o.Name.." is "..q.w.." by "..q.h);table.insert(pressed,{o.Name,q}) end end
				for i,m in pressed do for j=i+1,#pressed do
					local a,c=m[2],pressed[j][2]
					assert(math.min(a.x+a.w,c.x+c.w)-math.max(a.x,c.x)<=2.5 or math.min(a.y+a.h,c.y+c.h)-math.max(a.y,c.y)<=2.5,string.format("%s: %s is under %s",at,m[1],pressed[j][1]))
				end end
				if word=="code" then w:back() end
			end
			panel:hide()
		end end
	end
	bar=0
end)
test("reduced motion: all of it at once; still, a frame writes nothing; word after word, opened again and again it makes nothing more",function()
	sell(true);attributes.NinjaReducedMotion=true
	local p,w,got,panel=open(1600,900,{wait=3/60});assert(w.redWord.TextTransparency<.02 and w.rows[4].word.TextTransparency<.02 and w.hung[1].linen.body.ImageTransparency<.02 and w.hung[1].price.TextTransparency<.02,"it comes in");attributes.NinjaReducedMotion=nil
	p,w,got,panel=open(1600,900);run(1);w.redWord.TextTransparency=.5;w.title.TextTransparency=.5;w.hung[1].coins.ImageTransparency=.5;w.says[1].TextTransparency=.5
	run(1);assert(w.redWord.TextTransparency==.5 and w.title.TextTransparency==.5 and w.hung[1].coins.ImageTransparency==.5 and w.says[1].TextTransparency==.5,"it writes the same thing again every frame")
	local function count() local k=0;local function all(o) for _,c in o:GetChildren() do k+=1;all(c) end end;all(p.root);all(p.ground);return k end
	for _=1,2 do for _,t in {"Fighters","Sets","Rare","VIP","Ryo"} do p:turnTo(t);run(.6) end end;local k=count()
	for _=1,3 do for _,t in {"Fighters","Sets","Rare","VIP","Ryo"} do p:turnTo(t);run(.6) end;panel:hide();panel:show(kits(),"RYŌ","shop");run(.6) end;assert(count()<=k+4,"it grows: "..k.." then "..count())
	panel:hide();local alive=0;for _,b in bodies do if b.alive then alive+=1 end end;assert(alive==0,alive.." bodies are drawn for nobody")
	-- the wall's shadow comes and goes with the wall
	panel:show(kits(),"RYŌ","shop");run(1);assert(p.edge.Transparency.Keypoints[3].Value>.99);p:turnTo("Fighters");run(1);assert(math.abs(p.edge.Transparency.Keypoints[3].Value-.45)<.02);p:turnTo("VIP");run(1);assert(p.edge.Transparency.Keypoints[3].Value>.99);panel:hide()
end)

test("a wide window: the purses and what is said under them go together towards the middle, what stands beside stays at the right; another window, another size",function()
	sell(true);local p,w=open(1600,900);local function at() return centre(w.hung[1].box).x,centre(w.hung[3].box).x,text(w.says[1]).x,text(w.title).x,w.hung[2].sum.cap end
	local a,b,c,d,z=at();assert(math.abs(z-38)<.5)
	p,w=open(2560,1080);local u,spare=1.2,2560-1920;local a2,b2,c2,d2,z2=at()
	assert(math.abs(a2-a*u-spare*.4)<=1.5 and math.abs(b2-b*u-spare*.4)<=1.5 and math.abs(c2-c*u-spare*.4)<=1.5 and math.abs(d2-(2560-(1600-d)*u))<=1.5 and math.abs(z2-38*u)<=1,a2.." "..c2.." "..d2)
	-- (the window changes under his eyes)
	Gui.view={X=1280,Y=720};lens.ViewportSize=roblox.Vector2.new(1280,720);run(.5);local _,_,_,_,z3=at();assert(math.abs(z3-38*.8)<=1,"the sums keep the size of the other window: "..z3)
end)

-- ------------------------------------------------------------------ who holds it
test("held by the counter's panel: the words of the card before it, the market shut while it is open, that card again when the switch is off",function()
	sell(false);local p,w,got,panel=open(1600,900)
	for tab,word in {KITS="Fighters",OUTFIT="Sets",HAIR="Rare",CHAKRA="Rare",FRAMES="Rare",WEAPONS="Rare",PASSES="VIP",["RYŌ"]="Ryo"} do if tab=="KITS" or tab=="PASSES" or tab=="RYŌ" or Panel.CATEGORY[tab] then panel:show(kits(),tab,"shop");assert(p:shown() and p.tab==word,tab.." opens "..tostring(p.tab)) end end
	panel:hide();panel:show(kits());assert(p:shown() and panel.counter=="shop");p:turnTo("Ryo");panel:hide();panel:show(kits());assert(p.tab=="Ryo","he does not come back to the word he left")
	-- the market, then the shop: one page at a time, the panel speaks to the one that is on
	panel:show(kits(),nil,"market");assert(panel:page()==panel.market and not p:shown());panel:refresh(kits(900));assert(panel.market.count.to==900);panel:show(kits(),nil,"shop");assert(panel:page()==p and not panel.market:shown());panel:refresh(kits(777));assert(p.count.to==777);panel:hide();assert(panel:page()==nil and not panel:shown())
	Config.UI4=false
	local ok,err=pcall(function() panel:show(kits(),"KITS","shop");assert(panel.root.Visible and not p:shown(),"both at once");panel:hide();local old=Panel.new(UI.kit,window(1600,900),function() end);old:show(kits(),"RYŌ","shop");assert(old.root.Visible and not old.shop);old:back();assert(not old:shown()) end)
	Config.UI4=true;assert(ok,err)
	local hub,main,ui=fs.readFile("src/Client/HubClient.luau"),(fs.readFile("src/Client/Main.client.luau")..fs.readFile("src/Client/PadPages.luau")),fs.readFile("src/Client/UI.luau")
	assert(string.find(hub,"ui.shopPanel:page()",1,true) and string.find(main,"ui.shopPanel.shop:first()",1,true) and string.find(ui,"self.shopPanel:heard()",1,true));local Skin=H.load("Client/InkSkin");assert(Skin.OWN.ShopPage and Skin.OWN.ShopPageGround and p.root.Name=="ShopPage")
end)

for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
print("PASS "..passed.." checks of the shop")
