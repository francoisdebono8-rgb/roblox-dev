-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/choix-maitre*.svg, ECRANS.md « Choix du modèle ») Which
-- one does he want to be like? The three wait in the street, just past the gate. One line asks him; he walks up to the one he
-- likes, the lens comes before that one's face (Client/TalkLens), who he is passes on the strip of linen, and what can be done
-- stands beside him on three strokes (Client/ChoiceInk). No card, no portrait in a frame: the village's own masters, as they are.
-- Once the server has said yes, the same page offers his first duel.
-- (31/12, the DESIGN: « la page choix-maitre telle quelle », and François: no old card beside the new screens) The same page for
-- whoever he talks to in the village: a master at home, the exam's proctor. Alone: no row of heads, no next one; what he says on
-- the linen, what he asks under it, and three strokes at most, « Later » among them.
--   Model.new(ctx)   ctx: {order() -> {id…}, from left to right; model(id) -> him in the street; card(id) -> what his three
--                    buttons do (Shared/MastersView.card); act(id,which); wants() -> he still has to choose; free() -> nothing
--                    else is open; place(id) -> where he lives; later -> how many come later; changed() -> the village's own screen
--                    looks again at what it may show}
--   page:show(id)  page:show(id,true): that one alone (ctx.says(id) -> {name, line, note})  page:hide(atOnce)  page:shown()  page:holds()  page:asks()  page:walk(root) (each frame of his walk)
-- Presentation only: the server gives him his inspiration.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Choice=require(script.Parent.ChoiceInk)
local C=I.C
local P={}
P.__index=P
-- the mock-ups' places. him: where he stands in the picture; heads: {middle x and y of the first, side, how far the next, a
-- padlock's side, how far, the gap before them}; row: the stroke under them; strip: from the left, from the top, its height;
-- name: {x, y, its stroke x, y, w, h, baseline, size}; lines: {x, baseline, size}; first: the first stroke's corner; keys: the
-- line that says how to look at the next one {x, y, side, how far the second key, its words' x, baseline, size}; arrows: {the
-- two middles, y, side}
P.WIDE={w=1600,h=900,him={x=.27,tall=.74,foot=.77},heads={876,82,66,86,46,58,84},row={796.8,25.2,627,113.5},strip={106,638,204,.80},
	name={150,604,-40,-16,330,84,34,24},lines={{160,718,27},{160,756,22},{160,798,22}},first={880,192},keys={160,858,28,34,234,878,18},
	ask={400,728,800,118,{776,29},{810,19}}}
P.PHONE={w=844,h=390,him={x=.27,tall=.88,foot=.885},heads={415,40,42,50,28,34,48},row={364.6,3.9,375,72.2},strip={24,270,104,.62},
	name={40,252,-20,-9,186,46,19,15.5},lines={{46,312,15.5},{46,333,14},{46,356,14}},first={438,80},arrows={48,352,150,46},
	ask={206,301.6,432,66,{327.6,17},{347.6,13.5}}}
P.LEAN,P.NAME_LEAN=-.7,-2
P.SHADE={4,8}
P.ON,P.REST,P.DIM=1.14,.94,.82      -- the head he looks at, the others; how much of them is left
P.LINEN,P.SHADOW,P.SOFT=Color3.fromHex("#EEE4CE"),Color3.fromHex("#0B0F1E"),Color3.fromHex("#3A332D")
P.LOCK,P.LOCKED=Color3.fromHex("#33416F"),Color3.fromHex("#AEBADF")
P.TIME={come=.34,go=.24,turn=.18,row=.30}
P.SEEN,P.NEAR,P.SLOW,P.STAY,P.AGAIN,P.AWAY=82,8.5,4,.25,13,5 -- studs, studs/s, s: he is asked; he has walked up to one; he has walked off
P.WAIT=3                            -- s: the server has said nothing: he can press again
P.QUESTION={"Which one do you want to be like?","Walk up to him, he will tell you"}
P.NUMBERS={E=1,Return=1,KeypadEnter=1,ButtonA=1,Two=2,KeypadTwo=2,ButtonX=2,Three=3,KeypadThree=3,ButtonB=3,Backspace=3,B=3,N=3}
P.STEPS={A=-1,Left=-1,DPadLeft=-1,ButtonL1=-1,D=1,Right=1,DPadRight=1,ButtonR1=1}

