-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/boutique*.svg; ECRANS.md « Boutique en Robux ») THE SHOP:
-- what is sold for Robux. The market's own page (Client/MarketInk: the street under the night, his purse, a word for each kind of
-- thing) at another counter: its walls hang Client/ShopGoods's, its purses and its passes are Client/ShopPurses's.
-- Client/ShopPanel holds it, as it holds the market. Nothing is asked here twice: Roblox's own window asks, and it is Roblox's.
-- It sends BuyRobux, BuyPass, BuyKit, RedeemCode, Tutorial, ChooseStarter, EquipItem, as the card before it did. Presentation only.
local K=require(script.Parent.PageKit)
local Price=require(script.Parent.RobuxPrice)
local Market=require(script.Parent.MarketInk)
local S=setmetatable({},{__index=Market})
S.__index=S
S.SPEC={name="ShopPage",title="SHOP",first="Fighters",tabs={{id="Fighters",name="Fighters"},{id="Sets",name="Outfits"},{id="Rare",name="Rare looks"},{id="VIP",name="VIP"},{id="Ryo",name="Ryō"}},
	new={Fighters="MarketWall",Sets="MarketWall",Rare="MarketWall",VIP="ShopPurses",Ryo="ShopPurses"}}
-- the words of the card before it (Client/ShopPanel)
S.WORD={KITS="Fighters",PASSES="VIP",["RYŌ"]="Ryo",Outfit="Sets"}
-- (pure but for the config, 31/12) Its words, without those that have nothing to show: the outfits, the rare looks and the passes come
-- with their first product (Shared/Shop.shown). The fighters are always there, and his purse, where a code of ours is typed.
function S.words():any
	local Shared=game:GetService("ReplicatedStorage").NinjaDuel
	local Goods,Stall,Shop,Config=require(script.Parent.ShopGoods),require(Shared.Stall),require(Shared.Shop),require(Shared.Config)
	local cfg=Config.Shop or {}
	-- (no price is asked for here)
	local passes=Shop.shown((cfg.Passes or {}).VIP,nil,cfg.Unsold) or Shop.shown((Config.Progression or {}).MasteryPass,nil,cfg.Unsold)
	local spec=table.clone(S.SPEC);spec.tabs,spec.new={},{}
	for _,q in S.SPEC.tabs do
		local full=if q.id=="VIP" then passes elseif q.id=="Sets" or q.id=="Rare" then #Goods.posters(Stall.word(q.id,Stall.SHOP),nil)>0 else true
		if full then table.insert(spec.tabs,q);spec.new[q.id]=S.SPEC.new[q.id] end
	end
	return spec
end
function S.new(gui,glass,actions)
	local self=Market.new(gui,glass,actions,S.words(),S)
	self.goods=require(script.Parent.ShopGoods)
	self.priced=Price.count
	self.wallS={x=1,v=0}
	return self
end
-- What the server said of a code (Client/ShopPanel, « codeNotice »): {text, ok}.
function S:answered(said) if self.part and self.part.answered then self.part:answered(said) end end
function S:step(dt:number)
	-- (Roblox has answered: what it asks is written)
	if self.priced~=Price.count then self.priced=Price.count;if self.part then self.part:fill(self.kits);self.laid=nil end end
	-- (his purses hang in the street: no wall behind them)
	K.spring(self.wallS,if self.spec.new[self.tab]=="MarketWall" then 1 else 0,if self.still or os.clock()-self.t0<.1 then 0 else .2,dt)
	self.walled=self.wallS.x
	Market.step(self,dt)
end
return S
