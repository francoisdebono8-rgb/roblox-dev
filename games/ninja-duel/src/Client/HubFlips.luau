-- Which figure his body makes in the air (25/12, DEV; François: « que les
-- saltos, ça soit moins répétitif, qu'il y en ait plusieurs, de plusieurs
-- formes, que ça s'adapte un peu au mouvement »). It was one turn, the same
-- at every jump. Now eleven figures (tools/blender/p7_flips.py, the clips
-- Parkour.Fly.*, and the wall's own twist), drawn among those that suit the
-- way he moves, never the one he has just made:
--   * the second jump: the way he goes, seen from his own front: a cartwheel
--     or a blade to the side, a back turn going back or standing, a turn, a
--     wheel or a drill going forward;
--   * the chakra leap (Client/HubLeap): two turns or a long stretched one when
--     it is high, a dive when it comes down on something lower, the glide of a
--     runner when it is flat;
--   * the kick off a wall: the twist, or away from it over his head.
-- Pure: Client/HubMove asks, Client/HubBody plays, Server/Hub.pose passes the
-- figure on so that everyone sees the same one.
local Flips={}

-- Every figure: its clip, and what it is good for. `time`: under this many
-- seconds in the air it would be rushed. `sided`: it has a left and a right.
Flips.LIST={
	Front={clip="Parkour.Fly.Front",time=.42},
	Aerial={clip="Parkour.Fly.Aerial",time=.48},
	Cork={clip="Parkour.Fly.Cork",time=.5,sided=true},
	Side={clip="Parkour.Fly.Side",time=.46,sided=true},
	Butterfly={clip="Parkour.Fly.Butterfly",time=.52,sided=true},
	Back={clip="Parkour.Fly.Back",time=.44},
	Layout={clip="Parkour.Fly.Layout",time=.74},
	Double={clip="Parkour.Fly.Double",time=.7},
	Dive={clip="Parkour.Fly.Dive",time=.8},
	Glide={clip="Parkour.Fly.Glide",time=.4,sided=true},
	Twist={clip="Parkour.Fly.Twist",time=.5,sided=true},
	Wall={clip="Parkour.WallSpin",time=.4,sided=true},
}
-- The order they are sent in (Server/Hub.pose: a number, not a name).
Flips.ORDER={"Front","Aerial","Cork","Side","Butterfly","Back","Layout","Double","Dive","Glide","Twist","Wall"}
Flips.SIDE=.5              -- going this much to the side, it is a sideways figure
Flips.BACK=-.35            -- and this much back, a backward one
Flips.SLOW=7               -- studs/s: under it he jumps on the spot
Flips.HIGH=24              -- a leap that climbs this much over where it starts
Flips.DOWN=10              -- a leap that lands this much lower

-- (pure) The figures that suit a move. `m`: {kind = "bound" | "leap" | "kick",
-- forward, side (his way in his own frame, -1..1), speed (flat, studs/s),
-- rise (how high it climbs), drop (how much lower it lands), time (seconds in
-- the air, nil when nobody knows)}.
function Flips.suits(m)
	local list
	if m.kind=="leap" then
		if (m.drop or 0)>=Flips.DOWN then list={"Dive","Dive","Cork","Layout"}
		elseif (m.rise or 0)>=Flips.HIGH then list={"Double","Layout","Cork","Double","Aerial"}
		else list={"Glide","Aerial","Front","Cork","Butterfly"} end
	elseif m.kind=="kick" then
		list={"Wall","Back","Side","Cork"}
	elseif (m.speed or 0)<Flips.SLOW then
		list={"Back","Twist","Layout"}
	elseif (m.forward or 0)<=Flips.BACK then
		list={"Back","Layout","Twist"}
	elseif math.abs(m.side or 0)>=Flips.SIDE then
		list={"Side","Butterfly","Side"}
	else
		list={"Front","Aerial","Cork","Butterfly"}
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
	local mirror=false
	if spec.sided then
		local side=m.side or 0
		-- to his right as it is drawn; straight ahead, now one way, now the other
		if math.abs(side)>.2 then mirror=side<0 else mirror=((roll or 0)*7)%1>=.5 end
	end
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
-- knows how long, the clip at its own pace). A flight longer than the clip
-- holds the way up, then the way down; the turn itself keeps its pace (a turn
-- stretched over a second floats). A shorter one plays it a little quicker.
-- `c`: {length, markers={spin, open}}. nil once it is over.
function Flips.clock(c,el,time)
	local L=c.length
	local spin=(c.markers and c.markers.spin) or L*.1
	local open=(c.markers and c.markers.open) or L*.75
	if not time then return if el<L then el else nil end
	if el>=time then return L*.999 end
	if time<=L then return el*L/time end
	local extra=time-L
	local up=spin+extra*.42
	if el<up then return spin*(el/up) end
	local turned=el-up
	if turned<open-spin then return spin+turned end
	local down=time-up-(open-spin)
	return open+(L-open)*math.clamp((turned-(open-spin))/math.max(down,1e-3),0,.999)
end

return Flips
