-- The walker's body in Konoha, moving like a ninja (23/11, step 4, DEC-048;
-- François after step 3: « la course ninja, le double saut, le mur, ce n'est
-- pas du tout ninja feel », « tout doit être dans cet esprit »).
--
-- In the village only, Roblox's default walk is replaced by the kit's own
-- authored clips (Client/AuthoredMotion, the duel's: <kit>.Idle, Walk.F,
-- Run.F, Sprint, Jump.Air, AirJump, Land, and the ninja parkour authored once
-- on Lion, Parkour.Leap / Vault / LandRoll / LandHard), written on his own
-- avatar's R15 joints every frame after the Animator: nothing to publish.
--   * the gait follows the ground covered (the planted foot's share of the
--     clip's stride, as Client/KonohaFolkFX and the engine do): no glide;
--   * the run up a wall is the anime's: the body leans back off the wall, the
--     feet on it, the sprint's legs running up;
--   * the second jump plays the kit's AirJump, a kick off a wall the parkour
--     leap, the hop over a roof's edge the vault;
--   * a landing from high plays the roll (moving) or the hard landing (still).
-- An avatar that is not R15, or a kit without its clips, keeps Roblox's walk.
-- Client/HubMove (the body's movement) steps it with the frame's facts.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")

local Body={}
Body.__index=Body
Body.STRIDE=.7                 -- the planted foot's share of a clip's stride
Body.WALK_BELOW=20             -- world studs/s: under it the walk, then the run
Body.SPRINT_ABOVE=25           -- over it the sprint (HubMove.RUN is 30 on the ground)
Body.STILL=1.5                 -- under it he stands
Body.ROLL_FALL=62              -- landing faster than this down: the roll or the hard landing
Body.ROLL_MOVING=14            -- the roll when he still moves this fast, else the hard landing
Body.WALL_TILT=math.rad(70)    -- the body off the wall, the feet on it
Body.WALL_BACK=1.4             -- studs the tilted body is moved off the wall
Body.SIDE_LEAN=math.rad(38)    -- (27/11) running along a wall: the lean into it
Body.SIDE_SHIFT=.6             -- and the hips moved toward it (studs)
Body.BLEND=.12                 -- seconds to ease from one clip into the next
Body.VAULT=.35                 -- the hop over a roof's edge
Body.KICK=.45                  -- the leap after a kick off a wall
Body.LUNGE=.65                 -- (19/12) a chakra leap's flight, when it is not told (the others)
-- (25/12, François: « la fluidité des mouvements de jeu ») What his body does
-- on top of its clips, so that one move runs into the next:
--   * it leans into a turn, forward when it speeds up, back when it brakes;
--   * landing while he runs, the legs give under him and the run goes on (a
--     landing clip stopped the legs for a quarter of a second while the body
--     went on at full speed: he slid);
--   * gathering his leap, he runs on lower, a hand in a seal.
Body.TURN_LEAN=math.rad(4.2)   -- a radian a second of turn leans him this much, up to TURN_MOST
Body.TURN_MOST=math.rad(24)
Body.SPEED_LEAN=math.rad(.16)  -- a stud/s² of speeding up or braking, up to SPEED_MOST
Body.SPEED_MOST=math.rad(13)
Body.GIVE={fall=26,full=110,flex=math.rad(46),time=.3} -- the legs giving on a landing
Body.GATHER={flex=math.rad(24),pitch=math.rad(9),ease=.12}
Body.CLIP_ARMS={Right=true,RightElbow=true,RightWrist=true,Left=true,LeftElbow=true,LeftWrist=true}
local okFlips,Flips=pcall(function() return require(script.Parent.HubFlips) end)
local MOTOR={Right="RightShoulder",Left="LeftShoulder"}

-- (26/11, passe 2, DEC-054: François, « des animations faites pour le
-- déplacement dans le village à plusieurs étapes de notre avatar »; the
-- ANIMATEUR's three stages, tools/blender/p2_loco.py) How he moves grows with
-- his kit's mastery (the player attribute NinjaMastery, Server/Hub.badge): the
-- novice (arms everywhere, stiff, eyes on his feet) until his tree's second
-- tier (300, Masters.Need), trained until its third (800, DEC-039), then his
-- kit's own way. No kit yet (the forest, the gate): the novice.
Body.TRAINED=300
Body.OWN=800
function Body.stage(kit,mastery)
	if type(kit)~="string" then return "Novice" end
	local m=tonumber(mastery) or 0
	if m<Body.TRAINED then return "Novice" end
	if m<Body.OWN then return "Trained" end
	return nil
end
-- The clip a kit plays for a gait or a move ("Sprint", "AirJump", "Parkour.Leap"...):
-- his stage's (Novice.Walk.F, Trained.Sprint) when there is one; standing in
-- Konoha, his kit's way of standing (<kit>.Rest: Kakashi's book, Sasuke's
-- pockets) before its guard (`rest`: he has a kit); else the kit's own, else
-- Sasuke's (AuthoredMotion's donor for the shared ones).
-- (27/11, the OUTILLEUR's kit bench: Gaara's heavy in the street was
-- Sasuke's spinning kick) A kit without a clip of its own for a strike plays
-- its own nearest strike first; then its motion family's (Fighters[kit].Motion:
-- its clips, then its body, as the duel's engine draws it); Lion last.
Body.STRIKE_NEAR={Heavy={"Light3","Light2","Light1"},Light3={"Light2","Light1"},Light2={"Light1"},Air1={"Light1"},Light4={"Light1"},Light5={"Light2","Light1"}}
local okFighters,Fighters=pcall(function() return require(game:GetService("ReplicatedStorage").NinjaDuel.Fighters) end)
function Body.family(kit)
	local def=okFighters and Fighters and Fighters[tostring(kit)]
	local m=def and def.Motion
	local out={}
	for _,id in {m and m.clips,m and m.body} do
		if type(id)=="string" and id~=tostring(kit) and not table.find(out,id) then table.insert(out,id) end
	end
	return out
end
-- (27/11, François after playing: « la course de notre avatar est trop rapide
-- et pas assez ninja », his choice: « course ninja nette ») Before he masters
-- a kit, his run is a clean ninja run, leaning forward, the arms back, the
-- head up (the ANIMATEUR's tight ninja run, Lion's), not the novice's upright
-- flailing nor the trained athlete's pumping arms; the walk, the jumps and
-- the landings keep his stage.
Body.NINJA_RUN={["Run.F"]="Lion.Run.F",Sprint="Lion.Sprint"}
-- (21/12, François again: « mon avatar au début », after 19/12 « on a
-- toujours la position de Lee au début ») Standing still, a novice stands his
-- own way: the stage's Idle when the ANIMATEUR makes one, else its guard,
-- never his kit's (Lee's stance on the newcomer's kit).
Body.STAGE_STAND={Idle={"Idle","Guard"}}
function Body.clipName(Authored,kit,move,stage,rest)
	local ninja=stage and Body.NINJA_RUN[move]
	if ninja and Authored.has(ninja) then return ninja end
	if stage and Authored.has(stage.."."..move) then return stage.."."..move end
	if stage=="Novice" then
		for _,k in Body.STAGE_STAND[move] or {} do
			if Authored.has(stage.."."..k) then return stage.."."..k end
		end
	end
	if rest and move=="Idle" and Authored.has(tostring(kit)..".Rest") then return tostring(kit)..".Rest" end
	local own=tostring(kit).."."..move
	if Authored.has(own) then return own end
	for _,near in Body.STRIKE_NEAR[move] or {} do
		local name=tostring(kit).."."..near
		if Authored.has(name) then return name end
	end
	for _,id in Body.family(kit) do
		local name=id.."."..move
		if Authored.has(name) then return name end
	end
	local donor="Lion."..move
	if Authored.has(donor) then return donor end
	-- (the emotes are everyone's: "Emote.Wave")
	if Authored.has(move) then return move end
	return nil
end

function Body.new(Authored)
	return setmetatable({Authored=Authored,phase=0,airborne=false,lastVy=0,landing=nil,current=nil,from=nil,blendAt=-10,tilt=0},Body)
end

local WallRunFX=nil -- Client/WallRunFX, required on first use
local WaterRunFX=nil -- Client/WaterRunFX, the same
-- (27/11, passe commune 4: « le saut d'un mur à l'autre avec une vrille, une
-- réception en roulade ») the kick off a wall twists the body round in the
-- air (Parkour.WallSpin); a landing that soon after a kick is a roll
Body.ROLL_RATE=1.4 -- (25/12) the roll of a runner: .74 s of clip in .53 s, he covers 19 studs
Body.SPIN_ROLL=1.6 -- seconds after a kick a landing still rolls
Body.SPIN_FALL=8   -- and from this fall speed up

-- (pure) The frame's choice: {move = the clip's move, t = its time, tilt = 0..1}.
-- `f`: {now, dt, speed (horizontal, world studs/s), vy, grounded, climbing,
-- climbSpeed, leapAt, kickAt, mantleAt, kit}.
function Body.choose(b,f)
	local A=b.Authored
	local function len(move)
		local name=Body.clipName(A,f.kit,move,f.stage,f.rest)
		return name and A.length(name) or 0
	end
	-- the landing: a fall from high is a roll (still running) or a hard landing
	if f.grounded and b.airborne then
		local fall=-(b.lastVy or 0)
		-- (25/12) the figure he comes down from: each has its own way down
		local flown=b.flown
		b.flown=nil
		local leapt=f.lungeAt and f.now-f.lungeAt<(f.lungeTime or Body.LUNGE)+.3
		local kicked=f.kickAt and f.now-f.kickAt<Body.SPIN_ROLL and fall>=Body.SPIN_FALL
		if leapt or kicked or fall>=Body.ROLL_FALL then
			if f.speed<Body.ROLL_MOVING and not kicked then
				-- on the spot, a tree's top: a hand on the ground, side-on or crouched,
				-- as his figure ends; a plain fall: crouched, a hand down from very high
				local land=if not okFlips then nil elseif flown then Flips.landing(flown.clip)
					else Flips.LANDS[if fall>=Body.ROLL_FALL*1.6 then "Three" else "Squat"]
				b.landing=if land and len(land)>0 then {move=land,at=f.now,mirror=flown and flown.mirror} else {move="Parkour.LandHard",at=f.now}
			else
				-- (25/12) running: now a roll, now the legs only and the run goes on
				-- (always the same roll, it was the salto's fault again); from very
				-- high, the roll. The next leap already in his legs: no roll.
				b.rolls=(b.rolls or 0)+1
				if f.gather==nil and (kicked or fall>=Body.ROLL_FALL*1.9 or b.rolls%2==1) then 
					local roll=if okFlips and len(Flips.ROLL)>0 then Flips.ROLL else "Parkour.LandRoll"
					b.landing={move=roll,at=f.now,rate=Body.ROLL_RATE,roll=true,mirror=flown and flown.mirror}
				else b.give={at=f.now,k=1} end
			end
		elseif fall>=Body.GIVE.fall*.75 then
			if f.speed>=Body.ROLL_MOVING or f.gather~=nil then
				b.give={at=f.now,k=math.clamp((fall-Body.GIVE.fall*.5)/(Body.GIVE.full-Body.GIVE.fall*.5),.25,1)}
			else b.landing={move="Land",at=f.now,short=.22} end
		end
	end
	b.airborne=not f.grounded and not f.climbing
	if b.airborne then b.flown=f.fly end
	b.lastVy=f.vy
	if b.landing then
		local l=b.landing
		local rate=l.rate or 1
		local length=(l.short or len(l.move))/rate
		-- (25/12) a landing on the spot lets go the moment he runs off, or gathers again
		-- or strikes, guards, charges
		local acts=f.act=="Guard" or f.act=="Charge" or (f.act~=nil and f.actAt~=nil and f.actAt>=l.at)
		local gone=f.gather~=nil or acts or (not l.roll and f.speed>=Body.ROLL_MOVING and f.now-l.at>.06)
		if f.grounded and f.now-l.at<length and not gone then return {move=l.move,t=(f.now-l.at)*rate,tilt=0,mirror=l.mirror} end
		b.landing=nil
	end
	-- (26/11, passe 3, DEC-055) his kit in the street (Client/HubFightClient):
	-- the move plays through, over the walk; the guard is held on its pose
	if f.act=="Guard" and len("Guard")>0 and (f.actAt==nil or f.now-f.actAt<len("Guard")) then
		return {move="Guard",t=math.min(len("Guard")*.5,.25),tilt=0}
	end
	-- (19/12, passe 5) charging his chakra: the awakening's gathering, held
	if f.act=="Charge" then
		for _,move in {"Awaken","Guard"} do
			local l=len(move)
			if l>0 then return {move=move,t=l*Body.CHARGE_AT,tilt=0} end
		end
	end
	-- (19/12, passe 5) a technique of his kit: its clips one after the other
	if type(f.act)=="table" and f.actAt then
		local move,t=Body.sequence(len,f.act,f.now-f.actAt)
		if move then return {move=move,t=t,tilt=0} end
	elseif f.act and f.actAt and f.act~="Guard" and f.act~="Charge" then
		local length=len(f.act)
		if length>0 and f.now-f.actAt<length then return {move=f.act,t=f.now-f.actAt,tilt=0} end
	end
	-- up the wall: the ANIMATEUR's wall run (23/11, Parkour.WallRun: long
	-- strides in the air, knees high, arms pumping), the body off the wall;
	-- the sprint's legs for a kit without it
	if f.climbing then
		local stride=b.strideOf and b:strideOf("Sprint") or 7
		b.phase+=(f.dt or 0)*(f.climbSpeed or 38)/math.max(stride*Body.STRIDE,1)
		local move=if len("Parkour.WallRun")>0 then "Parkour.WallRun" else "Sprint"
		return {move=move,t=(b.phase%1)*len(move),tilt=1}
	end
	-- (27/11) along the wall: the sprint's strides, the body leaning into the
	-- wall (the ANIMATEUR's Parkour.WallRunSideR / L, tools/blender/p3_kits.py)
	if f.sideRun then
		local own=if f.sideRun>0 then "Parkour.WallRunSideR" else "Parkour.WallRunSideL"
		local move=if len(own)>0 then own else "Sprint"
		local stride=b.strideOf and b:strideOf(move) or 7
		b.phase+=(f.dt or 0)*(f.sideSpeed or 40)/math.max(stride*Body.STRIDE,1)
		return {move=move,t=(b.phase%1)*len(move),tilt=0,roll=if move=="Sprint" then f.sideRun else 0}
	end
	-- (19/12, passe 5, ANIMATEUR) the chakra leap held on the ground: sunk on bent
	-- knees, a hand in a seal, held on its last key until the release. (25/12)
	-- From the moment he presses; running, his legs run on, lower, his arms in it.
	local gatherAt=f.gatherAt or (f.grounded and f.aimAt) or nil
	if gatherAt and f.grounded then
		local l=len("Parkour.ChakraCrouch")
		if l>0 then
			local t=math.min(l*.999,(f.now-gatherAt)*1.7)
			if f.speed<Body.STILL then return {move="Parkour.ChakraCrouch",t=t,tilt=0} end
			local run=Body.gait(b,f,len)
			run.over={move="Parkour.ChakraCrouch",t=l*.999,joints=Body.CLIP_ARMS,k=math.clamp((f.now-gatherAt)/Body.GATHER.ease,0,1)}
			return run
		end
	end
	if f.mantleAt and f.now-f.mantleAt<Body.VAULT then return {move="Parkour.Vault",t=f.now-f.mantleAt,tilt=0} end
	-- (23/11, step 5) an emote in the street: played while he stands, once
	if f.emote and f.emoteAt and f.grounded and f.speed<Body.STILL then
		local length=len(f.emote)
		if length>0 and f.now-f.emoteAt<length then return {move=f.emote,t=f.now-f.emoteAt,tilt=0} end
	end
	if not f.grounded then
		-- (25/12) the figure of this flight (Client/HubFlips), whichever jump it is
		local fly=f.fly
		if fly and okFlips then
			local l=len(fly.clip)
			if l>0 then
				local clip=A.clip(Body.clipName(A,f.kit,fly.clip,f.stage,f.rest))
				local t=clip and Flips.clock(clip,f.now-fly.at,fly.time)
				if t then return {move=fly.clip,t=t,tilt=0,mirror=fly.mirror} end
			end
		end
		-- (19/12, passe 5, Client/HubLeap) the chakra leap: the parkour leap
		-- stretched over the flight, pushed off, tucked, reaching for the target
		if f.lungeAt and f.now-f.lungeAt<(f.lungeTime or Body.LUNGE) then
			local l=len("Parkour.Leap")
			if l>0 then return {move="Parkour.Leap",t=math.min(.999,(f.now-f.lungeAt)/(f.lungeTime or Body.LUNGE))*l,tilt=0} end
		end
		if f.kickAt then
			local spin=len("Parkour.WallSpin")
			if spin>0 and f.now-f.kickAt<spin then return {move="Parkour.WallSpin",t=f.now-f.kickAt,tilt=0} end
			if spin==0 and f.now-f.kickAt<Body.KICK then return {move="Parkour.Leap",t=f.now-f.kickAt,tilt=0} end
		end
		local air=len("AirJump")
		if f.leapAt and f.now-f.leapAt<math.max(air,.3) then return {move="AirJump",t=f.now-f.leapAt,tilt=0} end
		-- the jump's own clip, held at the height of the arc: rising early, falling late
		local u=math.clamp((56-(f.vy or 0))/140,0,1)
		return {move="Jump.Air",t=u*len("Jump.Air"),tilt=0}
	end
	if f.speed<Body.STILL then return {move="Idle",t=f.now,tilt=0} end
	return Body.gait(b,f,len)
end
-- (pure) The walk, the run or the sprint, its foot where the ground is.
function Body.gait(b,f,len)
	local move=if f.speed<Body.WALK_BELOW then "Walk.F" elseif f.speed<Body.SPRINT_ABOVE then "Run.F" else "Sprint"
	local stride=b.strideOf and b:strideOf(move) or 7
	b.phase+=(f.dt or 0)*f.speed/math.max(stride*Body.STRIDE,1)
	return {move=move,t=(b.phase%1)*len(move),tilt=0}
end
-- (pure, 25/12) What the frame adds to the clips: {roll (into the turn), pitch
-- (forward +), flex (the knees giving, radians)}, eased from one frame to the
-- next in `b`. `f.turning`: radians a second, + to his right.
function Body.sway(b,f)
	local dt=math.clamp(f.dt or 0,0,.1)
	local s=b.swaying
	if not s then s={roll=0,pitch=0,flex=0,speed=f.speed or 0,acc=0};b.swaying=s end
	local ground=f.grounded and not f.onWall and not f.climbing and not f.sideRun
	local acc=if dt>0 then ((f.speed or 0)-s.speed)/dt else 0
	s.speed=f.speed or 0
	s.acc+=(math.clamp(acc,-140,140)-s.acc)*math.clamp(dt*10,0,1)
	local fast=math.clamp((s.speed-8)/24,0,1)
	local roll=if ground then math.clamp((f.turning or 0)*Body.TURN_LEAN*fast,-Body.TURN_MOST,Body.TURN_MOST) else 0
	local pitch=if ground then math.clamp(s.acc*Body.SPEED_LEAN,-Body.SPEED_MOST,Body.SPEED_MOST) else 0
	local flex=0
	if f.gather and f.grounded and s.speed>=Body.STILL then
		flex=Body.GATHER.flex;pitch+=Body.GATHER.pitch
	end
	local ease=math.clamp(dt*11,0,1)
	s.roll+=(roll-s.roll)*ease;s.pitch+=(pitch-s.pitch)*ease
	s.flex+=(flex-s.flex)*math.clamp(dt*16,0,1)
	-- the landing: down fast, up slower
	local give=0
	if b.give then
		local u=(f.now-b.give.at)/Body.GIVE.time
		if u>=1 or not f.grounded then b.give=nil
		else
			local k=if u<.28 then math.sin(u/.28*math.pi/2) else (1-(u-.28)/.72)^2
			give=Body.GIVE.flex*b.give.k*k
		end
	end
	return {roll=s.roll,pitch=s.pitch+give*.35,flex=math.max(s.flex,give)}
end

-- (pure) A technique's clips (Shared/HubFight.techMoves: groups of moves):
-- the first group the kit has a clip of, played one after the other. The
-- move and its time `t` seconds in, or nil once played through.
Body.CHARGE_AT=.4
function Body.sequence(len,groups,t)
	for _,group in groups do
		local moves,total={},0
		for _,move in group do
			local l=len(move)
			if l>0 then table.insert(moves,{move,l});total+=l end
		end
		if #moves>0 then
			if t>=total then return nil,0 end
			for _,m in moves do
				if t<m[2] then return m[1],t end
				t-=m[2]
			end
			return nil,0
		end
	end
	return nil,0
end

-- A gait clip's stride (world studs: its meta, else 7).
function Body:strideOf(move)
	self.strides=self.strides or {}
	local key=tostring(self.kit)..tostring(self.walkStage)..move
	if self.strides[key] then return self.strides[key] end
	local name=Body.clipName(self.Authored,self.kit,move,self.walkStage,self.rest)
	local clip=name and self.Authored.clip(name)
	local stride=(clip and clip.meta and clip.meta.stride) or 7
	self.strides[key]=stride
	return stride
end

-- The pose of a choice, eased from the last one when the clip changed, the
-- wall's tilt on the root. Returns {joint=CFrame}.
function Body:pose(choice,now,sway)
	local name=Body.clipName(self.Authored,self.kit,choice.move,self.walkStage,self.rest)
	if not name then return nil end
	local pose=self.Authored.sample(name,choice.t)
	if not pose then return nil end
	if choice.mirror then pose=self.Authored.mirror(pose) end
	-- (25/12) a part of another clip over it (the seal of the leap on a run)
	local over=choice.over
	if over then
		local other=Body.clipName(self.Authored,self.kit,over.move,self.walkStage,self.rest)
		local arms=other and self.Authored.sample(other,over.t)
		for joint in arms and over.joints or {} do
			if arms[joint] then pose[joint]=if pose[joint] then pose[joint]:Lerp(arms[joint],over.k or 1) else arms[joint] end
		end
	end
	local key=if choice.mirror then name.."|m" else name
	if key~=self.current then
		self.from=self.last;self.blendAt=now;self.current=key
	end
	-- the tilt eases in and out with the clip
	local target=choice.tilt or 0
	local k=math.clamp((now-self.blendAt)/Body.BLEND,0,1)
	self.tilt=if target>0 then math.max(self.tilt*(1-k),target*k) else self.tilt*(1-k)
	if self.tilt>1e-3 and pose.Root then
		pose.Root=CFrame.new(0,0,Body.WALL_BACK*self.tilt)*CFrame.Angles(Body.WALL_TILT*self.tilt,0,0)*pose.Root
	end
	-- (27/11) running along a wall: leaning into it (+1: the wall on his right),
	-- eased in and out like the tilt
	local rollTo=choice.roll or 0
	self.roll=(self.roll or 0)+(rollTo-(self.roll or 0))*math.clamp(k*1.5,0,1)
	if math.abs(self.roll)>1e-3 and pose.Root then
		pose.Root=CFrame.new(Body.SIDE_SHIFT*self.roll,0,0)*CFrame.Angles(0,0,-Body.SIDE_LEAN*self.roll)*pose.Root
	end
	if self.from and k<1 then
		local out={}
		for joint,cf in pose do
			local a=self.from[joint]
			out[joint]=if a then a:Lerp(cf,k) else cf
		end
		pose=out
	end
	self.last=pose
	return if sway then Body.swayed(pose,sway) else pose
end
-- (pure, 25/12) The pose with the frame's sway: the knees bent the same on both
-- sides (the feet stay under the hips, the body comes down by what they give),
-- the lean about the feet, the head and the chest keeping some of the upright.
Body.LEG=2.15 -- studs from the hip to the sole
function Body.swayed(pose,sway)
	local flex,roll,pitch=sway.flex,sway.roll,sway.pitch
	if flex<1e-3 and math.abs(roll)<1e-3 and math.abs(pitch)<1e-3 then return pose end
	local out=table.clone(pose)
	if flex>=1e-3 then
		for _,side in {"Right","Left"} do
			out[side.."Hip"]=CFrame.Angles(flex,0,0)*(out[side.."Hip"] or CFrame.identity)
			out[side.."Knee"]=(out[side.."Knee"] or CFrame.identity)*CFrame.Angles(-2*flex,0,0)
			out[side.."Ankle"]=(out[side.."Ankle"] or CFrame.identity)*CFrame.Angles(flex,0,0)
		end
	end
	if out.Root then
		-- about the soles: the lean goes through the feet, not through the hips
		local foot=CFrame.new(0,-Body.LEG,0)
		out.Root=CFrame.new(0,-Body.LEG*(1-math.cos(flex)),0)*foot*CFrame.Angles(-pitch,0,-roll)*foot:Inverse()*out.Root
	end
	if out.Waist then out.Waist=CFrame.Angles(pitch*.25,0,roll*.35)*out.Waist end
	if out.Neck then out.Neck=CFrame.Angles(pitch*.4,0,roll*.45)*out.Neck end
	return out
end

-- ------------------------------------------------------------------ in the game
-- (23/11, François: « je ne vois pas la course ninja, le double saut, la
-- course sur les murs ») Roblox now joins a player's avatar with
-- AnimationConstraints, not Motor6Ds (seen on his own avatar in Studio: 15
-- AnimationConstraints, no Motor6D). Both carry the same Transform, written
-- the same way: a body with only the old joints found nothing to pose, and
-- Roblox's own walk showed.
function Body.joints(character)
	local j={}
	for _,d in character:GetDescendants() do
		if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then
			if not j[d.Name] or d:IsA("Motor6D") then j[d.Name]=d end
		end
	end
	return j
end
local joints=Body.joints

-- The joints of `character` looked for now, and again whenever one is added,
-- replaced or taken away.
function Body:watch(character)
	for _,c in self.watching or {} do pcall(function() c:Disconnect() end) end
	self.watching={}
	self.stale=true
	local function changed(d)
		if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then self.stale=true end
	end
	pcall(function()
		table.insert(self.watching,character.DescendantAdded:Connect(changed))
		table.insert(self.watching,character.DescendantRemoving:Connect(changed))
	end)
end

-- One frame: HubMove's facts. Remembers the pose; it is written on the joints
-- after the Animator (PreSimulation), so Roblox's walk never shows.
function Body:step(character,hum,f)
	if not character or not hum then self.pending=nil;return end
	if hum.RigType~=Enum.HumanoidRigType.R15 then self.pending=nil;return end
	if self.character~=character then
		self.character=character;self.strides=nil
		self:watch(character)
	end
	-- (21/12, François: « je perds les sauts types salto une fois le bandit
	-- vaincu ») His body is made anew after a duel, then grown and dressed: its
	-- joints come one by one and some are replaced. Only one was looked at to
	-- know whether to look again, so the hips' could stay unknown for good: the
	-- jump went up and the body did not turn over. Any joint that comes or goes
	-- has them all looked for again.
	if self.stale then self.stale=false;self.j=joints(character) end
	-- (26/11, passe 3, seen in the game: after the gate's card, his body walked
	-- Roblox's own walk again and his kit's blows did not show) A character
	-- taken while Roblox still built it had no joint yet: looked for again
	-- until there are some (and when one went with a rebuilt part).
	local any=next(self.j or {})
	if not any or not self.j[any].Parent then self.j=joints(character) end
	local kit=f.kit or (Players.LocalPlayer and Players.LocalPlayer:GetAttribute("NinjaKit"))
	-- his stage, from his real kit and its mastery (the others': crowdFacts)
	local mastery=f.mastery
	if mastery==nil and f.kit==nil and Players.LocalPlayer then mastery=Players.LocalPlayer:GetAttribute("NinjaMastery") end
	local stage=Body.stage(kit,mastery)
	-- (27/12: in a duel he stands in his guard, not the way he waits in the street)
	local rest=type(kit)=="string" and not f.fights
	if not (type(kit)=="string" and Body.clipName(self.Authored,kit,"Sprint")) then kit="Lion" end
	if kit~=self.kit or stage~=self.walkStage then self.kit=kit;self.walkStage=stage;self.strides=nil end
	self.rest=rest
	f.kit=kit;f.stage=stage;f.rest=rest
	local choice=Body.choose(self,f)
	-- (27/11, passe commune 4) the chakra rings and the dust of his steps on the wall
	local mode=if f.climbing then "climb" elseif f.sideRun then "side" elseif f.onWall then "stand" else nil
	if WallRunFX==nil then local ok,m=pcall(require,script.Parent.WallRunFX);WallRunFX=if ok then m else false end
	if WallRunFX then pcall(WallRunFX.step,character,mode,f.now) end
	-- (22/12) and the rings of his steps on the water
	if WaterRunFX==nil then local ok,m=pcall(require,script.Parent.WaterRunFX);WaterRunFX=if ok then m else false end
	if WaterRunFX then pcall(WaterRunFX.step,character,{now=f.now,grounded=f.grounded and not mode,speed=f.speed}) end
	-- (a blow, an emote, a figure in the air play as they are made)
	self.pending=self:pose(choice,f.now,Body.sway(self,f))
	self.pendingAt=f.now
	if not self.connection then
		local event=RunService.PreSimulation or RunService.Stepped
		self.connection=event:Connect(function() self:write() end)
	end
end
function Body:write()
	local pose=self.pending
	-- a pose a quarter of a second old: the walk is not stepped (a duel, a
	-- menu): the Animator has the body again
	if not pose or os.clock()-(self.pendingAt or 0)>.25 then return end
	for joint,cf in pose do
		local m=self.j and self.j[MOTOR[joint] or joint]
		if m and m.Parent then m.Transform=cf end
	end
end
function Body:stop()
	self.pending=nil
	if self.connection then self.connection:Disconnect();self.connection=nil end
end

-- ------------------------------------------------------------ the other walkers
-- (23/11, step 5, DEC-049) What this client writes on joints stays on this
-- client: so each screen poses every walker near it, his own way. Speed and
-- height come with his body's physics; the ground by a ray under him; the
-- wall, the bound, the kick and the hop by his character's NinjaPose /
-- NinjaPoseSeq (Server/Hub.pose, sent by his own HubMove).
Body.CROWD_RANGE=160
Body.crowd={} -- (emptied by `tidy`; weak, it forgot a walker's stride between two frames)
-- (27/12) The bodies something else draws on this screen: the two of the duel he looks at (Client/Onlooker).
Body.drawn={}
-- Those who fight in the street, both of them (Server/Onlookers names their way of fighting on them: NinjaFights).
function Body.fighters()
	local out={}
	local duels=workspace:FindFirstChild("NinjaDuels")
	for _,folder in duels and duels:GetChildren() or {} do
		for _,m in folder:GetChildren() do if m:IsA("Model") and m:GetAttribute("NinjaFights")~=nil then table.insert(out,m) end end
	end
	return out
end
-- (pure) a walker's frame from what this screen sees of him; `w` keeps what
-- the previous frames saw (the pose's sequence and when each move began).
function Body.crowdFacts(w,now,dt,velocity,grounded,pose,seq,kit,emote,mastery,act,actSeq,charging,figure,flight)
	if seq~=w.seq then
		w.seq=seq
		if pose=="leap" then w.leapAt=now elseif pose=="kick" then w.kickAt=now elseif pose=="vault" then w.mantleAt=now
		elseif pose=="lunge" then w.lungeAt=now
		elseif pose=="emote" then w.emoteAt=now end
		-- (25/12) the figure he makes, the same on every screen (Server/Hub.pose)
		if pose=="leap" or pose=="kick" or pose=="lunge" then
			local name,mirror=nil,false
			if okFlips then name,mirror=Flips.read(figure) end
			local time=if type(flight)=="number" then flight else nil
			w.lungeTime=if pose=="lunge" then time else nil
			w.fly=if name then {clip=Flips.LIST[name].clip,mirror=mirror,at=now,time=time} else nil
		end
	end
	if grounded and w.fly and now-w.fly.at>.15 then w.fly=nil end
	-- how he turns, from what this screen sees of him
	local flatV=Vector3.new(velocity.X,0,velocity.Z)
	if flatV.Magnitude>6 and dt and dt>0 then
		local way=flatV.Unit
		local rate=if w.way then math.atan2(w.way:Cross(way).Y,w.way:Dot(way))/-dt else 0
		w.turning=(w.turning or 0)+(math.clamp(rate,-9,9)-(w.turning or 0))*math.clamp(dt*9,0,1);w.way=way
	else w.turning=0;w.way=nil end
	if pose=="gather" then w.gatherAt=w.gatherAt or now else w.gatherAt=nil end
	-- (26/11, passe 3) his kit's move in the street (Server/HubFight: NinjaAct, NinjaActSeq)
	if actSeq~=w.actSeq then
		if w.actSeq~=nil and type(act)=="string" then w.act,w.actAt=act,now end
		w.actSeq=actSeq
	end
	local Rules=require(game:GetService("ReplicatedStorage").NinjaDuel.HubFight)
	local clip=w.act and (Rules.Moves[w.act] or {}).clip
	-- (19/12, Server/Thieves) robbed: thrown down and up again, as he sees it himself
	if w.act and Rules.Falls and Rules.Falls[w.act] then clip=Rules.Falls[w.act] end
	-- (19/12, passe 5) a technique of his kit: its clips' groups (Shared/HubFight.techMoves)
	local i=w.act and tonumber(string.match(w.act,"^Tech(%d)$"))
	if i and type(kit)=="string" then
		local ok,Fighters=pcall(function() return require(game:GetService("ReplicatedStorage").NinjaDuel.Fighters) end)
		local def=ok and Fighters[kit]
		local t=def and def.Techniques and def.Techniques[i]
		if t then clip=Rules.techMoves(t) end
	end
	if charging then clip="Charge" end
	local side=if pose=="siderunR" then 1 elseif pose=="siderunL" then -1 else nil
	return {now=now,dt=dt,speed=Vector3.new(velocity.X,0,velocity.Z).Magnitude,vy=velocity.Y,grounded=(grounded and pose~="climb" and side==nil) or pose=="wallstand",
		climbing=pose=="climb",climbSpeed=38,sideRun=side,sideSpeed=40,onWall=pose=="wallstand",leapAt=w.leapAt,kickAt=w.kickAt,mantleAt=w.mantleAt,lungeAt=w.lungeAt,lungeTime=w.lungeTime,kit=kit,mastery=mastery or 0,
		fly=w.fly,gather=if w.gatherAt then 1 else nil,gatherAt=w.gatherAt,turning=w.turning,
		emote=if pose=="emote" then emote else nil,emoteAt=w.emoteAt,act=clip,actAt=if clip and clip~="Charge" then w.actAt else nil}
end
local LeapFX=nil
function Body.look()
	if LeapFX==nil then local ok,m=pcall(function() return require(script.Parent.LeapFX) end);LeapFX=if ok then m else false end
	return LeapFX or nil
end
-- (27/12) The duels he is not told (another one is nearer, or it is too far): the two of them on their feet, in their guard. The
-- one who is nobody's (a master, a rogue) had no pose at all: he slid about, straight as a board. `mine`: the folder of his own.
local function poseFighters(Authored,dt,here,seen,mine)
	local now=os.clock()
	for _,model in Body.fighters() do
		if Body.drawn[model] or (mine~=nil and model.Parent==mine) then continue end
		local hum=model:FindFirstChildOfClass("Humanoid")
		local root=model:FindFirstChild("HumanoidRootPart")
		if not (hum and root and hum.Health>0) or (here and (root.Position-here).Magnitude>Body.CROWD_RANGE) then continue end
		seen[model]=true
		local w=Body.crowd[model]
		if not w then w={body=Body.new(Authored)};Body.crowd[model]=w end
		local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={model}
		local grounded=workspace:Raycast(root.Position,Vector3.new(0,-(hum.HipHeight+root.Size.Y/2+.6),0),params)~=nil
		local f=Body.crowdFacts(w,now,dt,root.AssemblyLinearVelocity,grounded,nil,nil,model:GetAttribute("NinjaFights"),nil,Body.OWN)
		f.fights=true
		pcall(w.body.step,w.body,model,hum,f)
	end
end
local function tidy(seen)
	for character,w in Body.crowd do
		if not seen[character] then w.body:stop();Body.crowd[character]=nil end
	end
end
-- He fights himself: the other duels he can see from his ring.
function Body.poseNear(Authored,dt,here,mine)
	local seen={}
	poseFighters(Authored,dt,here,seen,mine)
	tidy(seen)
end
function Body.poseOthers(Authored,dt,here)
	local me=Players.LocalPlayer
	local now=os.clock()
	local seen={}
	poseFighters(Authored,dt,here,seen,nil)
	for _,player in Players:GetPlayers() do
		if player==me then continue end
		local character=player.Character
		if character and (seen[character] or Body.drawn[character]) then continue end
		local hum=character and character:FindFirstChildOfClass("Humanoid")
		local root=character and character:FindFirstChild("HumanoidRootPart")
		if not (hum and root and hum.Health>0) or (here and (root.Position-here).Magnitude>Body.CROWD_RANGE) then continue end
		seen[character]=true
		local w=Body.crowd[character]
		if not w then w={body=Body.new(Authored)};Body.crowd[character]=w end
		local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={character}
		local grounded=workspace:Raycast(root.Position,Vector3.new(0,-(hum.HipHeight+root.Size.Y/2+.6),0),params)~=nil
		local kit=player:GetAttribute("NinjaKit")
		local f=Body.crowdFacts(w,now,dt,root.AssemblyLinearVelocity,grounded,character:GetAttribute("NinjaPose"),character:GetAttribute("NinjaPoseSeq"),if type(kit)=="string" then kit else nil,character:GetAttribute("NinjaEmote"),player:GetAttribute("NinjaMastery"),
			character:GetAttribute("NinjaAct"),character:GetAttribute("NinjaActSeq"),character:GetAttribute("NinjaCharging")==true,character:GetAttribute("NinjaFlip"),character:GetAttribute("NinjaFlight"))
		pcall(w.body.step,w.body,character,hum,f)
		-- (25/12) his leap's look (Client/LeapFX), as he sees it himself
		local pose,seq=character:GetAttribute("NinjaPose"),character:GetAttribute("NinjaPoseSeq")
		local show=Body.look()
		if show then
			pcall(show.charge,character,if pose=="gather" then math.clamp((now-(w.gatherAt or now))/.5,.05,1) else nil)
			if seq~=w.shownSeq then
				if w.shownSeq~=nil then
					if pose=="lunge" then pcall(show.launch,character,1) elseif pose=="leap" then pcall(show.bound,character) end
				end
				w.shownSeq=seq
			end
			if grounded and w.aloft and now-(w.lungeAt or -10)<3 then pcall(show.land,character,.5) end
			w.aloft=not grounded
		end
	end
	tidy(seen)
end

return Body
