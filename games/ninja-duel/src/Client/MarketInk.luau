-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/marche*.svg, achat*.svg, achat-fait*.svg; ECRANS.md
-- « Marché en Ryō », « Achat et reçu ») THE MARKET: what Konoha sells for Ryō, pasted on a wall in the street. One page, a word
-- for each kind of thing (Shared/Stall); what they show is Client/MarketWall's, the question and the receipt Client/MarketTill's.
-- The page is the duels' own (Client/DuelPage) with another ground: the street he is in, out of focus, under the night.
-- Client/ShopPanel holds it: whoever opens, closes, refreshes or turns the market speaks to that panel.
--   page:show(kits,word,look)   `look`: the item whose poster he wants to see (« You can buy… »)
--   page:back()                 the question, then the receipt, then the market
-- It sends BuyItem and EquipItem, as the counter before it did. Presentation only.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Stall=require(Shared.Stall)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Page=require(script.Parent.DuelPage)
local C=I.C
local M=setmetatable({},{__index=Page})
M.__index=M
-- the mock-ups' places: the duels' own, but for its words on a phone, and his purse {right, baseline, size, the coin's top, its side,
-- a figure's width, what is between them}
M.WIDE=table.clone(Page.WIDE);M.WIDE.purse={1536,72,23,48,30,13.4,42}
M.PHONE=table.clone(Page.PHONE);M.PHONE.title={76,12,25};M.PHONE.tabs={238,32,15,24,6,6};M.PHONE.purse={828,32,16,16,21,9.6,26}
M.SPEC={name="MarketPage",title="MARKET",tabs={},new={},first="Outfit",least=34} -- (one word more than the drawing: as far from the last as the others)
for i,w in Stall.WORDS do M.SPEC.tabs[i]={id=w.id,name=w.name};M.SPEC.new[w.id]="MarketWall" end
M.VEIL,M.WALL,M.SHADOW=.74,.36,Color3.fromHex("#0F1430") -- the night over the street; where the wall's own shadow begins
M.BLUR=9
M.ROLL=.4 -- s: his Ryō go down (or up) that long

function M.measures(x:number,y:number):(any,number)
	local m=if y<560 and x>y then M.PHONE else M.WIDE
	return m,math.min(x/m.w,y/m.h)
end
-- 1240 → « 1,240 ».
function M.amount(n:number?):string
	local s=tostring(math.floor((n or 0)+.5))
	return (string.gsub(string.reverse((string.gsub(string.reverse(s),"(%d%d%d)","%1,"))),"^,",""))
end
-- (pure) What the purse shows `t` seconds after it had `from` and has `to`.
function M.rolled(from:number,to:number,t:number):number
	if t>=M.ROLL then return to end
	local k=1-(1-math.max(0,t)/M.ROLL)^3
	return math.floor(from+(to-from)*k+.5)
end

-- (over it, a question of another page: what is pressed is for that one)
local function asked():boolean local ok,on=pcall(function() return require(script.Parent.PageAsk).q~=nil end);return ok and on end
-- (`spec`, `class`: the same page at another counter, Client/ShopInk)
function M.new(gui,glass,actions,spec,class)
	local self=Page.new(gui,glass,actions,spec or M.SPEC,class or M)
	self.purse={coin=I.sign(self.root,"shop",10,C.ivory,{Name="PurseCoin",ZIndex=30}),word=F.words(self.root,23,"strong",C.ivory,{Name="Purse",ZIndex=30})}
	-- (31/12, the DESIGN) it opens the shop on what fills it
	self.purse.button=self:press("Purse_",function() if not asked() and not self.hushed and self.actions.purse then K.sound("cloth");self.actions.purse() end end)
	return self
end
-- Its ground: the street under the night, darker where the wall is.
function M:paper(ground)
	ground.BackgroundTransparency=1
	self.wall=K.make("Frame",ground,{Name="WallShadow",BackgroundColor3=M.SHADOW,BorderSizePixel=0,Position=UDim2.fromScale(M.WALL,0),Size=UDim2.fromScale(1-M.WALL,1),ZIndex=1})
	self.edge=K.make("UIGradient",self.wall)
end
function M:spread(_L) end
function M:dawn(t:number,_t1:number)
	local k=Page.ease(t,0,.22)
	-- (`deep`: the question and the receipt are over a darker street)
	local deep=self.deep or 0
	self.ground.BackgroundTransparency=1-(M.VEIL+(.80-M.VEIL)*deep)*k
	-- (`walled`: a page of it that has no wall, Client/ShopInk)
	local s=.55*k*(1-deep)*(self.walled or 1)
	if self.shadowed~=s then
		self.shadowed=s
		self.edge.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.22,1-s),NumberSequenceKeypoint.new(1,1-s)})
	end
	if self.blur then self.blur.Size=M.BLUR*k end
