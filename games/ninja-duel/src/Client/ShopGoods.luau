-- (DEV 27/12, the DESIGN's V8) What hangs on the walls of the shop (Client/ShopInk), and what is said of it: the eight fighters, the
-- outfits and the rare looks, for Robux. The wall is the market's (Client/MarketWall, `goods`).
-- Nothing here is a number in a duel: a look is a look, and a fighter bought is one he would have been taught for nothing.
-- Presentation only: every price is Roblox's own (Client/RobuxPrice), every state the server's view.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Shop=require(Shared.Shop)
local Stall=require(Shared.Stall)
local Masters=require(Shared.Masters)
local View=require(Shared.MastersView)
local Fighters=require(Shared.Fighters)
local KitTexts=require(Shared.KitTexts)
local Config=require(Shared.Config)
local Price=require(script.Parent.RobuxPrice)
local G={}
G.FIGHTERS={id="Fighters",name="Fighters",kinds={{name="Fighters",more="More fighters",slots={"fighter"}}}}
G.SOON="Not on sale yet"
local function words(t:string?):string return require(script.Parent.PageMenu).words(t) end
-- « the Avenger », in a line.
local function called(id:string?):string return (string.gsub(words(KitTexts.name(id)),"^The ","the ")) end
local function plain(t:string?):string return require(script.Parent.FightHud).plain(t or "") end

function G.word(id:string?) return if id=="Fighters" then G.FIGHTERS else Stall.word(id,Stall.SHOP) end
function G.posters(word,style):{any}
	if word==G.FIGHTERS then
		local out={}
		for i,id in Masters.Kits do
			local def=Fighters[id]
			out[i]={key="fighter:"..id,slot="fighter",kind=1,name=KitTexts.name(id),plain=true,items={{id="Fighter"..id,slot="fighter",name=KitTexts.name(id),fighter=id,colors=if def and def.Color then {Vest=def.Color} else nil}}}
		end
		return out
	end
	local all=Stall.posters(word,style,true)
	-- (31/12) what cannot be bought yet, and is not his, is not hung
	local cfg=Config.Shop or {}
	local out={}
	for _,p in all do
		local items={}
		for _,item in p.items do if Shop.shown((cfg.Products or {})[item.robux],style and style.owned and style.owned[item.id]==true,cfg.Unsold) then table.insert(items,item) end end
		if #items>0 then p.items=items;table.insert(out,p) end
	end
	-- (« THE AVENGER'S HIGH COLLAR »: whose it is stands on the line under it)
	for _,p in out do p.name=Stall.naming(require(script.Parent.ShopPanel).shortName(p.items[1])) end
	return out
end
function G.state(kits,item):any
	if item.fighter then return {kind="fighter",status=View.status(kits,item.fighter)} end
	return Shop.state(kits and kits.style,item,kits and kits.ryo or 0,Config.Shop and Config.Shop.Products or nil)
end
-- (pure) Whoever he goes the furthest with, of those who lead to that one: « the Loudmouth ».
function G.via(kits,id:string):string?
	local rule=Masters.Map[id]
	local best,most=nil,-1
	for _,from in rule and rule.from or {} do
		local n=if kits and kits.owned and kits.owned[from] then (kits.mastery and kits.mastery[from] or 0) else -1
		if best==nil or n>most then best,most=from,n end
	end
	return best and called(best) or nil
end
-- What is said of one of the eight: where he is for him, what to do about it.
function G.fighter(kits,id:string,status:string):any
	local try={red="Try him",act="try"}
	local function say(price,sub,small,does) return {price=price,sub=sub,small=small,red=does and does.red,act=does and does.act} end
	if status=="owned" then
		local tree=kits.trees and kits.trees[id];local free=tree and tree.free or 0
		return say("Yours","Level "..Masters.level(kits.mastery and kits.mastery[id] or 0)..(if free>0 then ", "..free..(if free==1 then " point" else " points").." to spend" else ""),nil,{red="His techniques",act="tree"})
	elseif status=="master" then
		return say("He waits for you","Beat him at his home and he is yours","Beat him at his home",try)
	elseif status=="starter" then
		return say("Free","One of the first three","One of the first three",{red="Take him",act="take"})
	elseif status=="starterLocked" then
		return say("Not yours yet","Choose your first one before him","Choose your first one",try)
	elseif status=="loading" then return say("…","",nil,nil) end
	-- (still closed: how he comes for nothing; at once, if he is sold)
	local via=G.via(kits,id)
	local free=if via then "level "..Masters.levelFor(Masters.Need).." with "..via else ""
	local product=(Config.Progression and Config.Progression.Products or {})[id]
	if type(product)=="number" and product>0 then return say(Price.words(product),if via then "Or "..free else "Yours for good",nil,{red="Learn him now",act="kit"}) end
	return say("Not yours yet",(string.gsub(free,"^l","L")),nil,try)
end
function G.says(kits,item,state):any
	if item.fighter then return G.fighter(kits,item.fighter,state.status) end
	if state.kind=="robux" then return {price=Price.words(state.product),sub="Stays yours, a look only",small="Stays yours",red="Get it",act="robux"} end
	if state.kind=="owned" or state.kind=="equipped" then return require(script.Parent.MarketWall).says(item,state,0) end
	return {price=G.SOON,sub="A look only: it never wins a duel",small="A look only"}
end
-- Under a small one's name.
function G.tag(item,state):(string,boolean)
	if item.fighter then
		local s=state.status
		return if s=="owned" then "Yours" elseif s=="master" then "He waits for you" elseif s=="starter" then "Free" else "Not yours yet",false
	end
	if state.kind=="robux" then return Price.words(state.product),false end
	if state.kind=="owned" or state.kind=="equipped" then return require(script.Parent.MarketWall).tag(item,state) end
	return G.SOON,false
end
-- Under a large one's name: how he fights; whose outfit it is; what a rare look is for.
function G.line(poster,at:number):string
	local item=poster.items[at]
	if item.fighter then return plain(KitTexts.tag(item.fighter)) end
	if item.slot=="set" then
		local whose=string.match(item.name,"^(THE .-)'S ") or string.match(item.name,"^(THE .-)' ")
		return if whose then words(whose).."'s, head to toe" else "Head to toe"
	end
	return Stall.line(poster,at)
end
-- What the red does. `page`: Client/ShopInk.
function G.act(page,what:string,item)
	local send=page.actions.send
	if what=="robux" then send("BuyRobux",{product=G.state(page.kits,item).product})
	elseif what=="kit" then send("BuyKit",{player=item.fighter})
	elseif what=="take" then send("ChooseStarter",{player=item.fighter})
	elseif what=="tree" then if page.actions.tree then page.actions.tree(item.fighter) end
	elseif what=="try" then send("Tutorial",{player=item.fighter,bot=require(Shared.FirstMinute).rival(item.fighter) or "Lion"});page.actions.back() end
end
-- The eight on one wall: seven behind the one he looks at.
function G.places(tab:string?):any?
	if tab~="Fighters" then return nil end
	if not G.EIGHT then
		local W=require(script.Parent.MarketWall)
		G.EIGHT=table.clone(W.WIDE);G.EIGHT.wall={838,204,178,300,158,232,4};G.EIGHT.tilts={1.2,-1.4,1,-1.2,1.4,-1,1.2};G.EIGHT.fs=15
	end
	return G.EIGHT
end
return G
