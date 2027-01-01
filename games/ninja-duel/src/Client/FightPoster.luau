-- (DEV 26/12, after the DESIGN's V7: docs/design/systeme/maquettes/a-integrer/affiche*.svg and mesures.json) What a duel
-- opens on, in the menu's language, behind the same switch (PageKit.enabled("fight")).
--   the poster   before one who dared him, once he has said his line: the picture parted by one blow of the blade, his
--                night and the other's, the two of them whole and in their guard, each name cut, the two kunai between
--   the names    before any other duel: the lens is on each one's entrance in turn (Client/Camera), and must stay there.
--                Only the poster's words come, at the poster's places: his while he is seen, then the other's
--   the rounds   « ROUND 2 », who leads; then BEGIN, for every one
-- Client/UI goes on drawing its own bands and its card before this, unseen. F3 brings them back. Presentation only.
local RunService=game:GetService("RunService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Config=require(Shared.Config)
local Text=require(Shared.Text)
local Controls=require(Shared.Controls)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Body=require(script.Parent.FightBody)
local Dressed=require(script.Parent.Dressed)
local C=I.C
local P={}
P.__index=P

-- ------------------------------------------------------------------ the mock-ups' places
-- (units of the mock-up. A body and its strokes: the middle as a share of the width, then from the foot of the screen.
-- His name from the left and the top, the other's from the right and the foot.)
P.WIDE={w=1600,h=900,blade={.62,.40,12},body={{.2125,-156,860},{.7886,-80,860}},wash={{.2125,390,1000,900},{.7875,430,1000,900}},
	name={56,60,74,8},sub={60,176,22},other={56,210,74,8},otherSub={56,94,22},disc={184,104},place={60,38,20},
	dots={{-6,-6,907.7,490.8},{-67.3,-6.6,746,491.3}},big={.40,118,8},under=22,note=24,drift=7}
P.PHONE={w=844,h=390,blade={.60,.42,6.3},body={{.2473,-68,392},{.7858,-36,392}},wash={{.2014,170,460,420},{.782,180,460,420}},
	name={64,20,31,4},sub={66,72,13},other={22,78,31,4},otherSub={22,26,13},disc={80,46},big={.42,62,5},under=11,note=14,drift=3.3}
P.NIGHT={Color3.fromHex("#1B2650"),Color3.fromHex("#3A1A2A")}
P.WASH={Color3.fromHex("#4A66B8"),Color3.fromHex("#8E3B52")}
P.DOTS={Color3.fromHex("#6F8BD2"),Color3.fromHex("#E08C7C")}
P.OUT={C.night,Color3.fromHex("#2A1220")} -- the line round each name
P.PALE={Color3.fromHex("#C9D3F0"),Color3.fromHex("#F2C9BF")}
P.INK=Color3.fromHex("#17181C")
P.FACE={"focus","smug"}
P.AROUND=8
P.CUT={gap=.036,shift=.082} -- (the mock-up: .5 and 1.15 of 14)
P.TURN={-34,-14} -- (in his guard he stands turned by 24 degrees) from the front, each a little towards the other
P.ARM={.60,12} -- the foot of his brush would cross the blade: from there down (a share of its height) it is in so many slices, each
-- stopped at the blade (which hides their steps)

-- ------------------------------------------------------------------ pure
function P.measures(x:number,y:number):(any,number)
	local M=if y<560 and x>y then P.PHONE else P.WIDE
	return M,math.min(x/M.w,y/M.h)
end
-- Where the blade is at a height of the screen (both in px).
function P.edge(M,w:number,h:number,y:number):number return w*(M.blade[1]+(M.blade[2]-M.blade[1])*y/h) end
-- Its lean (radians), and the unit vector from it into the other's half.
function P.lean(M,w:number,h:number):(number,number,number)
	local dx=w*(M.blade[1]-M.blade[2])
	local n=math.sqrt(dx*dx+h*h)
	return math.atan2(dx,h),h/n,dx/n
end
-- Under his name: his rank, and what he has won in a row; else the ninja he fights as.
function P.standing(ranked,kit:string?):string
	local rank=type(ranked)=="table" and type(ranked.rank)=="table" and ranked.rank.name or nil
	local out={}
	if rank then table.insert(out,F.plain(rank)) end
	if rank and (ranked.run or 0)>=2 then table.insert(out,ranked.run.." wins in a row")
	elseif kit and kit~="" then table.insert(out,F.plain(kit)) end
	return table.concat(out,", ")
end
-- Under the other's: what the game says of him, else why he is there.
function P.other(dare,sub:string?):string
	if dare and dare.struck=="folk" then return "Steps in" elseif dare and dare.struck then return "Hits back" end
	if sub and sub~="" then return F.plain(sub) end
	return if dare then "Dares you" else ""
end
local COUNT={"one","two","three","four","five"}
-- Where, and for how many rounds.
function P.where(data):string
	local site,cup=data.site,data.cup
	local place=if cup then "Prodigy tournament"..(if cup.next and cup.next.roundName then ", "..string.lower(cup.next.roundName) else "")
		elseif type(site)=="table" and type(site.place)=="string" and site.place~="" then F.plain(Text.upper(site.place))
		elseif data.online then "Online duel" elseif data.first then "Your first duel" elseif data.master then "An inspiration's duel" else "The exam hall"
	local n=data.roundsToWin or 1
	return place..(if n>1 then ", first to "..(COUNT[n] or n).." rounds" else ", one round")
end
-- A round after the first: its word, and who leads.
function P.round(n:number,wins,toWin:number?,who:string?):(string,string)
	local mine,his=wins and wins.human or 0,wins and wins.bot or 0
	local last=mine==his and mine>0 and mine==(toWin or 2)-1
	local score=function(a,b) return (COUNT[a] or tostring(a)).." to "..(if b==0 then "none" else COUNT[b] or tostring(b)) end
	return if last then "FINAL ROUND" else "ROUND "..n,if mine==his then (if mine==0 then "" elseif mine==1 then "One round each" else "Level") elseif mine>his then "You lead, "..score(mine,his) else (who or "He").." leads, "..score(his,mine)
end
-- (26/12, Server/LastJutsu) One round each, one jutsu left: the one he keeps, and how to take another while it is announced.
function P.last(h,touch:boolean?,pad:boolean?):(string,string)
	local own=h and h.last and h.techniques and h.techniques[h.last.slot]
	local many=0
	for _,t in (h and h.techniques) or {} do if not t.locked then many+=1 end end
	local how=if touch then "tap it" elseif pad then "R1 and its button" else "1 to "..#((h and h.techniques) or {})
	return "ONE  JUTSU  LEFT",(if own then "You keep "..(own.card or own.name or "one") else "One each, once")..(if own and many>1 then ". Another one: "..Controls.padText(how) else "")
end
-- Which moment it is: "line" (he speaks: nothing of ours), "poster", "names", "round", "begin", and how long it has been.
function P.moment(data,total:number,phase:string?,since:number?):(string,number)
	local left=data.intro or 0
	local begin=Config.IntroBegin or .75
	if left<begin then return "begin",begin-left end
	if data.dare then
		if phase=="vs" then return "poster",since or 0 end
		return "line",0
	end
	return if (data.round or 1)>1 then "round" else "names",total-left
end

-- ------------------------------------------------------------------ making
-- A name in Lame with a line round it: the same word, whole, `AROUND` times under it.
local function named(parent,z)
	local hold=K.make("Frame",parent,{Name="Name",BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),ZIndex=z})
	local q={gui=hold,width=0}
	-- `room`: a longer one is written smaller. Gives the size it took.
	function q.set(text,cap,edge,out,room)
		local key=text.."|"..math.floor(cap*10).."|"..math.floor(room or 0)
		if q.key==key then return q.cap end
		q.key=key
		hold:ClearAllChildren()
		-- (a player's name is his own: « Mimi_Lune » is two words; one of another alphabet is written whole, with the same line)
		local spelled=I.spell(text)
		if not spelled then
			local wide=room or cap*14
			local t=I.text(hold,text,cap*1.5,"strong",C.ivory,{Name="Plain",AutomaticSize=Enum.AutomaticSize.None,TextScaled=true,Position=UDim2.fromOffset(0,-cap*.32),Size=UDim2.fromOffset(wide,cap*1.64),ZIndex=z+1})
			K.make("UITextSizeConstraint",t,{MaxTextSize=math.max(13,math.floor(cap*1.5)),MinTextSize=13})
			K.make("UIStroke",t,{Color=out,Thickness=edge,LineJoinMode=Enum.LineJoinMode.Round})
			q.width,q.cap=wide,cap
			return cap
		end
		text=spelled
		local probe=I.word(hold,cap,C.ivory,{ZIndex=z+1},P.CUT);probe.set(text,true)
		if room and probe.width>room then
			cap*=room/probe.width
			probe.gui:Destroy();probe=I.word(hold,cap,C.ivory,{ZIndex=z+1},P.CUT);probe.set(text,true)
		end
		for k=1,P.AROUND do
			local a=k/P.AROUND*2*math.pi
			I.word(hold,cap,out,{Position=UDim2.fromOffset(math.cos(a)*edge,math.sin(a)*edge),ZIndex=z}).set(text,false)
		end
		q.width,q.cap=probe.width,cap
		return cap
	end
	return q
end
P.named=named -- (Client/DuelPage: a name over a body)
function P.new(ui)
	local self=setmetatable({ui=ui,on=false,mode=nil,bodies={}},P)
	local ground=K.make("Frame",ui.glass or ui.gui,{Name="FightPosterGround",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=if ui.glass then 40 else 68})
	self.ground=ground
	-- (his night over the other's: the other's brush throws its drops across the blade)
	self.night,self.dots,self.wash,self.holds={},{},{},{}
	for i=1,2 do
		local z=if i==1 then 4 else 1
		self.night[i]=K.make("Frame",ground,{Name="Night",BackgroundColor3=P.NIGHT[i],BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),ZIndex=z})
		self.dots[i]=I.draw(ground,"dots",P.DOTS[i],{ImageTransparency=if i==1 then .78 else .80,ZIndex=z+1})
		self.wash[i]=I.draw(ground,"sp_duels",P.WASH[i],{ImageTransparency=.1,ZIndex=z+2})
		self.holds[i]=K.make("Frame",ground,{Name=if i==1 then "Him" else "Rival",BackgroundTransparency=1,ZIndex=8})
	end
	self.arms={};for k=1,P.ARM[2] do self.arms[k]=I.draw(ground,"sp_duels",P.WASH[1],{ImageTransparency=.1,ZIndex=6}) end
	-- (the brush of the menu turned over for the other, the dots for him)
	F.mirror(self.dots[1],640,512);F.mirror(self.wash[2],420,420)
	self.blade=K.make("Frame",ground,{Name="Blade",BackgroundColor3=C.ivory,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),ZIndex=9})
	local root=K.make("Frame",ui.gui,{Name="FightPoster",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=70})
	self.root=root
	self.names,self.subs,self.halos={},{},{}
	for i=1,2 do
		self.names[i]=named(root,5)
		self.subs[i]=F.words(root,22,"half",P.PALE[i],{Name="Sub",ZIndex=6,AnchorPoint=Vector2.new(i-1,0),TextXAlignment=if i==1 then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right})
		self.halos[i]=F.halo(self.subs[i],2,P.OUT[i])
	end
	self.place_=F.words(root,20,"half",P.PALE[2],{Name="Place",ZIndex=6});self.placeHalo=F.halo(self.place_,2,P.OUT[2])
	self.disc=I.draw(root,"disc",C.ivory,{AnchorPoint=Vector2.new(.5,.5),Rotation=-8,ZIndex=4})
	self.kunai=I.sign(self.disc,"duels",10,P.INK,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.489),ZIndex=5})
	self.discScale=K.make("UIScale",self.disc,{Scale=1})
	self.big=named(root,8)
	self.bigLine=I.shape(root,"ligne",C.red,{AnchorPoint=Vector2.new(.5,0),ZIndex=8})
	self.note=F.words(root,24,"half",C.ivory,{Name="Note",AnchorPoint=Vector2.new(.5,0),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=9});self.noteHalo=F.halo(self.note,2.4,C.night)
	self.conn=RunService.RenderStepped:Connect(function() if self.mode then pcall(self.step,self) end end)
	return self
