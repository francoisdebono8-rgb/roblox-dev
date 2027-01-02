-- The way in (26/11, DEC-054; François: « intro du jeu à revoir : arrive avec
-- une tenue de base […] en dehors du village et faire un combat sans
-- compétence très court, contre un PNJ, on arrive par une forêt »; « je veux
-- plus qu'il apparaisse nu »).
--
-- A new player (Progression.needsIntro) appears at the far end of the forest
-- outside the great gate (HubMap.Forest, built by Server/Hub.forestOutside),
-- his own avatar in the base outfit, the village ahead of him. A bandit blocks
-- the path at the clearing: when he comes near (or after a few seconds) it is
-- a fight, there and then, one short round without any technique (Combat:
-- the session's `bare`), the coach's prompts at the right moments (Server/
-- Coach, without the jutsu and the tool). The bandit down, back on the path;
-- at the gate's foot his character's creation opens (the client: the player
-- attribute NinjaIntro = "create"); done, he enters Konoha through the gate,
-- for good (the profile's `intro`).
--
-- Stages (the player attribute NinjaIntro, read by the client):
--   forest   walking to the clearing (the bandit waits there, up a tree)
--   ambush   (19/12) he drops in front of the walker, his line, then:
--   fight    the duel with the bandit
--   path     the bandit down: the path to the gate
--   create   at the gate: his ninja (the creation card)
local Players=game:GetService("Players")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local HubMap=require(Shared.HubMap)
local Config=require(Shared.Config)

local Forest={}
-- The bodies' moves: a kit's taijutsu only (its techniques, tools, awakening,
-- ultimate and substitution are refused: Combat's `bare`). Lee's: pure
-- strikes, no clone, no sand, no eye.
Forest.KIT="Leaf"
Forest.BANDIT_KIT="Leaf"
Forest.LEVEL="first"
-- He stops the walker who comes this near (studs, at the village's scale), or
-- who tries to get past him (PASS studs beyond his line, toward the gate).
-- (18/12, DEC-056, JOUEUR-002: « en reculant de 8 studs le duel démarre encore
-- après 7,5 s » — a fight from nowhere, the walker carried back to the
-- clearing) No clock any more: the fight starts where the bandit is, in front
-- of the walker, when he comes to him; whoever walks away or stands still is
-- left alone (the HUD says FOLLOW THE PATH).
Forest.TRIGGER=22
Forest.PASS=2
-- After a lost fight, a breath before he stops him again (s).
Forest.AGAIN=4
-- « très court »: the bandit falls in a handful of blows (his blows are the
-- novice's, the player's health has the coach's floor).
Forest.PLAYER_DAMAGE=3.2
-- On the K.O., the duel's result shows this long, then back on the path.
Forest.RESULT=2.6
-- (19/12, François after the forest: « le premier bandit […] on n'a pas
-- d'animation, d'introduction ») His entrance: he waits up on a tree's top by
-- the path (Server/Hub's Perch), arms crossed; the walker near, he drops in
-- one arc onto the path AMBUSH_IN studs in front of him, lands hard, says his
-- line (his tag), and the fight starts there, AMBUSH_HOLD after he landed
-- (Client/KonohaRogueFX plays the leap, the landing, the taunt).
Forest.AMBUSH_TIME=.9
Forest.AMBUSH_HOLD=1.0
Forest.AMBUSH_IN=9
Forest.AMBUSH_APEX=6
Forest.PERCH_NEAR={6,34}   -- the tree he waits on: this far from his spot on the path (flat studs)
Forest.perch=nil           -- the statue's root where he waits (CFrame)
Forest.landing={}          -- player -> where he landed in front of him (Matches.forestFight)
-- (26/12, the OUTILLEUR's check of the week, N1: in the game's very first fight the bandit stood half inside a
-- giant trunk, the ring drawn across it) Where a fight of the forest is set: neither body in a trunk, a root,
-- a log or a rock, nothing between the two, and no giant tree on the ring's line.
Forest.STANDS={Tree=true,GiantTrunk=true,GiantRoot=true,Log=true,Rock=true}
Forest.BODY=2.4      -- half a body and a breath of air round it (studs)
Forest.TREE_FOOT=3.4 -- a tree is drawn that wide at the floor (Client/HubMeshData's TreeA to C, its roots), before its scale
Forest.CLOSE=9       -- nearer than this, two bodies are on each other: he steps back
Forest.RING=20       -- the smallest ring (the hospital's roof has 21)
Forest.EDGE=8        -- nobody starts nearer to its line than this
-- (01/01/2027, François: « corriger le bandit d'abord »; seen by the OUTILLEUR: the fight among a giant's roots, both of them hidden) The
-- ring went up to the first giant, and a street's fight goes StreetOverflow past its line: half of it was fought against the trunks.
Forest.WIDE=34       -- the widest ring of this first fight (the clearing is wider)
Forest.CLEAR=4       -- a body stops this far before the nearest giant
-- (26/11) The CM's words (Shared/Banter.Bandit): his name, the toll on his tag,
-- his line in a bubble before the fight (Matches:forestFight, the duel's dare).
local okBanter,Banter=pcall(require,Shared.Banter)
local Words=if okBanter and Banter and Banter.Bandit then Banter.Bandit else {}
Forest.NAME=Words.name or "FOREST BANDIT"
Forest.LINE=(Words.block and Words.block[1]) or "Halt! This forest has a toll."
Forest.BEFORE=Words.beforeFight or "Hand it over, or I hand you this!"
-- The base outfit (DEC-054: never naked), equipped on his profile on arrival
-- (the same one Server/Outfit puts on anyone with nothing on top).
Forest.BASE=require(script.Parent.Outfit).BASE

Forest.state={}         -- player -> {stage, at, resultAt}
Forest.matches=nil
Forest.bandit=nil       -- the statue (the client draws him as a rogue: NinjaThug)

local function stage(player,name)
	local st=Forest.state[player]
	if st then st.stage=name;st.at=os.clock() end
	pcall(function() player:SetAttribute("NinjaIntro",name) end)
end
Forest.stage=stage
function Forest.of(player)
	local st=Forest.state[player]
	return st and st.stage or nil
end
function Forest.root(player)
	local Hub=require(script.Parent.Hub)
	local body=Hub.bodies and Hub.bodies[player]
	local character=body and body.character
	return character and character:FindFirstChild("HumanoidRootPart")
end

-- Whether this player starts in the forest (a new profile, the hub on, the
-- plan's village, which has the forest).
function Forest.needs(player)
	local Hub=require(script.Parent.Hub)
	if not (Hub.folder and Hub.folder:FindFirstChild("Forest")) then return false end
	local ok,needs=pcall(function() return require(script.Parent.Progression).needsIntro(player) end)
	return ok and needs==true
end
-- His base outfit, if he wears nothing yet (his profile's own pieces after).
function Forest.dress(player)
	local Progression=require(script.Parent.Progression)
	local Shop=require(Shared.Shop)
	local h=Progression.handles and Progression.handles[player]
	if not h or Shop.dressed(h.data.style) then return end
	-- (19/12, François, 21 h 07: Lee's weights are not his, « pourquoi il les
	-- aurait ») the base pieces only, nothing given
	for _,id in {Forest.BASE.top,Forest.BASE.bottom,Forest.BASE.feet} do
		pcall(Progression.run,player,"equipItem",{item=id})
	end
end
-- Where he appears (Matches.selection): the forest's far end, its clearing
-- after the fight (the duel's returnTo does that), never the village.
function Forest.arrive(player)
	if not Forest.state[player] then
		Forest.state[player]={stage="forest",at=os.clock()}
		Forest.dress(player)
	end
	local st=Forest.state[player]
	if st.stage=="fight" then stage(player,"path") else stage(player,st.stage) end
	return "forest"
end

-- The fight: the bandit, here and now (Matches.forestFight).
function Forest.fight(player)
	local m=Forest.matches
	if not m then return false end
	local ok=m:forestFight(player)
	if ok then stage(player,"fight") end
	return ok
end

-- The gate's foot: his ninja.
function Forest.atGate(player)
	stage(player,"create")
end
-- (26/11, DESIGN passe 2) The gate's card (Client/CreatorPanel) sent "Create"
-- {top, bottom, feet, headband, hair, hairColor}: at the gate's foot only, he
-- wears them (Progression.create: his way in with them), then Konoha.
function Forest.create(player,picks)
	local st=Forest.state[player]
	if not st or st.stage~="create" then return false end
	local Progression=require(script.Parent.Progression)
	-- (18/12, JOUEUR-004, audit du 17: « le test renvoie un succès et efface
	-- l'étape de création alors que le profil occupé n'a enregistré ni
	-- l'introduction ni la tenue ») not taken: the card again (Client/
	-- ForestIntro reopens it at the gate), his choices kept on the card
	local okCall,made=pcall(Progression.create,player,picks)
	if not (okCall and made) and Progression.enabled() then return false end
	pcall(function()
		local Hub=require(script.Parent.Hub)
		local looks=Progression.looks(player)
		if Hub.restyle and looks then Hub.restyle(player,looks) end
	end)
	return Forest.created(player)
end
-- His ninja made: into Konoha, for good.
function Forest.created(player)
	local st=Forest.state[player]
	if not st or st.stage~="create" then return false end
	Forest.state[player]=nil
	pcall(function() player:SetAttribute("NinjaIntro",nil) end)
	pcall(function() require(script.Parent.Progression).introDone(player) end)
	local m=Forest.matches
	local s=m and m.sessions[player]
	if s then s.returnTo=nil;s.hubVisited=false end
	if m then m:selection(player) end
	return true
end

-- (pure) Whether a walker at `at` is past the bandit's line, toward the gate.
function Forest.past(at,bandit,gate)
	local toGate=Vector3.new(gate.X-bandit.X,0,gate.Z-bandit.Z)
	if toGate.Magnitude<.1 then return false end
	return Vector3.new(at.X-bandit.X,0,at.Z-bandit.Z):Dot(toGate.Unit)>Forest.PASS
end
-- (pure) Whether a walker at `at` meets the bandit (at `bandit`, the gate at
-- `gate`): near him, or past his line toward the gate.
function Forest.meets(at,bandit,gate)
	if Vector3.new(at.X-bandit.X,0,at.Z-bandit.Z).Magnitude<Forest.TRIGGER then return true end
	return Forest.past(at,bandit,gate)
end
-- (pure) Whether he is at the gate: at its foot, or anywhere past its line. (26/12, the OUTILLEUR's N3, « THE
-- GREAT GATE IS AHEAD » left on the screen inside Konoha: the foot is 27 studs round, the forest 370 wide; who
-- ran by to one side was in the village without his ninja made, with the forest's words for good)
function Forest.arrived(at,bandit,gate,radius)
	if Vector3.new(at.X-gate.X,0,at.Z-gate.Z).Magnitude<radius then return true end
	local way=Vector3.new(gate.X-bandit.X,0,gate.Z-bandit.Z)
	return way.Magnitude>.1 and Vector3.new(at.X-gate.X,0,at.Z-gate.Z):Dot(way.Unit)>0
end
-- Every quarter second.
function Forest.tick(now)
	local m=Forest.matches
	if not m then return end
	local F=HubMap.Forest
	local bandit=HubMap.Origin+F.bandit
	local gate=HubMap.Origin+F.gate
	for player,st in Forest.state do
		local s=m.sessions[player]
		if not player.Parent or not s then Forest.state[player]=nil;continue end
		local root=Forest.root(player)
		if st.stage=="forest" and s.phase=="Selection" and not s.finishing then
			if root and now>=(st.againAt or 0) and Forest.meets(root.Position,bandit,gate) then Forest.ambush(player,root.Position) end
		elseif st.stage=="fight" then
			if s.phase=="Result" then
				st.resultAt=st.resultAt or now
				if now-st.resultAt>=Forest.RESULT then
					local won=s.forestWon==true
					st.resultAt=nil
					-- lost (the coach's floor makes it rare): he comes again
					stage(player,if won then "path" else "forest");st.at=now
					if not won then st.againAt=now+Forest.AGAIN end
					m:selection(player)
				end
			elseif s.phase=="Selection" and not s.finishing then
				-- the duel left before its end: the bandit is still there
				stage(player,"forest")
			end
		elseif st.stage=="path" and root then
			if Forest.arrived(root.Position,bandit,gate,F.gateRadius) then Forest.atGate(player) end
		end
	end
end

-- (pure) The top of the tree he waits on: the Perch (NinjaPerch) whose top is
-- nearest his spot on the path `at`, PERCH_NEAR flat studs from it; nil.
function Forest.perchFrom(perches,at)
	local best,bestD=nil,math.huge
	local S=HubMap.Scale or 1
	for _,top in perches do
		local d=Vector3.new(top.X-at.X,0,top.Z-at.Z).Magnitude
		if d>=Forest.PERCH_NEAR[1]*S and d<=Forest.PERCH_NEAR[2]*S and d<bestD then best,bestD=top,d end
	end
	return best
end
function Forest.perchNear(folder,at)
	local tops={}
	if folder then
		for _,d in folder:GetDescendants() do
			if d:IsA("BasePart") and d:GetAttribute("NinjaPerch")=="tree" then table.insert(tops,d.CFrame.Position+Vector3.new(0,d.Size.Y/2,0)) end
		end
	end
	return Forest.perchFrom(tops,at)
end
-- (pure) Where the bandit lands: AMBUSH_IN in front of the walker at `walker`,
-- toward his spot on the path `spot` (else toward `from`), on the ground `y`.
function Forest.landingFor(walker,spot,from,y)
	local d=Vector3.new(spot.X-walker.X,0,spot.Z-walker.Z)
	if d.Magnitude<1 then d=Vector3.new(from.X-walker.X,0,from.Z-walker.Z) end
	if d.Magnitude<.1 then d=Vector3.new(0,0,-1) end
	local reach=math.min(Forest.AMBUSH_IN*(HubMap.Scale or 1),math.max(4,d.Magnitude))
	local at=walker+d.Unit*reach
	return Vector3.new(at.X,y,at.Z)
end
-- What stands on the forest's floor within `reach` of `at`: {cf, size (what stops a body), seen (what is
-- drawn, where it is wider: a tree's roots), giant}.
function Forest.around(folder,at,reach)
	local out={}
	for _,d in (folder and folder:GetDescendants()) or {} do
		if d:IsA("BasePart") and Forest.STANDS[d.Name] then
			local c=d.CFrame.Position
			if Vector3.new(c.X-at.X,0,c.Z-at.Z).Magnitude<reach+d.Size.Magnitude/2 then
				local scale=d.Name=="Tree" and d.Parent and d.Parent:GetAttribute("DressScale") or nil
				local w=if typeof(scale)=="Vector3" then 2*Forest.TREE_FOOT*scale.X else 0
				table.insert(out,{cf=d.CFrame,size=d.Size,giant=d.Name=="GiantTrunk" or d.Name=="GiantRoot",
					seen=if w>d.Size.X then Vector3.new(w,d.Size.Y,w) else nil})
			end
		end
	end
	return out
end
-- (pure) Whether a body `m` wide each side of the ground point `p` touches none of them; `drawn`: nor what is
-- drawn of them.
function Forest.free(p,solids,m,drawn)
	for _,s in solids do
		local size=if drawn and s.seen then s.seen else s.size
		for _,up in {.8,2.6,4.6} do
			local l=s.cf:PointToObjectSpace(p+Vector3.new(0,up,0))
			if math.abs(l.X)<size.X/2+m and math.abs(l.Y)<size.Y/2+.6 and math.abs(l.Z)<size.Z/2+m then return false end
		end
	end
	return true
end
-- (pure) Whether nothing stands between two ground points.
function Forest.between(a,b,solids)
	local n=math.max(2,math.ceil((b-a).Magnitude/2.5))
	for k=1,n-1 do if not Forest.free(a:Lerp(b,k/n),solids,1.4) then return false end end
	return true
end
-- (pure) The ground point nearest `at` where a body stands free (`at` itself most of the time; who came
-- down from a giant's ledge stood over its trunk).
function Forest.footOf(at,solids)
	if Forest.free(at,solids,1.2) then return at end
	for r=3,45,3 do for k=0,23 do
		local a=k/24*math.pi*2
		local p=at+Vector3.new(math.cos(a)*r,0,math.sin(a)*r)
		if Forest.free(p,solids,Forest.BODY,true) then return p end
	end end
	return at
end
-- (pure) Where the bandit stands before a walker at the ground point `me`: `reach` from him toward `to`,
-- else the nearest way to that, and a little closer, where he is free and nothing is between them. nil: none.
function Forest.before(me,to,reach,solids)
	local d=Vector3.new(to.X-me.X,0,to.Z-me.Z)
	local base=if d.Magnitude>.1 then math.atan2(d.X,d.Z) else math.pi
	local best,cost=nil,math.huge
	for k=0,17 do
		for _,side in {1,-1} do
			for _,part in {1,.8,.62} do
				local c=k*10/90+(1-part)*1.5
				if c<cost and reach*part>=Forest.CLOSE then
					local a=base+side*math.rad(k*10)
					local p=me+Vector3.new(math.sin(a),0,math.cos(a))*(reach*part)
					if Forest.free(p,solids,Forest.BODY,true) and Forest.between(me,p,solids) then best,cost=p,c end
				end
			end
		end
	end
	return best
end
-- (pure) Where the giants stand, seen from above: for each trunk and root, points of its outline {x, z, …}.
function Forest.outlines(solids)
	local out={}
	for _,s in solids do
		if s.giant then
			local line={}
			for _,x in {-.5,0,.5} do for _,y in {-.5,.5} do for _,z in {-.5,0,.5} do
				if x~=0 or z~=0 then
					local q=s.cf:PointToWorldSpace(Vector3.new(x*s.size.X,y*s.size.Y,z*s.size.Z))
					table.insert(line,q.X);table.insert(line,q.Z)
				end
			end end end
			table.insert(out,line)
		end
	end
	return out
end
-- (pure) The widest ring round (x, z), from RING to `most`, with no giant tree on its line (past them, or
-- wholly inside); nil: none.
function Forest.ring(x,z,most,outlines)
	local spans={}
	for _,line in outlines do
		local lo,hi=math.huge,0
		for i=1,#line,2 do
			local r=math.sqrt((line[i]-x)^2+(line[i+1]-z)^2)
			if r<lo then lo=r end
			if r>hi then hi=r end
		end
		table.insert(spans,lo-1.5);table.insert(spans,hi+1.5)
	end
	local r=most
	while r>=Forest.RING do
		local inner=nil
		for i=1,#spans,2 do
			if r>spans[i] and r<spans[i+1] and (not inner or spans[i]<inner) then inner=spans[i] end
		end
		if not inner then return r end
		r=inner-.01 -- (just inside that tree)
	end
	return nil
end
-- (pure, 31/12, the OUTILLEUR: « le combat du bandit traverse les arbres ») The widest ring round (x, z) that leaves every giant
-- outside it, `gap` studs past its line at least, from RING to `most`; nil: one of them is too near.
function Forest.bare(x,z,most,outlines,gap)
	local r=most
	for _,line in outlines do
		for i=1,#line,2 do r=math.min(r,math.sqrt((line[i]-x)^2+(line[i+1]-z)^2)-(gap or 1.5)) end
	end
	return if r>=Forest.RING then r else nil
end
-- (pure) What the smaller trees cost a ring: the nearer its middle, the more. `trees`: {x, z, half their width, …}.
Forest.IN_THE_WAY=12  -- (studs of radius: a tree in the very middle)
Forest.ROUND_A_GIANT=30 -- (the same, for a ring with a giant in it)
function Forest.crowd(x,z,r,trees)
	local cost=0
	for i=1,#trees,3 do
		local d=math.sqrt((trees[i]-x)^2+(trees[i+1]-z)^2)
		if d-trees[i+2]<r then cost+=Forest.IN_THE_WAY*math.clamp(1-(d-trees[i+2])/r,0,1) end
	end
	return cost
end
-- (pure) The ring of a fight between two ground points: as wide as can be, its centre as near their middle
-- as can be, both well inside it, no giant on its line, none in it when it can be, the fewest trees in its
-- middle. Returns centre, radius (none is clear: the middle and `most`, its line goes under a trunk), and
-- whether every giant is outside it.
function Forest.circle(me,him,most,solids,gap)
	local mid=me:Lerp(him,.5)
	local lines=Forest.outlines(solids)
	local trees={}
	for _,s in solids do
		if not s.giant then
			local size=s.seen or s.size
			local c=s.cf.Position
			table.insert(trees,c.X);table.insert(trees,c.Z);table.insert(trees,math.max(size.X,size.Z)/2)
		end
	end
	local best,wide,score,alone=mid,most,-math.huge,false
	for away=0,32,8 do for k=0,if away==0 then 0 else 15 do
		local a=k/16*math.pi*2
		local x,z=mid.X+math.cos(a)*away,mid.Z+math.sin(a)*away
		if most-away*.5>score then
			local c=Vector3.new(x,mid.Y,z)
			local far=math.max((me-c).Magnitude,(him-c).Magnitude)
			local bare=Forest.bare(x,z,most,lines,gap)
			local open=if bare==most then nil else Forest.ring(x,z,most,lines)
			for k2,try in {{bare,0},{open,if open and bare and open<=bare then 0 else Forest.ROUND_A_GIANT}} do
				local r=try[1]
				if r and far<=r-Forest.EDGE and r-away*.5-try[2]>score then
					local worth=r-away*.5-try[2]-Forest.crowd(x,z,r,trees)
					if worth>score then best,wide,score,alone=c,r,worth,k2==1 or try[2]==0 end
				end
			end
		end
	end end
	return best,wide,alone
end
-- (pure) How far past a ring's line a body may go: as in a street, but never to a giant.
function Forest.over(origin,radius,outlines)
	local near=math.huge
	for _,line in outlines do
		for i=1,#line,2 do near=math.min(near,math.sqrt((line[i]-origin.X)^2+(line[i+1]-origin.Z)^2)) end
	end
	return math.clamp(near-radius-Forest.CLEAR,0,Config.World.StreetOverflow)
end
-- (pure) The fight of a walker at `at`, the bandit landed at `landed` (or not), `toward` where he comes from:
-- {me, him, origin, radius, over, axis, start} on the floor `y`. The walker stays where he is; the ring's centre
-- is not always their middle.
function Forest.setting(at,landed,toward,y,clearing,solids)
	local me=Forest.footOf(Vector3.new(at.X,y,at.Z),solids)
	local him=landed and Vector3.new(landed.X,y,landed.Z)
	local d=him and (him-me).Magnitude or 0
	if not him or d<Forest.CLOSE or d>clearing.start*2 or not Forest.free(him,solids,Forest.BODY-.4,true) or not Forest.between(me,him,solids) then
		local reach=math.min(Forest.AMBUSH_IN*(HubMap.Scale or 1),clearing.start*2)
		local to=if him and d>1 then him else Vector3.new(toward.X,y,toward.Z)
		him=Forest.before(me,to,reach,solids)
		if not him then
			local flat=Vector3.new(to.X-me.X,0,to.Z-me.Z)
			him=me+(if flat.Magnitude>.1 then flat.Unit else Vector3.new(0,0,-1))*reach
		end
	end
	local flat=me-him
	-- (between giants, where no small ring is free of them: its line by their roots, then as wide as it takes)
	local origin,radius,alone
	for _,try in {{math.min(clearing.radius,Forest.WIDE),Forest.CLEAR},{math.min(clearing.radius,Forest.WIDE)},{clearing.radius}} do
		origin,radius,alone=Forest.circle(me,him,try[1],solids,try[2])
		if alone then break end
	end
	return {me=me,him=him,origin=origin,radius=radius,over=Forest.over(origin,radius,Forest.outlines(solids)),axis=flat.Unit,start=flat.Magnitude/2}
end
function Forest.folder()
	local Hub=require(script.Parent.Hub)
	return Hub.folder and Hub.folder:FindFirstChild("Forest")
end
-- (pure) His arc at `t` of `time`: from `a` to `b`, APEX over the higher.
function Forest.arc(a,b,t,time)
	local u=math.clamp(t/time,0,1)
	local top=math.max(a.Y,b.Y)+Forest.AMBUSH_APEX
	-- a parabola through a (u=0), b (u=1), with its top near top
	local mid=(a.Y+b.Y)/2
	local h=4*(top-mid)
	local y=a.Y+(b.Y-a.Y)*u+h*u*(1-u)
	return Vector3.new(a.X+(b.X-a.X)*u,y,a.Z+(b.Z-a.Z)*u)
end
-- The walker near: the bandit drops in front of him, then the fight.
function Forest.ambush(player,walker)
	local st=Forest.state[player]
	if not st or st.stage~="forest" then return false end
	stage(player,"ambush")
	local entry=Forest.bandit
	local root=entry and entry.root
	local F=HubMap.Forest
	local spot=HubMap.Origin+F.bandit
	-- (26/12) whoever ran past him finds him between himself and the gate, not behind his back; and he
	-- lands where nothing stands
	local gate=HubMap.Origin+F.gate
	if Forest.past(walker,spot,gate) then spot=gate end
	local y=HubMap.Origin.Y
	local landing=Forest.landingFor(walker,spot,root and root.Position or spot,y+3)
	local solids=Forest.around(Forest.folder(),walker,60)
	local set=Forest.setting(walker,landing,spot,y,F.clearing,solids)
	-- (on the road as it is drawn, Shared/RoundVillage.Floors: a third of a stud over the grass; his fight is laid there too, Matches.grounded)
	local floorAt=require(script.Parent.Hub).floorAt
	local ok,ground=pcall(function() return floorAt and floorAt(set.him) end)
	landing=set.him+Vector3.new(0,3+(if ok and type(ground)=="number" then math.clamp(ground-y,0,2) else 0),0)
	Forest.landing[player]=landing
	if root and entry.model.Parent and not Forest.dropping then
		Forest.dropping=player
		task.spawn(Forest.drop,entry,landing,walker)
	end
	task.delay(Forest.AMBUSH_TIME+Forest.AMBUSH_HOLD,Forest.afterAmbush,player)
	return true
end
-- His drop (the statue, drawn by each client: Client/KonohaRogueFX).
function Forest.drop(entry,landing,walker)
	local model,root=entry.model,entry.root
	local from=root.Position
	model:SetAttribute("NinjaAmbushAt",workspace:GetServerTimeNow())
	model:SetAttribute("NinjaAmbushTime",Forest.AMBUSH_TIME)
	local function put(at)
		local look=Vector3.new(walker.X,at.Y,walker.Z)
		if (look-at).Magnitude<.5 then look=at+Vector3.new(0,0,1) end
		pcall(function() model:PivotTo(CFrame.lookAt(at,look)*(root.CFrame:Inverse()*model:GetPivot())) end)
	end
	local t0=os.clock()
	local RunService=game:GetService("RunService")
	while os.clock()-t0<Forest.AMBUSH_TIME and model.Parent do
		put(Forest.arc(from,landing,os.clock()-t0,Forest.AMBUSH_TIME))
		RunService.Heartbeat:Wait()
	end
	put(landing)
end
-- Landed, his line said: the fight; then he is back up his tree.
function Forest.afterAmbush(player)
	local st=Forest.state[player]
	if st and st.stage=="ambush" and player.Parent then
		if not Forest.fight(player) then stage(player,"forest") end
	end
	Forest.landing[player]=nil
	local entry=Forest.bandit
	if Forest.dropping==player then
		Forest.dropping=nil
		if entry and entry.root and entry.model.Parent and Forest.perch then
			pcall(function() entry.model:PivotTo(Forest.perch*(entry.root.CFrame:Inverse()*entry.model:GetPivot())) end)
			entry.model:SetAttribute("NinjaAmbushAt",nil)
		end
	end
end

-- The bandit, standing on the path at the clearing, facing the far end: a
-- kit's portrait, darkened, drawn by each client as a rogue (KonohaRogueFX).
function Forest.spawnBandit(holder,portraits)
	local Thugs=require(script.Parent.Thugs)
	local F=HubMap.Forest
	local entry=Thugs.spawn(holder,{key="ForestBandit",at=F.bandit,radius=0.01},Forest.BANDIT_KIT,portraits)
	if not entry then return nil end
	-- he is not one of the village's rackets
	Thugs.live.ForestBandit=nil
	local root=entry.root
	local at=HubMap.Origin+F.bandit+Vector3.new(0,3,0)
	local toward=HubMap.Origin+HubMap.Spawns.forest.at+Vector3.new(0,3,0)
	local delta=CFrame.lookAt(at,Vector3.new(toward.X,at.Y,toward.Z))*root.CFrame:Inverse()
	for _,piece in entry.model:GetDescendants() do
		if piece:IsA("BasePart") then piece.CFrame=delta*piece.CFrame end
	end
	entry.model.Name="ForestBandit"
	entry.model:SetAttribute("NinjaForestBandit",true)
	-- (19/12) up the nearest tree by the path, facing it: his entrance
	local perch=Forest.perchNear(holder,at)
	if perch then
		local up=CFrame.lookAt(perch+Vector3.new(0,3,0),Vector3.new(at.X,perch.Y+3,at.Z))
		local lift=up*root.CFrame:Inverse()
		for _,piece in entry.model:GetDescendants() do
			if piece:IsA("BasePart") then piece.CFrame=lift*piece.CFrame end
		end
	end
	Forest.perch=root.CFrame
	-- his own tag: no racket here (Thugs' label says « YOUR RYŌ OR A FIGHT »)
	local tag=root:FindFirstChild("ThugTag")
	if tag then
		local labels={}
		for _,l in tag:GetChildren() do if l:IsA("TextLabel") then table.insert(labels,l) end end
		if labels[1] then labels[1].Text=Forest.NAME end
		if labels[2] then labels[2].Text=Forest.LINE end
	end
	Forest.bandit=entry
	return entry
end

function Forest.start(hubFolder,portraits,matches)
	Forest.matches=matches
	local forest=hubFolder and hubFolder:FindFirstChild("Forest")
	if not forest then return end
	pcall(Forest.spawnBandit,forest,portraits)
	Players.PlayerRemoving:Connect(function(player) Forest.state[player]=nil end)
	task.spawn(function()
		while forest.Parent do
			task.wait(.25)
			pcall(Forest.tick,os.clock())
		end
	end)
end

return Forest
