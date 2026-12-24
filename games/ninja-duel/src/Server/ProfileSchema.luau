-- Fighter progression profile (PROG-001). Per fighter: the skill points earned,
-- the nodes unlocked with them and the saved builds (one may be selected).
-- Versioned and JSON-safe, validated on every load and every commit, never
-- repaired silently. Points are granted by the server only: no currency, no
-- purchase. Serialization limits, the command ledger and the refusal to repair
-- come from Codex's foundation (29a9ec1), without its pack/collection economy.
-- Version 2 (DEC-037, 12/11): the kits a player has learned on the masters'
-- path (Shared/Masters): owned, the starter, the selected kit, the mastery per
-- kit, and the purchase receipts already granted (a kit bought is pay for
-- time; skill points still never come from a purchase).
local SkillBuilds=require(script.Parent.SkillBuilds)
local Masters=require(game:GetService("ReplicatedStorage").NinjaDuel.Masters)
local TreeTiers=require(game:GetService("ReplicatedStorage").NinjaDuel.TreeTiers)
local Shop=require(game:GetService("ReplicatedStorage").NinjaDuel.Shop)
-- (19/11, vague 2 DEV 5) Two optional records, still version 3 (an older
-- server keeps them untouched): `daily`, an older profile's quests of the day
-- (Shared/DailyQuests; no longer written), and `exam`, the week's exam (Shared/Exam).
local Daily=require(game:GetService("ReplicatedStorage").NinjaDuel.DailyQuests)
local Exam=require(game:GetService("ReplicatedStorage").NinjaDuel.Exam)
-- (19/11) and `codes`: the codes he used and the mastery ×2 a code gave
-- (Shared/Codes).
local Codes=require(game:GetService("ReplicatedStorage").NinjaDuel.Codes)
-- (20/11, DEC-043) and `ranked` (the rating, Shared/Ranked) and `merit` (the
-- auras earned by winning, Shared/Merit).
local Ranked=require(game:GetService("ReplicatedStorage").NinjaDuel.Ranked)
local Merit=require(game:GetService("ReplicatedStorage").NinjaDuel.Merit)
-- (24/12, DEC-070) and `rivals`: what he and the village's rivals did to each
-- other on the ladder (Shared/Rivals).
local Rivals=require(game:GetService("ReplicatedStorage").NinjaDuel.Rivals)
-- (21/11, DEC-045) and `ninja`: the ninja's tree (Shared/NinjaTree), its
-- points from all the mastery earned.
local NinjaTree=require(game:GetService("ReplicatedStorage").NinjaDuel.NinjaTree)
-- (21/11, DEC-047) and `solo`: the things done alone in Konoha (Shared/Solo):
-- the rooftop race's and the targets' best times, the day's share paid.
local Solo=require(game:GetService("ReplicatedStorage").NinjaDuel.Solo)
-- (26/11, passe 3, STORY-001) the Ōtsutsuki's tournament: its own record
local Story=require(game:GetService("ReplicatedStorage").NinjaDuel.Story)
-- Version 3 (13/11, the shop): the wallet (Ryō, earned by playing or bought
-- in packs; the day of the last first win) and the looks (owned, and the one
-- worn in each slot: Shared/Shop). A look never changes a number.
local S={Version=3,MaxPoints=999,MaxBuilds=8,MaxSequence=1000000000,MaxReceipts=50}
S.copy=SkillBuilds.copy
function S.integer(n,max)
	return type(n)=="number" and n==n and n>=0 and n%1==0 and n<=(max or S.MaxSequence)
end
function S.id(v)
	return type(v)=="string" and #v>0 and #v<=64 and string.match(v,"^[%w_.:%-]+$")~=nil
end
-- Live players are u_<UserId>; tooling and tests use dev_<name>.
function S.profileId(v)
	return type(v)=="string" and #v<=40 and (string.match(v,"^u_%d+$")~=nil or string.match(v,"^dev_[%w_%-]+$")~=nil)
end
function S.buildName(v)
	return type(v)=="string" and #v>=1 and #v<=24 and string.match(v,"^[%w _%-]+$")~=nil
