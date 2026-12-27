-- CONTROLS: what each key does, for the device in hand — a keyboard, a pad, a finger.
-- Four columns by what a move is for, the key on a cap, the move in plain words; then
-- his fighter's strings, key after key, and his jutsu.
-- (23/12, drawn, tools/ui) The sheet before it: keys of 8 px lost in long red bars, one
-- line of code for the strings (« 2 hits → RMB: launch · Q: around »), and a phone told
-- WASD and CTRL, in words of 8 px, under its own buttons.
-- Opened by TAB, START, or CONTROLS in the settings (UI:toggleControls). The pure part:
-- Sheet.groups, Sheet.combos, Sheet.cap (tests/ControlsSheet.spec).
-- (27/12, the DESIGN's V8) Behind the switch the same keys on his page of ink (Client/ControlsInk): this sheet holds it, whoever
-- opens, closes or asks speaks to it (Sheet:show, hide, shown). Its pure part: Sheet.verbs, Sheet.strings, Sheet.caps.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Controls=require(Shared.Controls)
local Text=require(Shared.Text)
local KitTexts=require(Shared.KitTexts)

local Sheet={}
Sheet.__index=Sheet

-- ------------------------------------------------------------------- pure
-- The words on a phone's own buttons (Client/TouchControls).
Sheet.TOUCH={Light="STRIKE",Heavy="HEAVY",Jump="JUMP",Dodge="DASH",Guard="GUARD",Grab="GRAB",Tool="TOOL",Chakra="CHAKRA",Pursuit="JUMP",
	Substitute="SUB",Lock="LOCK",Arm="KUNAI",Awaken="AWAKEN",Ultimate="ULTIMATE",Seals="SEALS"}
-- What a move is for, then its key: `act` a name of Shared/Controls, or the device's own
-- words. A device that has no key for a move does not show it.
Sheet.GROUPS={
	{"MOVE",{
		{"Move",keys="WASD",pad="L stick",touch="LEFT THUMB"},
		{"Look around",keys="MOUSE",pad="R stick",touch="RIGHT THUMB"},
		{"Run",keys="HOLD SHIFT",pad="L3",touch="PUSH FURTHER"},
		{"Jump",act="Jump"},
		{"Lock on him",act="Lock"},
		{"Run up a wall",keys="RUN AT IT",pad="RUN AT IT",touch="RUN AT IT"},
		{"Let go of a wall",act="WallDetach"},
	}},
	{"STRIKE",{
		{"Strike",act="Light"},
		{"Heavy blow",act="Heavy"},
		{"Grab and throw",act="Grab"},
		{"Chase him",act="Pursuit"},
		{"Throw a tool",act="Tool"},
		{"Kunai in hand",act="Arm"},
	}},
	{"DEFEND",{
		{"Guard, held",act="Guard"},
		{"Dodge",act="Dodge"},
		{"Swap out, when hit",act="Substitute"},
		{"Break his grab",act="Grab"},
		{"Fake a heavy blow",act="Feint"},
	}},
	{"JUTSU",{
		{"Your jutsu",keys="1  2  3  4",pad="R1 + □△○×",touch="THE PAPERS"},
		{"Seal jutsu, held",keys="C + 1-4",pad="L2 + R1 + □△○×",touch="SEALS"},
		{"Charge a blow",keys="Z + BLOW",pad="L2 + BLOW",touch="CHAKRA + BLOW"},
		{"Awaken if hurt",act="Awaken"},
		{"Ultimate, bar full",act="Ultimate"},
	}},
}
-- In the village, on a keyboard (a pad and a phone have it on their screen).
Sheet.VILLAGE={{"Menu","N"},{"Map","M"},{"Talk, take","E"},{"Hide the screen","H"}}

-- The key of an action on this device ("keys", "pad", "touch"), or nil.
function Sheet.key(device:string,act:string):string?
	if device=="touch" then return Sheet.TOUCH[act] end
	if device=="pad" then return Controls.PadLabel[act] end
	return Controls.KeyLabel[act]
end
-- The columns: {{title, rows={{say, key}}}}.
function Sheet.groups(device:string)
	local out={}
	for _,g in Sheet.GROUPS do
		local rows={}
		for _,r in g[2] do
			local key=r[device]
			if key and device=="keys" then key=Controls.localize(key) elseif key and device=="pad" then key=Controls.padText(key) end
			if not key and r.act then key=Sheet.key(device,r.act) end
			if key then table.insert(rows,{say=r[1],key=key}) end
		end
		table.insert(out,{title=g[1],rows=rows})
	end
	return out
end
-- A fighter's strings as one plays them, from his graph (Shared/MoveGraphs):
-- {{keys={"LMB ×2","RMB"}, say="Launch him", air=true?}}.
function Sheet.combos(graph,device:string)
	local L,H=Sheet.key(device,"Light"),Sheet.key(device,"Heavy")
	local dodge,jump,tool=Sheet.key(device,"Dodge"),Sheet.key(device,"Jump"),Sheet.key(device,"Tool")
	local routes=graph.routes or {}
	local out={}
	local function add(hits,last,say,air) table.insert(out,{keys={if hits>1 then L.." ×"..hits else L,last},say=say,air=air}) end
	if graph.heavyAfterOne then add(1,H,"Hit hard, early") end
	add(2,H,"Launch him")
	if routes.down then add(3,H,"Sweep his legs") end
	if routes.side then add(2,dodge,"Get behind him") end
	if routes.up then add(2,jump,"Go up with him") end
	if graph.disengage then add(2,tool,"Step back, throw") end
	if routes.airDown then add(1,H,"Smash him down",true) end
	if routes.airSide then add(1,dodge,"Change sides",true) end
	if routes.airUp then add(1,jump,"Carry him on",true) end
	return out
end
-- ---- for the page of ink (maquettes/a-integrer/commandes*): four verbs, a key to a line, in the DESIGN's words
-- `keys`, `pad`: the device's own words, else `act`'s key; {key, words}: said otherwise for that one. The fifth line of each is
-- ours: a duel needs it and the drawing has it not. {long, short}: the short one where there is no room.
Sheet.PAGE={
	{"Move",{
		{"Walk",keys="WASD",pad="L stick"},
		{"Run, held",keys="SHIFT",pad={"L3","Run, on or off"}},
		{"Jump",act="Jump"},
		{"Let go of a wall",act="WallDetach"},
		{"Lock on him, one tap",keys="SHIFT",pad={"R3","Lock on him"}},
	}},
	{"Strike",{
		{"Strike",act="Light"},
		{"Heavy blow",act="Heavy"},
		{{"Grab and throw, or break his","Grab and throw"},act="Grab",pad={"L1 + □","Grab, or break his"}},
		{"Chase him",act="Pursuit"},
		{"Kunai in hand",act="Arm"},
	}},
	{"Defend",{
		{"Guard, held",act="Guard"},
		{"Dodge",act="Dodge"},
		{"Swap out, when hit",keys="X",pad="D-pad →"},
		{"Fake a heavy blow",act="Feint"},
		{"Awaken, when hurt",act="Awaken"},
	}},
	{"Powers",{
		{"Your techniques",keys="1 2 3 4",pad="R1 + □ △ ○ ×"},
		{"Your last strength",act="Ultimate"},
		{"Chakra, held",act="Chakra"},
		{"Throw a tool",act="Tool"},
		{"Hand seals, held",keys="C + 1 2 3 4",pad={"L2 + R1","Hand seals, held"}},
	}},
}
Sheet.CAPS={LMB="Click",RMB="R click",SHIFT="Shift",SPACE="Space"}
-- What is written on a key of that page: « Click », « W A S D ». (`Controls.KeyLabel` and `PadLabel` are already this keyboard's
-- and this pad's: only our own words are read again for them.)
function Sheet.caps(key:string):string
	return Sheet.CAPS[key] or (if #key==4 and string.match(key,"^%u+$") then string.sub((string.gsub(key,"."," %0")),2) else key)
end
function Sheet.capOf(act:string,device:string):string return Sheet.caps((if device=="pad" then Controls.PadLabel[act] else Controls.KeyLabel[act]) or "") end
-- Its columns for a keyboard or a pad: {{title, rows={{say={long, short?}, key}}}}.
function Sheet.verbs(device:string)
	local out={}
	for _,g in Sheet.PAGE do
		local rows={}
		for _,r in g[2] do
			local own=r[device]
			local key,say=if type(own)=="table" then own[1] else own,if type(own)=="table" then own[2] else r[1]
			key=if key then Sheet.caps(if device=="pad" then Controls.padText(key) else Controls.localize(key)) else Sheet.capOf(r.act,device)
			table.insert(rows,{say=if type(say)=="table" then say else {say},key=key})
		end
		table.insert(out,{title=g[1],rows=rows})
	end
	return out
end
-- A fighter's strings for that page, press after press: {{say, acts={"Light","Light","Heavy"}}}. The three of the drawing first,
-- then the others on the ground, then the air's.
function Sheet.strings(graph)
	local routes=(graph or {}).routes or {}
	local out={}
	local function add(has,hits,last,say) if has then local acts=table.create(hits,"Light");table.insert(acts,last);table.insert(out,{acts=acts,say=say}) end end
	add(true,2,"Heavy","Launch him");add(routes.side,2,"Dodge","Get behind him");add(routes.down,3,"Heavy","Sweep his legs")
	add((graph or {}).heavyAfterOne,1,"Heavy","Hit hard, early");add(routes.up,2,"Jump","Go up with him");add((graph or {}).disengage,2,"Tool","Step back, throw")
	add(routes.airDown,1,"Heavy","In the air: smash him down");add(routes.airSide,1,"Dodge","In the air: change sides");add(routes.airUp,1,"Jump","In the air: carry him on")
	return out
end
-- A cap's width for its word, in the page's units.
function Sheet.cap(word:string,size:number):number
	local n=utf8.len(word) or #word
	return math.max(math.floor(size*1.9),math.floor(n*size*.6+size*1.1))
end

Sheet.LAYOUT={
	wide={W=1256,H=756,pad=36,title={36,12,58},line={36,72,240,6},close={1168,14,68,68,34},effects={884,20,268,56,22},hint={640,34,230,30,18},
		cols={y=106,head=26,row=35,say=19,cap=17,gap=16},combos={y=402,head=26,row=38,cols=3,say=19},jutsu={y=560,head=26,row=34,cols=2,say=19},village=706},
	phone={W=1060,H=500,pad=16,title={18,6,38},line={18,51,150,5},close={986,3,68,60,28},effects={716,3,262,60,19},
		cols={y=72,head=23,row=33,say=18,cap=15,gap=10},combos={y=334,head=23,row=34,cols=3,say=17}},
}
function Sheet.isPhone(v):boolean return v.Y<560 and v.X>v.Y end
function Sheet.layout(v) return if Sheet.isPhone(v) then Sheet.LAYOUT.phone else Sheet.LAYOUT.wide end
function Sheet.fit(v,kit)
	local L=Sheet.layout(v)
	if L==Sheet.LAYOUT.phone then return kit.fitScale(v,L.W+14,L.H+14,1.1) end
	return kit.fitScale(Vector2.new(v.X,v.Y-58),L.W+24,L.H+20,1.1)
end

-- ------------------------------------------------------------------- page
-- `options`: close() and effects() -> the effects button's word.
function Sheet.new(kit,gui,options)
	local self=setmetatable({kit=kit,gui=gui,options=options or {},drawn={}},Sheet)
	local M=kit.MANGA
	self.root=kit.frame(gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),M.ink,.35)
	-- over the bracket (40-52) and the players' list (70), under an invitation (80);
	-- it takes the clicks
	self.root.ZIndex=75;self.root.Visible=false;self.root.Active=true;self.root.Name="Controls"
	self:build()
	pcall(function()
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() self:build();if self.root.Visible and self.last then self:draw(table.unpack(self.last,1,self.last.n)) end end)
	end)
	return self
end
function Sheet:build()
	local kit=self.kit
	local M=kit.MANGA
	local v=workspace.CurrentCamera.ViewportSize
	local L=Sheet.layout(v)
	local s=Sheet.fit(v,kit)
	if self.L~=L then
		self.L=L
		if self.card then self.card:Destroy();table.clear(self.drawn) end
		local card=kit.frame(self.root,UDim2.fromScale(.5,.5),UDim2.fromOffset(L.W,L.H),M.paper,0)
		card.AnchorPoint=Vector2.new(.5,.5);card.ZIndex=76
		kit.create("UIStroke",card,{Color=M.ink,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		self.card=card
		self.scale=kit.create("UIScale",card,{Scale=1})
		self.title=kit.text(card,"CONTROLS",UDim2.fromOffset(L.title[1],L.title[2]),UDim2.fromOffset(420,L.title[3]+4),L.title[3],M.ink,kit.TITLE_FONT);self.title.ZIndex=77
		self.line=kit.frame(card,UDim2.fromOffset(L.line[1],L.line[2]),UDim2.fromOffset(L.line[3],L.line[4]),M.red,0);self.line.ZIndex=77
		if L.hint then
			self.hint=kit.text(card,"",UDim2.fromOffset(L.hint[1],L.hint[2]),UDim2.fromOffset(L.hint[3],L.hint[4]),L.hint[5],M.brown or M.ink,kit.BODY_FONT,Enum.TextXAlignment.Right);self.hint.ZIndex=77
		else self.hint=nil end
		local e=L.effects
		self.effects=kit.button(card,self.effectsWord or "EFFECTS: FULL",UDim2.fromOffset(e[1],e[2]),UDim2.fromOffset(e[3],e[4]),function()
			if self.options.effects then self.effectsWord=self.options.effects();self.effects.Text=self.effectsWord end
		end,M.ink)
		self.effects.TextColor3=M.cream;self.effects.TextSize=e[5];self.effects.ZIndex=78
		local c=L.close
		self.close=kit.button(card,"X",UDim2.fromOffset(c[1],c[2]),UDim2.fromOffset(c[3],c[4]),function() if self.options.close then self.options.close() end end,M.ink)
		self.close.TextColor3=M.cream;self.close.TextSize=c[5];self.close.ZIndex=78
	end
	self.scale.Scale=s
	local x=if kit.clearBar then kit.clearBar((v.X-L.W*s)/2,(v.Y-L.H*s)/2,s,L.title[1],L.title[2]) else L.title[1]
	self.title.Position=UDim2.fromOffset(x,L.title[2]);self.line.Position=UDim2.fromOffset(x+L.line[1]-L.title[1],L.line[2])
end
-- A key on its cap; returns its width.
function Sheet:putKey(word,x,y,h,size,w)
	local kit,M=self.kit,self.kit.MANGA
	w=w or Sheet.cap(word,size)
	local cap=kit.frame(self.card,UDim2.fromOffset(x,y),UDim2.fromOffset(w,h),M.cream,0)
	cap.Name="Key";cap.ZIndex=77;kit.corner(cap,5);cap:SetAttribute("OwnColors",true);table.insert(self.drawn,cap)
	-- its thickness, under it
	local foot=kit.frame(cap,UDim2.new(0,0,1,-4),UDim2.new(1,0,0,4),M.off or M.brown,0);foot.ZIndex=78;kit.corner(foot,3);foot:SetAttribute("OwnColors",true)
	local t=kit.text(cap,word,UDim2.fromOffset(4,0),UDim2.new(1,-8,1,-4),size,M.ink,kit.STRONG_FONT or kit.BODY_FONT,Enum.TextXAlignment.Center)
	t.ZIndex=79;t:SetAttribute("OwnColors",true);t.TextWrapped=false
	return w
end
function Sheet:putWords(word,x,y,w,h,size,color,font)
	local kit,M=self.kit,self.kit.MANGA
	local t=kit.text(self.card,word,UDim2.fromOffset(x,y),UDim2.fromOffset(w,h),size,color or M.ink,font or kit.BODY_FONT)
	-- (23/12, seen at a phone's size: « Awaken when », its last word on a line nobody saw:
	-- it lacked 3 px at 10) down to 9
	t.ZIndex=77;t.TextScaled=true;kit.create("UITextSizeConstraint",t,{MaxTextSize=size,MinTextSize=9})
	table.insert(self.drawn,t)
	return t
end
-- ---- open, closed
-- (27/12) the DESIGN's page, made the first time it is asked for
function Sheet:pageOf()
	local on=false
	pcall(function() on=require(script.Parent.PageKit).enabled() end)
	if on and self.page==nil then
		local ok,made=pcall(function() return require(script.Parent.ControlsInk).open(self) end)
		if not ok then warn("[ControlsInk] "..tostring(made)) end
		self.page=ok and made or false
	end
	return if on and self.page then self.page else nil
end
function Sheet:shown():boolean return self.root.Visible or (self.page~=nil and self.page~=false and self.page:shown()) end
function Sheet:show(device,id,def,graph)
	local page=self:pageOf()
	if page then self.root.Visible=false;page:show(id) return end
	self:draw(device,id,def,graph)
	self.root.Visible=true
end
function Sheet:hide()
	self.root.Visible=false
	if self.page and self.page:shown() then self.page:hide() end
end
-- `device`: "keys", "pad" or "touch"; `id` his kit; `def` it (Shared/Fighters); `graph`.
function Sheet:draw(device,id,def,graph)
	self.last=table.pack(device,id,def,graph)
	local kit,M,L=self.kit,self.kit.MANGA,self.L
	local TITLE=kit.TITLE_FONT
	for _,d in self.drawn do d:Destroy() end
	table.clear(self.drawn)
	if self.hint then self.hint.Text=if device=="pad" then Controls.padText("OPTIONS to close") elseif device=="keys" then "TAB to close" else "" end
	-- the four columns
	local C=L.cols
	local groups=Sheet.groups(device)
	local cw=math.floor((L.W-2*L.pad-(#groups-1)*C.gap)/#groups)
	for i,g in groups do
		local x=L.pad+(i-1)*(cw+C.gap)
		self:putWords(g.title,x,C.y,cw,C.head+4,C.head,M.red,TITLE)
		local wide=0
		for _,r in g.rows do wide=math.max(wide,Sheet.cap(r.key,C.cap)) end
		wide=math.min(wide,math.floor(cw*.56))
		for k,r in g.rows do
			local y=C.y+C.head+10+(k-1)*C.row
			self:putKey(r.key,x,y,C.row-6,if Sheet.cap(r.key,C.cap)>wide then C.cap-3 else C.cap,wide)
			self:putWords(r.say,x+wide+10,y,cw-wide-12,C.row-8,C.say)
		end
	end
	-- his strings: on the ground, then in the air
	local B=L.combos
	local name=if def then KitTexts.fullName(id) else "YOUR FIGHTER"
	self:putWords(name.."  •  HIT, THEN…",L.pad,B.y,L.W-2*L.pad,B.head+4,B.head,M.red,TITLE)
	local list=Sheet.combos(graph or {},device)
	local bw=math.floor((L.W-2*L.pad-(B.cols-1)*C.gap)/B.cols)
	local rows=math.ceil(#list/B.cols)
	for i,c in list do
		local col,row=math.floor((i-1)/rows),(i-1)%rows
		local x,y=L.pad+col*(bw+C.gap),B.y+B.head+10+row*B.row
		local at=x
		for _,key in c.keys do at+=self:putKey(key,at,y,B.row-8,C.cap)+6 end
		self:putWords(if c.air then c.say..", in the air" else c.say,at+6,y,x+bw-at-8,B.row-10,B.say)
	end
	-- his jutsu, by name (a phone has them on its papers)
	local J=L.jutsu
	if J and def and def.Techniques then
		local half=math.floor((L.W-2*L.pad-C.gap)/2)
		local function names(title,x,words,keyOf)
			self:putWords(title,x,J.y,half,J.head+4,J.head,M.red,TITLE)
			for i,word in words do
				local col,row=(i-1)%2,math.floor((i-1)/2)
				local w=math.floor((half-10)/2)
				local kx,y=x+col*(w+10),J.y+J.head+10+row*J.row
				local k=self:putKey(keyOf(i),kx,y,J.row-6,C.cap)
				self:putWords(Text.upper(word),kx+k+10,y,w-k-12,J.row-8,J.say-2,nil,kit.STRONG_FONT)
			end
		end
		local own,seals={},{}
		for i,spec in def.Techniques do if i<=5 then own[i]=spec.Name or spec.Id or "" end end
		names("YOUR JUTSU",L.pad,own,function(i) return if device=="pad" then Controls.TechniquePad[i] else tostring(i) end)
		if def.SealJutsu then
			for i,spec in def.SealJutsu do if i<=5 then seals[i]=spec.Name end end
			names("SEAL JUTSU  •  HOLD "..(if device=="pad" then Controls.padText("L2 + R1") else Controls.KeyLabel.WallDetach),L.pad+half+C.gap,seals,function(i) return if device=="pad" then Controls.PadFace[i] else tostring(i) end)
		end
	end
	if L.village and device=="keys" then
		local x=L.pad
		local head=self:putWords("IN THE VILLAGE",x,L.village,170,C.row-6,C.head-4,M.red,TITLE);x+=190
		head.TextYAlignment=Enum.TextYAlignment.Center
		for _,v in Sheet.VILLAGE do
			x+=self:putKey(v[2],x,L.village,C.row-6,C.cap)+10
			self:putWords(v[1],x,L.village,170,C.row-8,C.say);x+=170
		end
	end
end

return Sheet
