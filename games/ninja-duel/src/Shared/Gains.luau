-- What he has just gained, and what he can do with it (23/12, DEV, François:
-- « dès qu'on a une amélioration possible, que ça soit dans l'arbre, qu'on a
-- assez de sous pour se débloquer une tenue […] ou qu'on monte de niveau,
-- qu'on peut passer de rang, on devrait nous le faire comprendre à l'écran
-- visuellement, que ça soit joli »).
--
-- Everything was already counted and paid (Server/Progression), and nearly
-- all of it in silence. This module only compares two views of his progress
-- (Progression.view, the `kits` the client receives), the one before and the
-- one after, and says:
--   * the GAINS: Ryō, a level, a rank, an aura;
--   * the NEWS: what he can do now and could not a moment ago: learn a node
--     of a tree, buy a look, change rank with one more win;
--   * the NEAREST goals: what he is closest to, and by how much.
-- No number of the game changes here: a level is a hundred of the mastery he
-- already has (ten tree points each).
-- Pure: tests/Gains.spec. Client/GainFX draws it, Client/UI's result page and
-- Client/InkHud's menu read it.
local Masters=require(script.Parent.Masters)
local Shop=require(script.Parent.Shop)
local SkillTrees=require(script.Parent.SkillTrees)
local TreeTiers=require(script.Parent.TreeTiers)
local Ranked=require(script.Parent.Ranked)
local TreeView=require(script.Parent.TreeView)
local Gains={}

-- ------------------------------------------------------------------ levels
Gains.LEVEL=Masters.LEVEL
Gains.level=Masters.level
-- How far into the level (0..1), and what is missing to the next one.
function Gains.within(mastery)
	local m=math.max(0,tonumber(mastery) or 0)
	local into=m%Gains.LEVEL
	return into/Gains.LEVEL,Gains.LEVEL-into