-- ------------------------------------------------------------------ pure
function P.measures(x:number,y:number):(any,number)
	local M=if y<560 and x>y then P.PHONE else P.WIDE
	return M,math.min(x/M.w,y/M.h)
end
local function ease(t:number,from:number,long:number):number local k=math.clamp((t-from)/long,0,1);return 1-(1-k)^3 end
-- Where he stands in this window's picture: the mock-up's place, its foot on the window's foot, its middle in the middle.
function P.stands(M:any,u:number,x:number,y:number):any
	local tall=M.h*u/y
	return {x=.5+(M.him.x-.5)*M.w*u/x,tall=M.him.tall*tall,foot=1-(1-M.him.foot)*tall}
end
-- What he says of himself, in two: his first sentence, then the rest of it.
function P.halves(line:string):(string,string)
	local at=string.find(line,"%. ")
	if not at then return line,"" end
	return string.sub(line,1,at),string.sub(line,at+2)
end
-- The three lines on the linen: who he is; once he is chosen, what he asks for.
function P.words(id:string,card:any):{string}
	local about=require(Shared.Inspirations).of(id) or {line="",with=""}
	if card.kind=="choose" or not card.line then local a,b=P.halves(about.line);return {a,b,about.with} end
	local a,b=P.halves(card.line)
	return {P.plain(a),b,"His kit is yours now."}
