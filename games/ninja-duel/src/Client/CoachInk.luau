-- (DEV 26/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/premier-combat*.svg, ECRANS.md « Premier combat »)
-- What he is asked to do now, on a stroke of night in the middle of the fight: the key (under a finger the button's own
-- sign), one sentence, why. One thing at a time, gone once it is done; what the game counts of it fills the stroke. Over it,
-- a stone for each thing to learn, lit once he knows it. It takes the place of Client/UI's black card (UI:coachPrompt), which
-- the same lines feed: the first fight's coach (Server/Coach), a kit's training (Server/Tutorial). Under a finger the button
-- it speaks of is lit where it is (Client/FightTouch), the others step back.
--   CoachInk.new(root,send)       in Client/FightHud's page
--   coach:place(view,k,u,phone)   k: the mock-up's pixels in the page's units
--   coach:read(data,hand,left)    "keys", "pad", "touch"; what the server says now; `left`: where « I know how to fight »
--                                 starts from the left, when the corner is taken
--   coach:step(dt)
-- Presentation only. « I know how to fight » sends what holding Backspace did (TutorialSkip): the server keeps the lines.
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Controls=require(Shared.Controls)
local PlayTexts=require(Shared.PlayTexts)
local FirstMinute=require(Shared.FirstMinute)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local C=I.C
local L={}
L.__index=L
-- the mock-ups' places: the line's own corner from the middle of the screen (px of theirs) and the height it stands at (a part
-- of it); then, from that corner, the stroke, the key or the sign, the two sentences {x, baseline, size}; the stones from the
-- top; « I know how to fight »: its words' right edge and their baseline from the right and the foot, their size, the gap to
-- its key, the key's top from the foot and its side
L.WIDE={at={-296,.665},stroke={-70,-30,700,150},key={0,18,56},title={80,42,28},why={80,76,19},room=470,stones={168,44,16,18},skip={64,37,19,32,60,28}}
L.PHONE={at={-168.8,.60},stroke={-34,-16,384,82},key={0,6,34},title={46,22,15.5},why={46,42,13.5},room=276,stones={88,25,11.2,12.6}}
L.PALE,L.WASH=Color3.fromHex("#C9D3F0"),Color3.fromHex("#4A66B8")
L.TIME={come=.18,go=.16,fill=.16}
L.MANY=9 -- more things than that to learn: a stroke that fills, not a row of stones

-- ------------------------------------------------------------------ pure
-- What a phone's button is called on it, and its sign, for each thing asked.
L.SIGNS={move="way",strike="strike",guard="guard",escape="dash",grab="grab",tool="tool",sprint="run",jump="jump",lock="lock",dodge="dash",wall="jump",string="strike",heavy="heavy",routeSide="dash",routeDown="heavy",launch="heavy",
	chase="jump",air="strike",airFinish="heavy",runStrike="strike",evade="dash",substitute="dash",interrupt="strike",throwBreak="grab",awaken="awaken",ultimate="lightning"}
local NUMBERS={["2"]="two",["3"]="three",["4"]="four",["5"]="five",["6"]="six"}
local NAMED={WASD=true,ZQSD=true,LMB=true,RMB=true,MMB=true,SPACE=true,SHIFT=true,CTRL=true,TAB=true,ALT=true,BACKSPACE=true,TOUCHPAD=true,VIEW=true,OPTIONS=true}
-- Whether a word is a key as it is written on it (its marks aside).
function L.isKey(word:string):boolean
	local bare=string.gsub(word,"[,%.]+$","")
	return NAMED[bare]==true or string.find(bare,"^[LR][%dTBS]%d?$")~=nil or (utf8.len(bare)==1 and string.find(bare,"%l")==nil)
