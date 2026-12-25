-- Which figure his body makes in the air (25/12, DEV; François: « que les
-- saltos, ça soit moins répétitif, qu'il y en ait plusieurs, de plusieurs
-- formes, que ça s'adapte un peu au mouvement », then « de vrais animes ninja
-- retravaillé dans blender »). Thirteen figures (tools/blender/p8_flips.py:
-- real acrobats, reworked in Blender; the clips Parkour.Fly.*, and the wall's
-- own twist), drawn among those that suit the way he moves, never one of the
-- last two he made:
--   * the second jump: the way he goes, seen from his own front: a side flip
--     or a butterfly to the side, a back turn going back, any of them on the
--     spot or running; a dive or a long one when he comes down from high;
--   * the chakra leap (Client/HubLeap): two turns or a long stretched one when
--     it is high, a dive when it comes down on something lower, the bound of a
--     runner when it is flat;
--   * the kick off a wall: the twist, or away from it over his head.
-- Each one has its way down (`land`: a hand on the ground, side-on, crouched).
-- Pure: Client/HubMove asks, Client/HubBody plays, Server/Hub.pose passes the
-- figure on so that everyone sees the same one.
local Flips={}

-- Every figure: its clip, and what it is good for. `time`: under this many
-- seconds in the air it would be rushed. `way`: it goes to a side, 1 his right,
-- -1 his left, as it is drawn (all of them are played now one way round, now
-- the other: none is the same on both sides). `land`: how he comes down from it.
Flips.LIST={
	Front={clip="Parkour.Fly.Front",time=.58,land="Squat"},
	Aerial={clip="Parkour.Fly.Aerial",time=.6,land="Skid"},
	Cork={clip="Parkour.Fly.Cork",time=.63,land="Three"},
	Side={clip="Parkour.Fly.Side",time=.6,way=-1,land="Skid"},
	Butterfly={clip="Parkour.Fly.Butterfly",time=.62,way=-1,land="Skid"},
	Back={clip="Parkour.Fly.Back",time=.6,land="Three"},
	Layout={clip="Parkour.Fly.Layout",time=.8,land="Three"},
	Double={clip="Parkour.Fly.Double",time=.95,land="Three"},
	Dive={clip="Parkour.Fly.Dive",time=.85,land="Three"},
	Glide={clip="Parkour.Fly.Glide",time=.4,land="Squat",level=true}, -- (a bound: no turn to rush)
	Twist={clip="Parkour.Fly.Twist",time=.62,land="Skid"},
	Wall={clip="Parkour.WallSpin",time=.4,way=1,land="Three"},
	Flash={clip="Parkour.Fly.Flash",time=.65,land="Squat"},
}
-- The order they are sent in (Server/Hub.pose: a number, not a name; Hub.FIGURES
-- is how many). New ones at the end.
Flips.ORDER={"Front","Aerial","Cork","Side","Butterfly","Back","Layout","Double","Dive","Glide","Twist","Wall","Flash"}
-- The ways down, and the roll of a runner.
Flips.LANDS={Three="Parkour.Fly.LandThree",Skid="Parkour.Fly.LandSkid",Squat="Parkour.Fly.LandSquat"}
Flips.ROLL="Parkour.Fly.Roll"
local byClip={}
for _,spec in Flips.LIST do byClip[spec.clip]=spec end
-- (pure) How he comes down from the figure of this clip, a move, or nil.
function Flips.landing(clip)
	local spec=clip and byClip[clip]
	return spec and Flips.LANDS[spec.land] or nil
end
Flips.SIDE=.5              -- going this much to the side, it is a sideways figure
Flips.BACK=-.35            -- and this much back, a backward one
Flips.SLOW=7               -- studs/s: under it he jumps on the spot
Flips.HIGH=24              -- a leap that climbs this much over where it starts
Flips.DOWN=10              -- a leap that lands this much lower
Flips.FAR=22               -- a second jump with this much under it (off a roof)