end
-- Bounded JSON-safe data: finite numbers, short strings, no cycles, arrays
-- without holes, string or array keys only.
function S.serializable(value)
	local seen,nodes,bytes={},0,0
	local function walk(v,depth)
		nodes+=1
		if nodes>20000 or depth>16 then return false end
		if type(v)=="number" then return v==v and math.abs(v)<math.huge end
		if type(v)=="boolean" or v==nil then return true end
		if type(v)=="string" then bytes+=#v;return #v<=2048 and bytes<1000000 end
		if type(v)~="table" or seen[v] then return false end
		seen[v]=true
		local numeric,text,count=false,false,0
		for k,item in v do
			count+=1
			if type(k)=="number" then numeric=true;if not S.integer(k,20000) or k<1 then return false end
			elseif type(k)=="string" then text=true else return false end
			if not walk(k,depth+1) or not walk(item,depth+1) then return false end
		end
		if numeric and (text or count~=#v) then return false end
		seen[v]=nil
		return true
	end
	return walk(value,0)
end
function S.new(id)
	assert(S.profileId(id),"Profile id must be u_<UserId> or dev_<name>")
	return {schemaVersion=S.Version,id=id,fighters={},sequence=0,kits=S.kits(),wallet=S.wallet(),style=S.style()}
end
function S.kits() return {owned={},mastery={},receipts={}} end
function S.wallet() return {ryo=0} end
function S.style() return {owned={},equipped={}} end
function S.fighter() return {earned=0,unlocked={},builds={}} end
-- Skill points spent on unlocks (derived, never stored).
function S.spent(fighterId,record)
	local total=0
	for id in record.unlocked do
		local node=SkillBuilds.node(fighterId,id)
		total+=if node then node.Cost else 0
	end
	return total
end
local function unlockReady(fighterId,node,unlocked)
	for _,need in node.Requires or {} do if not unlocked[need] then return false,node.Id.." requires "..need end end
	if node.RequiresAny then
		for _,need in node.RequiresAny do if unlocked[need] then return true end end
		return false,node.Id.." requires one of "..table.concat(node.RequiresAny,", ")
	end
	return true
end
local function fighterValid(fighterId,record)
	if type(record)~="table" or not S.integer(record.earned,S.MaxPoints) then return false,"points" end
	if type(record.unlocked)~="table" or type(record.builds)~="table" then return false,"record" end
	for id,flag in record.unlocked do
		local node=SkillBuilds.node(fighterId,id)
		if flag~=true or not node then return false,"unknown unlocked node "..tostring(id) end
		local ok,reason=unlockReady(fighterId,node,record.unlocked)
		if not ok then return false,reason end
	end
	if S.spent(fighterId,record)>record.earned then return false,"more points spent than earned" end
	local count=0
	for name,build in record.builds do
		count+=1
		if count>S.MaxBuilds or not S.buildName(name) or type(build)~="table" or type(build.nodes)~="table" then return false,"builds" end
		local ok,reason=SkillBuilds.validate(fighterId,build.nodes,{unlocked=record.unlocked})
		if not ok then return false,"build "..name..": "..reason end
	end
	if record.selected~=nil and record.builds[record.selected]==nil then return false,"selected build missing" end
	return true
end
local function kitsValid(k)
	if type(k)~="table" or type(k.owned)~="table" or type(k.mastery)~="table" or type(k.receipts)~="table" then return false,"kits record" end
	for id,flag in k.owned do if flag~=true or not Masters.isKit(id) then return false,"unknown owned kit "..tostring(id) end end
	for id,m in k.mastery do if not Masters.isKit(id) or not S.integer(m,Masters.MaxMastery) then return false,"mastery "..tostring(id) end end
	if k.starter~=nil and not (Masters.isStarter(k.starter) and k.owned[k.starter]) then return false,"starter" end
	if k.selected~=nil and not k.owned[k.selected] then return false,"selected kit not owned" end
	if #k.receipts>S.MaxReceipts then return false,"receipts" end
	for i,r in k.receipts do if type(i)~="number" or not S.id(r) then return false,"receipt" end end
	return true
end
local function walletValid(w)
	if type(w)~="table" or not S.integer(w.ryo,Shop.MaxRyo) then return false,"ryo" end
	if w.winDay~=nil and (type(w.winDay)~="string" or #w.winDay>10) then return false,"win day" end
	-- (19/12, François: « Faut plafonner ») the day's lost duels already paid
	if w.lossDay~=nil and (type(w.lossDay)~="string" or #w.lossDay>10) then return false,"loss day" end
	if w.losses~=nil and not S.integer(w.losses,1000) then return false,"losses" end
	return true
end
local function styleValid(st)
	if type(st)~="table" or type(st.owned)~="table" or type(st.equipped)~="table" then return false,"style record" end
	for id,flag in st.owned do
		local item=Shop.item(id)
		if flag~=true or not item then return false,"unknown look "..tostring(id) end
	end
	for slot,id in st.equipped do
		local item=Shop.item(id)
		if not Shop.Slots[slot] or not item or item.slot~=slot or not (item.base or st.owned[id]) then return false,"look worn in "..tostring(slot) end
	end
	return true
end
function S.validate(p)
	if not S.serializable(p) then return false,"Unsafe serialized data" end
	if type(p)~="table" or p.schemaVersion~=S.Version or not S.profileId(p.id) or not S.integer(p.sequence) or type(p.fighters)~="table" then return false,"Profile header/version" end
	local okKits,whyKits=kitsValid(p.kits)
	if not okKits then return false,"kits: "..whyKits end
	local okWallet,whyWallet=walletValid(p.wallet)
	if not okWallet then return false,"wallet: "..whyWallet end
	local okStyle,whyStyle=styleValid(p.style)
	if not okStyle then return false,"style: "..whyStyle end
	if p.daily~=nil then
		local ok,why=Daily.valid(p.daily)
		if not ok then return false,"daily: "..why end
	end
	if p.exam~=nil then
		local ok,why=Exam.valid(p.exam)
		if not ok then return false,"exam: "..why end
	end
	if p.codes~=nil then
		local ok,why=Codes.valid(p.codes)
		if not ok then return false,"codes: "..why end
	end
	if p.ranked~=nil then
		local ok,why=Ranked.valid(p.ranked)
		if not ok then return false,"ranked: "..why end
	end
	if p.rivals~=nil then
		local ok,why=Rivals.valid(p.rivals)
		if not ok then return false,"rivals: "..why end
	end
	if p.merit~=nil then
		local ok,why=Merit.valid(p.merit)
		if not ok then return false,"merit: "..why end
	end
	if p.intro~=nil and p.intro~=true then return false,"intro" end
	if p.solo~=nil then
		local ok,why=Solo.valid(p.solo)
		if not ok then return false,"solo: "..why end
	end
	if p.story~=nil then
		local ok,why=Story.valid(p.story)
		if not ok then return false,"story: "..why end
	end
	if p.ninja~=nil then
		local ok,why=NinjaTree.valid(p.ninja,NinjaTree.points(p.kits and p.kits.mastery))
		if not ok then return false,"ninja: "..why end
	end
	for fighterId,record in p.fighters do
		if not SkillBuilds.tree(fighterId) then return false,"No skill tree for "..tostring(fighterId) end
		local ok,reason=fighterValid(fighterId,record)
		if not ok then return false,fighterId..": "..reason end
	end
	local last=p.lastCommand
	if last~=nil and (type(last)~="table" or last.sequence~=p.sequence or not S.id(last.kind)) then return false,"Command ledger" end
	return true
end
-- Version 1 gains its kits record (nothing learned yet); a future or unknown
-- version is refused, never rewritten by an older server.
function S.migrate(raw)
	if not S.serializable(raw) or type(raw)~="table" then return nil,"Unknown/future schema" end
	if raw.schemaVersion==1 then
		raw=S.copy(raw);raw.schemaVersion=2;raw.kits=S.kits()
	end
	-- Version 2 gains an empty wallet and the base looks.
	if raw.schemaVersion==2 then
		raw=S.copy(raw);raw.schemaVersion=3;raw.wallet=S.wallet();raw.style=S.style()
	end
	if raw.schemaVersion~=S.Version then return nil,"Unknown/future schema" end
	local p=S.copy(raw)
	-- (19/12, audit du code A2) content taken out or changed since he saved:
	-- put right, never his whole profile refused for it (S.repair)
	if S.structural(p) then S.repair(p) end
	local ok,reason=S.validate(p)
	if not ok then return nil,reason end
	return p
end

-- (19/12, audit du code A2: « retirer ou renommer un contenu bloque les
-- profils des joueurs qui le possèdent » : a look gone from the shop, a node
-- gone from a tree, a kit no longer known, a node that costs more — the whole
-- profile refused, its owner stuck in `failed`.) The refusal stays for a
-- broken record (S.structural: the shapes); what the game took away or
-- changed is put right here:
--   * a look renamed (Shop.Renamed) is his under its new name; one gone
--     leaves his owned looks, its Ryō price back when the shop still knows it
--     (Shop.Retired), and what he wears there goes back to the slot's default;
--   * a kit no longer known leaves his kits (owned, mastery, starter, choice);
--   * a skill node gone leaves his tree; when his nodes then cost more than
--     he earned (a cost raised), the kit's nodes and builds are taken back and
--     all its points are his to spend again; a build no longer valid goes;
--   * a ninja node gone leaves the ninja tree; overspent, it is cleared;
--   * a record of the day (quests, exam, codes, solo, story) that no longer
--     holds is started again (the day's things, not his progress).
-- Each change leaves a line in p.repairs (at most S.MaxRepairs), for support.
S.MaxRepairs=20
function S.structural(p)
	return type(p)=="table" and type(p.fighters)=="table" and type(p.kits)=="table" and type(p.kits.owned)=="table"
		and type(p.kits.mastery)=="table" and type(p.style)=="table" and type(p.style.owned)=="table"
		and type(p.style.equipped)=="table" and type(p.wallet)=="table"
end
local function note(p,line)
	p.repairs=if type(p.repairs)=="table" then p.repairs else {}
	if #p.repairs<S.MaxRepairs then table.insert(p.repairs,string.sub(line,1,120)) end
end
function S.repair(p)
	local changed=false
	-- looks
	local renamed=Shop.Renamed or {}
	local retired=Shop.Retired or {}
	for id in table.clone(p.style.owned) do
		if not Shop.item(id) then
			p.style.owned[id]=nil
			local to=renamed[id]
			if to and Shop.item(to) then p.style.owned[to]=true;note(p,"look "..tostring(id).." -> "..to)
			else
				local back=retired[id] and retired[id].ryo or 0
				if back>0 and type(p.wallet.ryo)=="number" then p.wallet.ryo=math.min(Shop.MaxRyo,p.wallet.ryo+back) end
				note(p,"look "..tostring(id).." gone"..(if back>0 then ", "..back.." ryo back" else ""))
			end
			changed=true
		end
	end
	for slot,id in table.clone(p.style.equipped) do
		local to=renamed[id]
		if to and Shop.item(to) then p.style.equipped[slot]=to;id=to end
		local item=Shop.item(id)
		if not Shop.Slots[slot] or not item or item.slot~=slot or not (item.base or p.style.owned[id]) then
			p.style.equipped[slot]=nil;note(p,"worn "..tostring(slot).." reset");changed=true
		end
	end
	-- (19/12) the day's lost duels: a count that no longer holds starts again
	local w=p.wallet
	if (w.lossDay~=nil and (type(w.lossDay)~="string" or #w.lossDay>10)) or (w.losses~=nil and not S.integer(w.losses,1000)) then
		w.lossDay=nil;w.losses=nil;changed=true
	end
	-- kits
	local k=p.kits
	for id in table.clone(k.owned) do if not Masters.isKit(id) then k.owned[id]=nil;note(p,"kit "..tostring(id).." gone");changed=true end end
	for id in table.clone(k.mastery) do if not Masters.isKit(id) then k.mastery[id]=nil;changed=true end end
	if k.starter~=nil and not (Masters.isStarter(k.starter) and k.owned[k.starter]) then k.starter=nil;note(p,"starter reset");changed=true end
	if k.selected~=nil and not k.owned[k.selected] then k.selected=nil;changed=true end
	-- skill trees
	for fighterId,record in table.clone(p.fighters) do
		if not SkillBuilds.tree(fighterId) then p.fighters[fighterId]=nil;note(p,"tree "..tostring(fighterId).." gone");changed=true;continue end
		if type(record)~="table" or type(record.unlocked)~="table" or type(record.builds)~="table" then continue end
		for id in table.clone(record.unlocked) do
			if not SkillBuilds.node(fighterId,id) then record.unlocked[id]=nil;note(p,fighterId.." node "..tostring(id).." gone");changed=true end
		end
		local ready=true
		for id in record.unlocked do
			local ok=unlockReady(fighterId,SkillBuilds.node(fighterId,id),record.unlocked)
			if not ok then ready=false end
		end
		if not ready or (S.integer(record.earned,S.MaxPoints) and S.spent(fighterId,record)>record.earned) then
			record.unlocked={};record.builds={};record.selected=nil
			note(p,fighterId.." nodes taken back, points to spend again");changed=true
		end
		for name,build in table.clone(record.builds) do
			local ok=type(build)=="table" and type(build.nodes)=="table" and SkillBuilds.validate(fighterId,build.nodes,{unlocked=record.unlocked})
			if not ok then record.builds[name]=nil;changed=true end
		end
		if record.selected~=nil and record.builds[record.selected]==nil then record.selected=nil;changed=true end
	end
	-- the ninja tree
	if type(p.ninja)=="table" and type(p.ninja.learned)=="table" and type(p.ninja.active)=="table" then
		local keep,seen={},{}
		for _,id in p.ninja.learned do if type(id)=="string" and NinjaTree.ById[id] and not seen[id] then seen[id]=true;table.insert(keep,id) end end
		if #keep~=#p.ninja.learned then p.ninja.learned=keep;note(p,"ninja nodes gone");changed=true end
		local active={}
		for _,id in p.ninja.active do if seen[id] then table.insert(active,id) end end
		if #active~=#p.ninja.active then p.ninja.active=active;changed=true end
		if not NinjaTree.valid(p.ninja,NinjaTree.points(p.kits.mastery)) then p.ninja=NinjaTree.new();note(p,"ninja tree cleared");changed=true end
	end
	-- the day's records
	for key,module in {daily=Daily,exam=Exam,codes=Codes,solo=Solo,story=Story} do
		if p[key]~=nil and module.valid and not module.valid(p[key]) then p[key]=nil;note(p,key.." started again");changed=true end
	end
	return changed
end
-- Commands: server-side mutations, run on a copy by S.apply (an error aborts
-- the whole command). Refusals are errors with a readable reason.
local function record(p,fighterId)
	assert(SkillBuilds.tree(fighterId),"No skill tree for "..tostring(fighterId))
	p.fighters[fighterId]=p.fighters[fighterId] or S.fighter()
	return p.fighters[fighterId]
end
local function buildCount(r)
	local n=0
	for _ in r.builds do n+=1 end
	return n
end
S.Commands={}
-- Points come from the server only (match rewards, tooling): never a purchase.
function S.Commands.grant(p,args)
	assert(S.integer(args.amount,S.MaxPoints) and args.amount>0,"Invalid amount")
	local r=record(p,args.fighter)
	assert(r.earned+args.amount<=S.MaxPoints,"Point cap")
	r.earned+=args.amount
	return {fighter=args.fighter,earned=r.earned}
end
-- Unlock with earned points. Both options of an exclusive choice may be
-- unlocked; the build decides which one is active.
function S.Commands.unlock(p,args)
	local r=record(p,args.fighter)
	local node=SkillBuilds.node(args.fighter,args.node)
	assert(node,"Unknown node")
	assert(SkillBuilds.wired(args.fighter,node.Id),"Node not available yet")
	assert(not r.unlocked[node.Id],"Already unlocked")
	local ready,reason=unlockReady(args.fighter,node,r.unlocked)
	assert(ready,reason)
	assert(r.earned-S.spent(args.fighter,r)>=node.Cost,"Not enough skill points")
	r.unlocked[node.Id]=true
	return {fighter=args.fighter,node=node.Id,free=r.earned-S.spent(args.fighter,r)}
end
function S.Commands.saveBuild(p,args)
	local r=record(p,args.fighter)
	assert(S.buildName(args.name),"Invalid build name")
	assert(r.builds[args.name]~=nil or buildCount(r)<S.MaxBuilds,"Too many builds")
	local ok,reason=SkillBuilds.validate(args.fighter,args.nodes,{unlocked=r.unlocked})
	assert(ok,reason)
	local nodes=SkillBuilds.apply(args.fighter,args.nodes).nodes
	r.builds[args.name]={nodes=nodes}
	return {fighter=args.fighter,name=args.name,cost=SkillBuilds.cost(args.fighter,nodes)}
end
function S.Commands.deleteBuild(p,args)
	local r=record(p,args.fighter)
	assert(r.builds[args.name],"Unknown build")
	r.builds[args.name]=nil
	if r.selected==args.name then r.selected=nil end
	return {fighter=args.fighter,deleted=args.name}
end
-- name=nil selects the base fighter (no node active).
function S.Commands.selectBuild(p,args)
	local r=record(p,args.fighter)
	assert(args.name==nil or r.builds[args.name],"Unknown build")
	r.selected=args.name
	return {fighter=args.fighter,selected=args.name}
end
-- ------------------------------------------------------------ the masters' path
-- (DEC-037) A new player picks one kit among the starters, once.
function S.Commands.chooseStarter(p,args)
	local k=p.kits
	assert(k.starter==nil,"Starter already chosen")
	assert(Masters.isStarter(args.fighter),"Not a starter kit")
	k.owned[args.fighter]=true;k.starter=args.fighter;k.selected=args.fighter
	return {fighter=args.fighter}
end
-- Mastery from a decided duel with an owned kit (the server computes it,
-- Masters.duelGain; never more than Gain.Max at once).
function S.Commands.gainMastery(p,args)
	local k=p.kits
	assert(k.owned[args.fighter],"Kit not learned")
	assert(S.integer(args.amount,Masters.Gain.Max) and args.amount>0,"Invalid amount")
	k.mastery[args.fighter]=math.min(Masters.MaxMastery,(k.mastery[args.fighter] or 0)+args.amount)
	-- (DEC-038) The kit's tree grows with its mastery.
	local points=S.syncPoints(p,args.fighter)
	return {fighter=args.fighter,mastery=k.mastery[args.fighter],points=points}
end
-- The tree's points follow the kit's mastery (never down: a point already
-- earned stays). Returns the points earned, nil for a kit without a tree.
function S.syncPoints(p,fighterId)
	if not SkillBuilds.tree(fighterId) then return nil end
	local r=record(p,fighterId)
	r.earned=math.max(r.earned,math.min(S.MaxPoints,Masters.points(p.kits.mastery[fighterId] or 0)))
	return r.earned
end
-- (DEC-038) The tree at the master's: a node bought with the kit's points goes
-- straight into the kit's build ("Main", selected), when it fits beside the
-- nodes already active (an exclusive choice keeps the first one).
function S.Commands.syncPoints(p,args)
	assert(p.kits.owned[args.fighter],"Kit not learned")
	return {fighter=args.fighter,points=S.syncPoints(p,args.fighter)}
end
S.MainBuild="Main"
local function mainNodes(r)
	local build=r.builds[S.MainBuild]
	return if build then S.copy(build.nodes) else {}
end
local function setMain(fighterId,r,nodes)
	local ok,reason=SkillBuilds.validate(fighterId,nodes,{unlocked=r.unlocked})
	assert(ok,reason)
	r.builds[S.MainBuild]={nodes=SkillBuilds.apply(fighterId,nodes).nodes}
	r.selected=S.MainBuild
end
function S.Commands.learnNode(p,args)
	assert(p.kits.owned[args.fighter],"Kit not learned")
	-- (13/11) The tree opens in tiers with the kit's mastery (Shared/TreeTiers).
	local node=SkillBuilds.node(args.fighter,args.node)
	assert(node,"Unknown node")
	local need=TreeTiers.need(node)
	assert((p.kits.mastery[args.fighter] or 0)>=need,"Tier "..TreeTiers.Names[TreeTiers.of(node)].." opens at "..need.." mastery")
	local r=record(p,args.fighter)
	S.Commands.unlock(p,{fighter=args.fighter,node=args.node})
	local nodes=mainNodes(r)
	table.insert(nodes,args.node)
	local active=false
	if SkillBuilds.validate(args.fighter,nodes,{unlocked=r.unlocked}) then setMain(args.fighter,r,nodes);active=true
	elseif r.builds[S.MainBuild]==nil then setMain(args.fighter,r,mainNodes(r)) end
	return {fighter=args.fighter,node=args.node,active=active,free=r.earned-S.spent(args.fighter,r)}
end
-- Turn an unlocked node on or off in the kit's build. On: its exclusive
-- alternative goes off. Off: the nodes that require it go off too.
function S.Commands.setNode(p,args)
	assert(p.kits.owned[args.fighter],"Kit not learned")
	local r=record(p,args.fighter)
	local node=SkillBuilds.node(args.fighter,args.node)
	assert(node and r.unlocked[node.Id],"Node not unlocked")
	local nodes=mainNodes(r)
	local set={}
	for _,id in nodes do set[id]=true end
	if args.on==true then
		if node.Exclusive then
			for id in set do
				local other=SkillBuilds.node(args.fighter,id)
				if other and other.Exclusive==node.Exclusive then set[id]=nil end
			end
		end
		set[node.Id]=true
	else
		set[node.Id]=nil
		local changed=true
		while changed do
			changed=false
			for id in set do
				local other=SkillBuilds.node(args.fighter,id)
				for _,need in other and other.Requires or {} do if not set[need] then set[id]=nil;changed=true end end
				if other and other.RequiresAny then
					local any=false
					for _,need in other.RequiresAny do if set[need] then any=true end end
					if not any then set[id]=nil;changed=true end
				end
			end
		end
	end
	local list={}
	for id in set do table.insert(list,id) end
	setMain(args.fighter,r,list)
	return {fighter=args.fighter,node=node.Id,on=args.on==true,active=r.builds[S.MainBuild].nodes}
end
-- A kit learned: from its master (his duel won, the mastery condition met) or
-- bought (a receipt, granted once whatever happens to the save after it).
function S.Commands.learnKit(p,args)
	local k=p.kits
	assert(Masters.isKit(args.fighter),"Unknown kit")
	if args.via=="purchase" then
		assert(S.id(args.receipt),"Receipt required")
		assert(not table.find(k.receipts,args.receipt),"Receipt already granted")
		table.insert(k.receipts,args.receipt)
		while #k.receipts>S.MaxReceipts do table.remove(k.receipts,1) end
		local already=k.owned[args.fighter]==true
		k.owned[args.fighter]=true
		return {fighter=args.fighter,via="purchase",already=already}
	end
	assert(args.via=="master","Unknown way to learn")
	local ok,why=Masters.canLearn(k,args.fighter)
	assert(ok,why)
	k.owned[args.fighter]=true
	return {fighter=args.fighter,via="master"}
end
-- The kit the next duels are fought with: one already learned.
function S.Commands.selectKit(p,args)
	assert(p.kits.owned[args.fighter],"Kit not learned")
	p.kits.selected=args.fighter
	return {fighter=args.fighter}
end
-- ------------------------------------------------------------ the shop
-- (13/11) Ryō from a decided duel (the server computes it, Shop.duelRyo);
-- `day` marks the day's first win once it is paid.
function S.Commands.earnRyo(p,args)
	assert(S.integer(args.amount,10000) and args.amount>0,"Invalid amount")
	local w=p.wallet
	w.ryo=math.min(Shop.MaxRyo,w.ryo+args.amount)
	if args.day~=nil then assert(type(args.day)=="string" and #args.day<=10,"Invalid day");w.winDay=args.day end
	return {ryo=w.ryo,amount=args.amount}
end
-- (19/12, François: « pour l'économie, faut plafonner ») A lost duel paid
-- (Ryō and mastery): the day's count, started again on a new day. Returns
-- how many were paid today, this one included.
function S.Commands.countLoss(p,args)
	assert(type(args.day)=="string" and #args.day<=10,"Invalid day")
	local w=p.wallet
	if w.lossDay~=args.day then w.lossDay=args.day;w.losses=0 end
	w.losses=math.min(1000,(w.losses or 0)+1)
	return {losses=w.losses,day=w.lossDay}
end
-- (23/11, passe 1, Server/Thugs) Ryō handed over: a rogue's toll, a fight
-- lost to one, a purse snatched (19/12). Never below nothing.
function S.Commands.payRyo(p,args)
	assert(S.integer(args.amount,10000) and args.amount>0,"Invalid amount")
	local w=p.wallet
	local paid=math.min(w.ryo,args.amount)
	w.ryo-=paid
	return {ryo=w.ryo,paid=paid}
end
-- A look bought with Ryō: paid once, worn at once.
function S.Commands.buyItem(p,args)
	local item=Shop.item(args.item)
	assert(item,"Unknown look")
	assert(item.ryo and not item.base,"Not sold for Ryō")
	assert(not p.style.owned[item.id],"Already yours")
	assert(p.wallet.ryo>=item.ryo,"Not enough Ryō")
	p.wallet.ryo-=item.ryo
	p.style.owned[item.id]=true
	p.style.equipped[item.slot]=item.id
	return {item=item.id,ryo=p.wallet.ryo}
end
-- Bought with Robux (a receipt): a look, or a pack of Ryō. Once per receipt.
local function receipt(p,id)
	assert(S.id(id),"Receipt required")
	local k=p.kits
	assert(not table.find(k.receipts,id),"Receipt already granted")
	table.insert(k.receipts,id)
	while #k.receipts>S.MaxReceipts do table.remove(k.receipts,1) end
end
function S.Commands.grantItem(p,args)
	local item=Shop.item(args.item)
	assert(item and item.robux,"Not sold for Robux")
	receipt(p,args.receipt)
	p.style.owned[item.id]=true
	p.style.equipped[item.slot]=item.id
	return {item=item.id}
end
-- (23/11, step 5, DEC-049) a bundle bought with Robux: its looks, one receipt
-- (the eight prodigies' outfits). A look already owned stays owned; the
-- first of the bundle is worn.
function S.Commands.grantItems(p,args)
	assert(type(args.items)=="table" and #args.items>0 and #args.items<=16,"Invalid bundle")
	local items={}
	for _,id in args.items do
		local item=Shop.item(id)
		assert(item and item.robux,"Not sold for Robux")
		table.insert(items,item)
	end
	receipt(p,args.receipt)
	for _,item in items do p.style.owned[item.id]=true end
	p.style.equipped[items[1].slot]=items[1].id
	return {items=#items}
end
function S.Commands.grantRyo(p,args)
	assert(S.integer(args.amount,1000000) and args.amount>0,"Invalid amount")
	receipt(p,args.receipt)
	p.wallet.ryo=math.min(Shop.MaxRyo,p.wallet.ryo+args.amount)
	return {ryo=p.wallet.ryo}
end
-- ------------------------------------------------------------ coming back
-- (24/12, DEC-070) No quests of the day, no days in a row any more: a week, its
-- tournament, his rank. A profile's old record (`daily`) is kept as it is.
-- An attempt at the week's exam: its score (Shared/Exam.score), whether he
-- won the final. Keeps the week's best; a new week starts over.
function S.Commands.examResult(p,args)
	assert(type(args.week)=="string" and #args.week==10,"Invalid week")
	assert(S.integer(args.score,99999999),"Invalid score")
	local r=p.exam
	if not r or r.week~=args.week then
		assert(not r or args.week>r.week,"A week already past")
		r={week=args.week,best=0,passed=false};p.exam=r
	end
	local improved=args.score>r.best
	if improved then r.best=args.score end
	r.passed=r.passed or args.passed==true
	return {week=r.week,best=r.best,improved=improved,passed=r.passed}
end
-- (19/11) A code typed by the player (already normalized), at the server's
-- clock `now`: once per player, between its dates (Shared/Codes). Ryō to the
-- wallet, mastery ×2 for a while (after a running one), or a look owned.
function S.Commands.redeemCode(p,args)
	assert(S.integer(args.now,2^40),"Invalid time")
	local def=type(args.code)=="string" and Codes.get(args.code) or nil
	assert(def,"Code not found")
	local live,why=Codes.active(def,args.now)
	assert(live,why)
	local r=p.codes or {used={},boostUntil=0}
	p.codes=r
	assert(not r.used[def.code],"Code already used")
	r.used[def.code]=math.floor(args.now/86400)
	local out={code=def.code}
	if def.ryo then
		p.wallet.ryo=math.min(Shop.MaxRyo,p.wallet.ryo+def.ryo)
		out.ryo=def.ryo
	elseif def.boostMinutes then
		r.boostUntil=math.max(r.boostUntil,args.now)+math.floor(def.boostMinutes*60)
		out.minutes=def.boostMinutes;out.boostUntil=r.boostUntil
	elseif def.item then
		local item=Shop.item(def.item)
		assert(item and not item.robux,"Code not found")
		p.style.owned[item.id]=true
		out.item=item.id
	end
	out.total=p.wallet.ryo
	return out
end
-- (20/11, DEC-043) A duel against another player: his rating moves against
-- the opponent's (read by the server before either changes).
function S.Commands.rankedResult(p,args)
	assert(S.integer(args.opponent,Ranked.MAX),"Invalid rating")
	assert(type(args.won)=="boolean","Invalid result")
	p.ranked=p.ranked or Ranked.new()
	local out=Ranked.record(p.ranked,args.opponent,args.won)
	return S.rankPurse(p,out)
end
-- (24/12, DEC-070) The purse of a rank reached for the first time, paid at once.
function S.rankPurse(p,out)
	local ryo=Ranked.purse(p.ranked,out.top)
	if ryo>0 then p.wallet.ryo=math.min(Shop.MaxRyo,p.wallet.ryo+ryo);out.purse=ryo;out.ryoTotal=p.wallet.ryo end
	return out
end
-- (24/12, DEC-070) A duel against one of the village's rivals (Shared/Rivals):
-- his rating moves against the rival's of the week `week`, and the rival's the
-- other way, on his own ladder. Returns the ranked result, with the rival's
-- rating before it.
function S.Commands.rivalResult(p,args)
	assert(Rivals.of(args.id)~=nil,"Unknown rival")
	assert(type(args.week)=="string" and #args.week==10,"Invalid week")
	assert(type(args.won)=="boolean","Invalid result")
	p.ranked=p.ranked or Ranked.new()
	p.rivals=p.rivals or Rivals.new()
	local theirs=math.min(Ranked.MAX,Rivals.rating(args.id,args.week,p.rivals))
	local out=Ranked.record(p.ranked,theirs,args.won)
	Rivals.record(p.rivals,args.week,args.id,args.won,out.delta)
	out.opponent=theirs
	return S.rankPurse(p,out)
end
-- A duel won (counted by the profile): merit points, `pvp` against a player.
function S.Commands.meritAdd(p,args)
	assert(type(args.pvp)=="boolean","Invalid merit")
	p.merit=p.merit or Merit.new()
	return Merit.record(p.merit,args.pvp)
end
-- (21/11, DEC-047) A thing done alone in Konoha (Shared/Solo.record): kind
-- "race" or "targets" with its time (hundredths, checked by Server/SoloPlay),
-- "step" (the dummy), "challenge" (won). Returns what it pays (the mastery the
-- server then gives his kit), the best time and whether it improved.
function S.Commands.soloRecord(p,args)
	assert(S.integer(args.day,1000000),"Invalid day")
	assert(args.kind=="race" or args.kind=="targets" or args.kind=="step" or args.kind=="challenge" or args.kind=="feat" or args.kind=="drill","Invalid kind")
	if args.kind=="feat" then assert(Solo.FEATS[args.feat],"Invalid feat") end
	if args.kit~=nil then assert(type(args.kit)=="string" and #args.kit<=24,"Invalid kit") end
	if args.kind=="race" or args.kind=="targets" then assert(S.integer(args.time,6000000) and args.time>0,"Invalid time") end
	p.solo=p.solo or Solo.new()
	assert(args.day>=p.solo.day,"A day already past")
	return Solo.record(p.solo,args.day,args.kind,{time=args.time,won=args.won==true,kit=args.kit,feat=args.feat})
end
-- (26/11, passe 3; 24/12, DEC-070) The week's tournament (Shared/Story): its bracket
-- won (`week` the week's key: its host waits for him), its host's duel decided (`won`:
-- his purse, once a week, and he is back the next), the gate's scene seen or skipped.
function S.Commands.storyExam(p,args)
	assert(type(args.week)=="string" and #args.week==10,"Invalid week")
	p.story=p.story or Story.new()
	local first=p.story.cupWeek~=args.week
	p.story.exam=true;p.story.cupWeek=args.week
	return {exam=true,first=first}
end
function S.Commands.storyFinal(p,args)
	assert(type(args.week)=="string" and #args.week==10,"Invalid week")
	p.story=p.story or Story.new()
	local r=p.story
	local out={won=args.won==true,ryo=0}
	if args.won==true then
		if r.finalWeek~=args.week then
			out.ryo=Shop.Ryo.Host
			p.wallet.ryo=math.min(Shop.MaxRyo,p.wallet.ryo+out.ryo)
		end
		r.final=math.min(1000000,r.final+1)
		r.finalWeek=args.week
	end
	out.final=r.final;out.finalWeek=r.finalWeek;out.ryoTotal=p.wallet.ryo
	return out
end
function S.Commands.storySeen(p,args)
	assert(type(args.scene)=="string" and Story.Scenes[args.scene]~=nil,"Invalid scene")
	p.story=p.story or Story.new()
	p.story.seen[args.scene]=true
	return {scene=args.scene}
end
-- (21/11, DEC-047) A look earned, never sold (Shared/CatalogStyle: a title,
-- a merit aura or frame): given when the profile meets its rule.
function S.Commands.earnItem(p,args)
	local item=Shop.item(args.item)
	assert(item and item.earned,"Not an earned look")
	assert(not p.style.owned[item.id],"Already yours")
	assert(require(game:GetService("ReplicatedStorage").NinjaDuel.CatalogStyle).met(p,item.earned),"Not earned yet")
	p.style.owned[item.id]=true
	return {item=item.id}
end
-- (23/11, step 5, DEC-049) The VIP pass is his (a game pass, for good): the
-- profile remembers it, and its looks (CapeVIP, earned="vip") follow.
function S.Commands.setVip(p,args)
	assert(p.vip~=true,"Already VIP")
	p.vip=true
	return {vip=true}
end
-- (26/11, DEC-054) His first steps are behind him: the forest, its bandit and
-- the creation at the gate (Server/Forest). Never again.
function S.Commands.introDone(p,args)
	assert(p.intro~=true,"Already in")
	p.intro=true
	return {intro=true}
end
-- (26/11, DESIGN passe 2) His ninja made at the gate (Client/CreatorPanel's
-- ENTER KONOHA, Server/Forest): the starter pieces worn, one hair style and
-- one colour given (here only, once), and his first steps behind him, all in
-- one command. hair "" = his own Roblox hair. A slot not given stays as it is.
S.CreateSlots={"top","bottom","feet","headband"}
function S.Commands.create(p,args)
	assert(p.intro~=true,"Already in")
	local st=p.style
	for _,slot in S.CreateSlots do
		local id=args[slot]
		if id~=nil then
			local item=Shop.item(id)
			assert(item and item.slot==slot and item.base and not item.hidden,"Not a starter piece")
			st.equipped[slot]=item.id
		end
	end
	if args.hair=="" then st.equipped.hair=nil
	elseif args.hair~=nil then
		local item=Shop.item(args.hair)
		assert(item and item.slot=="hair" and item.ryo and not item.hidden,"Not a hair style")
		st.owned[item.id]=true;st.equipped.hair=item.id
	end
	if args.hairColor~=nil then
		local item=Shop.item(args.hairColor)
		assert(item and item.slot=="hairColor" and (item.base or item.ryo) and not item.hidden,"Not a hair colour")
		if not item.base then st.owned[item.id]=true end
		st.equipped.hairColor=item.id
	end
	p.intro=true
	return {intro=true,hair=st.equipped.hair,hairColor=st.equipped.hairColor}
end
-- Wear a look the player owns (or a base one) in its slot.
function S.Commands.equipItem(p,args)
	local item=Shop.item(args.item)
	assert(item,"Unknown look")
	assert(item.base or p.style.owned[item.id],"Not yours")
	p.style.equipped[item.slot]=item.id
	return {item=item.id,slot=item.slot}
end

-- Copy/validate/commit. The same sequence and kind replays the stored result
-- (an ambiguous save or a repeated request never applies twice); an older or
-- skipped sequence is refused.
function S.apply(profile,sequence,kind,args)
	assert(S.integer(sequence) and sequence>0,"Invalid command sequence")
	if sequence==profile.sequence and profile.lastCommand and profile.lastCommand.kind==kind then
		return S.copy(profile),S.copy(profile.lastCommand.result),true
	end
	assert(sequence==profile.sequence+1,"Stale or gapped command")
	local command=S.Commands[kind]
	assert(command,"Unknown command")
	assert(type(args)=="table" and S.serializable(args),"Invalid arguments")
	local p=S.copy(profile)
	local result=command(p,args)
	p.sequence=sequence;p.lastCommand={sequence=sequence,kind=kind,result=S.copy(result)}
	local ok,reason=S.validate(p)
	assert(ok,reason)
	return p,result,false
end
-- The nodes of a fighter's selected build (nil = base fighter): what a lobby
-- passes to Matches/SkillBuilds.admit together with the unlocked set.
function S.selection(p,fighterId)
	local r=p.fighters[fighterId]
	if not r then return nil,{} end
	local build=r.selected and r.builds[r.selected]
	return build and S.copy(build.nodes),S.copy(r.unlocked)
end
-- (21/11, DEC-045) The ninja's tree: learn a node with the ninja points (all
-- the mastery earned, 1 every 15), or turn a learned node on or off.
function S.Commands.ninjaLearn(p,args)
	assert(type(args.node)=="string" and NinjaTree.ById[args.node],"Unknown node")
	p.ninja=p.ninja or NinjaTree.new()
	local points=NinjaTree.points(p.kits.mastery)
	NinjaTree.learn(p.ninja,args.node,points)
	return {node=args.node,free=NinjaTree.free(p.ninja,points),nature=NinjaTree.nature(p.ninja)}
end
function S.Commands.ninjaSet(p,args)
	assert(type(args.node)=="string" and NinjaTree.ById[args.node],"Unknown node")
	assert(type(args.on)=="boolean","Invalid switch")
	assert(p.ninja,"Node not learned")
	NinjaTree.set(p.ninja,args.node,args.on)
	return {node=args.node,on=args.on,nature=NinjaTree.nature(p.ninja)}
end

return S