end
-- (a name in capitals reads as a name: « Show me on the Fated Genius first. »)
function P.named(name:string):string return (string.gsub(require(script.Parent.PageMenu).words(name),"^The ","the ")) end
function P.plain(line:string):string return (string.gsub(line,"%f[%w]%u%u+[%u%s]*%u%f[%W]",P.named)) end
-- Someone alone: his sentence on two rows, cut where one ends, else near its middle; then what he asks.
function P.said(q:any):{string}
	local a,b=P.halves(q.line)
	if b=="" and #a>48 then
		local best=nil
		for at in string.gmatch(a,"() ") do if not best or math.abs((at::any)-#a/2)<math.abs(best-#a/2) then best=at end end
		if best then a,b=string.sub(a,1,best-1),string.sub(a,best+1) end
	end
	return {a,b,P.plain(q.note or "")}
end
-- What can be done with him, from the card's own buttons (Shared/MastersView.card, .proctor): the first, the one that matters most
-- of the others, then « Later ». `slot`: which of the card's buttons a stroke presses.
P.DOES={
	-- (31/12, the DESIGN: one of the three, met at his own home by somebody who has none yet: « One moment », for ever)
	["HE'S MY INSPIRATION"]={icon="check",title="He's my inspiration",sub="His techniques become yours to learn"},
	["DUEL HIM"]={sign="duels",title="Duel him",sub="Win, and his kit is yours"},
	["TRY HIS KIT"]={sign="duels",title="Try his kit",sub="In training, nothing at stake"},
	["YOUR FIRST DUEL"]={sign="duels",title="Your first duel",sub="Show him what you can do"},
	["MAKE IT MY KIT"]={icon="check",title="Make it my kit",sub="You fight with it from now on"},
	["BUY HIS KIT"]={sign="shop",title="His kit now",sub="In the shop"},
	["ENTER THE TOURNAMENT"]={sign="trophy",title="Enter the tournament",sub="Three duels in a row"},
	["FACE THE ŌTSUTSUKI"]={sign="trophy",title="Face him",sub="He waits in the arena"},
	["OTHER DUELS"]={sign="duels",title="Other duels",sub="Your rank, the players, the tables"},
}
P.MATTERS={"MAKE IT MY KIT","TRY HIS KIT","BUY HIS KIT","OTHER DUELS"}
function P.does(item:any):any
	local label=item.label or ""
	local q=P.DOES[label]
	if q then return table.clone(q) end
	if string.sub(label,1,10)=="SPAR WITH " then return {sign="duels",title="Spar with him",sub="A friendly duel, on his ground"} end
	if string.sub(label,1,10)=="SKILL TREE" then
		local n=tonumber(string.match(label,"(%d+)"))
		return {sign="techniques",title="His techniques",sub=if n then (if n==1 then "One point to spend" else n.." points to spend") else "What you know, what is left"}
	end
	return {sign="run",title="One moment",sub="Your kits are on their way",shut=true}
end
function P.alone(card:any,place:string?):{any}
	local rows={}
	if card.primary then local q=P.does(card.primary);q.slot="primary";if not (card.primary.send or card.primary.board or card.primary.tree) then q.shut=true end;table.insert(rows,q) end
	local best,rank=nil,math.huge
	for _,slot in {"second","third"} do
		local item=card[slot]
		if item then
			local r=table.find(P.MATTERS,item.label) or 9
			if r<rank then best,rank=slot,r end
		end
	end
	if best then local q=P.does(card[best]);q.slot=best;table.insert(rows,q) end
	table.insert(rows,{sign="run",title="Later",sub=if place and place~="" then "He stays at "..P.named(place) else "He is not going anywhere",later=true})
	return rows
end
-- What can be done, as it is read. `card`: Shared/MastersView's; `place`: where he lives.
function P.rows(card:any,rival:string?,place:string?):{any}
	if card.kind=="choose" then
		return {{icon="check",title="He's my inspiration",sub="His techniques become yours to learn"},
			{sign="duels",title="Try his kit",sub="In training, nothing at stake"},{sign="run",title="Later",sub="Go and see the other two first"}}
	end
	return {{sign="duels",title="Your first duel",sub=if rival then "Against "..P.named(rival) else "Show him what you can do"},
		{sign="techniques",title="His techniques",sub="See what you will learn",shut=not card.second},
		{sign="run",title="Later",sub=if place and place~="" then "He will be at "..P.named(place) else "He is not going anywhere"}}
end
-- What is written on the keys: the three strokes', then the two that pass to the next one.
function P.keys(hand:string):({string}?,{string}?)
	if hand=="touch" then return nil,nil end
	local Controls=require(Shared.Controls)
	if hand=="pad" then return {Controls.face("A"),Controls.face("X"),Controls.face("B")},{"←","→"} end
	local map=Controls.layout or {}
	return {map.E or "E","2","3"},{map.A or "A",map.D or "D"}
end

-- ------------------------------------------------------------------ making
function P.new(ctx:any):any
	local self=setmetatable({ctx=ctx,order=ctx.order(),passed={},downs={},asking=false},P)
	local home=Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gui=Instance.new("ScreenGui")
	gui.Name="NinjaDuelModel";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.DisplayOrder=58;gui.Enabled=false
	gui.Parent=home
	self.gui=gui
	local Pan=require(script.Parent.InkPan)
	-- the one line, while he has chosen nobody
	local ask=K.make("Frame",gui,{Name="Ask",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=1})
	self.ask=ask
	self.askStroke=I.draw(ask,"stroke",C.night,{Name="AskStroke",ZIndex=1})
	local middle=Enum.TextXAlignment.Center
	self.question=F.words(ask,29,"strong",C.ivory,{Name="Question",Text=P.QUESTION[1],AnchorPoint=Vector2.new(.5,0),TextXAlignment=middle,ZIndex=2})
	self.hint=F.words(ask,19,"body",C.haze,{Name="Hint",Text=P.QUESTION[2],AnchorPoint=Vector2.new(.5,0),TextXAlignment=middle,ZIndex=2})
	-- the page
	local page=K.make("Frame",gui,{Name="Page",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=2})
	self.page=page
	self.row=I.draw(page,"stroke",C.night,{Name="Row",ZIndex=2})
	self.heads={}
	for i,id in self.order do
		local h=require(script.Parent.PageCast).head(page,3,{})
		h.id=id;h.swell={x=if i==1 then 1 else 0,v=0}
		h.button=K.make("TextButton",page,{Name="Head"..i,Text="",BackgroundTransparency=1,AutoButtonColor=false,Selectable=false,ZIndex=9})
		h.button.Activated:Connect(function() self:look(i) end)
		self.heads[i]=h
	end
	self.locks={}
	for i=1,ctx.later or 0 do self.locks[i]={disc=I.draw(page,"disc",P.LOCK,{Name="Later"..i,ZIndex=3}),sign=I.sign(page,"padlock",10,P.LOCKED,{Name="Padlock"..i,ZIndex=4})} end
	local strip=K.make("Frame",page,{Name="Strip",BackgroundTransparency=1,Rotation=P.LEAN,ZIndex=3})
	self.strip=strip
	self.shade=Pan.new(strip,P.SHADOW,1,true);self.linen=Pan.new(strip,P.LINEN,2,true)
	self.band=K.make("Frame",page,{Name="Who",BackgroundTransparency=1,Rotation=P.NAME_LEAN,Size=UDim2.fromOffset(0,0),ZIndex=4})
	self.stroke=I.draw(self.band,"stroke",C.night,{Name="Stroke",ZIndex=1})
	self.name=F.words(self.band,24,"strong",C.ivory,{Name="Name",ZIndex=2})
	self.lines={}
	for i,w in {"strong","body","strong"} do self.lines[i]=F.words(page,22,w,if i==2 then P.SOFT else C.ink,{Name="Line"..i,ZIndex=5}) end
	self.three=Choice.new(page,function(i) self:pick(i) end,5)
	-- how to look at the next one: two keys and a word; under a finger, two arrows
	self.caps={F.key(page,C.ivory,C.ink),F.key(page,C.ivory,C.ink)}
	self.next=F.words(page,18,"half",C.ivory,{Name="Next",Text="Look at the next one",ZIndex=5});self.nextHalo=F.halo(self.next,2.5)
	self.arrows={}
	for i=1,2 do
		local b=K.make("TextButton",page,{Name=if i==1 then "Before" else "After",Text="",BackgroundTransparency=1,AutoButtonColor=false,Selectable=false,AnchorPoint=Vector2.new(.5,.5),ZIndex=6})
		b.Activated:Connect(function() self:turn(if i==1 then -1 else 1) end)
		self.arrows[i]={button=b,disc=I.draw(b,"disc",C.night,{Name="Round",Size=UDim2.fromScale(1,1),ZIndex=1}),mark=I.icon(b,if i==1 then "chevron" else "next",10,C.ivory,{Name="Mark",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),ZIndex=2})}
	end
	RunService.RenderStepped:Connect(function(dt)
		if not self.gui.Enabled then return end
		local ok,err=pcall(self.step,self,dt)
		if not ok and not self.broke then self.broke=true;warn("[ModelInk] "..tostring(err)) end
	end)
	return self
