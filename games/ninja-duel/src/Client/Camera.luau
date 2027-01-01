-- Duel camera. A locked third-person rig that keeps both fighters readable:
--  * it sits behind the player on the line to the opponent, a little over the
--    shoulder, and *orbits* (speed-limited) when the fighters swap sides, so a
--    Minato teleport behind the opponent turns the view around instead of
--    leaving the camera on the wrong side of the fight;
--  * distance and height grow with separation and vertical gap, so launchers,
--    chases and slams stay in frame;
--  * framing modes blend over several frames; impact shake and FOV kicks are
--    reserved for heavy moments.
local Camera={}; Camera.__index=Camera
local Config=require(game:GetService("ReplicatedStorage").NinjaDuel.Config)
local framing={
 -- (Fluidity pass, user reference 28/10) close behind the shoulder: the
 -- body fills the frame, every motion of it reads; the opponent ahead.
 Ground={distance=12.5,height=3.6,fov=64,lift=1.8,side=.55},
 -- (05/11, user on the pad: "on sent qu'elle bascule entre 2") The air,
 -- chase, slam and wall framings were 6 to 10 studs further and 8 to 14
 -- degrees wider than the ground one, and a string with a launcher went in,
 -- out and in again. Closer to the ground frame now (the gap and the height
 -- between the bodies still pull the lens back on their own), and every
 -- change of framing is eased over a third of a second (Camera:update).
 Launcher={distance=15.5,height=4,fov=68,lift=3.5,side=.5},
 Pursuit={distance=17,height=5,fov=70,lift=3,side=.5},
 AirCombo={distance=15.5,height=3.5,fov=68,lift=2.5,side=.5},
 Slam={distance=16.5,height=7.5,fov=70,lift=-1,side=.45},
 Wall={distance=17,height=6,fov=70,lift=3,side=.5},
}
local function mode(h,b)
 if h.attackName=="Slam" or b.attackName=="Slam" then return "Slam" end
 if h.state=="Pursuit" or b.state=="Pursuit" then return "Pursuit" end
 if h.wall or b.wall or h.reaction=="WallSplat" or b.reaction=="WallSplat" then return "Wall" end
 if h.reaction=="Launched" or b.reaction=="Launched" then return "Launcher" end
 -- Air combo framing is for fighting in the air, not for every jump: an
 -- ordinary ninja jump keeps the ground rig and its vertical tracking.
 local function airFight(x) return x.airborne and (x.attackName~=nil or x.reaction~=nil) end
 if airFight(h) or airFight(b) then return "AirCombo" end
 return "Ground"
end
local function wrap(angle)
 return (angle+math.pi)%(2*math.pi)-math.pi
end
-- What stops the lens (it never goes into these): the floor, the stadium
-- wall in every piece (the wall, its cap: a lens lifted over a fight along the
-- wall used to slip through the cap into the stands), anything marked as a
-- wall, and any very large part. Smaller fighting-space props fade instead.
-- (15/11, François: « il faudrait que la caméra s'adapte avec tous les
-- bâtiments ») In a duel fought in Konoha the village's houses, walls and
-- roofs stop the lens as the stadium's wall does: it comes in front of them
-- and swings along them (Camera:steerAroundWall) instead of sitting behind a
-- house. Smaller things (a crate, a lamp, a bench) fade, with their mesh.
-- (19/12) the props grew with the village (HubMap.Grow): so does the threshold
Camera.BUILDING=18*((function()
	local ok,HubMap=pcall(function() return require(game:GetService("ReplicatedStorage").NinjaDuel.HubMap) end)
	return if ok and type(HubMap)=="table" and HubMap.Grow then HubMap.Grow else 1
end)())
-- (26/11, passe 3) The dare's shot (an inspiration's line, the Ōtsutsuki's,
-- the bandit's): the lens this far in front of him, looking this high over
-- his root, so his bubble (the top of the screen) leaves his head clear.
Camera.DARE_REACH=9.2
Camera.DARE_LOOK=2.6
local hubFolder=nil
local function village(part)
	if not (hubFolder and hubFolder.Parent) then hubFolder=workspace:FindFirstChild("NinjaDuelHub") end
	return hubFolder~=nil and part:IsDescendantOf(hubFolder)
end
local function solid(part)
	return part.Name=="Training floor" or string.sub(part.Name,1,8)=="Boundary" or part:GetAttribute("NinjaWall")==true or part.Size.Magnitude>40
		or (part.CanCollide==true and part.Size.Magnitude>=Camera.BUILDING and village(part))
end
Camera.solid=solid
-- (08/11, F7 tool: the lens behind a field tree hid the player) A field tree
-- is an invisible box (World: cover, line of sight, breakable) carrying the
-- Blender tree. The lens's ray stops on the box, and fading the box alone
-- changed nothing on screen: an invisible part in the way fades what it
-- carries.
local dressOf=nil
local function fadeHit(part,faded)
	faded[part]=true
	if part.Transparency>=.95 and part.GetDescendants then
		for _,d in part:GetDescendants() do if d:IsA("BasePart") then faded[d]=true end end
	end
	-- (15/11) a village prop is an invisible box dressed by a mesh
	-- (Client/HubDress): the mesh fades with it
	if dressOf==nil then
		local ok,HubDress=pcall(function() return require(script.Parent.HubDress) end)
		dressOf=if ok and HubDress and HubDress.copiesOf then HubDress.copiesOf else false
	end
	local copies=dressOf and dressOf[part]
	if copies then for _,copy in copies do if copy.Parent then faded[copy]=true end end end
end
Camera.fadeHit=fadeHit
-- (pure) Whether the segment a→b crosses the box `size` at `cf`.
function Camera.segmentBox(a,b,cf,size)
	local la,lb=cf:PointToObjectSpace(a),cf:PointToObjectSpace(b)
	local d=lb-la
	local half=size/2
	local t0,t1=0,1
	for _,axis in {"X","Y","Z"} do
		local s,e,h=la[axis],d[axis],half[axis]
		if math.abs(e)<1e-6 then
			if s<-h or s>h then return false end
		else
			local u,v=(-h-s)/e,(h-s)/e
			if u>v then u,v=v,u end
			t0=math.max(t0,u);t1=math.min(t1,v)
			if t0>t1 then return false end
		end
	end
	return true
end
-- (27/11, OUTILLEUR passe 3: the lens inside a Plaza tree's trunk) A tree
-- drawn wider than its box (Client/HubDress.wide) fades when the lens's line
-- from `from` to `to` crosses what is drawn (its trunk a little slimmer than
-- its mesh's bounds: the roots and the first branches spread them).
Camera.WIDE_SHARE=Vector3.new(.7,1,.7)
-- (25/12, the profiler: 1.3 ms of every frame of a duel, every tree of the village
-- asked three times a frame where it stands) They do not move: read once, and only
-- the ones around the lens are looked at (`list` within WIDE_AROUND studs of `mid`,
-- read again when it has moved WIDE_MOVED away or when the list has grown).
Camera.WIDE_AROUND=70
Camera.WIDE_MOVED=14
local around={list=nil,n=0,at=nil,near={}}
function Camera.wideAround(list,mid)
	local a=around
	if a.list==list and a.n==#list and a.at and (a.at-mid).Magnitude<=Camera.WIDE_MOVED then return a.near end
	a.list,a.n,a.at=list,#list,mid
	table.clear(a.near)
	for _,w in list do
		if not w.at then w.at=w.copy.Position;w.half=w.copy.Size.Magnitude/2 end
		if (w.at-mid).Magnitude<=Camera.WIDE_AROUND+w.half then table.insert(a.near,w) end
	end
	return a.near
end
local dressed=nil
function Camera.fadeWide(from,to,faded)
	if dressed==nil then
		local ok,HubDress=pcall(function() return require(script.Parent.HubDress) end)
		dressed=if ok and HubDress then HubDress else false
	end
	local list=dressed and dressed.wide
	if not list or #list==0 then return 0 end
	local mid=(from+to)/2
	local reach=(to-from).Magnitude/2
	local n=0
	for _,w in Camera.wideAround(list,mid) do
		local copy=w.copy
		if (w.at-mid).Magnitude<=reach+w.half and copy.Parent and not faded[copy] then
			local size=copy.Size
			if Camera.segmentBox(from,to,copy.CFrame,if w.thin then size else size*Camera.WIDE_SHARE) then
				-- (27/11) a scaffold, a rope (HubDress.THIN): itself alone
				if w.thin or not w.box then faded[copy]=true else fadeHit(w.box,faded) end
				n+=1
			end
		end
	end
	return n
end
-- (26/11, passe 3, seen in the forest: the bandit's statue, hidden by its
-- client drawing (KonohaRogueFX), lay in the clearing during his duel) A part
-- someone else hid (LocalTransparencyModifier 1) is left alone by a lens: not
-- faded (.72 showed it), so never "restored" to 0 either. `faded`: the parts
-- in the way; `mine`: the ones this lens faded last time. (pure)
function Camera.keepHidden(faded,mine)
	local out={}
	for part in faded do
		if (mine and mine[part]) or part.LocalTransparencyModifier<.99 then out[part]=true end
	end
	return out
end
-- (23/12, DEV, the playtest: an ultimate filmed through a shoulder, a door, a
-- wall) An ultimate's shots are written for open ground (Shared/
-- UltimateScripts); in a street their lens could stand in a house or in a
-- body. KEEP_OFF: the nearest its lens comes to a body's middle.
Camera.KEEP_OFF=4.2
Camera.LAST_OFF=6 -- the last blow's, the closest look at the two of them there is
Camera.SHOT_TURNS={0,25,-25,50,-50,80,-80,120,-120}
-- (pure) `eye` pushed out of the bodies at `bodies` (their middles). `least`:
-- one distance for all, or a list of each one's.
function Camera.keepOff(eye,bodies,least)
	for i,p in bodies do
		local need=(if type(least)=="table" then least[i] else least) or Camera.KEEP_OFF
		local off=eye-p
		if off.Magnitude<need then
			eye=p+(if off.Magnitude>.05 then off.Unit else Vector3.new(0,.3,1).Unit)*need
		end
	end
	return eye
end
-- (27/12, the DESIGN's run: our own head over half of the bandit who speaks; the other's back over the whole screen under
-- « ROUND 2 ») A close shot stands between the two and films one of them. When they are nearer to each other than its lens is
-- far (nine studs in the forest, eight in a duel a blow has opened), the other one is in the way like a wall. (pure) The share
-- of the way along `reach` from `from` that is free of the body at `body`: BESIDE to either side of his middle, FRONT before
-- it; one within `near` of `from` is what is filmed.
Camera.BESIDE=2.6
Camera.FRONT=1.8
function Camera.past(from:Vector3,reach:Vector3,body:Vector3,near:number?):number
	local way=Vector3.new(reach.X,0,reach.Z)
	local to=Vector3.new(body.X-from.X,0,body.Z-from.Z)
	if way.Magnitude<.1 or to.Magnitude<=(near or 0) then return 1 end
	local along=to:Dot(way.Unit)
	if along<=0 or (to-way.Unit*along).Magnitude>=Camera.BESIDE then return 1 end
	local free=(along-Camera.FRONT)/way.Magnitude
	return if free>=.92 then 1 else math.max(0,free)
end
-- (23/12, the playtest, F225: the Ōtsutsuki's hair, then his back, over the whole
-- screen of an ultimate; F223: his horns in his own bubble) A body's size: how
-- far a lens keeps from its middle, how much taller than a fighter it stands.
Camera.STANDS=3.1 -- a fighter's hair over his root
function Camera.bodySize(model)
	local ok,cf,size=pcall(function() return model:GetBoundingBox() end)
	local root=model and model:FindFirstChild("HumanoidRootPart")
	if not (ok and cf and root) then return Camera.KEEP_OFF,0 end
	return Camera.sizeOf(size.X,size.Z,cf.Position.Y+size.Y/2-root.Position.Y)
end
-- (pure) from the box's width and depth, and its top over his root
function Camera.sizeOf(x,z,top)
	return math.clamp(math.max(x,z)/2+1.4,Camera.KEEP_OFF,6.4),math.clamp(top-Camera.STANDS,0,3)
end
-- A shot's lens with a clear line to what it films: turned about it (the same
-- turn for the whole shot: `turn`, nil on its first frame), then brought in
-- before what still stands in the way. `blocked(from, reach)` gives the share
-- of the way that is free (1: all of it). (pure) Returns the lens, the turn.
-- `beside(turned)`: the same of the bodies it must not look through (Camera.past), for a turn: `turned(v)` turns a way by it.
function Camera.clearShot(eye,at,blocked,turn,beside)
	local offset=eye-at
	local function free(deg)
		local spin=CFrame.Angles(0,math.rad(deg),0)
		local function way(v) return if deg==0 then v else spin:VectorToWorldSpace(v) end
		local reach=way(offset)
		local share=blocked(at,reach)
		return if beside then math.min(share,beside(way)) else share,reach
	end
	if turn==nil then
		local best=-1
		for _,deg in Camera.SHOT_TURNS do
			local share=free(deg)
			if share>=.92 then turn=deg;break end
			if share>best+.05 then best=share;turn=deg end
		end
	end
	local share,reach=free(turn or 0)
	if share<1 then
		local length=reach.Magnitude
		reach=reach.Unit*math.max(math.min(length,2.6),length*share-1.2)
	end
	return at+reach,turn or 0