end
local function capital(s:string):string return (string.gsub(s,"^%l",function(c) return string.char(string.byte(c)-32) end)) end
-- The keys a text starts with, held together or alone (« L1 + □ », « D-pad ↓ », « L stick », « Q »), and what is left of it.
local function head(s:string):(string?,string)
	local function one(t:string):string?
		local long=string.match(t,"^D%-pad %S+") or string.match(t,"^[LR] stick")
		if long then return long end
		if string.find(t,"^%d %l") then return nil end -- (« 2 hits »: a number, not its key)
		local w=string.match(t,"^%S+")
		return if w and L.isKey(w) then w else nil
	end
	local keys,rest={},s
	while true do
		local k=one(rest)
		if not k then break end
		table.insert(keys,(string.gsub(k,",$","")))
		rest=string.sub(rest,#k+1)
		local after=string.match(rest,"^ %+ (.+)$")
		if not after or not one(after) then break end
		rest=after
	end
	if #keys==0 then return nil,s end
	return table.concat(keys," + "),(string.gsub(rest,"^%s+",""))
end
-- A key and its moment as the server writes them (« Hold F », « LMB x3 », « Q as his blow lands », « 2 hits, then RMB »): the
-- keys alone for the cap, or none, and how they are pressed.
function L.split(raw:string?):(string?,string)
	local s=raw or ""
	-- a direction with a key
	local k=string.match(s,"^Direction %+ (%S+)$") or string.match(s,"^L stick %+ (%S+)$")
	if k and L.isKey(k) then return k,"With a direction" end
	-- held
	local held=string.match(s,"^Hold (.+)$")
	if held then
		local keys,rest=head(held)
		if keys then
			local n=select(2,string.gsub(keys," %+ ",""))+1
			if n>2 then return keys,"Hold the first two, press the last" elseif n==2 then return keys,"Hold the first, press the last" end
			local with=string.match(rest,"^%+ (.+)$")
			return keys,if with then "Hold it and "..with elseif rest=="" then "Hold it" else "Hold it "..rest
		end
	end
	-- its key, then its moment
	local keys,rest=head(s)
	if keys then
		local n=string.match(rest,"^x(%d)$")
		if n then return keys,capital(NUMBERS[n] or n).." times" end
		return keys,capital((string.gsub(rest,"^%((.-)%)$","%1")))
	end
	-- something before it
	local first,x,y=string.match(s,"^(.-),? then (%S+) or (%S+)$")
	if first and L.isKey(x) and L.isKey(y) then return x.." / "..y,capital(first)..", then press one" end
	local before,last=string.match(s,"^(.-),? then (%S+)$")
	if before and L.isKey(last) then return last,capital((string.gsub(before,"^(%d)",function(d) return NUMBERS[d] or d end)))..", then press it" end
	return nil,capital(s)
end
-- What a phone player does for a key's moment: the button's own word in the key's place (`name`: a technique's).
local JOINED={As=true,During=true,After=true,In=true,Twice=true,At=true}
function L.tapped(id:string?,how:string,name:string?):string
	if id=="move" then return "Drag on the left of the screen" elseif id=="sprint" then return "Push the stick further" elseif id=="sealPage" then return "Tap Seals, then its jutsu" end
	local button=FirstMinute.Button[id or ""]
	local word=if button=="Attack" then "Strike" elseif button=="Dodge" then "Dash" else button or name
	if not word then return how end
	if how=="Hold it" then return "Hold "..word end
	if how=="" then return "Tap "..word end
	local n=string.match(how,"^(%a+) times$")
	if n then return "Tap "..word.." "..string.gsub(n,"^%u",function(c) return string.char(string.byte(c)+32) end).." times" end
	local first=string.match(how,"^(.+), then press %a+$")
	if first then return first..", then tap "..word end
	return "Tap "..word..(if JOINED[string.match(how,"^%a+") or ""] then " " else ": ")..(string.gsub(how,"^%u",function(c) return string.char(string.byte(c)+32) end))
end
-- What he reads: {cap, sign, title, why}. `fill`: {jutsu, tool, sign}.
function L.words(tut:any,hand:string,fill:any?):any
	local raw=if hand=="pad" then Controls.padText(tut.pad or "") else Controls.localize(tut.key or "")
	local cap,how=L.split(raw)
	local out={cap=if hand=="touch" then nil else cap,sign=if hand=="touch" then (fill and fill.sign) or L.SIGNS[tut.id or ""] else nil}
	local mine=tut.coach and PlayTexts.Coach[tut.id or ""] or nil
	local function filled(s) return (string.gsub(s,"{(%w+)}",function(k) return tostring((fill or {})[k] or k) end)) end
	if mine and mine.say then
		out.title=filled(if hand=="touch" and mine.tap then mine.tap else mine.say)
		out.why=filled(if hand=="touch" and mine.tapWhy then mine.tapWhy else mine.why or "")
	else
		out.title=F.plain(tut.title or "")
		out.why=if hand=="touch" then tut.touch or L.tapped(tut.id,how,if string.find(tostring(tut.id),"^jutsu%d$") then (fill and fill.jutsu) or "its button" else nil) else how
	end
	return out
