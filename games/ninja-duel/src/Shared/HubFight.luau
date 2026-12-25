-- His kit in the street (26/11, passe 3, DEC-055, HUB-002; François : « qu'on
-- puisse utiliser nos attaques et tout quand on se balade, ça y est pas » ;
-- his choice: « le coup lance le duel »). The rules shared by the walker's
-- client (Client/HubFightClient: the keys, his body plays the move at once)
-- and the server (Server/HubFight: the move granted, everyone sees it, the
-- blow lands on what is in front of him).
--
-- The moves are the duel's own clips on the walker's body (Client/HubBody):
-- the light chain (his kit's own string), the heavy blow, the dash, the
-- guard held, the air strike. What a blow meets:
--   * a crate, a barrel, a bench, a stump: it cracks, then breaks (the duel's
--     world, Server/WorldReaction), and is put back a little later;
--   * the training dummy: it takes the blow;
--   * a rogue: his street fight, now; an inspiration's challenger: his
--     challenge, now; the forest's bandit: his fight;
--   * another player: the first blow is a challenge, without damage. If he
--     hits back within the window, the 1v1 starts there (Server/Lobby).
local Attacks=require(script.Parent.Attacks)
local HubFight={}

-- Each move: its clip (the kit's own, Client/HubBody.clipName), when its blow
-- lands (s after the press), how far and how wide it reaches (studs), the
-- energy it gives the world (WorldReaction.impact), how long the walker is
-- slowed, and the shortest gap before the same move again.
HubFight.Moves={
	Light1={clip="Light1",contact=.14,reach=4.4,width=3.6,energy=22,slow=.34,gap=.16,kind="Light"},
	Light2={clip="Light2",contact=.14,reach=4.4,width=3.6,energy=22,slow=.34,gap=.16,kind="Light"},
	Light3={clip="Light3",contact=.2,reach=4.8,width=4,energy=34,slow=.44,gap=.16,kind="Light"},
	Light4={clip="Light4",contact=.14,reach=4.4,width=3.6,energy=22,slow=.34,gap=.16,kind="Light"},
	Light5={clip="Light5",contact=.14,reach=4.4,width=3.6,energy=22,slow=.34,gap=.16,kind="Light"},
	Heavy={clip="Heavy",contact=.32,reach=5.2,width=4.2,energy=60,slow=.62,gap=.55,kind="Heavy"},
	Air={clip="Air1",contact=.16,reach=4.6,width=4,energy=26,slow=0,gap=.3,kind="Light"},
	Dodge={clip="Dash.F",dash=58,dashTime=.17,slow=0,gap=.55,kind="Dodge"},
	Guard={clip="Guard",hold=true,slow=0,gap=.1,kind="Guard"},
}
-- (19/12, Server/Thieves) Not moves a walker sends: what happens to him. The
-- clips in groups (the first group whose clips exist plays them in turn,
-- Client/HubBody.sequence): robbed, thrown back, down, up again.
HubFight.Falls={
	Robbed={{"Knockback","Knockback.Land","Getup"},{"Knockdown","Getup"},{"Hit.Body"}},
}
-- The light chain: the next light within this long after the last one began
-- (its clip played through and a little more) goes on; later, it starts over.
HubFight.CHAIN=.75
-- How slow the walker goes while a blow plays (studs/s), and while guarding.
HubFight.SLOW_SPEED=5
HubFight.GUARD_SPEED=7
-- A player struck: his answer within this long starts the duel; the same two
-- not again before the cooldown.
-- (18/12, DEC-056, JOUEUR-006: « deux registres de provocation, fenêtres de 5 et
-- 20 s ») one window for the hit back, the street challenge's card on his
-- screen (Client/ChallengeMark) and its invite (Server/Lobby: quick)
HubFight.CHALLENGE_WINDOW=8
HubFight.CHALLENGE_COOLDOWN=10
-- A broken prop is put back after this long without a new blow nearby.
HubFight.RESTORE=25
-- The server takes no more than this many moves a second from a walker.
HubFight.RATE=8

-- (pure) The light chain: which light a press is (the first, the second...), given
-- the last light's number and when it began. `count`: how many his string has
-- (HubFight.string; 3 when nobody says), `hold`: how long that last one lasted.
function HubFight.chain(lastN,lastAt,now,count,hold)
	if type(lastN)~="number" or type(lastAt)~="number" or now-lastAt>math.max(HubFight.CHAIN,(hold or 0)+.45) then return 1 end
	return (lastN%(count or 3))+1
end
-- (25/12, François, on the duel's new rhythm: « que les animations soient revisitées
-- pour s'adapter vraiment à ça, à ce rythme ») In the street the light chain is the
-- duel's own string: his kit's blows in its order, each landing when its clip does,
-- and the next one leaves when this one is through. It was three blows for everybody,
-- and hammering the button cut each of them before it landed.
HubFight.STRINGS={[4]={"Light1","Light2","Light4","Light3"},[5]={"Light1","Light2","Light4","Light5","Light3"}}
function HubFight.string(def)
	return HubFight.STRINGS[if type(def)=="table" and (def.StringLength or 4)>=5 then 5 else 4]
end
-- (pure) A light blow as his kit throws it (Shared/Attacks by its AttackProfile):
-- `contact`, and `hold`: until the next one may leave. Another move: as it is.
function HubFight.blow(move,def)
	local spec=HubFight.Moves[move]
	local base=spec and string.match(move,"^Light%d$") and Attacks[move]
	if not base or type(def)~="table" then return spec end
	local p=def.AttackProfile and (def.AttackProfile[move] or def.AttackProfile[base.clip or ""]) or {}
	local out=table.clone(spec)
	out.contact=base.startup*(p.startup or 1)
	out.hold=out.contact+base.active*(p.active or 1)
	out.slow=math.max(spec.slow,out.hold)
	return out
end

-- (pure) Whether the server grants `move` to a walker whose last grants are
-- `last` ({[move]=time, all={times}}) at `now`; records it when granted.
-- `spec` (a technique's, HubFight.tech) stands for a move of the table.
function HubFight.grant(last,move,now,spec)
	spec=spec or HubFight.Moves[move]
	if not spec then return false,"unknown" end
	if last[move] and now-last[move]<spec.gap then return false,"too soon" end
	last.all=last.all or {}
	local recent=0
	for _,t in last.all do if now-t<1 then recent+=1 end end
	if recent>=HubFight.RATE then return false,"rate" end
	last[move]=now
	table.insert(last.all,now)
	while #last.all>HubFight.RATE*2 do table.remove(last.all,1) end
	return true
end

-- (pure) The box a blow reaches, from the walker's root frame: its centre
-- frame and size (in front of him, chest high).
function HubFight.box(rootCFrame,spec)
	local reach=spec.reach or 4
	local cf=rootCFrame*CFrame.new(0,.3,-(reach/2+.6))
	return cf,Vector3.new(spec.width or 3.6,5,reach)
end

-- (26/11, seen in Studio: three blows beside the training dummy went where
-- the camera looked, past it) The blow turns to the nearest body or dummy
-- within AIM_REACH studs and AIM_ANGLE degrees of where he looks.
HubFight.AIM_REACH=7
HubFight.AIM_ANGLE=65
-- (25/12) Somebody a little too far for the blow (up to STEP_REACH): it takes him
-- there, a step of its own, to STEP_TO studs from him.
HubFight.STEP_REACH=13
HubFight.STEP_TO=3.3
-- (pure) How far he steps in (studs) with the blow `spec` for somebody `gap` away,
-- or nil (close enough, too far, or a blow that does not step).
function HubFight.step(gap,spec)
	if not spec or spec.dash or gap>HubFight.STEP_REACH then return nil end
	local far=gap-HubFight.STEP_TO
	return if far>.4 then far else nil
end
-- (pure) The flat direction a blow from `from` looking `look` takes, given
-- the positions `targets` around him: toward the nearest one in reach and in
-- the cone, else `look` itself (flattened). nil when there is nowhere to look.
-- And how far that one is (nil: nobody). `reach`: AIM_REACH unless told.
function HubFight.aim(from,look,targets,reach)
	local flat=Vector3.new(look.X,0,look.Z)
	if flat.Magnitude<.05 then return nil end
	flat=flat.Unit
	local best,bestD=nil,math.huge
	local cos=math.cos(math.rad(HubFight.AIM_ANGLE))
	for _,at in targets or {} do
		local d=Vector3.new(at.X-from.X,0,at.Z-from.Z)
		local m=d.Magnitude
		if m>.05 and m<=(reach or HubFight.AIM_REACH) and d.Unit:Dot(flat)>=cos and m<bestD then best,bestD=d.Unit,m end
	end
	return best or flat,if best then bestD else nil
end

-- (pure) The walker's state for a challenge between `from` and `to` at
-- `now` in the record `challenges` ({[to]={from, at}}) and `cooldowns`
-- ({[pairKey]=time}): "accept" (to had challenged from: the riposte),
-- "challenge" (a new one), or "wait" (the same two, too soon).
function HubFight.pairKey(a,b) return if a<b then a..":"..b else b..":"..a end
function HubFight.answer(challenges,cooldowns,from,to,now)
	local mine=challenges[from]
	if mine and mine.from==to and now-mine.at<=HubFight.CHALLENGE_WINDOW then return "accept" end
	local key=HubFight.pairKey(from,to)
	if cooldowns[key] and now-cooldowns[key]<HubFight.CHALLENGE_COOLDOWN then return "wait" end
	return "challenge"
end

-- ---------------------------------------------------------- his techniques
-- (19/12, passe commune 5, DEC-057, HUB-002; François: « le kit à tout
-- moment ») His kit's four techniques in the street too (keys 1 to 4, as in
-- the duel), and his chakra: they cost it, it comes back by itself, faster
-- while he charges it (Z held, the pad's L2). The ultimate stays the duel's.
-- Each technique of the kit (Shared/Fighters) is played in the street as
-- what it is to the eye: thrown far ("throw": a fireball, a kunai, a
-- shuriken, the vacuum palm), a rush onto what he aims at ("dash": the
-- dynamic entry, the lightning cut, the Chidori's charge), a blow right in
-- front of him ("blast": the Rasengan, the whirlwind, the rotation, a
-- sequence), or on himself ("self": the weights off, the sand armour, the
-- Byakugan, the clones). What it meets is what a blow meets (above).
HubFight.TECHS={"Tech1","Tech2","Tech3","Tech4"}
HubFight.TECH={ThrowReach=40,ThrowWidth=3.4,DashReach=24,DashSpeed=96,BlastReach=9,BlastWidth=7,
	CooldownMin=2,CooldownMax=10,Slow=.3,Energy={30,95}}
HubFight.CHARGE=4          -- charging, the chakra comes back this many times faster
HubFight.CHARGE_SPEED=6    -- and he walks this slowly
HubFight.CHAKRA=100        -- a kit without its own pool
HubFight.REGEN=7

-- (pure) What a technique of the kit is in the street (see above).
function HubFight.techKind(t)
	if type(t)~="table" then return nil end
	if t.Family=="Buff" then return "self" end
	if t.Family=="Teleport" or t.Requires=="Anchor" or (t.Element=="Lightning" and (t.Range or 0)>=18 and (t.Damage or 0)>=18) then return "dash" end
	if t.Throw or t.Family=="Projectile" or t.Requires=="Target" or ((t.Range or 0)>=28 and (t.Damage or 0)>0) then return "throw" end
	if (t.Damage or 0)>0 or t.Family=="Sequence" then return "blast" end
	return "self"
end
-- (pure) The moves his body plays for it, by groups: the first group the
-- kit has a clip of is played (its channel, release and recovery; its own
-- clip; its throw; the move it borrows; the heavy blow).
function HubFight.techMoves(t)
	if type(t)~="table" or type(t.Id)~="string" then return {{"Heavy"}} end
	local groups={{t.Id..".Channel",t.Id..".Release",t.Id..".Recover"},{t.Id}}
	if type(t.Throw)=="string" then table.insert(groups,{"Throw."..t.Throw}) end
	if type(t.Move)=="string" then table.insert(groups,{t.Move}) end
	table.insert(groups,{"Heavy"})
	return groups
end
-- (pure) The street's spec of technique `i` of the kit `def` (Shared/Fighters),
-- or nil: {move, id, name, kind, reach, width, contact, gap (its cooldown),
-- cost, energy, element, dash (studs), dashTime, slow, moves}.
function HubFight.tech(def,i)
	local t=type(def)=="table" and type(def.Techniques)=="table" and def.Techniques[i]
	if type(t)~="table" or i<1 or i>4 then return nil end
	local T=HubFight.TECH
	local kind=HubFight.techKind(t)
	local spec={move="Tech"..i,id=t.Id,name=t.Name,kind=kind,element=t.Element,moves=HubFight.techMoves(t),
		gap=math.clamp(tonumber(t.Cooldown) or 4,T.CooldownMin,T.CooldownMax),cost=math.max(0,tonumber(t.Cost) or 12),
		energy=math.clamp(T.Energy[1]+(tonumber(t.Damage) or 8)*3,T.Energy[1],T.Energy[2]),slow=if t.Mobile then 0 else T.Slow}
	local channel=math.clamp((tonumber(t.Channel) or .1)+(tonumber(t.Active) or .04),.1,.7)
	if kind=="throw" then
		spec.reach=math.min(tonumber(t.Range) or 30,T.ThrowReach);spec.width=T.ThrowWidth;spec.contact=channel
	elseif kind=="dash" then
		local far=tonumber(t.Distance) or 0
		if far<10 then far=tonumber(t.Range) or 16 end
		spec.dash=math.min(far,T.DashReach);spec.dashTime=math.clamp(spec.dash/T.DashSpeed,.12,.3)
		spec.reach=5;spec.width=4.6;spec.contact=channel+spec.dashTime
	elseif kind=="blast" then
		spec.reach=math.clamp(tonumber(t.Range) or 6,4.5,T.BlastReach);spec.width=T.BlastWidth;spec.contact=channel
	else
		spec.contact=channel
	end
	return spec
end
-- (25/12, François: « j'ai l'impression que les attaques 1, 2, 3, 4 ne marchent pas
-- toutes ») The same two that a duel keeps shut until he learns them on his tree went off
-- in the street: nothing told him which was the rule. One rule: `shut`, written on his
-- player by the server (NinjaShut, Server/Hub.badge), the ids of his kit's techniques not
-- learned yet ("WireTrap,Chidori"); nil: the whole kit.
-- (pure) Whether the technique `id` is one of them.
function HubFight.isShut(shut,id)
	if type(shut)~="string" or type(id)~="string" then return false end
	for s in string.gmatch(shut,"[^,]+") do if s==id then return true end end
	return false
end
-- (pure) How many of the kit's four techniques he can use: what a training post asks for.
function HubFight.openTechs(def,shut)
	local n=0
	for i=1,4 do
		local spec=HubFight.tech(def,i)
		if spec and not HubFight.isShut(shut,spec.id) then n+=1 end
	end
	return n
end
-- (pure) His chakra at `now`: `pool` = {value, at, charging}, `max`, `regen`
-- a second (CHARGE times that while charging). Moves the pool to `now`.
function HubFight.chakraAt(pool,now,max,regen)
	local dt=math.max(0,now-(pool.at or now))
	local rate=(regen or HubFight.REGEN)*(if pool.charging then HubFight.CHARGE else 1)
	pool.value=math.min(max or HubFight.CHAKRA,(pool.value or max or HubFight.CHAKRA)+rate*dt)
	pool.at=now
	return pool.value
end
-- (pure) Spends `cost` if he has it. Returns whether it was spent.
function HubFight.spend(pool,now,max,regen,cost)
	if HubFight.chakraAt(pool,now,max,regen)<cost then return false end
	pool.value-=cost
	return true
end

return HubFight
