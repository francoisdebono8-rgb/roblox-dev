-- The walk in Konoha (DEV): the run, the ninja's second jump, the fall back to
-- the gate. Split from Client/HubClient on 19/11 (plan « vague 2 », DEV 1) so
-- that the DESIGN owns the village's screen (HubClient: the HUD, the cards,
-- the markers, the buttons) and the DEV the body's movement, each in its own
-- file. HubClient makes one HubMove, steps it every frame while the village is
-- walked, and asks it to toggle the run (the RUN button, L3) and to jump.
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local HubMap=require(Shared.HubMap)

local Move={}
Move.__index=Move
-- (14/11) The run latched by L3 or the touch RUN button stops after this long
-- at rest (the duel's pad sprint does the same, DECISIONS socle 2).
Move.REST=.35
-- (15/11) the village is 1.3 times bigger (HubMap.Scale): the run a little faster
-- (27/11, François: « la course est trop rapide », his choice: slower
-- everywhere) The run on the ground 30, no longer 36; in the air the leap
-- still carries at 36 (AIR_RUN), so every roof the village's plan joins
-- (tools/village: run 36) is still reached.
-- (19/12, François: « le monde est petit ») the village 1.5 times bigger
-- (HubMap.Grow): what reaches (a run up a wall, a run along it, a kick, the
-- run in the air) reaches 1.5 times further, its speed and its time each
-- the square root of it, so crossing the village is not 1.5 times longer;
-- the jump a little higher only (the bodies keep their size)
local G=HubMap.Grow or 1
local R=math.sqrt(G)
-- (in eighths of a stud: exact as the engine's 32-bit vectors hold them)
local function q(x) return math.floor(x*8+.5)/8 end
Move.WALK,Move.RUN,Move.JUMP,Move.LEAP=q(16*R),q(30*R),q(56*math.sqrt(R)),q(54*R)
Move.AIR_RUN=q(36*R)
-- The second jump: not before this long after leaving the ground.
Move.LEAP_AFTER=.18
-- (25/12, François: « la fluidité des mouvements de jeu ») The jump's two
-- kindnesses: pressed this soon after running off an edge it is still the jump
-- from the ground (the second one is kept); pressed this soon before landing it
-- is not lost: it is gathering already when his feet touch.
Move.COYOTE=.12
-- (23/11, step 4, DEC-048) the second jump is a bound: for this long after it
-- the run carries this much more speed through the air (a roof to the next)
Move.BOUND,Move.BOUND_TIME=1.15,.6

-- (21/11, étape 3 DEV 3, DEC-047; François: « murs et toits courables
-- partout ») The run up a wall. Moving into a wall to run on (Server/Hub tags
-- them NinjaWall: every house of the plan, the village walls) in the air, or
-- running into it, he runs up it; at its top a hop onto the roof; jump on the
-- wall: a kick off it, back and up, and his second jump given back (alley to
-- alley). Once per wall touch, given back on the ground and by a kick. The
-- ninja tree's Wall Runner (DEC-045) makes it longer here too (the player's
-- attribute NinjaWallRun, Server/Progression.badges).
Move.CLIMB=q(38*R)         -- studs a second up the wall
Move.CLIMB_TIME=.95*R      -- about 36 x Grow studs: a three-storey house of the plan
Move.CLIMB_REACH=2.8       -- the wall ahead, from the body's centre
Move.CLIMB_INTO=.55        -- how straight into the wall he must be moving
Move.MANTLE=Vector2.new(q(18*R),q(42*R)) -- the hop over the top: forward, up (feet over the edge)
Move.KICK=Vector2.new(q(34*R),q(50*R))   -- the kick off the wall: away, up
Move.REGRAB=.3             -- after a kick, the same wall again not before
-- (23/12, François: « un ninja arrive toujours en haut d'un bâtiment et peut
-- s'accrocher sur le côté, même s'il y a un objet ») What is on a wall (a sign,
-- a sill, a pipe, a window's hollow) never drops him: his rays look through
-- all but the walls to run on; he is at the top only with nothing more of the
-- wall at his chest, his head nor his knees, and a roof to stand on ahead; the
-- run lasts as long as the wall is high; what hangs over him (an eave, an
-- awning, a balcony) he goes round, out past its edge, up and onto it, and
-- runs on up from there while the stick stays into the wall.
Move.HEAD,Move.KNEES=2.1,-2.1   -- the two other rays, from the body's centre
Move.LEDGE=6               -- a roof he can stand on, this far under his head at most
Move.GAP_TIME=.25          -- nothing of the wall and no roof: still up this long
Move.OVERHANG=3            -- what hangs this near over his head is in the way
Move.OVER_OUT=11           -- as deep as this he goes round it
Move.OVER_HIGH=9           -- and as thick as this
Move.OVER_LOW=8            -- its edge may hang this much lower than what is over his head
Move.OVER_SPEED=q(40*R)    -- his speed round it
Move.AGAIN=.7              -- up the wall again from its top within this, no press asked

-- (27/11, François: « course latérale sur les murs, une vraie adaptation au
-- mur, qu'on puisse combattre sur les murs à la perpendiculaire ») Two more
-- ways on a wall:
--   * the run ALONG it: in the air (or running) beside a wall, moving along
--     it, he runs on it sideways, leaning into it, a short arc up then down;
--     jump: the kick off it; it runs out: he falls, his second jump given back.
--   * standing ON it: a run up (or along) that runs out with the stick still
--     into the wall sticks there, the body at a right angle to it, its feet
--     on it. The stick walks on it (into the wall: up, away: down, sideways:
--     along); his kit's blows and guard are played there (HubFightClient:
--     the root itself is turned); jump: the kick; at the top: onto the roof;
--     at the foot: back on the ground. The duel does the same (Server/Motor).
Move.SIDE_SPEED=q(40*R)    -- studs a second along the wall
Move.SIDE_TIME=.9*R        -- how long the run along a wall lasts
Move.SIDE_RISE=16          -- the arc: up at first, falling SIDE_FALL a second after
Move.SIDE_FALL=34
Move.SIDE_INTO=.62         -- moving less straight into the wall than this: along it
Move.SIDE_REACH=2.9        -- the wall beside him, from the body's centre
Move.SIDE_MIN=14           -- the speed it takes (horizontal)
Move.SIDE_GAP=1.6          -- the body's centre off the wall while running on it
Move.STAND_SPEED=q(16*R)   -- studs a second walking on the wall
Move.STAND_TIME=6          -- how long he holds on a wall
Move.STAND_INTO=.3         -- how straight into the wall the stick must be to stick

function Move.new()
	return setmetatable({runLatch=false,runMoved=false,restFor=0,leapUsed=false,jumpedAt=nil,climb=nil,climbUsed=false,kickedAt=-1,kickedFrom=nil,leapAt=nil,mantleAt=nil,side=nil,stand=nil,groundAt=-1},Move)
end
-- (23/11, step 5, DEC-049) an emote in the street: the look of the emote slot
-- (Shared/Shop id), played by his body for all to see (Server/Hub.pose). G on
-- a keyboard; the DESIGN's emote wheel calls Move:emote(id) too.
Move.EMOTE_KEY=Enum.KeyCode.G
-- (19/12, Server/Thieves.strike, François: « qu'on puisse se prendre des
-- attaques, on n'a rien pu y faire ») robbed: thrown away from the thief,
-- down and up again (Shared/HubFight.Falls.Robbed), no step, jump nor blow
Move.FALL=1.4
Move.FALL_PUSH=26
Move.FALL_UP=16
-- (pure) Whether the server's NinjaActSeq changed to a robbery this frame:
-- m.robbedSeen/m.robbedSeq remember what the last frame saw.
function Move.robbed(m,seq,act)
	if not m.robbedSeen then m.robbedSeen=true;m.robbedSeq=seq;return false end
	if seq==m.robbedSeq then return false end
	m.robbedSeq=seq
	return act=="Robbed"
end
function Move.falling(m,now) return m.fallAt~=nil and now-m.fallAt<Move.FALL end
-- (26/12) The forest's bandit stops him (Server/Forest.ambush): his feet wait while he drops, lands and says
-- his line, two seconds. He used to run on, and the fight began wherever he had got to, 80 studs further, in
-- the trunks. (pure) `stage`: his NinjaIntro; never longer than STOP, whatever the server does.
Move.STOP=3
function Move.stopped(m,stage,now)
	if stage~="ambush" then m.stopAt=nil;return false end
	m.stopAt=m.stopAt or now
	return now-m.stopAt<Move.STOP
end
function Move:emote(id)
	if type(id)~="string" then return end
	local remote=self.poseRemote or game:GetService("ReplicatedStorage"):FindFirstChild("NinjaDuel") and game:GetService("ReplicatedStorage").NinjaDuel:FindFirstChild("HubPose")
	self.poseRemote=remote
	if remote then remote:FireServer("emote:"..id) end
end

-- (19/12, passe 5) the chakra leap (Client/HubLeap); nil where it cannot load.
-- (21/12) A part of the walk that fails is said in the console, once a part:
-- the chakra leap failed every frame for two days without a word.
Move.said={}
function Move.broke(part,why)
	if Move.said[part] then return end
	Move.said[part]=true
	warn("[NinjaDuel] walk: "..part.." failed: "..tostring(why))
end
-- (25/12) Its look: the charge, the take-off, the landing (Client/LeapFX).
local LeapFX=nil
function Move.show(what,...)
	if LeapFX==nil then local ok,m=pcall(function() return require(script.Parent.LeapFX) end);LeapFX=if ok then m else false end
	if not LeapFX then return end
	local ok,why=pcall(LeapFX[what],...)
	if not ok then Move.broke("leap's look ("..what..")",why) end
end
function Move:leaper()
	if self.leapTried then return self.leap end
	self.leapTried=true
	pcall(function() self.leap=require(script.Parent.HubLeap).new() end)
	return self.leap
end

-- (23/11, step 4, DEC-048) his body posed like a ninja by the kit's clips
-- (Client/HubBody), in the village only; nil where the clips cannot load.
function Move:body()
	if self.bodyTried then return self.poser end
	self.bodyTried=true
	pcall(function()
		local Authored=require(script.Parent.AuthoredMotion)
		self.poser=require(script.Parent.HubBody).new(Authored)
	end)
	return self.poser
end

-- (22/12, François: « pas de rampe on est des ninjas ») (pure) How much longer
-- than a plain wall this one is run up: a runway (NinjaRun, Server/Village)
-- to its very top in one breath.
function Move.breath(part)
	local k=part and part:GetAttribute("NinjaRun")
	return if type(k)=="number" and k>0 then k else 1
end

-- The run up a wall, one frame (pure). `m` the walker's state, `now` the
-- clock, `see` what the rays found: {wall = {normal, part} or nil (the wall
-- ahead at the chest), into = how straight into it he moves (0..1), air =
-- off the ground, run = running, scale = the tree's share}. Returns the velocity to give the body
-- this frame (nil: leave it to the humanoid) and what happened ("start",
-- "climb", "top", "spent", nil).
-- (23/12) and `near` (the wall at his head or his knees: a window's hollow is
-- still the wall), `ledge` (true, false or nil when not looked for: a roof to
-- stand on ahead), `over` (the way round what hangs over him, {out, top, low}),
-- `high` (how far up the wall goes over his chest).
function Move.climbStep(m,now,see)
	local c=m.climb
	if c then
		if see.over then
			m.climb=nil;m.leapUsed=false
			m.over={at=now,normal=c.normal,out=see.over.out,top=see.over.top,low=see.over.low}
			return nil,"over"
		end
		-- the chest over the top: a hop onto the roof
		if not see.wall then
			if see.near and see.ledge~=true then
				c.gapAt=nil
				return -c.normal*2+Vector3.yAxis*Move.CLIMB,"climb"
			end
			-- nothing of the wall, and no roof seen ahead: a little more of the way up
			if see.ledge==false then
				c.gapAt=c.gapAt or now
				if now-c.gapAt<Move.GAP_TIME then return -c.normal*2+Vector3.yAxis*Move.CLIMB,"climb" end
			end
			m.climb=nil
			return -c.normal*Move.MANTLE.X+Vector3.yAxis*Move.MANTLE.Y,"top"
		end
		c.gapAt=nil
		-- round a corner, or spent: he falls, his second jump given back
		if see.wall.normal:Dot(c.normal)<.9 or now-c.at>=math.max(Move.CLIMB_TIME*(c.scale or 1),c.high or 0) then
			m.climb=nil;m.leapUsed=false
			return nil,"spent"
		end
		c.part=see.wall.part -- the next segment of the same wall
		return -c.normal*6+Vector3.yAxis*Move.CLIMB,"climb"
	end
	if m.climbUsed or not see.wall or (see.into or 0)<Move.CLIMB_INTO then return nil,nil end
	if not (see.air or see.run or (m.againUntil~=nil and now<m.againUntil)) then return nil,nil end
	if m.kickedFrom==see.wall.part and now-m.kickedAt<Move.REGRAB then return nil,nil end
	-- `high`: the time it takes to its very top, a second over
	m.climb={at=now,normal=see.wall.normal,part=see.wall.part,scale=see.scale or 1,
		high=if see.high then see.high/Move.CLIMB+1 else nil}
	m.climbUsed=true
	return -see.wall.normal*6+Vector3.yAxis*Move.CLIMB,"start"
end
-- (pure, 23/12) The way round what hangs over him: from `from` down to `low`
-- when its edge hangs lower, out past that edge, up over it, back onto it, the
-- soles `lift` under the body's centre.
function Move.overPath(from,normal,out,top,lift,low)
	local under=Vector3.new(from.X,math.min(from.Y,low or from.Y),from.Z)
	local side=under+normal*out
	local over=Vector3.new(side.X,top+lift+.4,side.Z)
	local path={from,side,over,over-normal*2.6}
	if from.Y-under.Y>.05 then table.insert(path,2,under) end
	return path
end
-- (pure) Where he is on that way after `gone` studs: the point, the way he
-- moves (unit), and whether it is done.
function Move.overAt(path,gone)
	for i=2,#path do
		local leg=path[i]-path[i-1]
		local long=leg.Magnitude
		if gone<long then return path[i-1]+leg.Unit*gone,leg.Unit,false end
		gone-=long
	end
	local last=path[#path]-path[#path-1]
	return path[#path],last.Unit,true
end
-- The jump pressed on the wall: the kick (pure). Returns the velocity or nil.
function Move.kick(m,now)
	local c=m.climb
	if not c then return nil end
	m.climb=nil;m.climbUsed=false;m.leapUsed=false
	m.kickedAt=now;m.kickedFrom=c.part
	return c.normal*Move.KICK.X+Vector3.yAxis*Move.KICK.Y
end
-- On the ground: the wall run is his again.
function Move.landed(m)
	m.climb=nil;m.climbUsed=false;m.leapUsed=false;m.side=nil;m.sideUsed=false;m.queued=nil
end

-- ------------------------------------------------------------ along the wall
-- (pure) The run along a wall starting: `see` = {wall = {normal, part} (the
-- wall beside him), dir = his flat move (unit), speed (horizontal), air, run}.
-- Returns the velocity of its first frame, or nil.
function Move.sideStart(m,now,see)
	if m.side or m.climb or m.stand or m.sideUsed then return nil end
	local w=see.wall
	if not w or not see.dir or (see.speed or 0)<Move.SIDE_MIN or not (see.air or see.run) then return nil end
	local into=see.dir:Dot(-w.normal)
	if into>=Move.SIDE_INTO or into<-.2 then return nil end
	if m.kickedFrom==w.part and now-m.kickedAt<Move.REGRAB then return nil end
	local along=see.dir-w.normal*see.dir:Dot(w.normal)
	if along.Magnitude<.3 then return nil end
	along=along.Unit
	-- the wall on his right: +1
	local side=if along:Cross(Vector3.yAxis):Dot(-w.normal)>0 then 1 else -1
	m.side={at=now,normal=w.normal,part=w.part,along=along,side=side,speed=math.max(Move.SIDE_SPEED,see.speed),scale=see.scale or 1}
	m.sideUsed=true
	return along*m.side.speed+Vector3.yAxis*Move.SIDE_RISE
end
-- (pure) One frame of the run along: `see.wall` the wall still beside him
-- (nil: it ended, a corner, a door). Returns the velocity and what happened
-- ("run", "spent", "lost").
function Move.sideStep(m,now,see)
	local r=m.side
	if not r then return nil,nil end
	local t=now-r.at
	if not see.wall or see.wall.normal:Dot(r.normal)<.9 then m.side=nil;m.leapUsed=false;return nil,"lost" end
	if t>=Move.SIDE_TIME*(r.scale or 1) then m.side=nil;m.leapUsed=false;return nil,"spent" end
	r.part=see.wall.part
	local speed=r.speed*math.exp(-.6*t)
	return r.along*speed+Vector3.yAxis*(Move.SIDE_RISE-Move.SIDE_FALL*t),"run"
end
-- The jump on a wall run along it: the kick, away and up, the run kept (pure).
function Move.sideKick(m,now)
	local r=m.side
	if not r then return nil end
	m.side=nil;m.sideUsed=false;m.leapUsed=false
	m.kickedAt=now;m.kickedFrom=r.part
	return r.normal*Move.KICK.X*.8+r.along*Move.SIDE_SPEED*.6+Vector3.yAxis*Move.KICK.Y
end

-- -------------------------------------------------------------- on the wall
-- (pure) The wall's axes: up it (the world's up laid on it), along it.
function Move.wallAxes(normal)
	local up=Vector3.yAxis-normal*normal.Y
	if up.Magnitude<.05 then up=Vector3.zAxis end
	up=up.Unit
	return up,up:Cross(normal).Unit
end
-- (pure) The stick on a wall: into it climbs, away comes down, sideways along.
function Move.wallStick(move,normal)
	local m=Vector3.new(move.X,0,move.Z)
	if m.Magnitude<.2 then return Vector3.zero end
	local up,along=Move.wallAxes(normal)
	local v=up*m:Dot(-normal)+along*m:Dot(along)
	return if v.Magnitude>1 then v.Unit else v
end
function Move.standStart(m,now,wall,scale)
	m.climb=nil;m.side=nil
	m.stand={at=now,normal=wall.normal,part=wall.part,look=Move.wallAxes(wall.normal),scale=scale or 1}
	return m.stand
end
-- The jump on the wall standing: the kick off it (pure).
function Move.standKick(m,now)
	local st=m.stand
	if not st then return nil end
	m.stand=nil;m.climbUsed=false;m.sideUsed=false;m.leapUsed=false
	m.kickedAt=now;m.kickedFrom=st.part
	return st.normal*Move.KICK.X+Vector3.yAxis*Move.KICK.Y
end

-- (pure) A surface the walker runs up: a NinjaWall, upright, and not the
-- village's own wall (NinjaNoClimb, Server/Hub: the edge of the village).
function Move.climbable(part,normal)
	if not part or part:GetAttribute("NinjaWall")~=true or part:GetAttribute("NinjaNoClimb")==true then return false end
	return math.abs(normal.Y)<.3
end
local params
local function rays(character)
	if not params then params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude end
	params.FilterDescendantsInstances={character}
	return params
end
-- The first wall to run on along `way`, through whatever is hung on it (three
-- things at most); nil when there is none, or its face there is not upright.
Move.THROUGH=3
local function wallAlong(character,from,way)
	local p=rays(character)
	local ignore={character}
	for _=0,Move.THROUGH do
		local hit=workspace:Raycast(from,way,p)
		if not hit then return nil end
		if hit.Instance:GetAttribute("NinjaWall")==true then
			return if Move.climbable(hit.Instance,hit.Normal) then hit else nil
		end
		table.insert(ignore,hit.Instance);p.FilterDescendantsInstances=ignore
	end
	return nil
end
-- The ray of a frame: the wall ahead at the chest, `up` studs over it (only
-- parts tagged NinjaWall, in the village).
local function look(character,root,direction,up,reach)
	local flat=Vector3.new(direction.X,0,direction.Z)
	if flat.Magnitude<.1 then return nil end
	local hit=wallAlong(character,root.Position+Vector3.new(0,up or 0,0),flat.Unit*(reach or Move.CLIMB_REACH))
	if not hit then return nil end
	return {normal=Vector3.new(hit.Normal.X,0,hit.Normal.Z).Unit,part=hit.Instance}
end
-- How far up the wall goes over `y` (its part's own top).
local function heightLeft(part,y)
	local s,cf=part.Size,part.CFrame
	local half=(math.abs(cf.RightVector.Y)*s.X+math.abs(cf.UpVector.Y)*s.Y+math.abs(cf.LookVector.Y)*s.Z)/2
	return part.Position.Y+half-y
end
-- A roof he can stand on just past the wall `normal` faces: true or false.
local function ledgeAhead(character,root,normal)
	local head=root.Position+Vector3.new(0,Move.HEAD+1.6,0)
	for _,far in {2.2,3.6,5} do
		local hit=workspace:Raycast(head-normal*far,Vector3.new(0,-Move.LEDGE-1.6,0),rays(character))
		if hit and hit.Normal.Y>.5 and hit.Instance.CanCollide then return true end
	end
	return false
end
-- What hangs over his head while he runs up, and the way round it: {out (past
-- its edge), top (its upper side there), low (its lowest under side on the
-- way: an eave comes down as it goes out)}, or nil (nothing there, or no way).
local function overhang(character,root,normal)
	local p=rays(character)
	local head=root.Position+Vector3.new(0,1.6,0)
	local over=workspace:Raycast(head+normal*.3,Vector3.new(0,Move.OVERHANG,0),p)
	if not (over and over.Instance.CanCollide) then return nil end
	-- outwards, looking up from well under it, to where nothing is over him
	local edge,low=nil,over.Position.Y
	for out=.75,Move.OVER_OUT,.75 do
		local hit=workspace:Raycast(head+normal*out-Vector3.new(0,Move.OVER_LOW,0),Vector3.new(0,Move.OVER_LOW+Move.OVERHANG+Move.OVER_HIGH,0),p)
		if not (hit and hit.Instance.CanCollide and hit.Position.Y-over.Position.Y<Move.OVER_HIGH) then edge=out;break end
		low=math.min(low,hit.Position.Y)
	end
	if not edge then return nil end
	-- its upper side, just inside that edge
	local above=Vector3.new(root.Position.X,over.Position.Y+Move.OVER_HIGH,root.Position.Z)+normal*(edge-1.1)
	local down=workspace:Raycast(above,Vector3.new(0,low-above.Y-1,0),p)
	if not (down and down.Instance.CanCollide and down.Normal.Y>.4) then return nil end
	local out=edge+1.4
	local under=math.min(root.Position.Y,low-Move.HEAD-.6)
	local side=workspace:Raycast(Vector3.new(root.Position.X,under,root.Position.Z),normal*(out+1),p)
	if side and side.Instance.CanCollide then return nil end
	return {out=out,top=down.Position.Y,low=under}
end

-- (23/12, the playtest, F196: running, a trunk stopped him dead, three seconds
-- against it, its crown over the screen) What is thin (a trunk, a post: both
-- sides of it free) is not run up from the ground: he goes round it, the stick
-- untouched. From a jump he still catches it.
Move.THIN=2.6              -- its sides are looked for this far beside him
Move.POST_REACH=3.4
-- (pure) His way round it: `dir` where he runs, `side` where he already is of
-- its middle (the studs to its right, < 0: to its left).
function Move.roundPost(dir,side)
	local right=dir:Cross(Vector3.yAxis)
	return (right*(if side<0 then -1 else 1)+dir*.3).Unit
end
local function postAhead(character,root,dir)
	local p=rays(character)
	local from=root.Position-Vector3.new(0,.6,0)
	local hit=workspace:Raycast(from,dir*Move.POST_REACH,p)
	if not hit or not hit.Instance.CanCollide or math.abs(hit.Normal.Y)>.4 then return nil end
	local right=dir:Cross(Vector3.yAxis)
	for _,s in {-1,1} do
		local there=workspace:Raycast(from+right*s*Move.THIN,dir*(Move.POST_REACH+2.4),p)
		if there and there.Instance.CanCollide then return nil end
	end
	-- a round trunk's face says which side of it he is on, a square one its middle
	local side=hit.Normal:Dot(right)
	if math.abs(side)<.05 then side=(root.Position-hit.Instance.Position):Dot(right) end
	return Move.roundPost(dir,side)
end

-- The wall beside him (left or right, at the chest), for the run along it.
local function beside(character,root,direction)
	local flat=Vector3.new(direction.X,0,direction.Z)
	if flat.Magnitude<.1 then return nil end
	flat=flat.Unit
	local right=flat:Cross(Vector3.yAxis)
	local best=nil
	for _,dir in {right,-right,(right+flat).Unit,(-right+flat).Unit} do
		local hit=wallAlong(character,root.Position,dir*Move.SIDE_REACH)
		if hit and (not best or hit.Distance<best.distance) then
			best={normal=Vector3.new(hit.Normal.X,0,hit.Normal.Z).Unit,part=hit.Instance,distance=hit.Distance,position=hit.Position}
		end
	end
	return best
end
-- The wall under his feet while he stands on it (a ray from the root back to it).
local function under(character,root,normal,reach)
	local hit=wallAlong(character,root.Position,-normal*reach)
	if not hit then return nil end
	return {normal=Vector3.new(hit.Normal.X,0,hit.Normal.Z).Unit,part=hit.Instance,position=hit.Position}
end

local function body()
	local character=Players.LocalPlayer.Character
	local hum=character and character:FindFirstChildOfClass("Humanoid")
	local root=character and character:FindFirstChild("HumanoidRootPart")
	return character,hum,root
end

-- The run latch (the touch RUN button, L3). Returns the new state.
function Move:toggleRun()
	self.runLatch=not self.runLatch;self.runMoved=false;self.restFor=0
	return self.runLatch
end

-- (25/12, seen in Studio on the first great leap: down at 116 studs a second he
-- went two studs into the ground, bounced off it, lost all his run and took a
-- quarter of a second to find it again) A fast fall is ended by us: the frame
-- before his feet would go through the ground they are set on it, his run kept.
Move.TOUCH=-36             -- falling faster than this (studs/s)
-- (pure) Whether the ground, `gap` studs under his soles, is met before the
-- next frame is over.
function Move.meets(vy,gap,dt)
	return vy<Move.TOUCH and gap<=-vy*math.clamp(dt,1/60,.1)*1.3+.15
end
local solesParams
-- What his soles can land on (what he passes through is no ground).
local function soles(character)
	if not solesParams then
		solesParams=RaycastParams.new();solesParams.FilterType=Enum.RaycastFilterType.Exclude
		pcall(function() solesParams.RespectCanCollide=true end)
	end
	solesParams.FilterDescendantsInstances={character}
	return solesParams
end
function Move.touchdown(character,hum,root,dt)
	local v=root.AssemblyLinearVelocity
	if v.Y>=Move.TOUCH then return false end
	local lift=hum.HipHeight+root.Size.Y/2
	local ahead=-v.Y*math.clamp(dt,1/60,.1)*1.3+.15
	local hit=workspace:Raycast(root.Position,Vector3.new(0,-lift-ahead,0),soles(character))
	if not hit or hit.Normal.Y<.6 or not Move.meets(v.Y,root.Position.Y-lift-hit.Position.Y,dt) then return false end
	root.CFrame=root.CFrame.Rotation+Vector3.new(root.Position.X,hit.Position.Y+lift,root.Position.Z)
	root.AssemblyLinearVelocity=Vector3.new(v.X,0,v.Z)
	pcall(function() hum:ChangeState(Enum.HumanoidStateType.Landed) end)
	return true
end
-- (25/12) Roblox's own jump (the key held, the body hops at every landing) is
-- off in the village: his jump, his great leap and the ones in the air are ours
-- (Move.launch). Given back when the walk stops (Move:rest).
function Move.ownJump(hum,own)
	pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Jumping,not own) end)
end
-- Off the ground (or off the air) at this velocity.
Move.LAUNCH=.12            -- the engine's jumping state is let in this long
function Move:launch(hum,root,velocity)
	self.launchedAt=os.clock()
	Move.ownJump(hum,false)
	pcall(function()
		hum.UseJumpPower=true;hum.JumpPower=math.max(0,velocity.Y)
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end)
	root.AssemblyLinearVelocity=velocity
end
-- (pure, 25/12) Seconds until he is `gap` studs lower, going up at `vy`; nil if
-- he never gets there (a roof higher than he jumps).
function Move.airTime(vy,gap,g)
	local k=vy*vy+2*g*gap
	return if k<0 then nil else (vy+math.sqrt(k))/g
end
-- Where this jump comes down: the seconds it has and how much lower it lands,
-- by the ground under him, then by the ground where that takes him. His figure
-- opens in time for it.
local function comesDown(character,hum,root,v)
	local g=workspace.Gravity
	if g<=0 then return nil,nil end
	local feet=root.Position.Y-hum.HipHeight-root.Size.Y/2
	local flat=Vector3.new(v.X,0,v.Z)
	local time,drop=nil,nil
	local from=root.Position
	for _=1,2 do
		local hit=workspace:Raycast(from,Vector3.new(0,-260,0),soles(character))
		local t=hit and Move.airTime(v.Y,feet-hit.Position.Y,g)
		if not t then break end
		time,drop=t,feet-hit.Position.Y
		from=root.Position+Vector3.new(0,math.max(0,v.Y)^2/(2*g)*.9,0)+flat*t
	end
	return time,drop
end
-- The figure his body makes in the air (Client/HubFlips), kept until he lands:
-- `kind` "bound" | "leap" | "kick", `m` {rise, drop, time}.
local okFlips,Flips=pcall(function() return require(script.Parent.HubFlips) end)
function Move:figure(kind,hum,root,m)
	if not okFlips then return end
	m=m or {};m.kind=kind
	local v=root.AssemblyLinearVelocity
	local flat=Vector3.new(v.X,0,v.Z)
	m.speed=m.speed or flat.Magnitude
	if not m.time then
		local ok,time,drop=pcall(comesDown,root.Parent,hum,root,v)
		if ok and time then m.time=math.clamp(time,.2,3);m.drop=drop end
	end
	-- the way he goes, seen from his own front (his stick: his body turns to it
	-- a moment later, so a sharp turn is a sideways figure, a way back a back turn)
	local way=Vector3.new(hum.MoveDirection.X,0,hum.MoveDirection.Z)
	if way.Magnitude>.1 then
		local l=root.CFrame:VectorToObjectSpace(way.Unit)
		m.forward,m.side=-l.Z,l.X
		-- (running straight, his turn of the last moments: he banks into it)
		if math.abs(m.side)<.3 and math.abs(self.turning or 0)>1.6 then m.side=math.clamp((self.turning or 0)/3,-1,1) end
	end
	local name,mirror=Flips.pick(m,self.figureLast,self.figureBefore,math.random())
	self.figureBefore=self.figureLast;self.figureLast=name
	self.fly={clip=Flips.LIST[name].clip,mirror=mirror,at=os.clock(),time=m.time,kind=kind,code=Flips.code(name,mirror)}
end
-- (pure) A move as it is sent (Server/Hub.readPose): "leap", "leap/3m",
-- "leap/3m/96" (its figure, and the flight in hundredths of a second).
function Move.told(name,fly,time)
	if not (fly and fly.code) then return name end
	time=time or fly.time
	if not time then return name.."/"..fly.code end
	return string.format("%s/%s/%d",name,fly.code,math.clamp(math.floor(time*100+.5),10,300))
end
-- The jump button pressed: in the air, once per jump, a ninja's second jump
-- (chakra under the feet); on a wall, the kick off it. On the ground it is
-- Client/HubLeap's: gathered while it is held (Move:step).
function Move:jump()
	local _,hum,root=body()
	if not hum or not root then return false end
	if Move.falling(self,os.clock()) or Move.stopped(self,Players.LocalPlayer:GetAttribute("NinjaIntro"),os.clock()) then return false end
	-- (25/12) one press, one jump: Roblox asks again every frame the key is held
	-- (held from the ground onto a wall, it kicked him off it at once)
	if self.pressing then return false end
	self.pressing=true;self.tapped=true
	-- on a wall: the kick off it (standing on it, running along it, up it)
	local wasStanding=self.stand~=nil
	local kick=Move.standKick(self,os.clock()) or Move.sideKick(self,os.clock()) or Move.kick(self,os.clock())
	if wasStanding then self:leaveWall(hum,root) end
	if kick then
		-- (19/12) a kick off the wall is a press: let go before the second jump
		self.released=false;self.jumpedAt=os.clock();self.groundAt=-1
		root.CFrame=CFrame.lookAt(root.Position,root.Position+Vector3.new(kick.X,0,kick.Z))
		self:launch(hum,root,kick)
		self:figure("kick",hum,root,{speed=Vector3.new(kick.X,0,kick.Z).Magnitude})
		return true
	end
	local state=hum:GetState()
	local air=state==Enum.HumanoidStateType.Freefall or state==Enum.HumanoidStateType.Jumping
	-- (25/12) just off an edge he ran over: still the jump from the ground
	if air and os.clock()-(self.groundAt or -1)<Move.COYOTE then return false end
	local what=Move.secondJump(self,os.clock(),air)
	if what=="now" then
		return self:bound(hum,root)
	elseif what=="queue" then
		return false
	end
	return false
end
-- (25/12) The jump from the ground, his feet pushing now (the key let go early,
-- Client/HubLeap « jump »): the key is up already, a second press is the second
-- jump.
function Move:hop(hum,root)
	local v=root.AssemblyLinearVelocity
	self.jumpedAt=os.clock();self.groundAt=-1;self.fly=nil
	self:launch(hum,root,Vector3.new(v.X,Move.JUMP,v.Z))
	return true
end
-- (19/12, François after the forest: « plus de double saut ni de salto en
-- balade »; seen in Studio, NATIVE_STUDIO: Roblox asks the jump again every
-- frame the key is held, so a first jump held a fifth of a second spent the
-- second one in the climb, unseen, and the real second press did nothing; a
-- quick double tap, under LEAP_AFTER, was dropped.) The second jump wants a
-- new press, the key let go in between (`released`, Move:step); a press too
-- early waits for LEAP_AFTER (`queued`). (pure) "now", "queue", or nil.
function Move.secondJump(m,now,air)
	if not air or m.leapUsed then return nil end
	if m.released==false then return nil end
	local since=now-(m.jumpedAt or 0)
	if since>Move.LEAP_AFTER then return "now" end
	m.queued=(m.jumpedAt or now)+Move.LEAP_AFTER
	return "queue"
end
-- The second jump: chakra under the feet, the bound.
function Move:bound(hum,root)
	self.leapUsed=true;self.queued=nil
	self.leapAt=os.clock()
	local v=root.AssemblyLinearVelocity
	self:launch(hum,root,Vector3.new(v.X,Move.LEAP,v.Z))
	self:figure("bound",hum,root)
	Move.show("bound",root.Parent)
	return true
end
-- The walk stops (a duel, a page over the village): Roblox's jump given back.
function Move:rest()
	local _,hum=body()
	if hum then Move.ownJump(hum,false) end
	local leap=self.leap
	if leap then leap.heldAt=nil;leap.gathering=nil;leap.target=nil;pcall(leap.showMark,leap,nil) end
	self.gather=nil
	if self.solid then pcall(self.solid.rest,self.solid) end
end
-- (25/12) the people who stand in the street stop him (Client/HubSolid); nil where
-- there is no village to read
function Move:crowd()
	if self.solidTried then return self.solid end
	self.solidTried=true
	pcall(function() self.solid=require(script.Parent.HubSolid).new() end)
	return self.solid
end

-- Off the wall he stood on: upright again, his own physics back.
function Move:leaveWall(hum,root)
	self.stand=nil
	pcall(function() hum.PlatformStand=false end)
	local look=Vector3.new(root.CFrame.LookVector.X,0,root.CFrame.LookVector.Z)
	if look.Magnitude<.2 then look=Vector3.new(root.CFrame.UpVector.X,0,root.CFrame.UpVector.Z) end
	if look.Magnitude<.1 then look=Vector3.new(0,0,-1) end
	root.CFrame=CFrame.lookAt(root.Position,root.Position+look.Unit)
end
-- One frame standing on the wall. Returns what happened ("stand", "top",
-- "foot", "lost", "spent") and the speed he walks it.
function Move:standFrame(character,hum,root,dt,busy)
	local st=self.stand
	local height=math.max(1.5,hum.HipHeight+root.Size.Y/2)
	local wall=under(character,root,st.normal,height+1.8)
	if not wall then self:leaveWall(hum,root);return "lost",0 end
	st.normal,st.part=wall.normal,wall.part
	local up=Move.wallAxes(wall.normal)
	rays(character) -- (what hangs on the wall no longer left out: the floor under it counts)
	local walk=if busy then Vector3.zero else Move.wallStick(hum.MoveDirection,wall.normal)
	local motion=walk*Move.STAND_SPEED
	local foot=wall.position+motion*dt
	if os.clock()-st.at>=Move.STAND_TIME*(st.scale or 1) then self:leaveWall(hum,root);return "spent",0 end
	-- down at the foot of the wall: back on the ground
	if walk:Dot(up)<-.3 then
		local floor=workspace:Raycast(foot+wall.normal*.6,Vector3.new(0,-2.4,0),params)
		if floor and floor.Normal.Y>.6 then
			self:leaveWall(hum,root)
			root.CFrame=CFrame.new(floor.Position+wall.normal*1.2+Vector3.yAxis*height)*root.CFrame.Rotation
			root.AssemblyLinearVelocity=Vector3.zero
			return "foot",0
		end
	end
	-- the top: over it onto the roof
	local top=foot.Y+heightLeft(wall.part,foot.Y)
	if foot.Y>top-.4 then
		self:leaveWall(hum,root)
		root.AssemblyLinearVelocity=-wall.normal*Move.MANTLE.X+Vector3.yAxis*Move.MANTLE.Y
		return "top",0
	end
	-- where he looks: where he walks; still, his last look
	if motion.Magnitude>1 then st.look=motion.Unit end
	local look=st.look-wall.normal*st.look:Dot(wall.normal)
	look=if look.Magnitude>.1 then look.Unit else up
	local at=foot+wall.normal*height
	pcall(function() hum.PlatformStand=true end)
	root.CFrame=CFrame.fromMatrix(at,look:Cross(wall.normal),wall.normal,-look)
	root.AssemblyLinearVelocity=Vector3.zero
	root.AssemblyAngularVelocity=Vector3.zero
	return "stand",motion.Magnitude
end

-- One frame of the walk. Returns the character's root (nil without a body)
-- (pure) His speed: walking, running on the ground, running in the air (the
-- leap carries further than the run on the ground).
function Move.speed(run,grounded)
	if not run then return Move.WALK end
	return if grounded then Move.RUN else Move.AIR_RUN
end

-- and whether the run latch just ended (the screen repaints its RUN button).
function Move:step(dt)
	local character,hum,root=body()
	if not hum or not root then return nil,false end
	-- (21/12) a new body: nothing of the old one's jump, wall or fall goes on
	if self.of~=character then
		self.of=character
		Move.landed(self);self.stand=nil;self.over=nil;self.leapAt=nil;self.kickedAt=-1;self.mantleAt=nil;self.lungeAt=nil;self.fallAt=nil;self.jumpedAt=nil;self.released=true
		self.fly=nil;self.free=nil;self.gather=nil;self.gatherAt=nil;self.tapped=nil;self.turning=0;self.wayBefore=nil
	end
	local crowd=self:crowd()
	if crowd then
		local ok,why=pcall(crowd.step,crowd,os.clock(),root.Position)
		if not ok then Move.broke("the people of the street",why) end
	end
	-- Shift held, or the run latched (L3, the touch RUN button) until he stops.
	-- (Latched standing still, it waits for him to move: the rest that ends
	-- it is the one after a run.)
	local ended=false
	if self.runLatch then
		if hum.MoveDirection.Magnitude>=.1 then self.runMoved=true;self.restFor=0
		elseif self.runMoved then self.restFor=(self.restFor or 0)+dt end
		if self.restFor>Move.REST then self.runLatch=false;self.runMoved=false;self.restFor=0;ended=true end
	end
	-- (23/12) CTRL too: the duel's run key works in the village as well
	local run=self.runLatch or UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift) or UIS:IsKeyDown(Enum.KeyCode.LeftControl)
	local state=hum:GetState()
	local grounded=state==Enum.HumanoidStateType.Running or state==Enum.HumanoidStateType.Landed or state==Enum.HumanoidStateType.RunningNoPhysics
	if not grounded and not (self.leap and self.leap.arc) and not self.climb and not self.side and not self.stand and not self.over then
		grounded=Move.touchdown(character,hum,root,dt)
	end
	hum.WalkSpeed=Move.speed(run,grounded)
	-- the bound of the second jump carries him further
	if self.leapAt and os.clock()-self.leapAt<Move.BOUND_TIME and hum.MoveDirection.Magnitude>.1 then hum.WalkSpeed=Move.AIR_RUN*Move.BOUND end
	-- (25/12) and the great leap (Client/HubLeap) at the speed it left with
	if self.free then
		if grounded and os.clock()-self.free.at>.2 then self.free=nil else hum.WalkSpeed=math.max(hum.WalkSpeed,self.free.speed) end
	end
	hum.UseJumpPower=true;hum.JumpPower=Move.JUMP
	if os.clock()-(self.launchedAt or -1)>Move.LAUNCH then Move.ownJump(hum,true) end
	-- (19/12, Server/Thieves.strike) robbed: thrown down, nothing to do until he is up
	if Move.robbed(self,character:GetAttribute("NinjaActSeq"),character:GetAttribute("NinjaAct")) then
		self.fallAt=os.clock()
		local from=character:GetAttribute("NinjaRobbedFrom")
		local away=if typeof(from)=="Vector3" then Vector3.new(root.Position.X-from.X,0,root.Position.Z-from.Z) else -root.CFrame.LookVector
		away=Vector3.new(away.X,0,away.Z)
		if away.Magnitude<.1 then away=Vector3.new(root.CFrame.LookVector.X,0,root.CFrame.LookVector.Z) end
		if away.Magnitude>.01 then away=away.Unit end
		if self.stand then self:leaveWall(hum,root) end
		self.climb=nil;self.side=nil;self.stand=nil;self.queued=nil;self.over=nil
		root.AssemblyLinearVelocity=away*Move.FALL_PUSH+Vector3.new(0,Move.FALL_UP,0)
		pcall(function() hum:ChangeState(Enum.HumanoidStateType.Freefall) end)
	end
	local robbed=Move.falling(self,os.clock())
	local stopped=Move.stopped(self,Players.LocalPlayer:GetAttribute("NinjaIntro"),os.clock())
	if stopped and not self.halted then
		-- (in the middle of a leap, up a giant's trunk: down, here)
		if self.stand then self:leaveWall(hum,root) end
		self.climb=nil;self.side=nil;self.stand=nil;self.queued=nil;self.over=nil;self.free=nil;self.gather=nil;self.gatherAt=nil
		if self.leap then self.leap.arc=nil end
		root.AssemblyLinearVelocity=Vector3.new(0,math.min(root.AssemblyLinearVelocity.Y,0),0)
	end
	self.halted=stopped
	local falling=stopped or robbed
	if falling then hum.WalkSpeed=0;hum.JumpPower=0 end
	if grounded and not self.climb and not self.stand and not self.over then Move.landed(self) end
	local share=tonumber(Players.LocalPlayer:GetAttribute("NinjaWallRun")) or 1
	local now=os.clock()
	if grounded and now-(self.launchedAt or -1)>Move.LAUNCH then self.groundAt=now end
	-- how fast he turns (radians a second, + to his right), smoothed
	do
		local v=root.AssemblyLinearVelocity
		local way=Vector3.new(v.X,0,v.Z)
		if way.Magnitude>6 then
			way=way.Unit
			local was=self.wayBefore
			local rate=if was and dt>0 then math.atan2(was:Cross(way).Y,was:Dot(way))/-dt else 0
			self.turning=(self.turning or 0)+(math.clamp(rate,-9,9)-(self.turning or 0))*math.clamp(dt*9,0,1)
			self.wayBefore=way
		else self.turning=(self.turning or 0)*math.exp(-dt*9);self.wayBefore=nil end
	end
	local what=nil
	local wallSpeed=nil
	local busy=self.fight and self.fight.busy and self.fight:busy()
	-- (19/12) the jump key held or let go: a second jump wants a new press
	-- (Move.secondJump); one pressed too early goes now (`queued`)
	local held=UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsGamepadButtonDown(Enum.UserInputType.Gamepad1,Enum.KeyCode.ButtonA)
	-- (the touch jump button: the Humanoid's Jump, which Roblox's controls hold true while it is pressed)
	if UIS:GetLastInputType()==Enum.UserInputType.Touch then held=held or hum.Jump end
	if UIS:GetFocusedTextBox() then held=false end
	if not held then self.released=true;self.pressing=false end
	if self.queued and now>=self.queued and not falling then
		if not grounded and not self.leapUsed then self:bound(hum,root) else self.queued=nil end
	end
	-- (19/12, passe 5, DEC-057, JOUEUR-007; 25/12: on the ground, running) the
	-- jump held: gathered, charged, let go: the jump, the flight onto the target,
	-- or the great leap (Client/HubLeap)
	local leap=if falling then nil else self:leaper()
	local flying=false
	if leap then
		-- (just off an edge, his feet are still his: Move.COYOTE)
		local feet=(grounded or (now-(self.groundAt or -1)<Move.COYOTE and not self.leapUsed)) and not self.climb and not self.side and not self.over and not self.stand
		local dashing=self.fight~=nil and self.fight.dashVelocity~=nil
		local ok,happened,value=pcall(leap.step,leap,dt,character,hum,root,{held=held,grounded=feet,now=now,
			move=hum.MoveDirection,speed=if hum.MoveDirection.Magnitude>.1 then hum.WalkSpeed else 0,gather=not dashing,dashing=dashing})
		if not ok then Move.broke("leap",happened);happened=nil end
		self.aimAt=if happened=="aim" then (self.aimAt or now) else nil
		if happened=="gather" then
			self.gather=value;self.gatherAt=self.gatherAt or now
		else
			-- (a tap shorter than a frame: the key was never seen down)
			if happened==nil and self.tapped and not held and feet and not dashing and not leap.arc and self.gather==nil then happened="jump" end
			self.gather=nil;self.gatherAt=nil
		end
		self.tapped=nil
		if happened=="jump" then
			self:hop(hum,root)
		elseif happened=="free" then
			self:launch(hum,root,value)
			self.jumpedAt=now;self.groundAt=-1
			self.free={at=now,speed=Vector3.new(value.X,0,value.Z).Magnitude}
			self:figure("leap",hum,root,leap.last)
			self.lungeAt,self.lungeTime=now,leap.last.time
			Move.show("launch",character,leap.last.charge or 1,value)
		elseif happened=="start" or happened=="fly" then
			flying=true
			if happened=="start" then
				self.lungeAt,self.lungeTime=now,value
				if self.stand then self:leaveWall(hum,root) end
				self.climb=nil;self.side=nil;self.stand=nil;self.over=nil;self.free=nil;self.groundAt=-1
				self:figure("leap",hum,root,leap.last)
				Move.show("launch",character,1,root.AssemblyLinearVelocity)
			end
		end
	end
	-- what everyone sees of it: the charge round his feet, his landing
	Move.show("charge",character,if self.gather and self.gather>0 then self.gather else nil)
	if grounded and self.airborne and not self.climb then
		local fall=-(self.fallV or 0)
		if self.fly and self.fly.kind=="leap" or fall>45 then Move.show("land",character,math.clamp(fall/120,.35,1)) end
		self.flown=true -- (his figure is over once his body has seen the landing)
	end
	self.airborne=not grounded
	if not grounded then self.fallV=root.AssemblyLinearVelocity.Y end
	if flying then
		-- carried on the arc: no wall to run on until he lands
	elseif falling then
		-- (19/12) down: no wall either
	elseif self.over then
		-- (23/12) round what hung over him: out, up, onto it
		local o=self.over
		if not o.path then
			o.path=Move.overPath(root.Position,o.normal,o.out,o.top,hum.HipHeight+root.Size.Y/2,o.low)
			hum:ChangeState(Enum.HumanoidStateType.Freefall)
		end
		local spot,way,done=Move.overAt(o.path,(now-o.at)*Move.OVER_SPEED)
		root.CFrame=CFrame.lookAt(spot,spot-o.normal)
		root.AssemblyLinearVelocity=way*(if done then 8 else Move.OVER_SPEED)
		root.AssemblyAngularVelocity=Vector3.zero
		if done then
			self.over=nil;self.climbUsed=false;self.sideUsed=false
			self.againUntil=now+Move.AGAIN
			self.mantleAt=now;what="top"
		end
	elseif self.stand then
		-- standing on the wall (27/11)
		local happened,speed=self:standFrame(character,hum,root,dt,busy)
		what=if happened=="top" then "top" else nil
		if happened=="top" then self.mantleAt=now end
		wallSpeed=speed
	elseif self.side then
		-- running along the wall (27/11)
		local wall=beside(character,root,self.side.along)
		local velocity,happened=Move.sideStep(self,now,{wall=wall})
		if velocity then
			root.AssemblyLinearVelocity=velocity
			-- kept off the wall at the same gap, facing the run
			local at=root.Position
			if wall then at=at+wall.normal*(Move.SIDE_GAP-wall.distance) end
			root.CFrame=CFrame.lookAt(at,at+self.side.along)
		elseif happened=="spent" and wall and hum.MoveDirection.Magnitude>.1 and hum.MoveDirection.Unit:Dot(-wall.normal)>=Move.STAND_INTO then
			Move.standStart(self,now,wall,share)
		end
	else
		-- the run up a wall
		local direction=if self.climb then -self.climb.normal else hum.MoveDirection
		local wall=look(character,root,direction)
		if run and grounded and not self.climb and not busy and hum.MoveDirection.Magnitude>.1 then
			local round=postAhead(character,root,Vector3.new(hum.MoveDirection.X,0,hum.MoveDirection.Z).Unit)
			if round then
				root.AssemblyLinearVelocity=round*hum.WalkSpeed+Vector3.new(0,root.AssemblyLinearVelocity.Y,0)
				wall=nil
			end
		end
		local near,ledge,over=nil,nil,nil
		if self.climb then
			if wall then
				over=overhang(character,root,self.climb.normal)
			else
				near=look(character,root,direction,Move.HEAD,Move.CLIMB_REACH+.8) or look(character,root,direction,Move.KNEES,Move.CLIMB_REACH+.8)
				ledge=ledgeAhead(character,root,self.climb.normal)
			end
		end
		local into=0
		if wall and hum.MoveDirection.Magnitude>.1 then into=hum.MoveDirection.Unit:Dot(-wall.normal) end
		local stickInto=into
		if self.climb then into=1 end
		local climbWall=self.climb
		local velocity
		velocity,what=Move.climbStep(self,now,{wall=wall,into=into,air=not grounded,run=run,scale=share*Move.breath(wall and wall.part),
			near=near,ledge=ledge,over=over,high=if wall then heightLeft(wall.part,root.Position.Y) else nil})
		if velocity then
			root.AssemblyLinearVelocity=velocity
			if what=="start" then
				root.CFrame=CFrame.lookAt(root.Position,root.Position-wall.normal)
				hum:ChangeState(Enum.HumanoidStateType.Freefall)
			end
		elseif what=="spent" and wall and climbWall and stickInto>=Move.STAND_INTO then
			-- the climb spent, the stick still into the wall: he stands on it
			Move.standStart(self,now,wall,share)
		elseif not what and not self.climb then
			-- beside a wall, moving along it: he runs on it
			local flat=Vector3.new(root.AssemblyLinearVelocity.X,0,root.AssemblyLinearVelocity.Z)
			local dir=if hum.MoveDirection.Magnitude>.1 then Vector3.new(hum.MoveDirection.X,0,hum.MoveDirection.Z).Unit else nil
			local side=dir and beside(character,root,dir)
			local first=side and Move.sideStart(self,now,{wall=side,dir=dir,speed=flat.Magnitude,air=not grounded,run=run,scale=share})
			if first then
				root.AssemblyLinearVelocity=first
				root.CFrame=CFrame.lookAt(root.Position,root.Position+self.side.along)
				hum:ChangeState(Enum.HumanoidStateType.Freefall)
			end
		end
		if what=="top" then self.mantleAt=now end
	end
	-- (23/11, step 5) the emote key, and the emote the server granted (his own
	-- character's NinjaPose / NinjaEmote, as everyone sees it)
	if not self.emoteBound then
		self.emoteBound=true
		UIS.InputBegan:Connect(function(input,processed)
			-- (only while he walks the village: the walk was stepped just now)
			if not processed and input.KeyCode==Move.EMOTE_KEY and os.clock()-(self.steppedAt or -10)<.5 then self:emote("equipped") end
		end)
	end
	self.steppedAt=os.clock()
	local seq=character:GetAttribute("NinjaPoseSeq")
	if seq~=self.seenSeq then
		self.seenSeq=seq
		if character:GetAttribute("NinjaPose")=="emote" then self.emoteClip,self.emoteAt=character:GetAttribute("NinjaEmote"),os.clock() end
	end
	self.climbing=self.climb~=nil or self.over~=nil
	-- (23/11, step 5) what the others need to pose him: his move, sent on change
	local pose=if self.climb or self.over then "climb" elseif self.stand then "wallstand"
		elseif self.side then (if self.side.side>0 then "siderunR" else "siderunL") else "none"
	-- (25/12) with the figure he makes (Client/HubFlips.code), and how long the
	-- flight lasts (hundredths of a second)
	local moment=true
	if self.lungeAt and self.lungeAt>(self.sentLunge or 0) then pose=Move.told("lunge",self.fly,self.lungeTime or .65);self.sentLunge=self.lungeAt
	elseif self.leapAt and self.leapAt>(self.sentLeap or 0) then pose=Move.told("leap",self.fly);self.sentLeap=self.leapAt
	elseif self.kickedAt and self.kickedAt>0 and self.kickedAt>(self.sentKick or 0) then pose=Move.told("kick",self.fly);self.sentKick=self.kickedAt
	elseif what=="top" then pose="vault"
	else
		moment=false
		if self.gather and self.gather>0 then pose="gather" end
	end
	if pose~=self.sentPose or moment then
		self.sentPose=pose
		local remote=self.poseRemote or game:GetService("ReplicatedStorage"):FindFirstChild("NinjaDuel") and game:GetService("ReplicatedStorage").NinjaDuel:FindFirstChild("HubPose")
		self.poseRemote=remote
		if remote then remote:FireServer(pose) end
	end
	-- (26/11, passe 3, DEC-055) his kit in the street: the keys, the slow of a
	-- blow, the dash (Client/HubFightClient)
	if not self.fight then
		local ok,Fight=pcall(require,script.Parent.HubFightClient)
		if ok then self.fight=Fight.new(self);self.fight.blocked=self.fightBlocked;self.fight:bind() end
	end
	local act,actAt=nil,nil
	if self.fight and not falling then
		local ok,a,at=pcall(self.fight.step,self.fight,dt,hum,root)
		if ok then act,actAt=a,at else Move.broke("fight",a) end
	end
	if robbed then
		local okR,Rules=pcall(function() return require(Shared.HubFight) end)
		act,actAt=okR and Rules.Falls and Rules.Falls.Robbed or nil,self.fallAt
	end
	-- the body, posed by the kit's clips (Client/HubBody); the other walkers too
	local poser=self:body()
	if poser then
		pcall(require(script.Parent.HubBody).poseOthers,poser.Authored,dt,root.Position)
		local v=root.AssemblyLinearVelocity
		local okP,why=pcall(poser.step,poser,character,hum,{now=os.clock(),dt=dt,speed=wallSpeed or Vector3.new(v.X,0,v.Z).Magnitude,vy=if self.stand then 0 else v.Y,
			grounded=(grounded and not self.climb and not self.side and not self.over) or self.stand~=nil,climbing=self.climbing,climbSpeed=Move.CLIMB,
			sideRun=self.side and self.side.side,sideSpeed=self.side and self.side.speed,onWall=self.stand~=nil,
			leapAt=self.leapAt,kickAt=if self.kickedAt and self.kickedAt>0 then self.kickedAt else nil,mantleAt=self.mantleAt,
			lungeAt=self.lungeAt,lungeTime=self.lungeTime,aimAt=self.aimAt,
			fly=self.fly,gather=self.gather,gatherAt=self.gatherAt,turning=self.turning,
			emote=self.emoteClip,emoteAt=self.emoteAt,act=act,actAt=actAt})
		if not okP then Move.broke("body",why) end
	end
	if self.flown then self.flown=nil;self.fly=nil end
	-- Fell out of the village (into the lake's floor, off the cliff): the gate.
	if root.Position.Y<HubMap.Origin.Y-40 then
		-- (26/11, DEC-054) out of the forest's ground: its far end, not the village
		local rel=root.Position-HubMap.Origin
		local spot=if HubMap.inForest and HubMap.inForest(rel) then HubMap.Spawns.forest else HubMap.Spawns.gate
		local at=HubMap.Origin+spot.at+Vector3.new(0,4,0)
		character:PivotTo(CFrame.lookAt(at,at+spot.face))
	end
	return root,ended
end

return Move