end
-- (pure) The stands' lens: how far and how high, for a pair `gap` studs apart.
function Camera.stand(gap)
	return math.max(19,gap*.8+12),6+gap*.16
end
-- (27/11, passe 4) the heights a street duel's lens may rise to over a house
-- in its way (Camera:update)
Camera.CRANE={0,4,8}
-- (26/12, a first evening played blind, seen from straight above with a house in his
-- back) A lens that can swing along the house (locked, a pad's, a phone's) hardly
-- rises: the swing (steerAroundWall) finds the clear side. Over none of these is
-- there a clear way: it does not rise at all, and comes in instead.
Camera.CRANE_SWUNG={0,3}
-- (pure) How high a lens rises: the first step of `steps` that is `clear(step)`, else 0.
function Camera.rise(steps,clear)
	for _,k in steps do if clear(k) then return k end end
	return 0
end
-- (26/12, the same evening: a post of the street over his ninja; the lens jumped in
-- and out as they went by) Narrower than a body: what a line along `reach` meets at
-- `hit` leaves both sides of itself free, POST studs off. Such a thing never brings
-- the lens in; it swings a little (POST_TRIES, radians) when it stands there for good.
Camera.POST=1.4
Camera.POST_TRIES={.2,-.2,.34,-.34,.5,-.5}
function Camera.post(from,reach,hit,ray)
	local flat=Vector3.new(reach.X,0,reach.Z)
	if flat.Magnitude<1 then return false end
	local side=flat.Unit:Cross(Vector3.yAxis)*Camera.POST
	for _,k in {1,-1} do
		local beside=workspace:Raycast(from+side*k,reach,ray)
		if beside and math.abs(beside.Distance-hit.Distance)<5 then return false end
	end
	return true
end
-- What stops a line from `from` along `reach`, `hit` the first thing it meets: that,
-- or, past a post, the next solid; nil when nothing does. And the post looked past.
-- (A post so near the line's end that the lens would stand in it stops it.)
function Camera.stops(from,reach,hit,ray)
	if not hit or not Camera.post(from,reach,hit,ray) then return hit,nil end
	local skip=Camera.POST*2
	local left=reach.Magnitude-hit.Distance-skip
	if left<=.5 then return hit,nil end
	local behind=workspace:Raycast(hit.Position+reach.Unit*skip,reach.Unit*left,ray)
	if not behind or not solid(behind.Instance) then return nil,hit end
	return {Instance=behind.Instance,Position=behind.Position,Normal=behind.Normal,Distance=(behind.Position-from).Magnitude},hit
end
function Camera.new()
	-- (DEC-031, user 03/11: "on est sur du Storm total") Free by default:
	-- the mouse turns the lens, SHIFT locks on.
	local self=setmetatable({locked=false,look=Vector2.zero,yaw=0,pitch=.22,lastEpoch=-1,lastHealth=nil,lastEnemyHealth=nil,
		shakeUntil=0,shakeSize=0,fovKick=0,focus=nil,boomAngle=nil,distance=nil,rng=Random.new(),zoom=0,mode=nil},Camera)
 local UIS=game:GetService("UserInputService")
 -- Right mouse owns the heavy attack, so orbit and zoom are always live
 -- instead of needing a held modifier. Free-look only applies unlocked.
 UIS.InputChanged:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseMovement and not self.locked then
   self.yaw+=input.Delta.X*.004;self.pitch=math.clamp(self.pitch-input.Delta.Y*.003,.04,.9)
   if input.Delta.Magnitude>.5 then self.lastLookInput=os.clock() end
  elseif input.UserInputType==Enum.UserInputType.MouseWheel then
   self.zoom=math.clamp(self.zoom-input.Position.Z*1.4,-6,12)
  end
 end)
 return self
end
-- Locked, yaw is an offset from "behind the player"; unlocked it is an
-- absolute heading. Convert on toggle so the lens stays where it is instead of
-- swinging to world north (and dragging the movement axes with it).
function Camera:setLocked(locked)
 if locked==self.locked then return end
 if locked then self.yaw=0 else self.yaw=self.boomAngle or self.yaw end
 self.locked=locked
end
-- (23/12, the playtest: free lens, a whole duel of blows beside him, and
-- nothing ever says SHIFT locks on him) Two of his blows in the air one after
-- the other with the lens free: the quiet line names the key for a moment
-- (Client/UI), three times a duel at most.
Camera.LOCK_TIP={misses=2,gap=8,most=3,shown=3.5}
function Camera:missed(landed:boolean?,now:number)
	local T=Camera.LOCK_TIP
	if landed or self.locked then self.misses=0 return end
	self.misses=(self.misses or 0)+1
	if self.misses>=T.misses and (self.lockTold or 0)<T.most and now-(self.lockToldAt or -math.huge)>T.gap then
		self.misses=0;self.lockTold=(self.lockTold or 0)+1;self.lockToldAt=now
	end
end
function Camera:lockWord(now:number):boolean
	return not self.locked and self.lockToldAt~=nil and now-self.lockToldAt<Camera.LOCK_TIP.shown
end
-- Impact-driven impulse. Small events must not make the camera twitch: only a
-- finisher, launcher, parry, slam, teleport or big jutsu earns a reaction.
local IMPULSE={
 whiff={0,0},spent={0,0},seals={0,0},kunai={0,0},shuriken={0,0},stick={0,0},fade={0,0},cast={0,0},chase={.02,1.2},dodge={.01,.25},substitute={.02,.4},
 -- (FEEL 05/11) a landed light blow is felt in the lens too (was .02/.3).
 light={.05,.7},air={.055,.8},landing={.04,.6},block={.04,.6},quickstep={.015,.8},teleport={.03,2.2},mirage={0,0},burst={.02,1},
 -- (Stage 6) the ultimates and the awakenings' moments.
 jutsuclash={.26,3.2},conduct={.08,1},steam={.03,.8},puddle={0,0},sandmelt={0,0},
 ultimateStart={.08,2},ultimate={.12,1.2},ultimateTick={.05,.6},ultimateEnd={.3,3.2},ultimateMiss={0,0},tsukuyomi={.06,1.6},gate={.04,.8},reveal={0,0},
 launcher={.1,1.3},finisher={.13,1.6},parry={.14,1.7},jutsu={.15,1.8},fire={.32,3.2},
 slam={.26,2.6},wall={.14,1.1},wallbounce={.2,2.0},clash={.12,1.6},walltech={.02,.4},pin={.02,.25},ember={.02,.35},palm={.015,.2},palmburst={.06,.9},flow={.03,.6},awaken={.12,2.4},groundbounce={.18,1.8},worldbreak={.2,2.2},housebreak={.24,2.6},chidori={.1,2.2},afterimage={0,0},deflect={.01,.2},repel={.1,1.3},rotation={.04,.9},trigram={0,0},
}
-- (Stage 6) an ultimate takes the lens for its sequence (Server/Ultimates:
-- the "ultimate" contact carries kind, time, and the frame of the catch).
-- (Redone 02/11) Each sequence is filmed from its own shot list
-- (Shared/UltimateScripts: cuts, framings that follow a body, the fov of
-- each shot) instead of one orbit for all; it hands back where it stops.
local Scripts=require(game:GetService("ReplicatedStorage").NinjaDuel.UltimateScripts)
local CINEMA={
	clones={dist=14,height=4,rate=.5,fov=58},lion={dist=16,height=1.5,rate=.7,fov=62,follow=true},pyramid={dist=22,height=12,rate=.25,fov=60},
	lotus={dist=16,height=1.5,rate=.9,fov=62,follow=true},palms={dist=9,height=2.2,rate=.35,fov=48},tsukuyomi={dist=8,height=2,rate=.12,fov=42},
	flash={dist=15,height=5,rate=1.1,fov=60},raikiri={dist=15,height=3,rate=.35,fov=54},
}
Camera.CINEMA=CINEMA
function Camera:cinema(impact,now)
	local look=CINEMA[impact and impact.kind or ""] or CINEMA.clones
	local frame=nil
	if impact and impact.origin and impact.line and Scripts.KINDS[impact.kind or ""] then frame=Scripts.frame(impact.origin,impact.line) end
	self.cinematic={from=now,untilT=now+((impact and impact.time) or 3.4),look=look,sign=if math.random()<.5 then 1 else -1,
		kind=impact and impact.kind,frame=frame,owner=impact and impact.owner,victim=impact and impact.victim}