end
-- How many he knows, of how many: {known, total}.
function L.known(tut:any):(number,number) return math.max(0,(tut.index or 1)-(if tut.done then 0 else 1)),math.max(1,tut.total or 1) end

-- ------------------------------------------------------------------ making
function L.new(root,send:((string)->())?)
	local self=setmetatable({root=root,send=send,x=0,part=0,stones={},seen=false},L)
	local box=K.make("Frame",root,{Name="Lesson",BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),Visible=false,ZIndex=7})
	self.box=box
	self.stroke=I.draw(box,"stroke",C.night,{Name="Stroke",ZIndex=1})
	-- what is counted, over the night: the same stroke, cut where he is
	self.fill=I.draw(box,"stroke",L.WASH,{Name="Counted",ZIndex=2,Visible=false})
	self.key=F.key(box,C.ivory,C.ink)
	self.sign=I.sign(box,"guard",10,C.ivory,{ZIndex=4,Visible=false})
	self.title=F.words(box,28,"strong",C.ivory,{Name="Title",ZIndex=4});self.why=F.words(box,19,"body",L.PALE,{Name="Why",ZIndex=4})
	local row=K.make("Frame",root,{Name="Stones",BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),Visible=false,ZIndex=4})
	self.row=row
	self.bar=require(script.Parent.InkBar).new(row,C.ivory,C.night,4)
	self.barWords=F.words(row,17,"strong",C.ivory,{Name="Of",ZIndex=5});self.barHalo=F.halo(self.barWords,2.5)
	local skip={key=F.key(root,C.ivory,C.ink),word=F.words(root,19,"half",C.ivory,{Name="Skip",AnchorPoint=Vector2.new(1,0),TextXAlignment=Enum.TextXAlignment.Right,ZIndex=6,Visible=false})}
	skip.key.cap.Visible=false;skip.halo=F.halo(skip.word,2.5)
	self.skip=skip
	UIS.InputBegan:Connect(function(input,processed)
		if processed or not self.offers or input.KeyCode.Name~="P" then return end
		self.offers=false
		if self.send then self.send("TutorialSkip") end
	end)
	return self
end

-- ------------------------------------------------------------------ places
function L:place(view:Vector2,k:number,u:number,phone:boolean)
	local M=if phone then L.PHONE else L.WIDE
	-- (its phone's mock-up is 844 wide; FightHud counts a phone in the computer's pixels)
	if phone then k=k/F.PHONE;u=u/F.PHONE end
	self.M,self.k,self.u,self.view=M,k,u,view
	local function px(v) return v*k end
	self.box.Position=UDim2.new(.5,px(M.at[1]),M.at[2],0)
	local s=M.stroke
	self.inkAt={px(s[1]),px(s[2]),px(s[3]),px(s[4])}
	self.key.z=px(M.key[3]);self.key.for_=nil;self.key.cap.Position=UDim2.fromOffset(px(M.key[1]),px(M.key[2]));self.key.corner.CornerRadius=UDim.new(0,px(6))
	self.sign.Position=UDim2.fromOffset(px(M.key[1]),px(M.key[2]));self.sign.Size=UDim2.fromOffset(px(M.key[3]),px(M.key[3]))
	self.row.Position=UDim2.new(.5,0,0,px(M.stones[1]))
	self.shown=nil;self.counted=nil
	self:write()
