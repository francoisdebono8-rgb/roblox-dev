-- The duel lens as a pad player feels it (05/11, user: "pour la partie caméra
-- elle est vraiment pas bonne, on sent qu'elle bascule entre 2"): one rig whose
-- changes slide instead of cutting. On a pad the free lens keeps the opponent
-- in view by itself; the right stick borrows it and gives it back; the R3 lock
-- and the framing modes (launcher, chase, wall) ease from one to the other.
-- Real Camera module on harness rigs, a scripted clock; the screen is checked
-- in Studio.
local H=require("./Harness")
local V=H.V
local clock=100
H.envBase.os=setmetatable({clock=function() return clock end},{__index=os})
local passed=0
CALIBRATE=CALIBRATE or (require("@lune/process").env.CALIBRATE~=nil)
-- CALIBRATE=true prints the measures and runs every test (to compare builds).
local function test(name,fn)
	local ok,err=pcall(fn)
	if ok then passed+=1;print("PASS "..name)
	else print("FAIL "..name..": "..tostring(err));if not CALIBRATE then error(name..": "..tostring(err),0) end end
end
local function data(a,b,extra)
	local function actor(x)
		return {fighterId=x.fighterId,fighter=x.def.Name,health=x.health,state=x.state,airborne=x.airborne,reaction=x.reaction,
			attackName=x.attackName,wall=x.wall~=nil,speed=0,velocity=V.zero,impactSerial=0,position=x.root.Position,id=x.id}
	end
	local d={phase="Duel",epoch=1,human=actor(a),bot=actor(b)}
	for k,v in extra or {} do d[k]=v end
	return d
end
local function makeCamera()
	local camera=H.roblox.Instance.new("Camera")
	camera.CameraType=H.roblox.Enum.CameraType.Scriptable
	camera.FieldOfView=70
	camera.ViewportSize=H.roblox.Vector2.new(1280,720)
	camera.CFrame=H.roblox.CFrame.new(0,10,30)
	H.workspace.CurrentCamera=camera
	return camera
end
local function place(c,a,b,gap)
	c:relocate(a,c.match.origin+V.new(0,3,gap/2))
	c:relocate(b,c.match.origin-V.new(0,3,gap/2))
	a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
	b.root.CFrame=H.C.lookAt(b.root.Position,a.root.Position)
end
-- The angle between where the lens looks (flat) and the opponent.
local function offYaw(cam,a,b)
	local look=camera.CFrame.LookVector*V.new(1,0,1)
	local to=(b.root.Position-camera.CFrame.Position)*V.new(1,0,1)
	return math.deg(math.acos(math.clamp(look.Unit:Dot(to.Unit),-1,1)))
end
-- What Client/Presentation gives the lens: the drawn bodies (the roots here)
-- and the stick's direction.
local function presentation(dir)
	return {inputDir=dir,visualRoot=function() return nil end,visualVelocity=function() return nil end}
end
-- How far the lens's heading is from straight behind the player toward the
-- opponent (degrees): what decides whether he is in view.
local function offYaw(cam,a,b)
	local behind=(a.root.Position-b.root.Position)*V.new(1,0,1)
	local line=math.atan2(behind.Unit.X,behind.Unit.Z)
	local d=((cam.boomAngle-line)+math.pi)%(2*math.pi)-math.pi
	return math.abs(math.deg(d))
end
local Camera=H.load("Client/Camera")
local camera=makeCamera()
local function setup(gap)
	local c,a,b=H.duel("Flashstep","Mirage")
	H.localPlayer.Character=a.model
	place(c,a,b,gap or 9)
	return c,a,b,Camera.new()
end
-- Frames at 60 fps; returns the largest jolt of the lens (the change of its
-- per-frame velocity, studs per frame) and of its field of view.
local function run(cam,a,b,frames,extra,each)
	local worstJolt,worstFov,lastPos,lastVel,lastFov=0,0,nil,nil,nil
	for f=1,frames do
		if each then each(f) end
		clock+=1/60
		cam:update(data(a,b,extra),1/60)
		local p=camera.CFrame.Position
		if lastPos then
			local vel=p-lastPos
			if lastVel then worstJolt=math.max(worstJolt,(vel-lastVel).Magnitude) end
			lastVel=vel
			worstFov=math.max(worstFov,math.abs(camera.FieldOfView-lastFov))
		end
		lastPos=p;lastFov=camera.FieldOfView
	end
	return worstJolt,worstFov
end

-- (24/11, DEC-053, the CM's series) An inspiration's challenge: during his
-- line the lens is on him, then on the player under the VS card.
test("a challenge's intro: he who dares first, for his line; then the player",function()
	local _,a,b,cam=setup(20)
	local total=3.85
	local function near(x) return (camera.CFrame.Position-x.root.Position).Magnitude end
	for f=1,40 do clock+=1/60;cam:update(data(a,b,{intro=total-f/60,dare={kit="Legion",line="Hey!",lineFor=1.6,vsFor=1.5}}),1/60) end
	assert(near(b)<near(a),("during his line the lens is %.1f from him, %.1f from the player"):format(near(b),near(a)))
	-- (26/11, passe 3, seen in the street) his head under the screen's middle
	-- (his bubble is above it), his feet still in the frame
	local cf=camera.CFrame
	local function below(at) local d=at-cf.Position;return math.deg(math.atan2(-d:Dot(cf.UpVector),d:Dot(cf.LookVector))) end
	local head=below(b.root.Position+V.new(0,1.8,0))
	local feet=below(b.root.Position-V.new(0,3,0))
	assert(head>1,("his head is %.1f degrees above the middle, under his bubble"):format(-head))
	assert(feet<camera.FieldOfView*.5,("his feet out of the frame: %.1f degrees"):format(feet))
	for f=1,80 do clock+=1/60;cam:update(data(a,b,{intro=total-(40+f)/60,dare={kit="Legion",line="Hey!",lineFor=1.6,vsFor=1.5}}),1/60) end
	assert(near(a)<near(b),("under the VS card the lens is %.1f from the player, %.1f from him"):format(near(a),near(b)))
end)

-- (24/11, DEC-053 § 3.2) The blow that decides the duel: a close shot on the
-- impact while it is held in slow motion, then back to the K.O.'s drift.
test("the decisive blow: the lens close on the impact while it is held, then the K.O.'s drift",function()
	local _,a,b,cam=setup(9)
	H.workspace.GetServerTimeNow=function() return clock end
	run(cam,a,b,30,{})
	local blow={at=clock,by="PlayerFighter",pos=b.root.Position,decisive=true,slowFor=.6}
	run(cam,a,b,20,{ko=true,finalBlow=blow})
	local d=(camera.CFrame.Position-blow.pos).Magnitude
	local look=(blow.pos-camera.CFrame.Position).Unit:Dot(camera.CFrame.LookVector)
	assert(d<11 and look>.9,("not on the impact: %.1f studs, facing %.2f"):format(d,look))
	-- from the side of the blow: the hitter and the hit both across the frame
	local across=math.abs(((b.root.Position-a.root.Position)*V.new(1,0,1)).Unit:Dot(camera.CFrame.LookVector*V.new(1,0,1)))
	assert(across<.6,("filmed along the blow, not from its side: %.2f"):format(across))
	run(cam,a,b,70,{ko=true,finalBlow=blow})
	assert((camera.CFrame.Position-blow.pos).Magnitude>12,"still on the impact after the hold")
	-- a round's last blow that does not decide: the K.O.'s drift only
	local _,a2,b2,cam2=setup(9)
	run(cam2,a2,b2,30,{})
	run(cam2,a2,b2,20,{ko=true,finalBlow={at=clock,by="AIFighter",pos=a2.root.Position,decisive=false,slowFor=.45}})
	assert(cam2.blowShot==nil,"a round that decides nothing got the shot")
end)

-- (23/12, measured in Studio) the loser at the screen's edge after one second, his head
-- out of it, the winner behind the lens: both stay in the picture, however far he flies
test("the last blow's close shot holds the two of them while the loser flies off",function()
	local Camera=H.load("Client/Camera")
	local impact,hitter=V.new(3,4,0),V.new(-1,3,0)
	for _,throw in {V.new(6,9,0),V.new(14,3,4),V.new(1,1,0),V.new(2,-1,-9)} do
		local line=nil
		for i=0,20 do
			local u=i/20
			local loser=impact+throw*u
			local step=hitter+V.new(1.2,0,.8)*u
			local focus,eye
			focus,eye,line=Camera.lastBlow(impact,step,loser,u,line)
			local cf=H.envBase.CFrame.lookAt(eye,focus)
			for who,at in {winner=step,loser=loser} do
				local p=cf:PointToObjectSpace(at)
				local tall=math.tan(math.rad(65/2))*-p.Z
				assert(p.Z<-2,who.." behind the lens")
				-- (the lens eases to its place: the picture's edge is left free)
				assert(math.abs(p.X)<=tall*1.5*.92 and math.abs(p.Y)<=tall*.95,string.format("%s out of the picture at %.2f: %.2f %.2f",who,u,p.X/tall/1.5,p.Y/tall))
			end
		end
	end
end)

test("pad, free: an opponent off to the side comes back into view by itself, running or not",function()
	local _,a,b,cam=setup(10)
	run(cam,a,b,30,{gamepad=true})
	cam.yaw+=math.rad(100);cam.lastLookInput=clock-5
	cam.presentation=presentation(V.new(1,0,0))
	run(cam,a,b,30,{gamepad=true})
	assert(offYaw(cam,a,b)<60,("still %.0f degrees off after half a second"):format(offYaw(cam,a,b)))
	run(cam,a,b,60,{gamepad=true})
	assert(offYaw(cam,a,b)<30,("still %.0f degrees off after 1.5 s"):format(offYaw(cam,a,b)))
	-- inside the dead zone the lens holds still (no constant swaying)
	run(cam,a,b,60,{gamepad=true})
	b.root.CFrame=b.root.CFrame+V.new(-1.2,0,0)
	run(cam,a,b,10,{gamepad=true})
	local yaw=cam.yaw
	run(cam,a,b,30,{gamepad=true})
	assert(math.abs(cam.yaw-yaw)<math.rad(2),"the lens swayed inside its dead zone")
	cam.presentation=nil
end)

test("pad: the right stick borrows the lens, and let go it comes back gently",function()
	local _,a,b,cam=setup(10)
	run(cam,a,b,30,{gamepad=true})
	cam.look=H.roblox.Vector2.new(1,0)
	run(cam,a,b,45,{gamepad=true})
	cam.look=H.roblox.Vector2.new(0,0)
	local off=offYaw(cam,a,b)
	assert(off>50,("the stick did not turn the lens away (%.0f)"):format(off))
	-- held off for a beat: the stick's choice is respected
	run(cam,a,b,24,{gamepad=true})
	assert(offYaw(cam,a,b)>off-12,"the follow snatched the lens back at once")
	local jolt=run(cam,a,b,120,{gamepad=true})
	if CALIBRATE then print(("  stick return jolt %.3f"):format(jolt)) end
	assert(offYaw(cam,a,b)<30,("the follow did not come back (%.0f)"):format(offYaw(cam,a,b)))
	assert(jolt<.12,("the follow came back with a jolt of %.2f"):format(jolt))
end)

test("mouse, free: no help while the player moves; eased in when he stands",function()
	local _,a,b,cam=setup(10)
	run(cam,a,b,30,{})
	cam.yaw+=math.rad(90);cam.lastLookInput=clock-5
	cam.presentation=presentation(V.new(1,0,0))
	run(cam,a,b,60,{})
	assert(offYaw(cam,a,b)>70,"the mouse lens turned while the player was moving")
	cam.presentation=presentation(V.zero)
	local jolt=run(cam,a,b,150,{})
	if CALIBRATE then print(("  mouse help jolt %.3f"):format(jolt)) end
	assert(offYaw(cam,a,b)<40,("the standing help did not bring him back (%.0f)"):format(offYaw(cam,a,b)))
	assert(jolt<.12,("the standing help started with a jolt of %.2f"):format(jolt))
	cam.presentation=nil
end)

test("the lock toggle and back slide, they do not cut between two cameras",function()
	local _,a,b,cam=setup(9)
	run(cam,a,b,40,{gamepad=true})
	cam:setLocked(true)
	local j1,f1=run(cam,a,b,60,{gamepad=true})
	cam:setLocked(false)
	local j2,f2=run(cam,a,b,60,{gamepad=true})
	if CALIBRATE then print(("  toggle jolt %.3f %.3f fov %.2f %.2f"):format(j1,j2,f1,f2)) end
	assert(math.max(j1,j2)<.08,("the toggle jolted the lens %.2f"):format(math.max(j1,j2)))
	assert(math.max(f1,f2)<.5,("the toggle jumped the field of view %.2f in a frame"):format(math.max(f1,f2)))
end)

test("locked: a launcher, the chase and the landing ease the framing instead of switching it",function()
	local c,a,b,cam=setup(6)
	cam:setLocked(true)
	run(cam,a,b,40,{})
	local worstJolt,worstFov=0,0
	local function sequence(state)
		b.reaction=state.reaction;b.airborne=state.airborne;a.state=state.astate or "Neutral";a.airborne=state.aair
		local j,f=run(cam,a,b,state.frames,{})
		worstJolt=math.max(worstJolt,j);worstFov=math.max(worstFov,f)
	end
	sequence({reaction="Launched",airborne=true,frames=18})
	sequence({reaction="Hitstun",airborne=true,astate="Pursuit",aair=true,frames=24})
	sequence({reaction=nil,airborne=false,frames=40})
	sequence({reaction="Launched",airborne=true,frames=18})
	sequence({reaction=nil,airborne=false,frames=60})
	if CALIBRATE then print(("  framing jolt %.3f fov %.2f"):format(worstJolt,worstFov)) end
	assert(worstJolt<.08,("the framing jolted the lens %.2f"):format(worstJolt))
	assert(worstFov<.5,("the framing jumped the field of view %.2f in a frame"):format(worstFov))
	local _=c
end)

-- (FEEL 05/11, AVANT report) The two lens defects measured in Studio.
-- Where a point is on the screen: inside the frame (with the given margin, in
-- degrees) or not.
local function onScreen(p,margin)
	local v=camera.CFrame:PointToObjectSpace(p)
	if -v.Z<.5 then return false end
	local halfV=math.rad(camera.FieldOfView*.5-(margin or 0))
	local aspect=camera.ViewportSize.X/camera.ViewportSize.Y
	local halfH=math.atan(math.tan(math.rad(camera.FieldOfView*.5))*aspect)-math.rad(margin or 0)
	return math.abs(math.atan2(v.Y,-v.Z))<=halfV and math.abs(math.atan2(v.X,-v.Z))<=halfH
end

test("keepInFrame: nothing to do for a body in frame; a body far above tilts and widens",function()
	local cf=H.C.lookAt(V.new(0,8,20),V.new(0,4,0))
	local tilt,widen=Camera.keepInFrame(cf,68,V.new(0,6,0),V.new(0,0,0))
	assert(tilt==0 and widen==0,"a body in frame moved the lens")
	tilt,widen=Camera.keepInFrame(cf,68,V.new(0,60,0),V.new(0,0,0))
	assert(tilt>0,"no tilt for a body 60 studs up")
	assert(tilt<=.6 and widen<=16,"the keeper went past its caps")
end)

-- (23/12, seen in the estate's yard: 24 % of the frames lost one of the two)
test("a mouse's free lens lifts its eyes for a body over his head, only while he is before it",function()
	local cf=H.C.lookAt(V.new(0,10,13),V.new(0,4,0))
	assert(Camera.before(cf,V.new(0,12,0))==1,"straight ahead")
	assert(Camera.before(cf,V.new(0,12,30))==0,"behind the lens")
	local _,a,b,cam=setup(3)
	run(cam,a,b,60,{})
	b.airborne=true
	b.root.CFrame=H.C.new(b.root.Position.X,12,b.root.Position.Z)
	run(cam,a,b,60,{})
	assert(onScreen(b.root.Position+V.new(0,2.2,0)),"his head is cut by the top of the frame")
	assert(onScreen(a.root.Position-V.new(0,2.4,0)),"the player's feet were dropped for it")
end)

-- (23/12, F08: the VICTORY page hid the ninja who had won)
test("the winner stands left of the page in a wide window, in the middle of a tall one",function()
	local at,forward=V.new(10,3,-40),V.new(0,0,-1)
	local function where(aspect)
		local eye,aim=Camera.winnerShot(at,forward,aspect)
		local cf=H.C.lookAt(eye,aim)
		local v=cf:PointToObjectSpace(at)
		local half=math.tan(math.rad(Camera.WINNER.fov)/2)
		return (v.X/-v.Z)/(half*aspect),(v.Y/-v.Z)/half,(eye-at):Dot(forward)
	end
	local x,y,front=where(1.5)
	assert(x<-.35 and x>-.7,"not on the left third: "..x)
	assert(math.abs(y)<.3,"not at his height: "..y)
	assert(front>5,"filmed from behind")
	local mid=where(.5)
	assert(math.abs(mid)<.05,"a tall window: he is not in the middle: "..mid)
	-- and the page leaves him his place
	local roblox=require("@lune/roblox")
	H.envBase.UDim2=roblox.UDim2;H.envBase.UDim=roblox.UDim
	local UI=H.load("Client/UI")
	local V2=roblox.Vector2
	for _,size in {{1920,1080},{978,646},{844,390}} do
		local place=UI.resultPlace(V2.new(size[1],size[2]))
		local width=UI.RESULT_W*place.scale
		assert(place.aside and width<=size[1]*.56 and UI.RESULT_FULL*place.scale<=size[2],size[1].."x"..size[2]..": the page is too large")
		assert(size[1]-width-24*place.scale>size[1]*.4,"no room for him")
	end
	assert(not UI.resultPlace(V2.new(390,844)).aside,"a phone held upright: the page is not in the middle")
end)

-- (23/12, F67)
test("the opponent against the lens clears, and comes back as he was",function()
	assert(Camera.foeClear(V.new(0,5,0),V.new(0,3,2))>.8,"his hair fills the screen")
	assert(Camera.foeClear(V.new(0,5,0),V.new(0,3,9))==0,"he fades across the street")
	local part={LocalTransparencyModifier=0,Name="Hair",IsA=function(_,c) return c=="BasePart" end,Parent=true}
	local hidden={LocalTransparencyModifier=1,Name="Hidden",IsA=function(_,c) return c=="BasePart" end,Parent=true}
	local body={GetDescendants=function() return {part,hidden} end}
	local cam=Camera.new()
	local faded=cam:fadeBody(nil,body,.6)
	assert(math.abs(part.LocalTransparencyModifier-.6)<1e-6 and hidden.LocalTransparencyModifier==1,"fade")
	assert(cam:fadeBody(faded,body,0)==nil and part.LocalTransparencyModifier==0 and hidden.LocalTransparencyModifier==1,"not given back")
end)

test("locked: Neji's chakra launcher (66 studs up) keeps the opponent in frame",function()
	local _,a,b,cam=setup(6)
	cam:setLocked(true)
	run(cam,a,b,40,{})
	-- The flight (Studio take 1: 2.44 s, peak ~66 studs over the floor).
	b.reaction="Launched";b.airborne=true
	local off=0
	for f=1,150 do
		local t=f/60
		local y=math.max(0,58*t*1.6-0.5*48*t*t*1.6)
		b.root.CFrame=H.C.new(b.root.Position.X,3+y,b.root.Position.Z)
		run(cam,a,b,1,{})
		if not onScreen(b.root.Position+V.new(0,2.6,0),1) then off+=1 end
	end
	if CALIBRATE then print(("  launcher: opponent off screen %d of 150 frames"):format(off)) end
	assert(off<=15,("the opponent left the frame for %d of 150 frames"):format(off))
	assert(onScreen(a.root.Position,0),"the player left the frame")
end)

test("locked, back to the arena wall: the lens swings along it and keeps the player in view",function()
	local _,a,b,cam=setup(10)
	-- The wall on +X just behind the player, the opponent toward -X.
	local wall=H.addWall(12)
	a.root.CFrame=H.C.lookAt(V.new(10,3,0),V.new(-10,3,0))
	b.root.CFrame=H.C.lookAt(V.new(-10,3,0),V.new(10,3,0))
	cam:setLocked(true)
	run(cam,a,b,120,{})
	local seen=onScreen(a.root.Position+V.new(0,1,0),2)
	local side=camera.CFrame.Position.X
	H.clearWalls()
	local _=wall
	if CALIBRATE then print(("  wall: player on screen %s, lens x %.1f, swing %.2f"):format(tostring(seen),side,cam.wallYaw or 0)) end
	assert(side<12,"the lens went through the wall")
	assert(seen,"the player is still off screen with his back to the wall")
	assert(onScreen(b.root.Position,2),"the swing lost the opponent")
end)

-- How far down the lens looks (degrees).
local function pitch() return math.deg(math.asin(math.clamp(-camera.CFrame.LookVector.Y,-1,1))) end
test("(26/12, a first evening played blind: seen from straight above, a house in his back) in a street the lens swings along the house; over it only a little",function()
	local STREET={site={street=true}}
	local _,a,b,cam=setup(10)
	local house=H.addBox(V.new(27,20,0),V.new(30,40,60),"House");house.attributes.NinjaWall=true
	a.root.CFrame=H.C.lookAt(V.new(10,3,0),V.new(-10,3,0))
	b.root.CFrame=H.C.lookAt(V.new(-10,3,0),V.new(10,3,0))
	cam:setLocked(true)
	run(cam,a,b,150,STREET)
	local down,high=pitch(),camera.CFrame.Position.Y
	local both=onScreen(a.root.Position+V.new(0,1,0),2) and onScreen(b.root.Position,2)
	-- the mouse's own lens, the same house: it cannot swing, it rises 8 at most
	local _,a2,b2,free=setup(10)
	a2.root.CFrame=H.C.lookAt(V.new(10,3,0),V.new(-10,3,0));b2.root.CFrame=H.C.lookAt(V.new(-10,3,0),V.new(10,3,0))
	free:setLocked(true);free:setLocked(false)
	run(free,a2,b2,150,STREET)
	local freeDown=pitch()
	H.clearBoxes()
	if CALIBRATE then print(("  house in his back: %.0f degrees down, lens at %.1f, swing %.2f, both on screen %s; free %.0f degrees, crane %.1f"):format(down,high,cam.wallYaw or 0,tostring(both),freeDown,free.crane or 0)) end
	assert(down<32,("locked, the lens looks %.0f degrees down"):format(down))
	assert(both,"locked, one of the two left the frame")
	assert((free.crane or 0)<=8.01 and freeDown<48,("free, the lens looks %.0f degrees down"):format(freeDown))
	assert(Camera.rise({0,4,8},function() return false end)==0,"nothing clear, and it rises to the last step")
end)

test("(26/12, F7: a post over his ninja, the lens in and out as they go by) a post never brings the lens in; there for good, the locked lens steps aside",function()
	local _,a,b,cam=setup(10)
	a.root.CFrame=H.C.lookAt(V.new(10,3,0),V.new(-10,3,0))
	b.root.CFrame=H.C.lookAt(V.new(-10,3,0),V.new(10,3,0))
	cam:setLocked(true)
	run(cam,a,b,120,{})
	local lens,distance=camera.CFrame.Position,(camera.CFrame.Position-a.root.Position).Magnitude
	-- a lantern's post, on the very line from the lens to the pair, four studs before the lens
	local at=lens:Lerp(cam.focus or a.root.Position,.35)
	local post=H.addBox(V.new(at.X,20,at.Z),V.new(.9,60,.9),"Post");post.attributes.NinjaWall=true
	local nearest=math.huge
	run(cam,a,b,8,{},function() nearest=math.min(nearest,(camera.CFrame.Position-a.root.Position).Magnitude) end)
	assert(nearest>distance-1.5,("the post brought the lens in to %.1f studs (%.1f before)"):format(nearest,distance))
	run(cam,a,b,120,{},function() nearest=math.min(nearest,(camera.CFrame.Position-a.root.Position).Magnitude) end)
	local eye,body=camera.CFrame.Position,a.root.Position+V.new(0,1,0)
	local hides=H.workspace:Raycast(body,eye-body,{})
	local swing=cam.wallYaw or 0
	H.clearBoxes()
	if CALIBRATE then print(("  post: nearest %.1f of %.1f, swing %.2f, still over him %s"):format(nearest,distance,swing,tostring(hides~=nil))) end
	assert(nearest>distance-2,"the lens came in for a post")
	assert(math.abs(swing)>.1 and math.abs(swing)<.8,("a swing of %.2f"):format(swing))
	assert(not hides,"the post is still over him")
	assert(onScreen(b.root.Position,2),"the swing lost the opponent")
	-- and a wall is no post
	local reach=V.new(20,0,0)
	local wall=H.addBox(V.new(10,3,0),V.new(1,20,30),"Wall")
	local hit=H.workspace:Raycast(V.new(0,3,0),reach,{})
	assert(hit and not Camera.post(V.new(0,3,0),reach,hit,{}),"a wall passes for a post")
	H.clearBoxes()
	local _=wall
end)

test("pad, free, backed into the arena wall: the lens swings along it too",function()
	local _,a,b,cam=setup(10)
	H.addWall(12)
	a.root.CFrame=H.C.lookAt(V.new(10,3,0),V.new(-10,3,0))
	b.root.CFrame=H.C.lookAt(V.new(-10,3,0),V.new(10,3,0))
	run(cam,a,b,150,{gamepad=true})
	local seen=onScreen(a.root.Position+V.new(0,1,0),2)
	local side=camera.CFrame.Position.X
	H.clearWalls()
	if CALIBRATE then print(("  free pad wall: player on screen %s, lens x %.1f, swing %.2f"):format(tostring(seen),side,cam.wallYaw or 0)) end
	assert(side<12,"the lens went through the wall")
	assert(seen,"free on a pad, the player is still off screen with his back to the wall")
	assert(onScreen(b.root.Position,2),"free on a pad, the swing lost the opponent")
end)

-- (08/11, F7 tool, finding 7: the lens behind a tree trunk hid the player) A
-- field tree is an invisible box (World) carrying the Blender tree
-- (ArenaMeshData "Tree": trunk and crown pieces, sizes at scale 1).
local function fieldTree(at,scale)
	local R=H.roblox
	local folder=R.Instance.new("Folder");folder.Name="Match"
	local yard=R.Instance.new("Folder");yard.Name="Courtyard";yard.Parent=folder
	local box=R.Instance.new("Part");box.Name="Field tree";box.Transparency=1;box.LocalTransparencyModifier=0
	box.Size=V.new(2.2,15,2.2)*scale;box.Position=at+V.new(0,7.5*scale,0);box.Parent=yard
	local function piece(name,offset,size)
		local p=R.Instance.new("MeshPart");p.Name="Tree_"..name;p.LocalTransparencyModifier=0;p.Size=size*scale;p.Position=at+offset*scale;p.Parent=box
		return p
	end
	return folder,box,piece("Trunk",V.new(-.2,9.77,.19),V.new(7.51,19.54,9.49)),piece("Leaves",V.new(.3,19.16,-.22),V.new(18.7,13.1,21.9))
end

test("a field tree's trunk across the line from the lens to the player fades; its crown overhead stays",function()
	local cam=Camera.new()
	local folder,_,trunk,leaves=fieldTree(V.new(0,0,14),.85)
	-- The lens behind the trunk, at body height (the line crosses the trunk
	-- 4 studs up, its centre is 8 studs up).
	cam:fadeDecor(folder,V.new(0,3,0),nil,V.new(0,5,24),1)
	assert(trunk.LocalTransparencyModifier>=.69,"the trunk between the lens and the player stayed opaque")
	assert(leaves.LocalTransparencyModifier<.01,"the crown above the line faded")
	-- The line well beside the tree: the trunk comes back.
	cam:fadeDecor(folder,V.new(12,3,0),nil,V.new(12,5,24),2)
	assert(trunk.LocalTransparencyModifier<.01,"the trunk stayed faded once out of the line")
end)

test("the lens's ray stopped by a tree's invisible box fades the tree it carries; a visible prop fades alone",function()
	local _,box,trunk,leaves=fieldTree(V.new(0,0,14),.85)
	local faded={}
	Camera.fadeHit(box,faded)
	assert(faded[box] and faded[trunk] and faded[leaves],"the Blender tree under the invisible box was not faded")
	local R=H.roblox
	local crate=R.Instance.new("Part");crate.Name="Crate"
	local lid=R.Instance.new("Part");lid.Parent=crate
	local only={}
	Camera.fadeHit(crate,only)
	assert(only[crate] and not only[lid],"a visible prop faded what it carries")
end)

-- (26/11, passe 3, seen in the forest) a part another layer hid stays hidden
test("a lens never shows a part another layer hid (the rogues' statues)",function()
	local Camera=H.load("Client/Camera")
	local hidden={LocalTransparencyModifier=1}
	local prop={LocalTransparencyModifier=0}
	local out=Camera.keepHidden({[hidden]=true,[prop]=true},nil)
	assert(out[prop] and not out[hidden],"a hidden statue faded to .72")
	-- what this lens faded itself (at .72) stays its own
	prop.LocalTransparencyModifier=.72
	assert(Camera.keepHidden({[prop]=true},{[prop]=true})[prop],"its own fade dropped")
end)

test("the lens free, two blows in the air: the key that locks on him is named, three times a duel at most",function()
	local cam=setmetatable({locked=false},{__index=Camera})
	cam:missed(false,10);assert(not cam:lockWord(10),"one miss says nothing")
	cam:missed(true,11);cam:missed(false,12);assert(not cam:lockWord(12),"a blow that lands starts the count again")
	cam:missed(false,13);assert(cam:lockWord(14) and not cam:lockWord(17),"named, then gone")
	for t=20,200 do cam:missed(false,t) end
	assert(cam.lockTold==3,"told "..tostring(cam.lockTold).." times")
	cam=setmetatable({locked=true},{__index=Camera})
	cam:missed(false,1);cam:missed(false,2);assert(not cam:lockWord(2),"locked, nothing to say")
end)
print(("CameraFeel: %d passed"):format(passed))