end
function Camera:impulse(style,role,impact)
	if style=="ultimate" then self:cinema(impact,os.clock())
	elseif (style=="ultimateEnd" or style=="ultimateMiss") and self.cinematic then self.cinematic.untilT=math.min(self.cinematic.untilT,os.clock()+.3) end
	local spec=IMPULSE[style] or IMPULSE.light
	if not spec or (spec[1]<=0 and spec[2]<=0) then return end
	local weight=if role=="victim" then 1.25 elseif role=="neutral" then .6 else .85
	-- (B1 lot 3) effects LOW: a calmer lens (a little shake, a small kick).
	if self.calm then weight*=.4 end
	local now=os.clock()
	self.shakeSize=math.max(self.shakeSize or 0,spec[1]*weight)
	self.fovKick=math.max(self.fovKick or 0,spec[2]*weight)
	self.shakeUntil=math.max(self.shakeUntil or 0,now+(if style=="slam" or style=="fire" then .18 else .07))
	-- A decisive blow gets a beat of space: the lens eases back, then settles.
	local SETTLE={finisher=1.6,launcher=1.2,slam=2.4,wallbounce=2.4,wall=1.4,clash=1.4,repel=1.8,parry=1.4,fire=2}
	if SETTLE[style] then self.settleSize=math.max(if now<(self.settleUntil or 0) then self.settleSize or 0 else 0,SETTLE[style]);self.settleUntil=now+.75 end
end
-- (25/12, François: « je ne vois pas du tout la différence » between the two rhythms;
-- measured: a light blow turned the lens by nothing and opened it by a fifth of a degree, the
-- kick being filtered by the follow) The lens answers each blow of a string, on top of the
-- follow like the shake, so it comes on the very frame: it goes in, it leans to the side of
-- the arm that struck (one side, then the other), it closes in, and it springs back. Each
-- blow more than the one before; the last one holds as long as the bodies do.
--   push   studs toward them (away when he is the one struck); roll, fov  degrees
Camera.BEATS={
	{push=.5,roll=.8,fov=1.6,time=.2,hold=.03},
	{push=.8,roll=1.25,fov=2.6,time=.22,hold=.045},
	{push=1.15,roll=1.8,fov=3.8,time=.25,hold=.06},
	last={push=2.3,roll=2.6,fov=8.5,time=.5,hold=.13},
}
Camera.DRAW={push=-.9,fov=-2.4,over=.12}   -- before the last one: back, and wider
-- (pure) What is left of a beat `t` seconds after its blow: 1, held, then back with a rebound.
function Camera.beat(spec,t)
	if t<0 then return 0 end
	if t<=spec.hold then return 1 end
	local u=(t-spec.hold)/spec.time
	if u>=1 then return 0 end
	return (1-u)^2*math.cos(u*math.pi*.9)
end
-- (pure) How far the lens has drawn back `t` seconds into a wind-up that lands at `contact`;
-- a blow that meets nobody lets it come back in `over`.
function Camera.draw(t,contact)
	if t<0 then return 0 end
	if t<=contact then local u=t/contact;return u*u*(3-2*u) end
	return math.max(0,1-(t-contact)/Camera.DRAW.over)
end
function Camera:strike(step,struck,now)
	local spec=Camera.BEATS[step or 1] or Camera.BEATS[1]
	self.beatSide=-(self.beatSide or 1)
	self.beatNow={spec=spec,at=now,side=self.beatSide,way=if struck then -1 else 1,share=if self.calm then .3 elseif struck then .7 else 1}
	self.drawNow=nil
end
function Camera:windup(at,contact)
	if self.calm then return end
	self.drawNow={at=at,contact=contact}
end
-- What the lens adds to its follow now: studs in, degrees of roll, degrees of field.
function Camera:beating(now)
	local push,roll,fov=0,0,0
	local d=self.drawNow
	if d then
		local k=Camera.draw(now-d.at,d.contact)
		if k<=0 and now-d.at>d.contact then self.drawNow=nil end
		push+=Camera.DRAW.push*k;fov+=Camera.DRAW.fov*k
	end
	local b=self.beatNow
	if b then
		local k=Camera.beat(b.spec,now-b.at)*b.share
		if now-b.at>b.spec.hold+b.spec.time then self.beatNow=nil end
		push+=b.spec.push*k*b.way;fov+=b.spec.fov*k;roll+=if self.calm then 0 else b.spec.roll*k*b.side
	end
	return push,roll,fov
end
function Camera:mouse(data)
	local UIS=game:GetService("UserInputService")
	-- (Audit 04/11) watching a match: the cursor stays free for SKIP.
	local free=data~=nil and data.phase=="Duel" and not self.locked and not data.gamepad and not data.touch and not self.menuOpen and not data.spectate
	local want=if free then Enum.MouseBehavior.LockCenter else Enum.MouseBehavior.Default
	if UIS.MouseBehavior~=want then UIS.MouseBehavior=want end