end

-- ------------------------------------------------------------------ on, off
function P:shown():boolean return self.open==true and self.leaving==nil end
function P:holds():boolean return self.open==true end
-- (whoever speaks alone: a master at home, the proctor)
function P:single():string? return if self:shown() and self.lone then self.id else nil end
-- (the one line is there: the goal of the village says the same, it waits)
function P:asks():boolean return self.asking==true end
function P:show(id:string,alone:boolean?):boolean
	local i=if alone then 0 else table.find(self.order,id)
	-- (someone alone who is not in his street yet: his words all the same, the lens stays where it is)
	if not i or not (alone or self.ctx.model(id)) then return false end
	if self:shown() then
		if self.id==id then return true end
		if not alone and not self.lone then self:look(i) return true end
		self:hide()
	end
	self.lone=alone==true
	self.open=true;self.leaving=nil;self.t0=os.clock();self.asked=nil;self.near=nil;K.turned(self,true)
	self.still=K.reduced()
	self.chosen=self.lone or self.ctx.card(id).kind~="choose"
	self.rowAt=nil
	self.first=id
	self:face(i,id)
	self.turned=self.t0-9
	self.page.Visible=true;self.gui.Enabled=true;self.three.open=true
	self:bind(true)
	self.ctx.changed()
	K.sound("paper")
	self:step(0)
	return true
end
-- `atOnce`: the street is taken away (a duel): the lens is given back in the same frame.
function P:hide(atOnce:boolean?)
	if self:shown() then
		self.leaving=os.clock();self.three.open=false;K.turned(self,false)
		-- (he has heard this one: not again before he has walked off)
		self.passed[self.first]=true
		self:bind(false)
		pcall(function() require(script.Parent.TalkLens).finish() end)
	end
	if atOnce and self.open then
		pcall(function() require(script.Parent.TalkLens).leave() end)
		self:take()
	end
	if atOnce then self.asking=false;self.askedPart=0;self.ask.Visible=false;self.gui.Enabled=false end
end
function P:take()
	self.open=false;self.leaving=nil;self.framed=nil
	self.page.Visible=false
	for _,h in self.heads do h:who(nil) end
	self.gui.Enabled=self.asking==true
	self.ctx.changed()