end
-- The words where they go: after the key, however wide it is; too long, a little smaller, else on two rows.
function L:write()
	local q,M=self.q,self.M
	if not q or not M then return end
	local s=(self.k/self.u)
	local function px(v) return v*self.k end
	local function size(v) return math.max(v*F.EM*self.u,K.LEAST.read)*s end
	self.key.cap.Visible=q.cap~=nil
	if q.cap then F.write(self.key,q.cap) end
	self.sign.Visible=q.sign~=nil
	if q.sign then F.resign(self.sign,q.sign) end
	local from=if q.cap then math.max(px(M.title[1]),self.key.cap.Size.X.Offset+px(M.title[1]-M.key[3])) elseif q.sign then px(M.title[1]) else 0
	local room=px(M.room+M.title[1])-from
	local function put(t,x,baseline,z)
		t.TextWrapped=false;t.AutomaticSize=Enum.AutomaticSize.X
		t.TextSize=z;t.Size=UDim2.fromOffset(0,z)
		local wide=t.TextBounds.X*s
		if wide>room then z=math.max(K.LEAST.read*s,z*room/wide);t.TextSize=z;t.Size=UDim2.fromOffset(0,z) end
		t.Position=UDim2.fromOffset(x,px(baseline)-z*F.BASE/F.EM)
	end
	self.title.Text,self.why.Text=q.title,q.why
	-- (one sentence alone stands in the middle of the stroke)
	local alone=q.why==""
	put(self.title,from,if alone then (M.title[2]+M.why[2])/2 else M.title[2],size(M.title[3]));put(self.why,from,M.why[2],size(M.why[3]))
	-- a longer line, a longer stroke
	local wide=math.max(self.title.TextBounds.X,self.why.TextBounds.X)*s
	self.inkAt[3]=math.max(px(M.stroke[3]),from-self.inkAt[1]+wide+px(M.stroke[4]*.6))
	self.wrote=self.title.TextBounds.X+self.why.TextBounds.X
end
-- The stones, or the stroke that fills.
function L:count(known:number,total:number)
	local key=known.."/"..total
	if key==self.counted or not self.M then return end
	self.counted=key
	local M=self.M.stones
	local function px(v) return v*self.k end
	local many=total>=L.MANY
	for i=1,if many then 0 else total do
		local g=self.stones[i]
		if not g then g=K.make("Frame",self.row,{Name="Stone",BackgroundColor3=C.ivory,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Rotation=45,ZIndex=4});self.stones[i]=g end
		local side=px((M[3]+M[4])/2/math.sqrt(2))
		g.Size=UDim2.fromOffset(side,side);g.Position=UDim2.fromOffset(px((i-(total+1)/2)*M[2]),0);g.BackgroundTransparency=if i<=known then 0 else .65
	end
	for i,g in self.stones do g.Visible=not many and i<=total end
	self.bar:show(many);self.barWords.Visible=many
	if many then
		local w,h=px(M[2]*4.4),px(M[4]*.62)
		self.bar:lay(-w/2,-h/2,w,h);self.bar:set(known/total)
		local z=math.max(M[3]*1.05*F.EM*self.u,K.LEAST.read)*self.k/self.u
		self.barWords.Text=(known+1<=total and known+1 or total).." of "..total;self.barWords.TextSize=z;self.barWords.Size=UDim2.fromOffset(0,z);self.barWords.Position=UDim2.fromOffset(w/2+px(12),-z/2)
	end
end

-- ------------------------------------------------------------------ what is told
function L:read(data:any,hand:string,left:number?)
	local duel=data.phase=="Duel" and data.spectate~=true
	local tut=if duel then data.tutorial else nil
	-- how far he is: there between two lines of the coach too (`lesson`)
	local lesson=if duel then data.lesson else nil
	local known,total=nil,nil
	if lesson then known,total=lesson[1],lesson[2] elseif tut then known,total=L.known(tut) end
	self.row.Visible=total~=nil
	if total then self:count(known,total) end
	self.seen=tut~=nil
	if tut then
		local h=data.human
		local n=tonumber(string.match(tostring(tut.id),"^jutsu(%d)$")) or (if tut.id=="signature" then data.firstSlot else nil)
		local tech=n and h and h.techniques and h.techniques[n]
		local def=require(Shared.Fighters)[h and h.fighterId or ""]
		local fill={jutsu=tech and (tech.card or tech.name) or "your jutsu",tool=if def and def.Tool=="Sand" then "sand" else "kunai",sign=tech and F.sign(tech.id) or nil}
		local key=table.concat({tostring(tut.id),tut.title or "",tut.key or "",hand,fill.jutsu},"|")
		if key~=self.of then
			self.of=key;self.q=L.words(tut,hand,fill)
			self.x=0;self.part=0;self:write()
		end
		self.goal=if tut.done then 1 elseif tut.of and tut.of>0 then (tut.got or 0)/tut.of else 0
	end
	-- « I know how to fight »: in his first fight, where there is a key for it; a training: what passes a step
	local training=tut~=nil and not tut.coach
	self.offers=lesson~=nil and not data.ko
	local pass=if hand=="pad" then Controls.padText(Controls.PadLabel.Skip or "TOUCHPAD") else nil
	self:tell(if hand=="touch" then nil elseif self.offers then {pass or "P","I know how to fight"} elseif training then {pass or "Backspace","Next step, hold to leave"} else nil,left)