end
function P:turn(on:boolean) if on~=self.on then self.on=on;if not on then self:close() end end end
function P:close()
	self.mode=nil;self.epoch=nil
	self.ground.Visible=false;self.root.Visible=false
	for i,b in self.bodies do if b then b:gone() end;self.bodies[i]=nil end
end

-- ------------------------------------------------------------------ places
function P:lay()
	local ui=self.ui
	local view=ui.gui.AbsoluteSize
	local glass=if ui.glass then self.ground.AbsoluteSize else view
	local off=ui.gui.AbsolutePosition-self.ground.AbsolutePosition
	local bar=K.bar()
	local key=table.concat({math.floor(view.X),math.floor(view.Y),math.floor(glass.X),math.floor(off.X),math.floor(bar)}," ")
	if key==self.laid then return end
	self.laid=key;self.saidFor=nil
	local M,u=P.measures(view.X,view.Y)
	self.M,self.u,self.view=M,u,view
	local W,H=view.X,view.Y
	local function px(v) return v*u end
	-- the two nights: the other's whole, his over it, turned as the blade
	local lean,nx,ny=P.lean(M,W,H)
	local long=math.sqrt(glass.X^2+glass.Y^2)*1.3
	local mid=Vector2.new(P.edge(M,W,H,H/2),H/2)+off
	self.off=off
	self.night[2].Size=UDim2.fromScale(1,1);self.night[2].Position=UDim2.fromScale(.5,.5)
	local wide=glass.X*1.2
	self.night[1].Size=UDim2.fromOffset(wide,long);self.night[1].Rotation=math.deg(lean);self.nightAt=mid-Vector2.new(nx,ny)*(wide/2)
	self.blade.Size=UDim2.fromOffset(math.max(2,px(M.blade[3])*math.cos(lean)),long);self.blade.Rotation=math.deg(lean);self.blade.Position=UDim2.fromOffset(mid.X,mid.Y)
	for i=1,2 do
		local d=self.dots[i]
		d.Visible=M.dots~=nil
		if M.dots then
			local at=M.dots[i]
			d.Size=UDim2.fromOffset(px(at[3]),px(at[4]))
			d.Position=UDim2.fromOffset(if i==1 then px(at[1]) else glass.X-px(at[1])-px(at[3]),px(at[2]))
		end
		local s=M.wash[i]
		local x,y,w,h=off.X+W*s[1]-px(s[3]/2),off.Y+H-px(s[2]+s[4]/2),px(s[3]),px(s[4])
		local g=self.wash[i]
		g.Position=UDim2.fromOffset(x,y)
		if i==2 then g.Size=UDim2.fromOffset(w,h) else
			-- his is in two: all of it above, and below no further than the blade
			local part,n=P.ARM[1],P.ARM[2]
			g.Size=UDim2.fromOffset(w,math.floor(h*part));g.ImageRectSize=Vector2.new(420,420*math.floor(h*part)/h)
			for k,arm in self.arms do
				local a,b=math.floor(h*(part+(1-part)*(k-1)/n)),math.floor(h*(part+(1-part)*k/n))
				local stop=math.clamp((off.X+P.edge(M,W,H,y-off.Y+(a+b)/2)-x)/w,.1,1)
				arm.Position=UDim2.fromOffset(x,y+a);arm.Size=UDim2.fromOffset(w*stop,b-a)
				arm.ImageRectOffset=Vector2.new(0,420*a/h);arm.ImageRectSize=Vector2.new(420*stop,420*(b-a)/h)
			end
		end
		local b=M.body[i]
		self.holds[i].Size=UDim2.fromOffset(px(b[3]),px(b[3]))
	end
	self.disc.Size=UDim2.fromOffset(px(M.disc[1]),px(M.disc[1]));self.disc.Position=UDim2.fromOffset(mid.X-off.X,mid.Y-off.Y);self.kunai.Size=UDim2.fromOffset(px(M.disc[2]),px(M.disc[2]))