end
function M:finish(L):number
	local p=L.M.purse
	-- (on a phone the last word and his purse are two things to press, side by side)
	return L.right(p[1])-self.purse.word.TextBounds.X-L.px(p[7])-(if not L.phone then L.px(60) elseif self.actions.purse then math.max(L.px(24),20) else L.px(10))
end

-- ------------------------------------------------------------------ on, off
function M:show(kits,word:string?,look:string?)
	self.look=look
	local now=(kits and kits.ryo) or 0
	self.count={from=now,to=now,at=-99}
	pcall(function()
		if require(script.Parent.VfxKit).calm==true then return end
		self.blur=self.blur or K.make("BlurEffect",game:GetService("Lighting"),{Name="NinjaMarketBlur",Size=0,Enabled=false})
		self.blur.Enabled=true
	end)
	Page.show(self,kits,if self.spec.new[word or ""] then word else nil)
end
function M:hide()
	if self.blur then self.blur.Enabled=false end
	Page.hide(self)
	self:hush(false);self.stay,self.deep,self.paid=1,0,0
end
function M:refresh(kits)
	local now=(kits and kits.ryo) or 0
	local c=self.count
	if c and now~=c.to then c.from=M.rolled(c.from,c.to,os.clock()-c.at);c.to=now;c.at=os.clock();self.rolling=true end
	Page.refresh(self,kits)
end
-- The question's « Not now », the receipt's « Back to the market », then the street.
function M:back()
	if asked() then return end
	if self.part and self.part.back and self.part:back() then return end
	Page.back(self)
end
-- What a pad starts on (Client/PadFocus): the one thing to do; when there is none, the first poster of the wall.
function M:first() return self.part and self.part:stands() end
function M:key(key,processed:boolean?) if asked() then return end;Page.key(self,key,processed) end
-- Its own words leave the screen to something shown alone: nothing of them is pressed then.
function M:hush(on:boolean)
	if self.hushed==on then return end
	self.hushed=on
	for _,q in self.tabWords do q.button.Visible=not on end
	self.laid=nil
end
function M:turnTo(tab:string,fresh:boolean?) if self.hushed then return end;Page.turnTo(self,tab,fresh) end

function M:lay()
	local seal=self.laid
	Page.lay(self)
	if seal==self.laid then return end
	local L=self.L
	-- his purse: it stays where it is, whatever the page shows
	local p=L.M.purse
	local z=L.size(p[3])
	local q=self.purse
	L.put(q.word,L.right(p[1])-q.word.TextBounds.X,L.px(p[2]),z,M.amount(M.rolled(self.count.from,self.count.to,if self.still then 99 else os.clock()-self.count.at)))
	q.word.Position=UDim2.fromOffset(L.right(p[1])-q.word.TextBounds.X,q.word.Position.Y.Offset)
	q.coin.Size=UDim2.fromOffset(L.px(p[5]),L.px(p[5]));q.coin.Position=UDim2.fromOffset(L.right(p[1])-q.word.TextBounds.X-L.px(p[7]),L.px(p[4]))
	local b,tall=q.button,math.max(L.px(44),K.LEAST.touch)
	local right=math.min(L.view.X,L.right(p[1])+L.px(12))
	local left=math.min(q.coin.Position.X.Offset-L.px(4),right-K.LEAST.touch)
	b.Size=UDim2.fromOffset(right-left,tall);b.Position=UDim2.fromOffset(left,math.max(0,L.px(p[4]+p[5]/2)-tall/2))
	b.Visible=not self.hushed and self.actions.purse~=nil
	if self.hushed then self.backButton.Visible=false;self.otherButton.Visible=false else self.backButton.Visible=true end
	self.laid=self:seal()
end
function M:seal():string return Page.seal(self).."|"..(if self.purse then math.floor(self.purse.word.TextBounds.X) else 0) end
function M:step(dt:number)
	if self.rolling then
		self.rolling=os.clock()-self.count.at<M.ROLL
		self.laid=nil
	end
	Page.step(self,dt)
	local t=if self.still then 99 else os.clock()-self.t0
	-- (the street goes on darkening once the page's own words have left)
	if self.darkened~=self.deep then self.darkened=self.deep;self:dawn(t,99) end
	-- (the question says what is in it; it is there again on the receipt, going down)
	local v=1-Page.ease(t,.2,.2)*math.clamp(math.max(1-(self.deep or 0)*2,(self.paid or 0)*3),0,1)
	if self.purse.seen~=v then self.purse.seen=v;self.purse.word.TextTransparency=v;self.purse.coin.ImageTransparency=v end
end
return M