end
-- The i-th of them: his name, his words, what can be done with him; the lens goes to him.
function P:face(i:number,who:string?)
	local id=self.order[i] or who
	self.i,self.id=i,id
	local w=require(script.Parent.PageMenu).words
	self.name.Text=if self.lone then w(self.ctx.says(id).name) else w((require(Shared.Inspirations).of(id) or {}).title or require(Shared.KitTexts).name(id))
	self:read()
	self.laid=nil
	local view=self.gui.AbsoluteSize
	if view.X<2 then view=workspace.CurrentCamera.ViewportSize end
	local M,u=P.measures(view.X,view.Y)
	local ok,err=pcall(function() require(script.Parent.TalkLens).near(self.ctx.model(id),P.stands(M,u,view.X,view.Y)) end)
	if not ok then warn("[ModelInk] "..tostring(err)) end
end
-- What the server says of him now.
function P:read()
	local card=self.ctx.card(self.id)
	self.card=card
	if self.lone then
		for k,line in P.said(self.ctx.says(self.id)) do self.lines[k].Text=line end
		self.ways=P.alone(card,self.ctx.place(self.id))
		self.three:fill(self.ways)
		return
	end
	self.ways=nil
	for k,line in P.words(self.id,card) do self.lines[k].Text=line end
	local rival=require(Shared.FirstMinute).rival(self.id)
	self.three:fill(P.rows(card,rival and require(Shared.KitTexts).name(rival) or nil,self.ctx.place(self.id)))