end
function L:tell(q:any?,left:number?)
	local skip=self.skip
	local M=L.WIDE.skip
	local shows=q~=nil and self.M==L.WIDE
	skip.key.cap.Visible=shows;skip.word.Visible=shows
	if not shows then self.shown=nil return end
	local key=table.concat({q[1],q[2],tostring(self.k),tostring(left)},"|")
	if key==self.shown and skip.wide==skip.word.TextBounds.X then return end
	self.shown=key
	local k=self.k
	local z=math.max(M[3]*F.EM*self.u,K.LEAST.read)*k/self.u
	skip.word.Text=q[2];skip.word.TextSize=z;skip.word.Size=UDim2.fromOffset(0,z)
	skip.wide=skip.word.TextBounds.X
	skip.key.z=M[6]*k;skip.key.for_=nil;F.write(skip.key,q[1])
	local top=-M[2]*k-z*F.BASE/F.EM
	if left then
		skip.word.AnchorPoint=Vector2.zero
		skip.key.cap.Position=UDim2.new(0,left,1,-M[5]*k);skip.word.Position=UDim2.new(0,left+skip.key.cap.Size.X.Offset+M[4]*k,1,top)
	else
		skip.word.AnchorPoint=Vector2.new(1,0)
		skip.word.Position=UDim2.new(1,-M[1]*k,1,top)
		skip.key.cap.Position=UDim2.new(1,-M[1]*k-skip.wide*k/self.u-M[4]*k-skip.key.cap.Size.X.Offset,1,-M[5]*k)
	end
end

-- ------------------------------------------------------------------ what moves
function L:step(dt:number)
	local still=K.reduced()
	local to=if self.seen then 1 else 0
	local long=if to==1 then L.TIME.come else L.TIME.go
	self.x=if still then to elseif self.x<to then math.min(1,self.x+dt/long) elseif self.x>to then math.max(0,self.x-dt/long) else to
	self.box.Visible=self.x>0
	if self.x<=0 or not self.inkAt then self.of=if self.seen then self.of else nil;return end
	if self.wrote~=self.title.TextBounds.X+self.why.TextBounds.X then self:write() end
	local v=1-(1-self.x)^3
	local a=self.inkAt
	-- the stroke is drawn from the left, the words come with it
	self.stroke.Position=UDim2.fromOffset(a[1],a[2]);self.stroke.Size=UDim2.fromOffset(a[3],a[4]);self.stroke.ImageTransparency=1-.96*v
	self.part+=((self.goal or 0)-self.part)*(if still then 1 else math.min(1,dt/L.TIME.fill*2))
	local part=math.clamp(self.part,0,1)
	self.fill.Visible=part>.01
	if part>.01 then
		local size=self.stroke.ImageRectSize
		local w,h=if size.X>0 then size.X else 720,if size.Y>0 then size.Y else 132
		self.fill.Position=self.stroke.Position;self.fill.Size=UDim2.fromOffset(a[3]*part,a[4])
		self.fill.ImageRectOffset=self.stroke.ImageRectOffset;self.fill.ImageRectSize=Vector2.new(w*part,h);self.fill.ImageTransparency=1-.62*v
	end
	self.title.TextTransparency=1-v;self.why.TextTransparency=1-v
	self.key.cap.BackgroundTransparency=1-v;self.key.text.TextTransparency=1-v;self.sign.ImageTransparency=1-v
end
return L