-- (pure) The figures that suit a move. `m`: {kind = "bound" | "leap" | "kick",
-- forward, side (his way in his own frame, -1..1), speed (flat, studs/s),
-- rise (how high it climbs), drop (how much lower it lands), time (seconds in
-- the air, nil when nobody knows)}.
function Flips.suits(m)
	local list
	if m.kind=="leap" then
		if (m.drop or 0)>=Flips.DOWN then list={"Dive","Layout","Double","Dive","Flash"}
		elseif (m.rise or 0)>=Flips.HIGH then list={"Double","Layout","Cork","Flash","Double","Aerial"}
		else list={"Glide","Aerial","Front","Cork","Butterfly","Glide","Flash","Side"} end
	elseif m.kind=="kick" then
		list={"Wall","Back","Flash","Side","Cork"}
	elseif (m.drop or 0)>=Flips.FAR then
		list={"Dive","Layout","Double","Cork"}
	elseif (m.speed or 0)<Flips.SLOW then
		list={"Back","Twist","Flash","Cork","Layout"}
	elseif (m.forward or 0)<=Flips.BACK then
		list={"Back","Flash","Layout"}
	elseif math.abs(m.side or 0)>=Flips.SIDE then
		list={"Side","Butterfly","Aerial"}
	else
		list={"Front","Aerial","Flash","Cork","Butterfly","Side","Back","Twist"}
	end
	-- the ones there is no time for
	local out={}
	for _,name in list do
		if not m.time or m.time>=Flips.LIST[name].time then table.insert(out,name) end
	end
	if #out==0 then out={if m.kind=="leap" then "Glide" else "Front"} end
	return out
end

-- (pure) The figure he makes: one that suits, not the last one (`last`, a
-- name), nor the one before when there is a choice (`before`). `roll`: 0..1.
-- Returns its name and whether it is mirrored (to his left).
function Flips.pick(m,last,before,roll)
	local suits=Flips.suits(m)
	local fresh={}
	for _,name in suits do if name~=last and name~=before then table.insert(fresh,name) end end
	if #fresh==0 then for _,name in suits do if name~=last then table.insert(fresh,name) end end end
	if #fresh==0 then
		-- only the one he has just made suits: another way through the same air
		fresh={if last=="Front" then "Aerial" elseif last=="Glide" then "Front" else "Front"}
	end
	local name=fresh[math.clamp(1+math.floor((roll or 0)*#fresh),1,#fresh)]
	local spec=Flips.LIST[name]
	local side=m.side or 0
	-- a figure that goes to a side goes to his; any other, now one way round, now the other
	local mirror=((roll or 0)*7)%1>=.5
	if spec.way and math.abs(side)>.2 then mirror=(side>0)~=(spec.way>0) end
	return name,mirror
end

-- (pure) A figure as it is sent ("3", "3m") and read back: name, mirrored.
function Flips.code(name,mirror)
	local i=table.find(Flips.ORDER,name)
	return if i then tostring(i)..(if mirror then "m" else "") else nil
end
function Flips.read(code)
	if type(code)~="string" then return nil,false end
	local n,m=string.match(code,"^(%d%d?)(m?)$")
	local name=n and Flips.ORDER[tonumber(n)]
	if not name then return nil,false end
	return name,m=="m"
end

-- (pure) The clip's time `el` seconds into a flight of `time` (nil: nobody
-- knows how long, the clip at its own pace). The turn keeps its pace (stretched
-- over a second it floats, squeezed it is a blur): a flight longer than the
-- clip holds the way up, then the way down; a shorter one hurries them first,
-- down to a third, then the turn. `c`: {length, markers={spin, open}}. nil once
-- it is over.
Flips.LEAST=1/3
function Flips.clock(c,el,time)
	local L=c.length
	local spin=(c.markers and c.markers.spin) or L*.1
	local open=(c.markers and c.markers.open) or L*.75
	if not time then return if el<L then el else nil end
	if el>=time then return L*.999 end
	local turn=open-spin
	local rest=L-turn
	local up,down
	if time>=L then
		up=spin+(time-L)*.42;down=time-turn-up
	else
		local k=math.max(Flips.LEAST,(time-turn)/rest)
		up=spin*k;down=(L-open)*k
	end
	local spun=math.max(time-up-down,1e-3)
	if el<up then return spin*(el/up) end
	if el<up+spun then return spin+turn*(el-up)/spun end
	return open+(L-open)*math.clamp((el-up-spun)/math.max(down,1e-3),0,.999)
end

return Flips