end
-- What is written, for this duel.
function P:say(data,h,b)
	local M,u=self.M,self.u
	local W,H=self.view.X,self.view.Y
	local ui=self.ui
	local phone=M==P.PHONE
	local function px(v) return v*u end
	local function size(v) return math.max(v*F.EM*u,if phone then K.LEAST.read else 14) end
	local function top(baseline,z) return baseline-z*F.BASE/F.EM end
	-- his name starts past Roblox's own buttons, which stand at the top left
	local bar=K.bar()
	local x=if bar>0 and px(M.name[2]-M.name[4])<60 then math.max(px(M.name[1]),bar+14) else px(M.name[1])
	local cap=self.names[1].set(ui.fullName(h),px(M.name[3]),px(M.name[4]),P.OUT[1],P.edge(M,W,H,px(M.name[2]+M.name[3]))-x-px(40))
	self.at={{x=x,y=px(M.name[2])}}
	local right=W-px(M.other[1])
	local low=H-px(M.other[2])
	local cap2=self.names[2].set(ui.fullName(b),px(M.other[3]),px(M.other[4]),P.OUT[2],right-P.edge(M,W,H,low)-px(36))
	-- (a smaller name keeps its foot where the line under it expects it)
	self.at[1].y+=px(M.name[3])-cap
	self.at[2]={x=right-self.names[2].width,y=low+px(M.other[3])-cap2}
	local sub={P.standing(ui.kits and ui.kits.ranked,if ui.kits and ui.kits.ranked then nil else ui.subtitle and ui.subtitle(h)),P.other(data.dare,ui.subtitle and ui.subtitle(b))}
	for i=1,2 do
		local m=if i==1 then M.sub else M.otherSub
		local t=self.subs[i]
		local z=size(m[3])
		t.TextSize=z;t.Size=UDim2.fromOffset(0,z);t.Text=sub[i]
		self.at[i].sub=Vector2.new(if i==1 then x+px(M.sub[1]-M.name[1]) else W-px(m[1]),top(if i==1 then px(m[2]) else H-px(m[2]),z))
	end
	local p=self.place_
	if M.place then
		local z=size(M.place[3])
		p.TextSize=z;p.Size=UDim2.fromOffset(0,z);p.Text=P.where(data)
		-- (at the foot of the blade on the poster; over the street there is no blade: under his name's margin)
		self.placeAt={UDim2.fromOffset(P.edge(M,W,H,H)+px(M.place[1]),top(H-px(M.place[2]),z)),UDim2.fromOffset(px(M.name[1]),top(H-px(M.place[2]),z))}
	end
end
-- ROUND 2, BEGIN, K.O.: one word, a red line under it, a line of words. `down`: its middle, down the screen.
function P:shout(word:string,note:string,down:number?)
	local M,u=self.M,self.u
	if self.shouted==word.."|"..note..self.laid then return end
	self.shouted=word.."|"..note..self.laid
	local cap=self.big.set(word,M.big[2]*u,M.big[3]*u,C.night,self.view.X*.8)
	self.bigAt=Vector2.new(self.view.X/2-self.big.width/2,self.view.Y*(down or M.big[1])-cap/2)
	self.bigLine.Size=UDim2.fromOffset(self.big.width*1.02,M.under*u);self.bigLine.Position=UDim2.fromOffset(self.view.X/2,self.bigAt.Y+cap*1.12)
	local z=math.max(M.note*F.EM*u,14)
	self.note.TextSize=z;self.note.Size=UDim2.fromOffset(0,z);self.note.Text=note
	self.note.Position=UDim2.fromOffset(self.view.X/2,self.bigAt.Y+cap*1.12+(M.under+8)*u)
end

-- ------------------------------------------------------------------ what it follows
-- (Client/UI, each time it draws: `now` the server's clock)
-- (27/12, the DESIGN's run: « K.O. garde l'ancienne lettre rouge et blanche ») K.O. in the same hand, struck under the two
-- bodies (as the old one: UI.KO_AT): the one who stands and the one who fell both in sight.
P.KO=.82
function P:fallen(data,h,b)
	if self.epoch~=data.epoch or not self.at then self:close();self.epoch=data.epoch;self:lay();self:say(data,h,b) end
	self:lay()
	self:shout("K.O.","",P.KO)
	if self.mode~="ko" then self.mode="ko";self.t0=os.clock();self.still=K.reduced() end
	self:step()
end
function P:follow(data,h,b,now:number)
	if not self.on then return end
	if data.phase=="Duel" and data.ko==true and (data.intro or 0)<=0 and h and b then return self:fallen(data,h,b) end
	if data.phase~="Duel" or (data.intro or 0)<=0 or not h or not b then
		if self.mode then self:close() end
		return
	end
	if self.epoch~=data.epoch then self:close();self.epoch=data.epoch;self.total=data.intro;self.made=0 end
	self.total=math.max(self.total or 0,data.intro)
	self:lay()
	local ui=self.ui
	-- (27/12) said again when what is said has changed: a name that comes after the first picture
	local said=table.concat({self.laid,tostring(data.epoch),ui.fullName(h),ui.fullName(b),tostring(h.whoSub),tostring(b.whoSub),if data.dare then "dare" else ""},"|")
	if self.saidFor~=said then self.saidFor=said;self:say(data,h,b) end
	local phase,since=nil,nil
	if data.dare then phase,since=ui.darePhase(data.dare,now) end
	local mode,t=P.moment(data,self.total,phase,since)
	if mode=="round" and data.lastJutsu then self:shout(P.last(h,data.touch,data.gamepad)) elseif mode=="round" then self:shout(P.round(data.round or 1,data.wins,data.roundsToWin,F.written(b,data) or F.named(ui.fullName(b)))) elseif mode=="begin" then self:shout("BEGIN","") end
	if self.mode~=mode then self.mode=mode;self.t0=os.clock()-(if mode=="begin" then 0 else t);self.still=K.reduced();if mode=="poster" then K.sound("brush") end end
	self:step()
end
-- (each frame, Client/Main hands the two bodies: Client/UI.faceCams) One a frame, while the other speaks.
function P:see(data,mine,theirs)
	if not self.on or not self.mode or not data.dare or (data.dare.vsFor or 1)<=0 or self.mode=="begin" then return end
	for i,model in {mine or false,theirs or false} do
		-- (one still being dressed: at the next frame)
		if model and self.bodies[i]==nil and model:FindFirstChild("HumanoidRootPart") and model:FindFirstChild("Head") and Dressed.ready(model) then
			local ok,made=pcall(Body.new,self.holds[i],model,{moves={{"Guard",0}},face=P.FACE[i],turn=P.TURN[i],z=2})
			if not ok then warn("[FightPoster] "..tostring(made)) end
			self.bodies[i]=ok and made or false
			return
		end
	end
end

-- ------------------------------------------------------------------ what moves
local function ease(t,from,long) local k=math.clamp((t-from)/long,0,1);return 1-(1-k)^3 end
function P:step()
	local mode=self.mode
	if not mode or not self.at then return end
	local t=if self.still then 99 else os.clock()-self.t0
	local u=self.u
	local M=self.M
	local poster,names=mode=="poster",mode=="names"
	self.root.Visible=mode~="line"
	self.ground.Visible=poster
	self.disc.Visible=poster
	for i=1,2 do self.holds[i].Visible=poster end
	local big=mode=="round" or mode=="begin" or mode=="ko"
	self.big.gui.Visible=big;self.bigLine.Visible=big;self.note.Visible=big and self.note.Text~=""
	self.place_.Visible=(poster or names) and M.place~=nil
	-- (over the street the words are ivory and need their line; on the night they do not)
	if self.film~=names then
		self.film=names
		for i,t in {self.subs[1],self.subs[2],self.place_} do t.TextColor3=if names then C.ivory else P.PALE[math.min(i,2)] end
		for _,h in {self.halos[1],self.halos[2],self.placeHalo} do h.Enabled=names;h.Thickness=2.6 end
		-- (27/12, the DESIGN's run: « la ligne sous le nom passe derrière la jambe ») pale words on a bare leg: their dark line
		-- stays on the poster too, unseen on the night it has the colour of
		if not names then self.halos[2].Enabled=true end
	end
	if self.placeAt then self.place_.Position=self.placeAt[if names then 2 else 1] end
	-- which of the two is on the screen: both on the poster, one after the other while the lens goes from one to the other
	local half=(self.total or 2.6)*.5
	local from={if poster then .16 else .10,if poster then .24 else half+.06}
	for i=1,2 do
		local on=poster or (names and (if i==1 then t<half else t>=half))
		local k=ease(t,from[i],.18)
		local q,at=self.names[i],self.at[i]
		q.gui.Visible=on and k>0
		local slide=(1-k)*60*u*(if i==1 then -1 else 1)
		q.gui.Position=UDim2.fromOffset(at.x+slide,at.y)
		local s=self.subs[i]
		s.Visible=on
		s.TextTransparency=1-ease(t,from[i]+.14,.16);self.halos[i].Transparency=s.TextTransparency
		s.Position=UDim2.fromOffset(at.sub.X+slide,at.sub.Y)
	end
	self.place_.TextTransparency=1-ease(t,.34,.2);self.placeHalo.Transparency=self.place_.TextTransparency
	if poster then
		-- the blow: his night comes from his side, the blade is there with it; then the two of them
		local blow=ease(t,0,.16)
		local lean,nx,ny=P.lean(M,self.view.X,self.view.Y)
		local far=(1-blow)*self.view.X*.35
		self.night[1].Position=UDim2.fromOffset(self.nightAt.X-nx*far,self.nightAt.Y-ny*far)
		self.night[2].BackgroundTransparency=.04+.96*(1-ease(t,0,.08));self.night[1].BackgroundTransparency=.04
		self.blade.BackgroundTransparency=if blow>.6 then 0 else 1
		for i=1,2 do
			local k=ease(t,.06,.26)
			local b=M.body[i]
			-- (they lean towards each other for as long as it lasts)
			local drift=if self.still then 0 else math.min(t,2.5)*M.drift*u*(if i==1 then 1 else -1)
			local side=if i==1 then -1 else 1
			self.holds[i].Position=UDim2.fromOffset(self.off.X+self.view.X*b[1]-b[3]*u/2+side*(1-k)*140*u+drift,self.off.Y+self.view.Y-(b[2]+b[3])*u)
			local body=self.bodies[i]
			if body then body:show(ease(t,.04,.12));body:pose(99) end
			self.wash[i].ImageTransparency=1-.9*ease(t,.08,.22)
			self.dots[i].ImageTransparency=1-(if i==1 then .22 else .20)*ease(t,.1,.2)
		end
		for _,arm in self.arms do arm.ImageTransparency=self.wash[1].ImageTransparency end
		local pop=ease(t,.30,.16)
		self.disc.ImageTransparency=1-math.min(1,pop*1.6);self.kunai.ImageTransparency=self.disc.ImageTransparency
		self.discScale.Scale=1+.7*(1-pop)
	end
	if big and self.bigAt then
		local k=ease(t,0,.14)
		self.big.gui.Position=UDim2.fromOffset(self.bigAt.X,self.bigAt.Y-(1-k)*(if mode=="ko" then 80 else 26)*u)
		self.big.gui.Visible=k>.15
		self.bigLine.ImageTransparency=1-ease(t,.08,.14)
		self.note.TextTransparency=1-ease(t,.12,.16);self.noteHalo.Transparency=self.note.TextTransparency
	end
end
return P
