-- (DEV 31/12, the DESIGN: « le mur de lin de Ranked, avec les huit : tête du maître, nom, « Beaten » ou « In the street » au pied ;
-- celui qu'il regarde à droite ; le rouge « Show me where he is » ») The eight, a word of the duels' page (Client/DuelPage): the
-- same wall (Client/DuelWall), the names of the eight prodigies hung on two rails of four. They are met and beaten in the street,
-- not from here: the one red shows where he is. What the page before offered beside a fight stays a word away: his kit tried, or
-- made one's own.
-- Presentation only.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Roster=require(Shared.BetaRoster)
local KitTexts=require(Shared.KitTexts)
local HubMap=require(Shared.HubMap)
local MastersView=require(Shared.MastersView)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Board=require(script.Parent.DuelBoard)
local Cast=require(script.Parent.PageCast)
local Logic=require(script.Parent.InkLogic)
local W=require(script.Parent.DuelWall)
local C=I.C
local E=setmetatable({},{__index=W})
E.__index=E

-- ------------------------------------------------------------------ places
-- the wall's own, two rails of four in the room of its one: each linen wider and shorter, his head, his name, where he stands
-- with him. rails: the second one's distance from the first
local function shaped(from:any,with:any):any local M=table.clone(from);for k,v in with do M[k]=v end;return M end
E.WIDE=shaped(W.WIDE,{step=228,size={186,232},top=238,rails=274,disc={.44,.44},name={20,.80,20,1.12},place={16,16},mine={.18,4,.64,8},
	rank={64,796,24},rule={64,822,18},crest=false,stake={{1060,766,30},{1102,790,20}}})
E.PHONE=shaped(W.PHONE,{step=125,size={108,116},top=84,rails=132,disc={.36,.36},name={13.5,.70,6,1.12},place={13,8},mine={.18,2,.64,5},rank={26,360,14},rule={236,360,13}})
E.N,E.ROWS=4,2
E.WRAP=12

-- ------------------------------------------------------------------ pure
-- « Three of the eight beaten »
local COUNT={"One","Two","Three","Four","Five","Six","Seven"}
function E.count(states:{[string]:string}):(string,number)
	local n=0
	for _,id in Roster do if states[id]=="beaten" then n+=1 end end
	return (if n==0 then "None of the eight beaten yet" elseif n>=#Roster then "All eight beaten" else COUNT[n].." of the eight beaten"),n
end
-- What is told of one of them: {id, name, sub, words, asks, beaten}.
function E.tells(kits:any,id:string,states:{[string]:string}):any
	local M=require(script.Parent.ModelInk)
	local spot=HubMap.Masters[id]
	local said=M.halves(spot and spot.line or "")
	return {id=id,name=F.named(KitTexts.name(id)),sub=F.named(KitTexts.tag(id) or ""),
		words=(string.gsub(said,"%.$","")),asks=M.plain(MastersView.short(kits,id)),beaten=states[id]=="beaten",can=true}
end
-- What the red does with him, what Q does: {words, send} or {words, where}.
function E.offers(kits:any,id:string):(any,any?)
	local kit=Board.kitOf(kits)
	local first=MastersView.firstDuel(kits)
	local red={words="Show me where he is",where=id}
	if first and require(Shared.FirstMinute).rival(first)==id then red={words="Your first duel",send={"First",{player=first}}} end
	if not kit then return red,nil end
	local owned=kits.owned and kits.owned[id]
	if owned and kits.selected~=id then return red,{words="Make it my kit",send={"SelectKit",{player=id}}} end
	local acts=Board.actions(kits,id,"easy")
	return red,acts.second and {words=if owned then "Train with your kit" else "Try his kit",send=acts.second.send} or nil
end

-- ------------------------------------------------------------------ making
function E.new(page)
	local self=W.new(page,E)
	self.root.Name="DuelEight";self.name="The eight"
	self.rail2=self.rail:Clone();self.rail2.Name="Rail2";self.rail2.Parent=self.root
	F.resign(self.signs[1],"techniques")
	return self
end
function E:fill(kits)
	self.kits=kits
	self.kit=Board.kitOf(kits)
	self.said=nil
	self.states=Logic.eightStates(kits and kits.challenges8,Roster)
	for i,id in Roster do
		local p=self.plates[i]
		if not p then p=self:plate(i);self.plates[i]=p end
		p.key,p.id,p.can=id,id,true
		p.told={name=F.named(KitTexts.name(id)),rating="",place=if self.states[id]=="beaten" then "Beaten" else "In the street"}
		p.head:who({master=id});p.head:tint(Cast.DISC)
		p.box.Visible=true;p.button.Active=true;p.button.Selectable=true;p.laid=nil
	end
	self:look_(if self.pick and table.find(Roster,self.pick) then self.pick else Board.rivalOf(kits),true)
end
function E:look_(id:string,quiet:boolean?)
	self.pick=id
	self.about_=E.tells(self.kits,id,self.states)
	self.red,self.more=E.offers(self.kits or {},id)
	self.other=self.more and self.more.words or nil
	self.look.Text=self.other or ""
	self.since=os.clock();self.rest=false
	if not quiet then K.sound("wood") end
	self.page.laid=nil
end
function E:choose(id:string) if id~=self.pick then self:look_(id) end end
-- The arrows: the one beside him, the one above or below.
function E:move(x:number,y:number)
	local at=table.find(Roster,self.pick) or 1
	local col,row=(at-1)%E.N,math.floor((at-1)/E.N)
	local to=math.clamp(row+y,0,E.ROWS-1)*E.N+math.clamp(col+x,0,E.N-1)+1
	if Roster[to] then self:choose(Roster[to]) end
end
local function act(self,q)
	local actions=self.page.actions
	if not q then return end
	if q.where then if actions.where then actions.where(q.where) end elseif actions.send then actions.send(q.send) end
end
function E:go() act(self,self.red) end
function E:second() act(self,self.more) end

-- ------------------------------------------------------------------ what the wall asks (Client/DuelWall.lay)
function E:measures(L) return if L.phone then E.PHONE else E.WIDE end
function E:footed(L):(string,string)
	return (E.count(self.states or {})),self.said or (if L.phone then "Only a win in the street counts" else "They wait for you in the street: only a win there counts")
end
function E:reds(a:any?):(string,boolean) return self.red and self.red.words or "",a~=nil and self.red~=nil end
function E:stakes_(a:any,_L):{string} return {a.asks} end
function E:lay(L)
	W.lay(self,L)
	self.rail2.Size=self.rail.Size;self.rail2.Position=self.rail.Position+UDim2.fromOffset(0,L.px(self.M.rails))
end

-- ------------------------------------------------------------------ what moves
function E:step(t:number,dt:number)
	local L,M=self.L,self.M
	if not L then return end
	if self:seal()~=self.told_ then self.page.laid=nil end
	local now=os.clock()
	if self.rest then
		for _,p in self.plates do p.head:step(now) end
		if self.about_ then self:play(self.about_.id,99,now) end
		return
	end
	local ease,still=self.page.ease,self.page.still
	local s=math.min(if still then 99 else now-(self.since or 0),t)
	local moving=false
	for k,rail in {self.rail,self.rail2} do rail.Size=UDim2.fromOffset(self.railWide*ease(t,(k-1)*.08,.24),rail.Size.Y.Offset) end
	for i,p in self.plates do
		local col,row=(i-1)%E.N,math.floor((i-1)/E.N)
		local on=p.id==self.pick
		if K.spring(p.big,if on then 1 elseif p.over then .35 else 0,W.TIME.down,dt) then moving=true end
		local come=ease(t,.06+col*.045+row*.08,.26)
		p.box.Position=UDim2.fromOffset(self.left+col*self.step_+L.px(M.size[1])/2,L.px(M.top+row*M.rails));p.box.ZIndex=if on then 5 else 3
		self:hang(p,1+(W.BIG-1)*p.big.x,.35+.65*come)
		local lit=if on then W.LIT else W.CLOTH
		if p.lit~=lit then p.lit=lit;p.cloth.ImageColor3=lit end
		p.cloth.ImageTransparency=1-come;p.shadow.ImageTransparency=1-come
		for _,c in p.cords do c.BackgroundTransparency=1-come end
		local read=math.min(ease(t,.20+col*.045+row*.08,.2),come)
		for _,w in p.rows do w.TextTransparency=1-read end
		p.rating.TextTransparency=1;p.place.TextTransparency=1-read
		p.head:see(math.min(ease(t,.14+col*.045+row*.08,.2),come),1)
		-- (the seal of one he has beaten: the same stroke as under his own name on the ladder)
		p.mine.Visible=p.told.place=="Beaten";if p.mine.Visible then p.mine.ImageTransparency=1-ease(t,.40,.2) end
		p.head:step(now)
	end
	self.line.TextTransparency=1-ease(t,.16,.22);self.under.TextTransparency=1-ease(t,.22,.22)
	self:tell(t,s,now)
	self.rest=not moving and t>W.REST and s>W.REST
end
-- The master himself, as he stands in his street.
function E:cast(id:string) return Cast.master(id) end
function E:stands(id:string):any return {clip=id..".Idle",loop=true,moves={{"Guard",0}},at=0,turn=W.TURN,z=2,bust=W.PART,foot=W.FOOT} end
return E