end
-- The level a mastery opens at (the tree's tiers, the masters who come).
Gains.levelFor=Masters.levelFor

-- ----------------------------------------------------------------- a view
-- The kit he plays (as the menu's: Client/HubClient.treeKit).
function Gains.kitOf(kits)
	if not (kits and kits.owned) then return nil end
	if kits.selected and kits.owned[kits.selected] then return kits.selected end
	if kits.starter and kits.owned[kits.starter] then return kits.starter end
	for _,id in Masters.Kits or {} do if kits.owned[id] then return id end end
	return (next(kits.owned))
end
-- The market's looks he does not own, with their price: {id,name,price}.
local function forSale(style)
	local out={}
	for _,item in Shop.Items do
		if item.ryo and not item.hidden and not item.earned and not item.base and not (style and style.owned and style.owned[item.id]) then
			table.insert(out,{id=item.id,name=item.name or item.id,price=item.ryo,slot=item.slot})
		end
	end
	table.sort(out,function(a,b) return a.price<b.price or (a.price==b.price and a.id<b.id) end)
	return out
end
-- What matters of a view, or nil while his profile is not there.
function Gains.picture(kits)
	if type(kits)~="table" or kits.state~="ready" or not kits.owned then return nil end
	local kit=Gains.kitOf(kits)
	if not kit then return nil end
	local mastery=kits.mastery and kits.mastery[kit] or 0
	local out={kit=kit,mastery=mastery,level=Gains.level(mastery),ryo=kits.ryo or 0,learn={},ninja={},afford={},owned={}}
	local state=kits.trees and kits.trees[kit]
	out.free=state and state.free or 0
	if state then
		for _,node in (SkillTrees[kit] or {Nodes={}}).Nodes do
			if TreeView.status(kit,state,node)=="learn" then out.learn[node.Id]={id=node.Id,name=node.Name,cost=node.Cost,major=node.Major==true} end
		end
	end
	for _,node in kits.ninja and kits.ninja.nodes or {} do
		if node.state=="open" then out.ninja[node.id]={id=node.id,name=node.name,cost=node.cost,major=node.nature~=nil} end
	end
	for _,item in forSale(kits.style) do
		if item.price<=out.ryo then out.afford[item.id]=item elseif not out.wish then out.wish=item end
	end
	for id in kits.style and kits.style.owned or {} do out.owned[id]=true end
	local r=kits.ranked
	if r and r.rank then
		-- (what one win is worth against his equal: Ranked.after)
		local win=math.floor((if (r.games or 0)<Ranked.NEW then Ranked.K_NEW else Ranked.K)/2)
		out.rank={index=r.rank.index or 1,id=r.rank.id,name=r.rank.name,games=r.games or 0,rating=r.rating or 0,
			next=r.next and r.next.name,need=r.next and r.next.need,near=r.next~=nil and (r.games or 0)>0 and r.next.need<=win}
	end
	local m=kits.merit
	if m then out.aura={tier=m.tier or 0,name=m.name,points=m.points or 0,next=m.next and m.next.name,need=m.next and m.next.need} end
	return out
end

-- What a node of the tree is called in a sentence (26/12, read on the end's card: « YOU CAN LEARN LEARN THE WIRE TRAP »):
-- « Learn the Wire Trap » is the order it gives there. « you can learn » Wire Trap, the Curse Mark, Faster Lotus.
function Gains.called(name):string return (string.gsub(string.gsub(name or "","^Learn the ",""),"^The ","the ")) end
-- -------------------------------------------------------------- comparing
local function size(t) local n=0 for _ in t do n+=1 end return n end
Gains.size=size
-- The best of what is new in `now` and was not in `was`: a big one first,
-- then the dearest. And how many are new.
local function fresh(was,now,cost)
	local best,n=nil,0
	for id,x in now do
		if not was[id] then
			n+=1
			local a,b=(if x.major then 1 else 0),(if best and best.major then 1 else 0)
			if not best or a>b or (a==b and (x[cost]>best[cost] or (x[cost]==best[cost] and x.id<best.id))) then best=x end
		end
	end
	return best,n
end
-- {gains={…},news={…}} in the order they are shown. `was` nil (he has just
-- arrived): nothing is celebrated. `wish`: the look he last had his eye on.
function Gains.compare(was,now,wish)
	local gains,news={},{}
	if not was or not now then return {gains=gains,news=news} end
	local ryo=now.ryo-was.ryo
	if ryo>0 then table.insert(gains,{kind="ryo",amount=ryo,total=now.ryo}) end
	if was.kit==now.kit and now.mastery>was.mastery then
		if now.level>was.level then
			local points=Masters.points(now.mastery)-Masters.points(was.mastery)
			local open=TreeTiers.open(now.mastery)
			table.insert(gains,{kind="level",level=now.level,kit=now.kit,points=points,tier=if open>TreeTiers.open(was.mastery) then open else nil})
		else table.insert(gains,{kind="mastery",amount=now.mastery-was.mastery,mastery=now.mastery,level=now.level}) end
	end
	if was.rank and now.rank and now.rank.index>was.rank.index then table.insert(gains,{kind="rank",id=now.rank.id,name=now.rank.name}) end
	if was.aura and now.aura and now.aura.tier>was.aura.tier then table.insert(gains,{kind="aura",name=now.aura.name}) end
	if was.kit==now.kit then
		local node,n=fresh(was.learn,now.learn,"cost")
		-- (a node learned opens the ones behind it: he is at the tree, he sees them)
		if node and now.free>=was.free then table.insert(news,{kind="learn",id=node.id,name=node.name,cost=node.cost,more=n-1}) end
	end
	local own,m=fresh(was.ninja,now.ninja,"cost")
	if own and now.mastery>=was.mastery and size(was.ninja)<=size(now.ninja) and size(news)==0 then table.insert(news,{kind="ninja",id=own.id,name=own.name,cost=own.cost,more=m-1}) end
	if ryo>0 then
		local look,k=fresh(was.afford,now.afford,"price")
		if wish and now.afford[wish] and not was.afford[wish] then look=now.afford[wish] end
		if look then table.insert(news,{kind="wear",id=look.id,name=look.name,price=look.price,slot=look.slot,more=k-1}) end
	end
	if now.rank and now.rank.near and not (was.rank and was.rank.near and was.rank.index==now.rank.index) then table.insert(news,{kind="near",name=now.rank.next}) end
	return {gains=gains,news=news}
end

-- ----------------------------------------------------------- what is close
-- The goals he has not reached, nearest first: {kind,name,share,left}.
function Gains.nearest(now)
	local out={}
	if not now then return out end
	local share,left=Gains.within(now.mastery)
	table.insert(out,{kind="level",name="LEVEL "..(now.level+1),share=share,left=left})
	if now.wish then table.insert(out,{kind="wear",name=now.wish.name,share=math.clamp(now.ryo/math.max(1,now.wish.price),0,1),left=now.wish.price-now.ryo}) end
	if now.rank and now.rank.next and now.rank.games>0 then
		local from=Ranked.Ranks[now.rank.index].from
		local to=now.rank.rating+now.rank.need
		table.insert(out,{kind="rank",name=now.rank.next,share=math.clamp((now.rank.rating-from)/math.max(1,to-from),0,1),left=now.rank.need})
	end
	if now.aura and now.aura.next then
		table.insert(out,{kind="aura",name=now.aura.next,share=math.clamp(now.aura.points/math.max(1,now.aura.points+now.aura.need),0,1),left=now.aura.need})
	end
	table.sort(out,function(a,b) return a.share>b.share end)
	return out
end
-- The words of a goal still ahead.
function Gains.goalLine(goal):string
	local name=require(script.Parent.Text).upper(goal.name)
	if goal.kind=="level" then return string.format("%s: %d TO GO",name,goal.left) end
	if goal.kind=="wear" then return string.format("%s: %d RYŌ TO GO",name,goal.left) end
	if goal.kind=="rank" then return string.format("RANK %s: %d POINTS TO GO",name,goal.left) end
	return string.format("%s: %d WINS TO GO",name,goal.left)
end
-- How many improvements wait for him: the menu's dots (the tree: what he can
-- learn now, this kit's and the ninja's own).
function Gains.waiting(now)
	if not now then return {tree=0,ninja=0} end
	return {tree=size(now.learn),ninja=size(now.ninja)}
end
return Gains