end
-- (B1) The player's own body fades when the lens comes close to his head (a
-- wall behind him): see-through from 5.5 studs, at most 0.85. Only parts no
-- one else hid (an effect's hidden part stays at 1), and only parts it faded
-- itself are given back. The part list is kept per character.
local partsOf=setmetatable({},{__mode="k"})
function Camera:fadeSelf(character,lens,at)
	local amount=0
	if character and lens and at then
		amount=math.clamp((5.5-(lens-(at+Vector3.new(0,1.5,0))).Magnitude)/2.2,0,.85)
	end
	self.selfFaded=self:fadeBody(self.selfFaded,character,amount)
end
-- (23/12, the playtest F67: « les cheveux de l'adversaire remplissent l'écran »)
-- The opponent passing against the lens clears too, whatever the lens does:
-- how much, from the nearest point of him, his knees to the top of his hair.
-- Pure.
function Camera.foeClear(lens,at)
	local near=Vector3.new(at.X,math.clamp(lens.Y,at.Y-1.5,at.Y+2.4),at.Z)
	return math.clamp((4.8-(lens-near).Magnitude)/2,0,.85)
end
function Camera:fadeBody(faded,character,amount)
	if amount<=.01 then
		if faded then
			for part,value in faded do if part.Parent and math.abs(part.LocalTransparencyModifier-value)<1e-3 then part.LocalTransparencyModifier=0 end end
		end
		return nil
	end
	local parts=partsOf[character]
	if not parts or #parts==0 or not parts[1].Parent then
		parts={}
		local ok,list=pcall(function() return character:GetDescendants() end)
		for _,d in if ok then list else {} do if d:IsA("BasePart") and d.Name~="HumanoidRootPart" then table.insert(parts,d) end end
		partsOf[character]=parts
	end
	faded=faded or {}
	for _,part in parts do
		local now=part.LocalTransparencyModifier
		if now<.99 and (faded[part]==nil and now<.01 or faded[part]~=nil) then part.LocalTransparencyModifier=amount;faded[part]=amount end
	end
	return faded
end
-- (FEEL 05/11) How much to tilt the lens up (radians) and widen it (degrees)
-- so `top` (the higher body's head) is inside the frame without pushing
-- `bottom` (the player's feet) out of it. A margin of 5 degrees inside the
-- vertical field of view. Pure: Camera.spec checks it.
function Camera.keepInFrame(cf,fov,top,bottom)
	local half=math.rad(fov*.5)-math.rad(5)
	local function pitchOf(p)
		local v=cf:PointToObjectSpace(p)
		return math.atan2(v.Y,math.max(-v.Z,.1))
	end
	local need=pitchOf(top)-half
	if need<=0 then return 0,0 end
	-- Room under the feet before they leave the bottom edge.
	local room=math.max(0,pitchOf(bottom)+half)
	local tilt=math.min(need,room,.6)
	local widen=math.min(math.deg(need-tilt)*2,16)
	return tilt,widen
end
-- (23/12, seen in the estate's yard: he hung just over the player's head and
-- the top of the frame cut his) How much a mouse's free lens keeps the higher
-- body in frame too: 1 while he is before it, 0 past 60 degrees. A tilt turns
-- nothing the body follows. Pure.
function Camera.before(cf,target)
	local look=Vector3.new(cf.LookVector.X,0,cf.LookVector.Z)
	local to=Vector3.new(target.X-cf.Position.X,0,target.Z-cf.Position.Z)
	if look.Magnitude<.05 or to.Magnitude<.05 then return 0 end
	return math.clamp((look.Unit:Dot(to.Unit)-.5)/.35,0,1)
end
-- (FEEL 05/11, AVANT defect 1) The lens squeezed by a solid (the stadium
-- wall, the floor) looks for the nearest clear heading around the player:
-- tries half a radian, then one, then one and a half, on both sides, and
-- prefers what is closest to the swing it already has. Back at zero once the
-- plain heading has been clear for 0.6 s. Only solids count: props fade.
local WALL_TRIES={0,.5,-.5,1,-1,1.5,-1.5}
-- (26/12) `body`: a post stands between the lens and him (his place): once it has for
-- a fifth of a second, a small swing that shows him and leaves the pair's line clear.
function Camera:steerAroundWall(focus,distance,height,squeeze,ray,dt,clock,body)
	local base=self.baseAngle
	if not base or not distance then return end
	local current=self.wallGoal or 0
	local function spotAt(off)
		local angle=base+off
		return focus+Vector3.new(math.sin(angle),0,math.cos(angle))*distance+Vector3.new(0,height,0)
	end
	local function clear(off)
		local reach=spotAt(off)-focus
		local hit=workspace:Raycast(focus,reach,ray)
		return not (hit and solid(hit.Instance) and hit.Distance<reach.Magnitude*.75)
	end
	-- nothing at all before the lens, from the pair's middle nor from him
	local function open(off)
		local spot=spotAt(off)
		for _,from in {focus,(self.postBody or focus)+Vector3.new(0,1,0)} do
			local hit=workspace:Raycast(from,spot-from,ray)
			if hit and solid(hit.Instance) then return false end
		end
		return true
	end
	if body then self.postBody=body;self.postSince=self.postSince or clock else self.postSince=nil end
	if squeeze>.3 then
		self.wallClearSince=nil
		local best,score=nil,math.huge
		for _,step in WALL_TRIES do
			local off=current+step
			if math.abs(off)<=1.6 and clear(off) then
				local s=math.abs(step)+.25*math.abs(off)
				if s<score then best,score=off,s end
			end
		end
		if best then self.wallGoal=best end
	elseif self.postSince and clock-self.postSince>.2 then
		self.wallClearSince=nil
		if current==0 or not open(current) then
			for _,step in Camera.POST_TRIES do
				if open(current+step) and math.abs(current+step)<=1.6 then self.wallGoal=current+step;break end
			end
		end
	elseif current~=0 then
		if clear(0) and (not self.postBody or open(0)) then
			self.wallClearSince=self.wallClearSince or clock
			if clock-self.wallClearSince>.6 then self.wallGoal=0;self.wallClearSince=nil;self.postBody=nil end
		else
			self.wallClearSince=nil
		end
	end
	local goal=self.wallGoal or 0
	local yaw=self.wallYaw or 0
	yaw+=(goal-yaw)*(1-math.exp(-dt*4))
	self.wallYaw=if math.abs(yaw)<1e-3 and goal==0 then nil else yaw
end
-- (FEEL 05/11, AVANT defect 5) The bushes along the wall and the field
-- trees' crowns are decor: no collision, no query (World/ArenaMeshes), so
-- the lens never faded them and a body that ran into one vanished inside it
-- (Studio, take 1: both fighters in a bush at the wall). Pieces close to a
-- fighter, or across the line from the lens to the player, fade; the list is
-- read once per arena.
local DECOR_FADE=.7
function Camera:fadeDecor(folder,a,target,lens,clock)
	local yard=folder and folder:FindFirstChild("Courtyard")
	local list=self.decorList
	if yard~=self.decorYard then
		-- (QA 12/11) A stadium still arriving (Server/Stage) is read once
		-- it is whole, not half.
		if yard and yard:GetAttribute("Building") then return end
		list={}
		if yard then
			local center=nil
			for _,d in yard:GetDescendants() do
				if d:IsA("BasePart") and (string.sub(d.Name,1,5)=="Bush_" or string.sub(d.Name,1,5)=="Tree_") then
					table.insert(list,{part=d,center=d.Position,radius=math.max(d.Size.X,d.Size.Z)*.5,top=d.Position.Y+d.Size.Y*.5,bottom=d.Position.Y-d.Size.Y*.5})
				end
				if d.Name=="Training floor" then center=d.Position end
			end
			-- The forest beyond the wall stays as it is.
			if center then
				for i=#list,1,-1 do
					local flat=Vector3.new(list[i].center.X-center.X,0,list[i].center.Z-center.Z)
					if flat.Magnitude>(150) then table.remove(list,i) end
				end
			end
		end
		self.decorYard=yard;self.decorList=list
	end
	if not list or #list==0 then return end
	-- Ten times a second is enough for decor.
	if clock<(self.decorNext or 0) then return end
	self.decorNext=clock+.1
	local faded=self.decorFaded or {}
	local now={}
	local function near(item,p)
		local flat=Vector3.new(p.X-item.center.X,0,p.Z-item.center.Z).Magnitude
		return flat<item.radius+2.5 and p.Y-3<item.top
	end
	-- (08/11, F7 tool) Across the line over the piece's whole height, not
	-- near its centre: a trunk's centre stands 7 to 9 studs up, and a line at
	-- body height through the trunk passed "too far" from it - the trunk hid
	-- the player and stayed opaque.
	local function across(item)
		if not lens then return false end
		local seg=a-lens
		if seg.Magnitude<.1 then return false end
		local flat=Vector3.new(seg.X,0,seg.Z)
		local len2=flat:Dot(flat)
		local t=if len2>1e-4 then math.clamp(Vector3.new(item.center.X-lens.X,0,item.center.Z-lens.Z):Dot(flat)/len2,0,1) else 0
		local p=lens+seg*t
		return Vector3.new(p.X-item.center.X,0,p.Z-item.center.Z).Magnitude<item.radius*.9 and p.Y>item.bottom-1 and p.Y<item.top+1
	end
	for _,item in list do
		local part=item.part
		if part.Parent and (near(item,a) or (target and near(item,target)) or across(item)) then
			now[part]=true
			if part.LocalTransparencyModifier<DECOR_FADE then part.LocalTransparencyModifier=DECOR_FADE end
		end
	end
	for part in faded do
		if not now[part] and part.Parent and math.abs(part.LocalTransparencyModifier-DECOR_FADE)<1e-3 then part.LocalTransparencyModifier=0 end
	end
	self.decorFaded=now
end
-- What an ultimate's lens cannot see through (a house, the arena's wall, the
-- ground): Camera.clearShot's `blocked`. What it can (a prop, a trunk) fades.
function Camera:shotBlocked(character,bot,folder)
	local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Exclude
	local exclude={}
	if character then table.insert(exclude,character) end
	if bot then table.insert(exclude,bot) end
	for _,name in {"Effects"} do local f=folder and folder:FindFirstChild(name);if f then table.insert(exclude,f) end end
	local fx=workspace:FindFirstChild("NinjaDuelFX");if fx then table.insert(exclude,fx) end
	return function(from,reach)
		local length=reach.Magnitude
		if length<.1 then return 1 end
		for _=1,6 do
			ray.FilterDescendantsInstances=exclude
			local hit=workspace:Raycast(from,reach,ray)
			if not hit then return 1 end
			if solid(hit.Instance) or hit.Instance==workspace.Terrain then return math.clamp(hit.Distance/length,0,1) end
			table.insert(exclude,hit.Instance)
		end
		return 1
	end
end
-- (pure) The last blow's close shot, `u` 0 to 1 through it: from the side of the blow,
-- on the impact, then on the two of them as the thrown one leaves it, further off as they
-- part. Returns where it looks, where it stands and the blow's line (given back, it holds).
-- (23/12, measured in Studio: it stayed on the impact; in one second the loser was at the
-- edge of the screen, his head out of it, the winner behind the lens)
function Camera.lastBlow(impact:Vector3,hitter:Vector3,loser:Vector3,u:number,line:Vector3?)
	if not line then
		local to=(impact-hitter)*Vector3.new(1,0,1)
		line=if to.Magnitude>.1 then to.Unit else Vector3.zAxis
	end
	local side=(line::Vector3):Cross(Vector3.yAxis)
	local mid=hitter:Lerp(loser,.5)
	local focus=(impact+Vector3.new(0,1.2,0)):Lerp(mid+Vector3.new(0,.8,0),math.clamp(u*2,0,1))
	local back=math.max(7.5-u*1.5,math.min((loser-hitter).Magnitude*1.05,18))
	return focus,focus+side*back-(line::Vector3)*2+Vector3.new(0,1.4+u*.6,0),line
end
-- (B1, B0 defect 4) Whether the lens on screen is the player's own: not the
-- round's intro, a K.O., an ultimate's sequence or a watched match. Only then
-- does a free mouse lens turn the body (Main sends `look`): during the intro
-- the body followed the intro's lens and turned its back to the opponent.
-- (23/12, the playtest F08) The end of a duel: the winner, three-quarter
-- front, from his knees up, on the left of a wide screen (the page stands on
-- the right, UI.resultPlace), in the middle of a tall one. `forward`: where he
-- looks. Returns the eye and what it aims at. Pure.
Camera.WINNER={reach=8.6,height=1.1,chest=.7,fov=46,turn=math.rad(24),aside=.52}
function Camera.winnerShot(at,forward,aspect)
	local W=Camera.WINNER
	local f=Vector3.new(forward.X,0,forward.Z)
	f=if f.Magnitude>.05 then f.Unit else Vector3.zAxis
	local c,s=math.cos(W.turn),math.sin(W.turn)
	local toward=Vector3.new(f.X*c-f.Z*s,0,f.X*s+f.Z*c)
	local eye=at+toward*W.reach+Vector3.new(0,W.height,0)
	local aim=at+Vector3.new(0,W.chest,0)
	if aspect>=1.3 then
		-- to put him at `aside` of the half width on the left, the lens aims at
		-- his right (its own right) by as much at his distance
		local view=aim-eye;local right=Vector3.new(view.X,0,view.Z).Unit:Cross(Vector3.yAxis)
		aim+=right*(math.tan(math.rad(W.fov)/2)*aspect*W.reach*W.aside)
	end
	return eye,aim
end
-- (01/01/2027, François: « corriger le bandit d'abord »; the OUTILLEUR, a new profile: « le joueur tourne le dos au bandit […] un nouveau ne sait
-- pas où est son adversaire ») His first fight, in the forest: nobody told him yet that a mouse turns the lens, nor that a key
-- locks it. Free, the lens brings the other back into the frame by itself, as it does for a pad, and sooner. (pure)
function Camera.guides(data):boolean
	return type(data)=="table" and type(data.site)=="table" and data.site.forest==true and data.spectate~=true
end
function Camera:steers(data)
	if not data or data.phase~="Duel" or data.spectate or data.ko or (data.intro or 0)>0 then return false end
	if self.cinematic and os.clock()<self.cinematic.untilT then return false end
	return true
end
function Camera:update(data,dt)
	local camera=workspace.CurrentCamera
	pcall(self.mouse,self,data)
	-- Roster, online queue and fighter pick: no duel on screen yet.
	if not data or (data.phase~="Duel" and data.phase~="Result") or not data.human or not data.bot then
		self.lastHealth=nil; self.lastEnemyHealth=nil
		-- (DEC-038) Walking Konoha: Roblox's own follow lens (Client/HubClient).
		if self.hubWalk then return end
		camera.FieldOfView=70
		camera.CameraType=Enum.CameraType.Scriptable
		-- (27/12) two players choose on the DESIGN's page (Client/PickInk): it stands over the street he is in, the lens keeps still
		if self.stays and self.stays() then return end
		-- The roster and the online pick film the fighters' set (Client/MenuStage).
		if self.menuShot and data and (data.phase=="Selection" or data.phase=="Pick") then
			local shot,fov=self.menuShot()
			if shot then camera.CFrame=shot;camera.FieldOfView=fov or 70;return end
		end
		-- Slow establishing orbit over the training ground behind the menu.
		local t=os.clock()*.06
		camera.CFrame=CFrame.lookAt(Vector3.new(math.sin(t)*88,38,math.cos(t)*88),Vector3.new(0,8,0)); return
	end
	local character=game:GetService("Players").LocalPlayer.Character
	local root=character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	camera.CameraType=Enum.CameraType.Scriptable
	local fresh=self.lastEpoch~=data.epoch
	if fresh then self.faceOpponent=true end
	if fresh then self.lastHealth=data.human.health; self.lastEnemyHealth=data.bot.health;self.yaw=0;self.pitch=.22;self.focus=nil;self.boomAngle=nil;self.distance=nil;self.sprint=0;self.wasSprinting=false;self.lastImpactSerial=data.human.impactSerial or 0 end
	-- Fallback only: the impact-style impulse above owns normal reactions.
	-- Only a new contact counts: a health drain (curse mark) carries a stale
	-- impactHeavy and must not shake the lens every snapshot.
	local serial=data.human.impactSerial or 0
	if self.lastHealth and data.human.health<self.lastHealth and serial~=self.lastImpactSerial then
		local damage=self.lastHealth-data.human.health
		if data.human.impactHeavy or damage>=12 then
			self.shakeSize=math.max(self.shakeSize or 0,.2);self.fovKick=math.max(self.fovKick or 0,2);self.shakeUntil=math.max(self.shakeUntil or 0,os.clock()+.12)
		end
	end
	self.lastImpactSerial=serial
	self.lastHealth=data.human.health
	self.lastEnemyHealth=data.bot.health
	-- Frame the bodies where they are drawn (smoothed), not the stepping roots.
	local presentation=self.presentation
	local a=(presentation and presentation:visualRoot("human")) or root.Position
	local folder=root.Parent and root.Parent.Parent
	-- The opponent's model is named by its id (AIFighter locally, a duelist online).
	local bot=folder and folder:FindFirstChild(data.bot.id or "AIFighter")
	local b=bot and bot:FindFirstChild("HumanoidRootPart")
	local target=(presentation and presentation:visualRoot("bot")) or (if b then b.Position else data.bot.position)
	-- (23/12) the result: the winner's portrait, eased in from the fight's lens
	if data.phase=="Result" and data.winner and not data.spectate then
		local mine=data.winner=="PlayerFighter" or data.winner==data.human.id
		local at,body=if mine then a else target,if mine then root else b
		if at and body then
			local v=camera.ViewportSize
			local won=self.won
			if not won or won.epoch~=data.epoch then
				local eye,aim=Camera.winnerShot(at,body.CFrame.LookVector,v.X/math.max(1,v.Y))
				-- a wall there: turned round him to where the lens has room
				local clear,turn=Camera.clearShot(eye,at+Vector3.new(0,1,0),self:shotBlocked(character,bot,folder),nil)
				local spun=CFrame.Angles(0,math.rad(turn or 0),0)
				won={epoch=data.epoch,eye=clear-at,aim=spun:VectorToWorldSpace(aim-at),from=camera.CFrame,fov=camera.FieldOfView,t=0}
				self.won=won
			end
			won.t+=dt
			local k=math.clamp(won.t/.7,0,1);k=k*k*(3-2*k)
			camera.CFrame=won.from:Lerp(CFrame.lookAt(at+won.eye,at+won.aim),k)
			camera.FieldOfView=won.fov+(Camera.WINNER.fov-won.fov)*k
			self.rigCF=camera.CFrame
			self:fadeSelf(nil);self.foeFaded=self:fadeBody(self.foeFaded,bot,0)
			return
		end
	elseif self.won then self.won=nil end
	-- Lost in the opponent's shroud (snapshot family.shrouded, QA-004 M3): the
	-- lens stops following him. It keeps the last place it saw him for its
	-- framing and turns like an unlocked camera; the lock preference itself
	-- (self.locked) is untouched and comes back as soon as he is seen again.
	local lost=data.human.family~=nil and data.human.family.shrouded==true
	if lost then
		if not self.lostFrom then self.lostFrom=self.lastSeen or target;self.fogYaw=self.boomAngle end
		target=self.lostFrom
	else
		self.lostFrom=nil;self.fogYaw=nil;self.lastSeen=target
	end
	local follow=self.locked and not lost
	local flat=Vector3.new(target.X-a.X,0,target.Z-a.Z)
	if flat.Magnitude<.01 then flat=-Vector3.zAxis end
	local separation=flat.Magnitude
	local vertical=math.abs(target.Y-a.Y)
	local aerial=data.human.airborne or data.bot.airborne or vertical>5
	local pursuit=data.human.state=="Pursuit" or data.bot.state=="Pursuit"
	local slam=data.human.attackName=="Slam" or data.bot.attackName=="Slam"
	local selected=mode(data.human,data.bot)
	-- (Audit 29/10) A mode is kept at least 0.4 s: the air-combo flags drop
	-- between two blows, and the lens swung 12 degrees and dollied in and out
	-- in the middle of a string.
	local clock=os.clock()
	if self.mode and selected~=self.mode and clock<(self.modeSince or 0)+.4 and selected~="Slam" and selected~="Pursuit" then selected=self.mode end
	if selected~=self.mode then self.modeSince=clock end
	self.mode=selected
	-- (User 03/11, free lens: "sometimes the camera switches from free to the
	-- character and back") The framing modes (chase 21 studs, wall 22, slam
	-- 19 and 10 up, against 12.5 on the ground) frame the pair when locked
	-- on; free, they jumped the lens in and out. Free keeps the ground frame.
	local goal=if follow then framing[selected] else framing.Ground
	-- (05/11) The framing in use slides toward the selected one (a third of a
	-- second) instead of switching tables.
	local frame=self.frameNow
	if fresh or not frame then frame=table.clone(goal)
	else
		local k=1-math.exp(-dt*3)
		for key,value in goal do frame[key]+=(value-frame[key])*k end
	end
	self.frameNow=frame
	-- (05/11) How locked the rig is, eased from 0 (free) to 1 (locked): the
	-- R3 / SHIFT toggle, or the shroud taking the opponent away, slides the
	-- focus, the distance and the height from one rig to the other instead of
	-- cutting between two cameras.
	local lockGoal=if follow then 1 else 0
	self.lockT=if fresh or self.lockT==nil then lockGoal else self.lockT+(lockGoal-self.lockT)*(1-math.exp(-dt*5))
	local lockT=self.lockT
	-- A pad or a phone: the right thumb also strikes (Camera:update below).
	local guided=Camera.guides(data)
	local auto=data.gamepad==true or data.touch==true or guided
	-- Look-stick / unlocked mouse orbit.
	self.yaw+=(self.look.X or 0)*dt*2.4;self.pitch=math.clamp(self.pitch-(self.look.Y or 0)*dt,.04,.9)
	if (self.look.Magnitude or 0)>.05 then self.lastLookInput=clock end
	-- (Audit 29/10) Locked, a nudge of the right stick is a glance: it eases
	-- back behind the shoulder once the stick rests (it stayed off for good).
	if follow and not data.ko and math.abs(self.look.X or 0)<.05 then self.yaw*=math.exp(-dt*1.6) end
	-- Boom heading: behind the player on the player->opponent line, offset over
	-- the shoulder. When the fighters swap sides the heading orbits around at a
	-- bounded angular speed rather than staying on the old side.
	local behind=-flat.Unit
	local desiredAngle
	if follow then
		-- (Audit 29/10) Bodies on top of each other (a cross-up, a vault, a
		-- grab): the line between them is noise, the heading holds instead of
		-- whipping at up to 420 deg/s.
		if separation<3.2 and self.heldBehind then behind=self.heldBehind else self.heldBehind=behind end
		-- (FEEL 05/11, AVANT defect 1) the wall swing (Camera:steerAroundWall) is
		-- added on top of the heading, so the boom's own rate limits ease it.
		self.baseAngle=math.atan2(behind.X,behind.Z)+self.yaw+frame.side
		desiredAngle=self.baseAngle+(self.wallYaw or 0)
	elseif lost and self.locked then
		desiredAngle=self.fogYaw or self.boomAngle or 0
	else
		-- (01/01/2027) while the two are presented the mouse turned the lens unseen: the round began with the other out of the
		-- picture. It faces him until « BEGIN ».
		if self.faceOpponent or (data.intro or 0)>0 then self.yaw=math.atan2(behind.X,behind.Z);self.pitch=.22;self.boomAngle=nil;self.faceOpponent=nil end
		-- (B1, B0 defect 4 and Studio 04/11 v37: free, the opponent was often off
		-- screen, at the wall above all) The free lens brings the opponent back
		-- toward the frame.
		-- (05/11, user on the pad: "on sent qu'elle bascule entre 2") It used to
		-- switch on after 0.9 s without the stick and without a move, then off
		-- at the first step: the lens kept changing hands. Now:
		--  * pad or phone (the right thumb also strikes): the follow is always
		--    on, a dead zone of 22 degrees around the centre and a spring past
		--    it, run or not; the stick only borrows the lens and, let go, the
		--    follow comes back over 0.6 s. The body stays free (only a lock
		--    turns it toward the opponent, DEC-031);
		--  * mouse: the player steers the body with the lens, so it only helps
		--    a player who stands and leaves it alone, eased in, never switched.
		local idle=clock-(self.lastLookInput or -math.huge)
		if not lost and not data.ko and separation>3.2 then
			local weight,edge,rate
			if guided then weight=math.clamp((idle-.25)/.35,0,1);edge=math.rad(18);rate=4.5
			elseif auto then weight=math.clamp((idle-.6)/.6,0,1);edge=math.rad(22);rate=3.2
			else
				local still=presentation==nil or presentation.inputDir==nil or presentation.inputDir.Magnitude<.1
				weight=if still then math.clamp((idle-.9)/.6,0,1) else 0;edge=math.rad(32);rate=2.4
			end
			local off=wrap(self.yaw-math.atan2(behind.X,behind.Z))
			if weight>0 and math.abs(off)>edge then
				local turn=math.min((math.abs(off)-edge)*(1-math.exp(-dt*rate)),math.rad(150)*dt)*weight
				self.yaw=wrap(self.yaw-math.sign(off)*turn)
			end
		end
		-- (FEEL 05/11, Studio: free with a pad, backed into the wall, the player
		-- was off screen for 100 % of the frames) A pad's free lens swings
		-- along the wall too; a mouse lens stays the player's (it turns the body).
		self.baseAngle=self.yaw
		desiredAngle=self.yaw+(if auto then (self.wallYaw or 0) else 0)
	end
	if not self.boomAngle then self.boomAngle=desiredAngle end
	local delta=wrap(desiredAngle-self.boomAngle)
	-- A large swing (teleport behind, cross-up) turns faster than a small drift.
	local maxRate=if math.abs(delta)>1.4 then math.rad(420) else math.rad(240)
	local step=delta*(1-math.exp(-dt*(if math.abs(delta)>1.4 then 7 else 5)))
	step=math.clamp(step,-maxRate*dt,maxRate*dt)
	self.boomAngle=wrap(self.boomAngle+step)
	local boom=Vector3.new(math.sin(self.boomAngle),0,math.cos(self.boomAngle))
	-- Focus: between the fighters, biased towards the player, raised for air.
	local bias=if separation<=26 then .42 else math.max(.3,.42-(separation-26)*.003)
	local targetFocus=a:Lerp(target,bias)+Vector3.new(0,frame.lift,0)
	-- (FEEL 05/11, AVANT defect 2) A body far above (a chakra launcher at 66
	-- studs): the pair's focus rises to their middle, so the lens looks level
	-- at both instead of up from under one of them.
	if vertical>8 then
		local mid=a.Y+(target.Y-a.Y)*.5
		local k=math.clamp((vertical-8)/10,0,1)
		targetFocus=Vector3.new(targetFocus.X,targetFocus.Y+(mid+frame.lift-targetFocus.Y)*k,targetFocus.Z)
	end
	-- Sprint feel: only the player's own sprint (never the opponent's) eases
	-- in a wider lens, a slightly tighter and lower boom and a longer lead, so
	-- the floor streams past without the camera falling behind the body.
	local sprintTarget=if data.human.sprinting and (data.human.speed or 0)>24 then 1 else 0
	local sprint=self.sprint or 0
	sprint+=(sprintTarget-sprint)*(1-math.exp(-dt*(if sprintTarget>sprint then 6 else 3)))
	if sprintTarget==1 and not self.wasSprinting then self.fovKick=math.max(self.fovKick or 0,2.5) end
	self.sprint=sprint;self.wasSprinting=sprintTarget==1
	-- Lead a little where the player is going so a run is framed ahead of it.
	local moving=presentation and presentation:visualVelocity("human")
	if moving then
		local lead=Vector3.new(moving.X,0,moving.Z)*.11
		-- (B1, B0 defect 3: backing toward the lens, the body slid out of the
		-- bottom of the frame) No lead toward the lens: there is nothing to
		-- show "ahead" behind the camera, it only pulled the aim onto him.
		local back=lead:Dot(boom)
		if back>0 then lead-=boom*back end
		local leadCap=2.6+sprint*2.4
		if lead.Magnitude>leadCap then lead=lead.Unit*leadCap end
		self.lead=(self.lead or Vector3.zero):Lerp(lead,1-math.exp(-dt*4))
		targetFocus+=self.lead
	end
	-- Free, the lens follows the player (over the shoulder); locked, the pair.
	-- (05/11) Blended by lockT, so the toggle slides; on a pad the free lens
	-- leans a little toward the fight it keeps in view.
	-- (FEEL 05/11) A pad's free lens swung along the wall (steerAroundWall)
	-- frames the pair while it is swung, as a lock would: seen from the side,
	-- the player alone left the opponent out (Studio: 209 of 240 frames).
	local pairT=lockT
	if auto and not lost then pairT=math.max(lockT,math.clamp(math.abs(self.wallYaw or 0)/.6,0,1)) end
	if pairT<.999 then
		local look=Vector3.new(-boom.X,0,-boom.Z)
		local freeFocus=a+Vector3.new(0,1.6,0)+(if look.Magnitude>.05 then look.Unit:Cross(Vector3.yAxis)*1.7 else Vector3.zero)
		if auto and not lost then
			freeFocus+=flat.Unit*math.min(separation*.1,2.5)
			-- (FEEL 05/11) and climbs with a body launched far above.
			if vertical>8 then
				local k=math.clamp((vertical-8)/10,0,1)
				freeFocus=Vector3.new(freeFocus.X,freeFocus.Y+(targetFocus.Y-freeFocus.Y)*k,freeFocus.Z)
			end
		end
		targetFocus=freeFocus:Lerp(targetFocus,pairT)
	end
	-- (FEEL 05/11) a body shooting far up is followed faster (AVANT defect 2).
	local focusRate=if vertical>8 then 20 elseif aerial or pursuit then 13 else 9
	self.focus=if self.focus then self.focus:Lerp(targetFocus,1-math.exp(-dt*focusRate)) else targetFocus
	local focus=self.focus
	local settle=math.max(0,(self.settleUntil or 0)-os.clock())/.75
	-- K.O.: a slow drift around the finish while the lens eases out.
	if data.ko then self.yaw+=dt*.3 end
	local spread=math.min(math.max(0,separation-7),19)*.42+math.max(0,separation-26)*.22
	-- Free, the lens follows the player, not the pair: no pull-back for the gap
	-- to the opponent (a wall run 40 studs from him filmed the player tiny).
	-- (05/11) A pad's free lens keeps half of it (the opponent it keeps in view
	-- stays readable); the share slides with lockT.
	local freeShare=if auto and not lost then .5 else 0
	local share=freeShare+(1-freeShare)*pairT
	spread*=share
	local pairVertical=vertical*share
	-- (FEEL 05/11, AVANT defect 2) The distance that holds the whole height of
	-- the pair inside the vertical field of view (a launch of 60 studs needs a
	-- wide shot for its 2 seconds); ordinary jumps are under the threshold.
	-- A pad's free lens keeps the opponent in view by itself: for this it
	-- holds the whole height too (Studio 05/11: free, the lens still lost him
	-- for 1.1 s at half weight).
	local holdShare=if auto and not lost then 1 else share
	local verticalNeed=0
	if vertical*holdShare>8 then
		local halfV=math.rad(math.max(20,frame.fov*.5-6))
		verticalNeed=math.max(0,(vertical+6)*.5/math.tan(halfV)-(frame.distance+spread))*holdShare
	end
	local wantDistance=math.clamp(frame.distance-sprint*1.5+spread+pairVertical*.3+verticalNeed+self.zoom+(self.settleSize or 0)*math.sin(settle*math.pi*.5)+(if data.ko then 6 else 0),8.5,if verticalNeed>0 then 66 else 48)
	local distanceRate=if verticalNeed>0 and self.distance and wantDistance>self.distance then 12 else 4
	self.distance=if self.distance then self.distance+(wantDistance-self.distance)*(1-math.exp(-dt*distanceRate)) else wantDistance
	-- The lens rises with the gap up to 12 studs; past that the focus climbs
	-- to the pair's middle instead (above) and the lens stays level with it.
	local height=frame.height-sprint*.6+self.pitch*9+(math.min(vertical,12)*.28+math.min(math.max(0,separation-10)*.1,4))*share
	if slam then height+=math.clamp(-(data.human.velocity and data.human.velocity.Y or 0)*.04,0,4) end
	local desired=focus+boom*self.distance+Vector3.new(0,height,0)
	-- Match intro: a slow orbit that presents both fighters, then the normal
	-- rig takes over from wherever the orbit ended.
	-- (Partie 1 feedback: "I don't really see the opening pose".) The old
	-- orbit framed both bodies from 20+ studs, so an entrance pose was a few
	-- pixels. Fighting-game entrance instead (Storm 4, Tekken 8): each
	-- fighter in turn, three-quarter front, close enough that the pose reads,
	-- a slow dolly across; then, at BEGIN, a cut to the duel frame.
	if (data.intro or 0)>0 then
		self.introTotal=math.max(self.introTotal or 0,data.intro)
		local total,left=self.introTotal,data.intro
		local shown=total-left
		local split=total*.5
		local first=shown<split
		-- (23/12, the playtest, F130: rounds two and three open in 1.8 s: the other,
		-- then him for a blink before BEGIN) a round after the first shows one face
		-- up to BEGIN: his in the second, the other's in the third
		local round=data.round or 1
		local short=round>1 and data.dare==nil
		if short then split=math.max(.1,total-(Config.IntroBegin or .75));first=true end
		-- (24/11, an inspiration's challenge, Matches.challengeStart) he who
		-- dares is shown first, for his line; then the player, under the VS card
		local dare=data.dare
		if dare and dare.lineFor then split=math.min(dare.lineFor,total-.2);first=shown<split end
		local mine=if short then round%2==0 else (first and not dare) or (not first and dare~=nil)
		local subject=if mine then a else target
		local other=if mine then target else a
		local toward=Vector3.new(other.X-subject.X,0,other.Z-subject.Z)
		toward=if toward.Magnitude>.1 then toward.Unit else Vector3.zAxis
		local across=toward:Cross(Vector3.yAxis)
		local u=if first then shown/split else (shown-split)/math.max(total-split,1e-3)
		local sign=if first then 1 else -1
		-- (26/11, passe 3, seen in the street: his bubble covered his head)
		-- during his line the lens stands back and looks over his head: he
		-- stands whole under his bubble, in the lower half of the frame
		local dareShot=first and dare~=nil
		-- (23/12, F223) one taller than a fighter: the lens looks higher, from further
		if self.tallFor~=data.epoch then
			self.tallFor=data.epoch
			local _,tall=Camera.bodySize(bot)
			self.tall=tall
		end
		local tall=if mine then 0 else self.tall or 0
		local closeFocus=subject+Vector3.new(0,(if dareShot then Camera.DARE_LOOK+tall*.8 else 1.3+tall*.4)-u*.3,0)
		-- how far it stands from his face, `u` through the shot
		local function stands(k) return toward*((if dareShot then Camera.DARE_REACH+k*1 else 6.2+k*1.2)+tall*1.6)+across*sign*(2.6-k*1.6) end
		local close=closeFocus+stands(u)+Vector3.new(0,(if dareShot then .1 else .4)+u*.3,0)
		-- (QA 12/11: at BEGIN only the opponent was in the frame, far, the
		-- player behind the lens) BEGIN cuts to the duel frame, as a fighting
		-- game cuts to play: the old ease crossed the whole gap between the two
		-- (some 50 studs) and found the player only after the fight had begun.
		-- The rig's own focus keeps following the player during the shots (it
		-- was set to each shot's focus), so the cut lands on a settled frame.
		local begun=left<(Config.IntroBegin or .75)
		-- Each change of shot is a cut (the follow below glided it across the
		-- gap, through the bodies).
		local shot=if begun then "duel" elseif first then "first" else "second"
		if not begun then
			-- (23/12, the playtest: his VS filmed through a tree, he was not on it)
			-- a clear line to his face, the same turn for the whole shot
			if self.introShot~=shot then self.introTurn=nil end
			local eye
			-- (and the other one out of the way, from the first image of the shot to its last)
			eye,self.introTurn=Camera.clearShot(close,closeFocus,self:shotBlocked(character,bot,folder),self.introTurn,function(way)
				return math.min(Camera.past(closeFocus,way(stands(0)),other),Camera.past(closeFocus,way(stands(1)),other))
			end)
			focus=closeFocus;desired=eye
		end
		if self.introShot and self.introShot~=shot then self.cutNow=true end
		self.introShot=shot
	else
		self.introTotal=nil;self.introShot=nil
	end
	-- (24/11, DEC-053 § 3.2, the CM's series) The blow that decides the duel:
	-- while the thrown body is held in slow motion (Config.FinalBlow.Decisive),
	-- a close shot from the side of the blow on the impact, then a cut back to
	-- the K.O.'s drift. Every duel's last blow, not only the films'.
	local blow=data.ko and data.finalBlow
	local blowShot=nil
	if blow and blow.decisive and blow.pos then
		local t=workspace:GetServerTimeNow()-blow.at
		local hold=.22+(blow.slowFor or .6)+.3
		if t>=0 and t<hold then
			local mine=blow.by=="PlayerFighter"
			-- (the blow's own line, kept: the two of them turn round each other after it)
			if self.blowShot~=blow.at then self.blowLine=nil;self.blowTurn=nil end
			focus,desired,self.blowLine=Camera.lastBlow(blow.pos,if mine then a else target,if mine then target else a,t/hold,self.blowLine)
			-- (23/12) out of the houses and of the two bodies, as the other close shots
			local seen=desired-focus
			-- (27/12, the DESIGN's run: « au coup final, la tête de l'autre remplit l'image ») a house on one side turned it
			-- over the shoulder of the one who struck, four studs from his hair: the other side first
			local hitter=if mine then a else target
			desired,self.blowTurn=Camera.clearShot(desired,focus,self:shotBlocked(character,bot,folder),self.blowTurn,function(way)
				local free=math.min(Camera.past(focus,way(seen),a,Camera.BESIDE),Camera.past(focus,way(seen),target,Camera.BESIDE))
				return if ((focus+way(seen)-hitter)*Vector3.new(1,0,1)).Magnitude<Camera.LAST_OFF then math.min(free,.9) else free
			end)
			desired=Camera.keepOff(desired,{a,target},Camera.LAST_OFF)
			blowShot=blow.at
		end
	end
	if blowShot~=self.blowShot then self.cutNow=true end
	self.blowShot=blowShot
	self.fovKick*=math.exp(-dt*9)
	local speed=data.human.speed or 0
	local targetFov=frame.fov+math.clamp(separation*.08,0,5)+math.clamp(speed*.05,0,2)+sprint*5+self.fovKick+(self.keepWiden or 0)
	-- (the beat of the blows is laid over it at the end of the frame: taken off first)
	camera.FieldOfView+=self.beatFov or 0;self.beatFov=0
	camera.FieldOfView+=(targetFov-camera.FieldOfView)*(1-math.exp(-dt*(if pursuit or slam or (self.keepWiden or 0)>.5 then 8 else 5)))
	-- Keep the lens out of walls and cover; effects and fighters never block it.
	local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Exclude
	local exclude={character};if bot then table.insert(exclude,bot) end
	local effects=folder and folder:FindFirstChild("Effects");if effects then table.insert(exclude,effects) end
	local fx=workspace:FindFirstChild("NinjaDuelFX");if fx then table.insert(exclude,fx) end
	ray.FilterDescendantsInstances=exclude
	-- (27/11, passe 4, the OUTILLEUR's robot: a street duel down an alley, the
	-- lens stuck to the facades, went into the house that faded and lost both
	-- bodies) In a street, a lens a house stands in the way of rises over it
	-- (a crane, Camera.CRANE) before it comes in or fades the house; it comes
	-- down again slowly once the way is clear.
	if data.site and data.site.street and not data.spectate then
		local up=Camera.rise(if follow or auto then Camera.CRANE_SWUNG else Camera.CRANE,function(k)
			local spot=desired+Vector3.new(0,k,0)
			local blocked=workspace:Raycast(focus,spot-focus,ray)
			return not blocked or blocked.Distance>(spot-focus).Magnitude*.9 or Camera.post(focus,spot-focus,blocked,ray)
		end)
		local was=self.crane or 0
		self.crane=was+(up-was)*(1-math.exp(-dt*(if up>was then 7 else 1.5)))
		desired+=Vector3.new(0,self.crane,0)
	else
		self.crane=nil
	end
	-- Fighting-space props (slabs, cover, posts, platforms) never shove the lens
	-- into the player's back: the camera looks through them and they fade.
	-- Only the floor and the bowl's boundary still stop the lens.
	local faded={}
	-- (Studio 03/11, v26: a Naruto clone between the lens and the player hid
	-- him entirely) A body in the way (a clone, a puppet, a summon, the
	-- opponent's double) fades whole, and a body brushing the line counts
	-- too (a sphere, not a thin ray, from the player to the lens).
	local function fadeBody(part)
		local model=part:FindFirstAncestorOfClass("Model")
		if model and model~=workspace and model:FindFirstChildOfClass("Humanoid") then
			for _,d in model:GetDescendants() do if d:IsA("BasePart") then faded[d]=true end end
			table.insert(exclude,model)
			return true
		end
		return false
	end
	local function cast()
		local ok,result=pcall(workspace.Spherecast,workspace,focus,.9,desired-focus,ray)
		local sphere=if ok then result else nil
		if sphere and not solid(sphere.Instance) and sphere.Instance:FindFirstAncestorOfClass("Model") and sphere.Instance:FindFirstAncestorOfClass("Model"):FindFirstChildOfClass("Humanoid") then return sphere end
		return workspace:Raycast(focus,desired-focus,ray)
	end
	local hit=cast()
	for _=1,6 do
		if not hit or solid(hit.Instance) then break end
		if not fadeBody(hit.Instance) then
			fadeHit(hit.Instance,faded)
			table.insert(exclude,hit.Instance)
		end
		ray.FilterDescendantsInstances=exclude
		hit=cast()
	end
	-- (26/12) a post is looked past; what stands behind it still counts
	local post
	hit,post=Camera.stops(focus,desired-focus,hit,ray)
	-- and one between the lens and his own body, off the line of its aim
	if not hit and not post and typeof(a)=="Vector3" then
		local reach=desired-(a+Vector3.new(0,1,0))
		local own=workspace:Raycast(a+Vector3.new(0,1,0),reach,ray)
		if own and solid(own.Instance) and Camera.post(a+Vector3.new(0,1,0),reach,own,ray) then post=own end
	end
	Camera.fadeWide(focus,desired,faded)
	-- (and a tree between the lens and either fighter)
	if typeof(a)=="Vector3" then Camera.fadeWide(a+Vector3.new(0,1.5,0),desired,faded) end
	if typeof(target)=="Vector3" then Camera.fadeWide(target+Vector3.new(0,1.5,0),desired,faded) end
	faded=Camera.keepHidden(faded,self.faded)
	for part in self.faded or {} do if not faded[part] and part.Parent then part.LocalTransparencyModifier=if self.decorFaded and self.decorFaded[part] then DECOR_FADE else 0 end end
	for part in faded do part.LocalTransparencyModifier=.72 end
	self.faded=faded
	local squeeze=0
	if hit then
		local offset=desired-focus
		local full=offset.Magnitude
		local allowed=math.max(0,hit.Distance-1.2)
		local lost=math.clamp(full-allowed,0,full)
		squeeze=lost/math.max(full,1e-3)
		-- (B1, B0 defect 2: backed into the arena's wall, the lens sat on his
		-- head and looked down at it, the screen full of hair and the hedge,
		-- the opponent out of frame) The wall brings the lens in and only a
		-- little higher; the lens then looks ahead over the shoulder (below)
		-- and the player's own body fades, as Roblox's own close camera does.
		desired=focus+offset.Unit*math.max(allowed,3)+Vector3.new(0,lost*.2,0)
		local check=workspace:Raycast(focus,desired-focus,ray)
		if check then desired=check.Position+check.Normal*1.2 end
	end
	-- (FEEL 05/11, AVANT defect 1) Locked with his back to the wall, the
	-- squeezed lens sat on his head and looked past him: the player was off
	-- screen for 100 % of a wall run (Studio, take 2). The boom swings along
	-- the wall to the nearest clear side, so the body is seen three-quarter
	-- with the opponent; the squeeze above stays the last resort.
	if (follow or (auto and not lost)) and (data.intro or 0)<=0 and not data.ko then
		self:steerAroundWall(focus,self.distance,height,squeeze,ray,dt,clock,post~=nil and a or nil)
	else
		self.wallYaw=nil;self.wallGoal=nil;self.wallClearSince=nil
	end
	-- (FEEL 05/11, AVANT defect 5) Bushes and tree crowns are decor (no query,
	-- no collision): a body that ran into one was hidden inside it.
	self:fadeDecor(folder,a,target,desired,clock)
	-- In at once (never into the wall), out over a third of a second: the push
	-- of a body against the wall no longer shakes the lens frame to frame.
	self.squeeze=if squeeze>=(self.squeeze or 0) then squeeze else (self.squeeze or 0)+(squeeze-(self.squeeze or 0))*(1-math.exp(-dt*3))
	local aim=focus
	if self.squeeze>.02 then
		local ahead=Vector3.new(focus.X-desired.X,0,focus.Z-desired.Z)
		-- (FEEL 05/11) swung along the wall, the lens sees him from the side:
		-- it looks at the pair again instead of past him.
		local swung=math.clamp(math.abs(self.wallYaw or 0)/.5,0,1)
		if ahead.Magnitude>.05 then aim=focus+ahead.Unit*(16*self.squeeze*(1-swung)) end
	end
	local filming=(data.intro or 0)>0 or data.spectate or (self.cinematic~=nil and os.clock()<self.cinematic.untilT)
	self:fadeSelf(if self.squeeze>.02 and not filming then character else nil,desired,a)
	local near=if bot and not filming and not lost then Camera.foeClear(camera.CFrame.Position,target) else 0
	self.foeFaded=self:fadeBody(self.foeFaded,bot,near)
	local cf=CFrame.lookAt(desired,aim)
	-- (FEEL 05/11, AVANT defect 2) Neji's chakra launcher threw the opponent 66
	-- studs up and the lens lost him for 1.8 s. Whenever the pair is framed
	-- (locked, or a pad's free lens that keeps the fight in view), the lens
	-- tilts up to keep the higher body in frame, and widens for what the tilt
	-- cannot take without dropping the player's feet out of the bottom.
	local pairShare=if follow or (auto and not lost) then 1 elseif lost then 0 else Camera.before(cf,target)
	local tilt,widen=0,0
	if pairShare>0 and not filming and not data.ko then
		tilt,widen=Camera.keepInFrame(cf,camera.FieldOfView,target+Vector3.new(0,2.6,0),a-Vector3.new(0,2.8,0))
	end
	local keep=self.keepTilt or 0
	keep+=(tilt*pairShare-keep)*(1-math.exp(-dt*(if tilt*pairShare>keep then 12 else 3)))
	self.keepTilt=keep
	local wide=self.keepWiden or 0
	wide+=(widen*pairShare-wide)*(1-math.exp(-dt*(if widen*pairShare>wide then 10 else 2.5)))
	self.keepWiden=wide
	if keep>1e-3 then cf=cf*CFrame.Angles(keep,0,0) end
	-- Shake is an offset on top of the smoothed rig (applied last, never fed
	-- back into the follow), so it is neither damped away nor left behind.
	-- A continuous, decaying oscillation (~7-10 Hz) rather than a fresh random
	-- offset every frame: random per-frame offsets read as the whole image
	-- jumping (measured natively), an oscillation reads as an impact.
	local shake=CFrame.identity
	local clock=os.clock()
	if clock<self.shakeUntil then
		local amp=self.shakeSize*math.clamp((self.shakeUntil-clock)/.18,0,1)
		shake=CFrame.new(math.sin(clock*47)*amp,math.sin(clock*61+1.3)*amp*.8,0)
	end
	-- Studio capture aid: on high-DPI Windows the Studio window only shows the
	-- top-left two thirds of the play viewport, so tooling can ask for the view
	-- to be re-aimed at that visible region. Never active outside Studio.
	local studio=game:GetService("RunService"):IsStudio()
	-- (Stage 6) the ultimate's own lens: it orbits the two bodies for the
	-- sequence; the rig picks up from where it stops.
	local cine=self.cinematic
	if cine and clock<cine.untilT and data.phase=="Duel" then
		local look=cine.look
		local mid=a:Lerp(target,.5)
		local t=clock-cine.from
		if cine.frame then
			-- The script's shot at t: the bodies where they are drawn.
			local frame=cine.frame
			local casterIsHuman=cine.owner~=nil and cine.owner==data.human.id
			local live={caster=frame.anchor(if casterIsHuman then a else target),victim=frame.anchor(if casterIsHuman then target else a)}
			local eye,at,fov,index=Scripts.shot(cine.kind,t,function(name) return live[name] or live.victim end)
			if eye then
				local weye,wat=frame.world(eye),frame.world(at)
				weye=Vector3.new(weye.X,math.max(weye.Y,frame.origin.Y-2.4),weye.Z)
				if (wat-weye).Magnitude<.2 then wat=weye+frame.f end
				-- (23/12) out of the houses and of the bodies
				if cine.shotIndex~=index then cine.shotIndex=index;cine.turn=nil end
				weye,cine.turn=Camera.clearShot(weye,wat,self:shotBlocked(character,bot,folder),cine.turn)
				if not cine.least then cine.least={(Camera.bodySize(character)),(Camera.bodySize(bot))} end
				weye=Camera.keepOff(weye,{a,target},cine.least)
				if (wat-weye).Magnitude<.2 then wat=weye+frame.f end
				local cf=CFrame.lookAt(weye,wat)*shake
				-- The first shot eases in from the fight's lens; every later
				-- cut is a cut (the script decides).
				local ease=if index==1 then math.clamp(t/.25,0,1) else 1
				camera.CFrame=(self.rigCF or camera.CFrame):Lerp(cf,ease)
				camera.FieldOfView=if index==1 then camera.FieldOfView+(fov-camera.FieldOfView)*math.clamp(dt*10,0,1) else fov
				if ease>=1 then self.rigCF=camera.CFrame end
				return
			end
		end
		local line=Vector3.new(target.X-a.X,0,target.Z-a.Z)
		if line.Magnitude<.1 then line=Vector3.xAxis end
		local base=math.atan2(line.Unit.X,line.Unit.Z)+math.pi/2
		local angle=base+cine.sign*t*look.rate
		-- An aerial sequence (Sasuke, Lee): the lens stays down near the floor
		-- and looks up at the bodies, so the height reads.
		cine.floorY=cine.floorY or math.min(a.Y,target.Y)
		local eye=mid+Vector3.new(math.sin(angle)*look.dist,look.height,math.cos(angle)*look.dist)
		if look.follow then eye=Vector3.new(eye.X,cine.floorY+look.height,eye.Z) end
		eye=Camera.clearShot(eye,mid+Vector3.new(0,1,0),self:shotBlocked(character,bot,folder),0)
		if not cine.least then cine.least={(Camera.bodySize(character)),(Camera.bodySize(bot))} end
		eye=Camera.keepOff(eye,{a,target},cine.least)
		local cf=CFrame.lookAt(eye,mid+Vector3.new(0,1,0))*shake
		local ease=math.clamp(t/.3,0,1)
		camera.CFrame=(self.rigCF or camera.CFrame):Lerp(cf,ease)
		camera.FieldOfView=camera.FieldOfView+(look.fov-camera.FieldOfView)*math.clamp(dt*6,0,1)
		if ease>=1 then self.rigCF=camera.CFrame end
		return
	elseif cine then
		self.cinematic=nil;self.rigCF=camera.CFrame
	end
	-- (Tournament, 04/11) A match the player watches: the stands' lens, high
	-- on the side of the pair, drifting slowly along the arena, both bodies in
	-- frame whatever they do.
	if data.spectate then
		local mid=a:Lerp(target,.5)
		local line=Vector3.new(target.X-a.X,0,target.Z-a.Z)
		if line.Magnitude<.1 then line=self.spectateLine or Vector3.xAxis end
		self.spectateLine=line
		local side=line.Unit:Cross(Vector3.yAxis)
		if self.spectateSide and side:Dot(self.spectateSide)<0 then side=-side end
		self.spectateSide=side
		local drift=math.sin(clock*.12)*.35
		local dir=(side*math.cos(drift)+line.Unit*math.sin(drift)).Unit
		-- (23/12, the playtest, F204: fighters an eighth of the screen's height)
		local dist,high=Camera.stand(line.Magnitude)
		local eye=mid+dir*dist+Vector3.new(0,high,0)
		local look=mid+Vector3.new(0,2,0)
		-- (Studio 04/11: one of the arena's trees stood between the stands' lens
		-- and the pair) Props in the way fade, as for the player's own lens; the
		-- floor and the bowl's wall bring the lens in, a little higher.
		local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Exclude
		local exclude={character};if bot then table.insert(exclude,bot) end
		local effects=folder and folder:FindFirstChild("Effects");if effects then table.insert(exclude,effects) end
		local fx=workspace:FindFirstChild("NinjaDuelFX");if fx then table.insert(exclude,fx) end
		local faded={}
		local hit
		for _=1,8 do
			ray.FilterDescendantsInstances=exclude
			hit=workspace:Raycast(look,eye-look,ray)
			if not hit or solid(hit.Instance) then break end
			local model=hit.Instance:FindFirstAncestorOfClass("Model")
			if model and model~=workspace and model:FindFirstChildOfClass("Humanoid") then
				for _,d in model:GetDescendants() do if d:IsA("BasePart") then faded[d]=true end end
				table.insert(exclude,model)
			else
				fadeHit(hit.Instance,faded);table.insert(exclude,hit.Instance)
			end
		end
		if hit then eye=hit.Position+hit.Normal*1.2+Vector3.new(0,math.max(0,(eye-look).Magnitude-hit.Distance)*.4,0) end
		Camera.fadeWide(look,eye,faded)
		for part in self.faded or {} do if not faded[part] and part.Parent then part.LocalTransparencyModifier=if self.decorFaded and self.decorFaded[part] then DECOR_FADE else 0 end end
		for part in faded do part.LocalTransparencyModifier=.72 end
		self.faded=faded
		local cf=CFrame.lookAt(eye,look)*shake
		self.spectateCF=if self.spectateCF then self.spectateCF:Lerp(cf,math.clamp(dt*3,0,1)) else cf
		camera.CFrame=self.spectateCF
		camera.FieldOfView=camera.FieldOfView+(55-camera.FieldOfView)*math.clamp(dt*4,0,1)
		self.rigCF=camera.CFrame
		return
	end
	self.spectateCF=nil;self.spectateSide=nil
	-- Studio film camera (tooling only): a low side view of both fighters, the
	-- way a fighting-game camera shows feet, ground contact and body mechanics.
	local film=studio and workspace:GetAttribute("NinjaDuelFilmCam")
	if film then
		local mid=a:Lerp(target,.5)
		local line=Vector3.new(target.X-a.X,0,target.Z-a.Z)
		if line.Magnitude<.1 then line=Vector3.xAxis end
		local side=line.Unit:Cross(Vector3.yAxis)
		local dist=(if type(film)=="number" then film else 0)+math.max(11,separation*.75+8)
		local look=mid+Vector3.new(0,-.4,0)
		cf=CFrame.lookAt(look+side*dist+Vector3.new(0,1.2,0),look)
		camera.FieldOfView=50
	end
	if studio and workspace:GetAttribute("NinjaDuelCaptureShift") then
		-- Turn about the world vertical, then pitch, and rebuild with a world up
		-- so the horizon never rolls.
		local look=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(-21)):VectorToWorldSpace(cf.LookVector)
		look=(look-Vector3.yAxis*math.tan(math.rad(12))).Unit
		cf=CFrame.lookAt(cf.Position,cf.Position+look)
	end
	if film then camera.CFrame=cf;self.rigCF=nil;return end
	if fresh or not self.rigCF or self.cutNow then self.rigCF=cf; self.lastEpoch=data.epoch;self.cutNow=nil
	else
		-- Follow tightly enough for teleports, but never jump more than a few
		-- studs in one frame.
		local base=self.rigCF
		local nextCF=base:Lerp(cf,1-math.exp(-dt*(if vertical>8 then 20 elseif aerial or pursuit or slam then 15 else 11)))
		local move=nextCF.Position-base.Position
		local limit=math.max(3.5,520*dt)
		if move.Magnitude>limit then nextCF=CFrame.new(base.Position+move.Unit*limit)*nextCF.Rotation end
		self.rigCF=nextCF
	end
	-- (Continuity blocker) The smoothed lens and its shake are checked last:
	-- the follow lags behind a pushed-in target and the shake adds an offset,
	-- either could carry the lens through the wall. Whatever stops the lens
	-- now holds it on this side, without a lerp back through.
	local final=self.rigCF*shake
	local reach=final.Position-focus
	if reach.Magnitude>.05 then
		local block=workspace:Raycast(focus,reach,ray)
		for _=1,4 do
			if not block or solid(block.Instance) then break end
			table.insert(exclude,block.Instance);ray.FilterDescendantsInstances=exclude
			block=workspace:Raycast(focus,reach,ray)
		end
		block=Camera.stops(focus,reach,block,ray)
		if block then
			-- Off the surface along its normal (a ray grazing the wall puts a
			-- point "1.2 back along the ray" still on the wall's face).
			local safe=block.Position+block.Normal*1.2-reach.Unit*.4
			self.rigCF=CFrame.new(safe)*self.rigCF.Rotation
			final=self.rigCF*shake
		end
	end
	-- And never closer than the near plane allows to a solid surface the ray
	-- did not cross (a lens sliding along the wall, just short of it).
	local around=OverlapParams.new();around.FilterType=Enum.RaycastFilterType.Exclude;around.FilterDescendantsInstances=exclude
	for _,part in require(game:GetService("ReplicatedStorage").NinjaDuel.Room).inBall(final.Position,1.1,around) do
		if solid(part) then
			local p=part.CFrame:PointToObjectSpace(final.Position)
			local half=part.Size/2
			local closest=part.CFrame:PointToWorldSpace(Vector3.new(math.clamp(p.X,-half.X,half.X),math.clamp(p.Y,-half.Y,half.Y),math.clamp(p.Z,-half.Z,half.Z)))
			local away=final.Position-closest
			local gap=away.Magnitude
			if gap<1.1 then
				local push=(if gap>.01 then away.Unit else (focus-final.Position).Unit)*(1.1-gap)
				self.rigCF=self.rigCF+push;final=final+push
			end
		end
	end
	local into,roll,closer=self:beating(clock)
	if into~=0 or roll~=0 or closer~=0 then
		-- (never past the bodies, never back into what was behind it)
		into=math.min(into,math.max(0,(focus-final.Position).Magnitude-6))
		if into<0 and workspace:Raycast(final.Position,-final.LookVector*(-into+1),ray) then into=0 end
		final=final*CFrame.new(0,0,-into)*CFrame.Angles(0,0,math.rad(roll))
		self.beatFov=closer
		camera.FieldOfView-=closer
	end
	camera.CFrame=final
end
return Camera