end
-- The next one, the one before; the i-th.
function P:turn(step:number) if self:shown() and not self.chosen then self:look((self.i-1+step)%#self.order+1) end end
function P:look(i:number)
	if not self:shown() or self.chosen or self.asked or i==self.i then return end
	K.sound("brush")
	self:face(i);self.turned=os.clock()
end
function P:pick(i:number)
	if not self:shown() or self.asked then return end
	if self.lone then
		local row=self.ways and self.ways[i]
		if not row or row.shut then return end
		K.sound("brush")
		local id=self.id
		self:hide()
		if row.slot then self.ctx.act(id,row.slot) end
		return
	end
	if i==3 then K.sound("brush");self:hide() return end
	local which=if i==1 then "primary" else "second"
	local card=self.card
	if not card or not card[which] then return end
	K.sound("brush")
	if i==1 and card.kind=="choose" then self.asked=os.clock() else self:hide() end
	self.ctx.act(self.id,which)
end

-- ------------------------------------------------------------------ his keys
-- The walk is his: only what the page uses is taken from it, and a key he was holding before it opened is not.
function P:bind(on:boolean)
	table.clear(self.downs);self.flicked=nil
	pcall(function()
		local CAS=game:GetService("ContextActionService")
		if not on then CAS:UnbindAction("NinjaModel") return end
		local all={Enum.KeyCode.Thumbstick1}
		for _,t in {P.NUMBERS,P.STEPS} do for name in t do table.insert(all,(Enum.KeyCode::any)[name]) end end
		CAS:BindActionAtPriority("NinjaModel",function(_,state,input) return if self:key(input,state) then Enum.ContextActionResult.Sink else Enum.ContextActionResult.Pass end,false,Enum.ContextActionPriority.High.Value+50,table.unpack(all))
	end)
end
-- true: it was for the page.
function P:key(input:any,state:any):boolean
	-- (the controls are over it: the keys are theirs)
	if not self:shown() or (K.top()~=nil and K.top()~=self) then return false end
	local name=input.KeyCode.Name
	if name=="Thumbstick1" then return self:stick(input.Position.X,input.Position.Y) end
	if state.Name~="Begin" then local mine=self.downs[name]==true;self.downs[name]=nil;return mine end
	local i,step=P.NUMBERS[name],P.STEPS[name]
	if not i and not step then return false end
	self.downs[name]=true
	-- (whoever has only one thing to offer: « Later » is his second stroke, B and N still say it)
	if i==3 and self.lone and self.ways then i=#self.ways end
	if i then self.three:press(i) else self:turn(step) end
	return true
end
-- The stick: pushed aside from its rest, the next one; anything else walks.
function P:stick(x:number,y:number):boolean
	local far=math.sqrt(x*x+y*y)
	if self.flicked then if far<.3 then self.flicked=nil end return true end
	if self.walks then if far<.2 then self.walks=nil end return false end
	if math.abs(x)>.35 and math.abs(y)<math.abs(x)*.6 then
		if math.abs(x)>.6 then self.flicked=true;self:turn(if x>0 then 1 else -1) end
		return true
	end
	if far>.2 then self.walks=true end
	return false
end

-- ------------------------------------------------------------------ his walk
-- Each frame of it: near enough to the three he is asked; he stops before one, that one speaks; he walks off, it closes.
function P:walk(root:any)
	local now=os.clock()
	local near,far,dists=nil,math.huge,{}
	local order=self.order
	if self.open and self.lone and not table.find(order,self.first) then order=table.clone(order);table.insert(order,self.first) end
	for _,id in order do
		local m=self.ctx.model(id)
		if m then
			local body=m:FindFirstChild("HumanoidRootPart")
			local d=(((if body then body.Position else m:GetPivot().Position)-root.Position)*Vector3.new(1,0,1)).Magnitude
			dists[id]=d;if d<far and table.find(self.order,id) then near,far=id,d end
		end
	end
	for id in self.passed do if (dists[id] or math.huge)>P.AGAIN then self.passed[id]=nil end end
	local wants,free=self.ctx.wants(),self.ctx.free()
	if self:shown() then
		-- (the controls, his menu: something else took the screen, he said nothing to this one; it comes back after)
		if not free then self:hide();self.passed[self.first]=nil return end
		-- (from where he stood when that one began to speak)
		local d=dists[self.first] or math.huge
		self.from=math.min(self.from or d,d)
		if d>math.max(self.from,P.NEAR-2)+P.AWAY then self:hide() end
	else
		self.from=nil
	end
	local asking=wants and free and not self.open and far<P.SEEN
	if asking~=self.asking then
		self.asking=asking;self.askAt=now
		if asking then self.gui.Enabled=true end
		self.ctx.changed()
	end
	if asking and near and far<P.NEAR and not self.passed[near] and (root.AssemblyLinearVelocity*Vector3.new(1,0,1)).Magnitude<P.SLOW then
		self.near=self.near or now
		if now-self.near>=P.STAY then self:show(near) end
	else self.near=nil end
end

-- ------------------------------------------------------------------ places
function P:seal(view):string
	local t={view.X,view.Y,self.name.TextBounds.X,self.next.TextBounds.X,self.keyed or "-"}
	for _,l in self.lines do table.insert(t,l.TextBounds.X) end
	return table.concat(t,"|")
end
function P:lay(view)
	local M,u=P.measures(view.X,view.Y);self.M,self.u=M,u
	-- the whole of it on the foot of the window, in its middle; the linen goes from side to side
	local ox,oy=(view.X-M.w*u)/2,view.Y-M.h*u
	local function px(v) return v*u end
	local function x(v) return ox+v*u end
	local function y(v) return oy+v*u end
	local function size(v) return math.max(v*F.EM*u,K.LEAST.read) end
	local function put(t,at,baseline,z) t.TextSize=z;t.Size=UDim2.fromOffset(0,z);t.Position=UDim2.fromOffset(at,baseline-z*F.BASE/F.EM) end
	local h=M.heads
	-- (a finger's width between two of them, on the smallest phone too)
	local wide=math.max(px(h[4]),K.LEAST.touch)
	self.places={}
	for i,q in self.heads do self.places[i]={x(h[1])+(i-1)*wide,y(h[2]),px(h[3])} end
	local r=M.row;self.row.Position=UDim2.fromOffset(x(r[1]),y(r[2]));self.row.Size=UDim2.fromOffset(px(r[3]),px(r[4]))
	for i,q in self.locks do
		local cx,cy=x(h[1])+(#self.heads-1)*wide+px(h[7]+(i-1)*h[6]),y(h[2])
		local d=px(h[5]);q.disc.Size=UDim2.fromOffset(d,d);q.disc.Position=UDim2.fromOffset(cx-d/2,cy-d/2)
		local g=d*.62;q.sign.Size=UDim2.fromOffset(g,g);q.sign.Position=UDim2.fromOffset(cx-g/2,cy-g/2)
	end
	local s=M.strip
	self.home={px(s[1]),y(s[2]),view.X-px(s[1]*2),px(s[3])}
	self.strip.Size=UDim2.fromOffset(self.home[3],self.home[4])
	self.shade:lay(px(P.SHADE[1]),px(P.SHADE[2]),self.home[3],self.home[4],px(s[4]));self.linen:lay(0,0,self.home[3],self.home[4],px(s[4]))
	local n=M.name
	self.bandHome={px(n[1]),y(n[2])}
	put(self.name,0,px(n[7]),size(n[8]))
	self.stroke.Position=UDim2.fromOffset(px(n[3]),px(n[4]));self.stroke.Size=UDim2.fromOffset(math.max(px(n[5]),self.name.TextBounds.X-px(n[3])+px(n[6]*.9)),px(n[6]))
	-- what he says: as large as the linen lets it
	self.lined={}
	for i,l in self.lines do
		local at=M.lines[i]
		local z=size(at[3]);put(l,px(at[1]),y(at[2]),z)
		local room=self.home[3]-px(at[1]-s[1])*2
		if l.TextBounds.X>room then put(l,px(at[1]),y(at[2]),math.max(K.LEAST.read,z*room/l.TextBounds.X)) end
		self.lined[i]=l.Position
	end
	self.three:place(if M==P.PHONE then Choice.LONG_PHONE else Choice.LONG,u,x(M.first[1]),y(M.first[2]))
	local a=M.keys
	for i,cap in self.caps do
		cap.cap.Visible=a~=nil and self.pass~=nil
		if cap.cap.Visible then
			cap.z=math.max(px(a[3]),K.LEAST.sign);cap.for_=nil;F.write(cap,self.pass[i])
			cap.cap.Position=UDim2.fromOffset(px(a[1])+(i-1)*math.max(px(a[4]),cap.z+4),y(a[2]))
		end
	end
	self.next.Visible=a~=nil and self.pass~=nil
	if a then put(self.next,math.max(px(a[5]),px(a[1])+math.max(px(a[4]),self.caps[1].cap.Size.X.Offset+4)+self.caps[2].cap.Size.X.Offset+px(12)),y(a[6]),size(a[7])) end
	local b=P.PHONE.arrows
	for i,q in self.arrows do
		q.button.Visible=self.pass==nil
		local v=if M==P.PHONE then u else math.min(view.X/P.PHONE.w,view.Y/P.PHONE.h)
		local z=math.max(b[4]*v,K.LEAST.touch)
		q.button.Size=UDim2.fromOffset(z,z)
		q.button.Position=if M==P.PHONE then UDim2.fromOffset(x(b[i]),y(b[3])) else UDim2.fromOffset(x(M.w*(if i==1 then .057 else .417)),y(M.h*.385))
		q.mark.Size=UDim2.fromOffset(z*.62,z*.62)
	end
	self.laid=self:seal(view)
end
function P:layAsk(view)
	local M,u=P.measures(view.X,view.Y)
	local oy=view.Y-M.h*u
	local a=M.ask
	self.askStroke.Position=UDim2.fromOffset(view.X/2+(a[1]-M.w/2)*u,oy+a[2]*u);self.askStroke.Size=UDim2.fromOffset(a[3]*u,a[4]*u)
	for i,t in {self.question,self.hint} do
		local q=a[4+i];local z=math.max(q[2]*F.EM*u,K.LEAST.read)
		t.TextSize=z;t.Size=UDim2.fromOffset(0,z);t.Position=UDim2.fromOffset(view.X/2,oy+q[1]*u-z*F.BASE/F.EM)
	end
	self.askLaid=view.X.."|"..view.Y
end

-- ------------------------------------------------------------------ what moves
function P:step(dt:number)
	local now=os.clock()
	local view=self.gui.AbsoluteSize
	if view.X<2 then return end
	-- the one line
	local a=self.askedPart or 0
	local still=K.reduced()
	a=if self.asking then (if still then 1 else math.min(1,a+dt/P.TIME.come)) else (if still then 0 else math.max(0,a-dt/P.TIME.go))
	self.askedPart=a
	self.ask.Visible=a>.01
	if a>.01 then
		if self.askLaid~=view.X.."|"..view.Y then self:layAsk(view) end
		local e=1-(1-a)^3
		self.askStroke.ImageTransparency=1-.95*e;self.question.TextTransparency=1-e;self.hint.TextTransparency=1-e
	end
	if not self.open then
		if a<=.01 and not self.asking then self.gui.Enabled=false end
		return
	end
	-- he has said yes: the server has
	if self.card.kind=="choose" and not self.ctx.wants() then
		self.chosen=true;self.asked=nil
		self:read();self.turned=now;self.rowAt=now
		K.sound("tie")
	elseif self.asked and now-self.asked>P.WAIT then self.asked=nil end
	local hand=require(script.Parent.Say).hand()
	if hand~=self.hand or self.keyed==nil then
		self.hand=hand
		local keys,pass=P.keys(hand)
		self.pass=pass;self.keyed=hand
		self.three:keys(keys)
		self.laid=nil
	end
	if self.laid~=self:seal(view) then
		self:lay(view)
		-- (another window: the lens stands him where this one has him)
		if self.framed~=view.X.."|"..view.Y then
			self.framed=view.X.."|"..view.Y
			pcall(function() require(script.Parent.TalkLens).near(self.ctx.model(self.id),P.stands(self.M,self.u,view.X,view.Y)) end)
		end
	end
	local t=if self.still then 9 else now-self.t0
	local v=if self.leaving then (if self.still then 0 else 1-math.clamp((now-self.leaving)/P.TIME.go,0,1)) else 1
	if v<=0 then self:take() return end
	-- the linen comes up from the foot of the screen; it stays while they pass
	local come=ease(t,.06,P.TIME.come)
	local up=math.min(come,v)
	local rise=(1-up)*34*self.u
	self.strip.Position=UDim2.fromOffset(self.home[1],self.home[2]+rise)
	self.shade:see(up);self.linen:see(up)
	local said=if self.still then 1 else ease(now-self.turned,.04,P.TIME.turn)
	self.band.Position=UDim2.fromOffset(self.bandHome[1]-(1-said)*14*self.u,self.bandHome[2]+rise)
	self.stroke.ImageTransparency=1-.97*up;self.name.TextTransparency=1-up*said
	for i,l in self.lines do
		local w=if self.still then 1 else ease(now-self.turned,.04+.04*i,P.TIME.turn)
		l.TextTransparency=1-up*w;l.Position=self.lined[i]+UDim2.fromOffset((1-w)*10*self.u,rise)
	end
	-- the three to be met, then the ones the village keeps for later: gone once he has chosen
	local row=ease(t,.12,.24)*v*(if self.chosen then (if self.rowAt and not self.still then 1-ease(now-self.rowAt,0,P.TIME.row) else 0) else 1)
	self.row.ImageTransparency=1-.90*row;self.row.Visible=row>.01
	for i,h in self.heads do
		K.spring(h.swell,if i==self.i then 1 else 0,P.TIME.turn,dt)
		local s=if self.still then (if i==self.i then 1 else 0) else math.clamp(h.swell.x,0,1.1)
		local q=self.places[i]
		h.box.Visible=row>.01
		h.button.Visible=not self.chosen and self.leaving==nil
		local z=math.max(q[3],K.LEAST.touch);h.button.Size=UDim2.fromOffset(z,z);h.button.Position=UDim2.fromOffset(q[1]-z/2,q[2]-z/2)
		if row>.01 then
			h:who({master=h.id})
			h:place(q[1],q[2],q[3]*(P.REST+(P.ON-P.REST)*s))
			h:see(row*(P.DIM+(1-P.DIM)*s));h:ringed(s*row)
			h:step(now)
		end
	end
	for _,q in self.locks do q.disc.ImageTransparency=1-row;q.sign.ImageTransparency=1-row;q.disc.Visible=row>.01;q.sign.Visible=row>.01 end
	-- what can be done (while the server is asked: the one he pressed alone)
	self.three:step(dt,t-.10,v)
	if self.asked then for i,q in self.three.rows do if i>1 then self.three:fade(i,1-ease(now-self.asked,0,.2)*.7) end end end
	local pass=ease(t,.24,.20)*v*(if self.chosen then 0 else 1)
	for _,cap in self.caps do cap.cap.BackgroundTransparency=1-pass;cap.text.TextTransparency=1-pass end
	self.next.TextTransparency=1-pass;self.nextHalo.Transparency=1-pass
	for _,q in self.arrows do q.disc.ImageTransparency=1-.9*pass;q.mark.ImageTransparency=1-pass;if self.chosen then q.button.Visible=false end end
end
return P
