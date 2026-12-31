-- On the walls and through them (27/11, François: « course latérale sur les
-- murs, une vraie adaptation au mur, qu'on puisse combattre sur les murs à la
-- perpendiculaire ; je veux des dégâts de combat, les maisons se cassent lors
-- des combats en ville »). Headless: the duel's stand on a wall (Server/Motor),
-- the strings fought there, the leap off; a house's wall broken through
-- (Server/WorldReaction.breach, Client/HouseBreakFX); the walker's run along a
-- wall and his stand on it (Client/HubMove). The look of it is a Studio check.
local H=require("./Harness")
local roblox=require("@lune/roblox")
local CFrame,Vector3=roblox.CFrame,roblox.Vector3
local Instance,Enum=roblox.Instance,roblox.Enum
local V=H.V
local Motor=H.load("Server/Motor")
local Config=H.load("Shared/Config")
local WR=H.load("Server/WorldReaction")
local passed=0
local function test(name,fn)
	H.clearWalls()
	local ok,err=pcall(fn)
	H.clearWalls()
	if ok then passed+=1;print("PASS "..name) else print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
end
local function near(a,b,eps) return (a-b).Magnitude<=(eps or 1e-3) end

test("the stick on a wall: into it up, away from it down, sideways along it",function()
	local n=V.new(-1,0,0)
	assert(near(Motor.wallStick(V.new(1,0,0),n),V.new(0,1,0)),"into the wall is not up")
	assert(near(Motor.wallStick(V.new(-1,0,0),n),V.new(0,-1,0)),"away from the wall is not down")
	local side=Motor.wallStick(V.new(0,0,1),n)
	assert(math.abs(side.Y)<1e-3 and math.abs(math.abs(side.Z)-1)<1e-3,"sideways is not along the wall")
	assert(Motor.wallStick(V.zero,n).Magnitude==0,"no stick, a walk")
	-- the look on the wall: toward the opponent laid on it, else up it
	assert(near(Motor.wallLook(n,V.new(0,10,0),V.new(-5,10,6)),V.new(0,0,1)),"the look is not laid on the wall")
	assert(near(Motor.wallLook(n,V.new(0,10,0),nil),V.new(0,1,0)),"no opponent: up the wall")
end)

local function onWall(fighter)
	H.addWall(10)
	local c,a,b=H.duel(fighter or "Leaf","Mirage")
	c:relocate(a,V.new(8,3,0));c:relocate(b,V.new(-60,3,60))
	a.playerInput=true
	a.move=V.zero;H.step(c,.01)
	a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position+V.new(1,0,0))
	a.locomotion=V.new(30,0,0);a.move=V.new(1,0,0)
	H.step(c,.01)
	assert(a.wall,"no run up the wall")
	for _=1,300 do H.step(c,.01);if a.wall and a.wall.mode=="stand" then break end end
	return c,a,b
end

test("a run up a wall that runs out with the stick still into it stands on it, at a right angle",function()
	local c,a=onWall()
	assert(a.wall and a.wall.mode=="stand","it did not stand on the wall: "..tostring(a.wall and a.wall.mode))
	H.step(c,.05)
	assert(a.root.CFrame.UpVector.X<-.9,"the body's up is not the wall's normal: "..tostring(a.root.CFrame.UpVector))
	assert(a.root.Position.X<10 and a.root.Position.X>10-Motor.standHeight(a)-.5,"the feet are not on the wall")
	assert(a.airborne==false,"standing on the wall is not standing")
	-- the stick still into it: it walks up it
	local y=a.root.Position.Y
	H.step(c,.3)
	assert(a.root.Position.Y>y+2,"the stick into the wall does not walk up it")
	-- the stick let go: it holds there
	a.move=V.zero;H.step(c,.1);y=a.root.Position.Y
	H.step(c,.5)
	assert(a.wall and math.abs(a.root.Position.Y-y)<.3,"standing still, it slides on the wall")
end)

-- (27/11, passe 4, François: « on doit pouvoir vraiment se fighter et
-- continuer le combat sur un mur ») a light blow taken on the wall keeps the
-- body there; a heavy one throws it off
test("on the wall a light blow taken keeps the body there, a heavy one throws it off",function()
	local Combat=H.load("Server/Combat")
	local c,a,b=onWall()
	a.move=V.zero
	H.step(c,.1)
	-- the opponent comes up beside him on the wall
	b.root.CFrame=CFrame.new(a.root.Position+V.new(0,0,2.5))
	assert(Combat.staysOnWall(a,false) and not Combat.staysOnWall(a,true),"the rule")
	local hp=a.health
	assert(c:damage(b,a,4,false,false),"the light blow did not land")
	assert(a.health<hp,"no damage")
	H.step(c,.3)
	assert(a.wall and a.wall.mode=="stand" and a.root.CFrame.UpVector.X<-.9,"a light blow threw him off the wall")
	-- the stun over, he fights on up there
	H.step(c,.6)
	assert(c:request(a,"Attack"),"no strike back on the wall")
	H.step(c,.05)
	assert(a.wall and a.wall.mode=="stand","his strike back threw him off the wall")
	-- the heavy throws him off
	H.step(c,.8)
	c:damage(b,a,10,true,false)
	H.step(c,.05)
	assert(not a.wall,"the heavy left him on the wall")
end)

test("on the wall the string is fought there, then the jump leaps off it upright",function()
	local c,a=onWall()
	a.move=V.zero
	assert(c:request(a,"Attack"),"no strike on the wall")
	H.step(c,.05)
	assert(a.wall and a.wall.mode=="stand","the strike threw it off the wall")
	assert(a.attackName=="Light1","the strike on the wall is not the string's: "..tostring(a.attackName))
	H.step(c,.5)
	assert(a.wall and a.root.CFrame.UpVector.X<-.9,"after the strike the body is no longer on the wall")
	c:request(a,"Jump")
	assert(not a.wall,"the jump did not leave the wall")
	assert(a.root.CFrame.UpVector.Y>.9,"off the wall the body is not upright")
	assert(a.hum.PlatformStand~=true,"off the wall its own physics are not back")
end)

test("a house's wall breaks through under a heavy blow, the hole grows, a light blow only knocks",function()
	local WorldReaction=H.load("Server/WorldReaction")
	local stage=Instance.new("Folder")
	local feed={}
	local c={match={folder=stage},now=0,pushImpact=function(_,at,style,heavy,extra) table.insert(feed,{at=at,style=style,extra=extra}) end}
	local wall=Instance.new("Part");wall.Name="Solid1";wall.Size=Vector3.new(2,14,20);wall.CFrame=CFrame.new(0,7,0)
	wall.Material=Enum.Material.Plaster;wall.Transparency=1;wall:SetAttribute("WorldMaterial","house");wall.Parent=stage
	local light=WorldReaction.impact(c,{part=wall,position=Vector3.new(1,5,0),normal=Vector3.new(1,0,0),energy=20,contact="blunt"})
	assert(not (light and light.breach),"a light blow broke a house")
	local r=WorldReaction.impact(c,{part=wall,position=Vector3.new(1,5,0),normal=Vector3.new(1,0,0),energy=70,contact="blunt",direction=Vector3.new(-1,0,0)})
	assert(r and r.breach,"a heavy blow did not break through")
	local hole=r.breach
	assert(hole.part and hole.part.Name=="Breach" and hole.part.Parent~=nil,"the hole is not drawn")
	assert(feed[#feed].style=="housebreak" and feed[#feed].extra.size==hole.size,"the client is not told")
	local first=hole.size
	local again=WorldReaction.impact(c,{part=wall,position=Vector3.new(1,5.5,.5),normal=Vector3.new(1,0,0),energy=60,contact="blunt"})
	assert(again.breach==hole and hole.size>first,"a second blow next to it did not make it bigger")
	assert(wall.Parent==stage and wall.Size==Vector3.new(2,14,20),"the wall's own part changed")
	-- never more than Count holes, the oldest goes (and never the wall with it)
	for k=1,Config.World.Breach.Count+3 do
		WorldReaction.impact(c,{part=wall,position=Vector3.new(1,5,-9+k*1.4+20),normal=Vector3.new(1,0,0),energy=40,contact="blunt"})
	end
	assert(#WorldReaction.state(c).breaches<=Config.World.Breach.Count,"too many holes")
	assert(wall.Parent==stage,"an old hole took the wall with it")
	-- (27/11, the OUTILLEUR's robot: 16 houses opened by the bot's blows that
	-- only met a wall) a fist's blow opens a house only when it is huge; a
	-- body thrown in (the same weight) does
	local c2={match={folder=stage},now=0,pushImpact=function() end}
	local fist=WorldReaction.impact(c2,{part=wall,position=Vector3.new(1,9,6),normal=Vector3.new(1,0,0),energy=51,contact="blunt",strike=true})
	assert(not (fist and fist.breach),"a heavy fist that only met the wall opened the house")
	local body=WorldReaction.impact(c2,{part=wall,position=Vector3.new(1,9,6),normal=Vector3.new(1,0,0),energy=51,contact="blunt"})
	assert(body and body.breach,"a body thrown into the house did not open it")
	local huge=WorldReaction.impact(c2,{part=wall,position=Vector3.new(1,4,-7),normal=Vector3.new(1,0,0),energy=Config.World.Breach.StrikeEnergy,contact="blunt",strike=true})
	assert(huge and huge.breach,"the biggest blow did not open the house")
end)

-- (18/12, the CM's pilot « WATCH THE WALL », q02: the breach opened, « Naruto
-- reste collé au mur ») a body thrown fast into a house goes into the hole it
-- opens, the hole grows to its size, it stays in its pin, then falls out in
-- front of the wall; thrown slowly, it splats on the wall as before
local function thrown(speed)
	local wall=H.addWall(10)
	wall.attributes.WorldMaterial="house";wall.Material=Enum.Material.Plaster
	local c,a,b=H.duel("Leaf","Legion")
	c:relocate(a,V.new(-6,3,0));c:relocate(b,V.new(4,3,0))
	b.root.CFrame=CFrame.new(V.new(4,5,0))
	b.reaction="Knockback";b.reactionStartedAt=c.now;b.reactionUntil=c.now+1.2
	b.reactionVelocity=V.new(speed,10,0);b.airborne=true;b.flung=true;b.reactionSource=a
	return c,a,b,wall
end
test("a body thrown into a house goes into the hole, then falls out in front of it",function()
	local Through=Config.Wall.Through
	local c,a,b=thrown(48)
	local health=b.health
	for _=1,40 do H.step(c,.01);if b.embedded then break end end
	assert(b.embedded,"the body stayed on the wall's face")
	assert(b.reaction=="WallSplat" and b.root.Position.X>10+Through.Depth-.1,"not in the wall: x="..b.root.Position.X)
	assert(b.root.CanCollide==false and b.root.Anchored==true,"its root still collides, or is not held, inside the wall")
	assert(b.health<health,"going through the wall did no damage")
	local hole=WR.state(c).breaches[1]
	assert(hole and hole.size>=Through.Hole,"the hole is not the body's size: "..tostring(hole and hole.size))
	-- held in its pin, then out in front of the hole, colliding again
	H.step(c,Through.Hold*.5)
	assert(b.embedded and b.root.Position.X>10,"it left the wall before its pin was over")
	for _=1,200 do H.step(c,.02);if not b.embedded and not b.airborne then break end end
	assert(not b.embedded and b.root.CanCollide==true and b.root.Anchored==false,"still in the wall, or its root does not collide, or stays anchored")
	assert(b.root.Position.X<10-1,"it did not come out in front of the wall: x="..b.root.Position.X)
	assert(math.abs(b.root.Position.Y-3)<.6,"it is not down on the floor: y="..b.root.Position.Y)
end)
test("thrown slowly into a house, the body splats on its face as before",function()
	local c,a,b=thrown(22)
	for _=1,60 do H.step(c,.01);if b.reaction=="WallSplat" then break end end
	assert(b.reaction=="WallSplat" and not b.embedded and b.root.Position.X<10,"a slow body went into the house")
end)
test("knocked out into a house, the body stays in the wall",function()
	local c,a,b=thrown(48)
	b.health=0;b.state="Defeated";b.koFlight={at=c.now};b.root.Anchored=true
	for _=1,60 do H.step(c,.01);if b.embedded then break end end
	assert(b.embedded,"the K.O. did not take the body into the wall")
	H.step(c,3)
	assert(b.embedded and b.root.Position.X>10,"the K.O.'d body came out of the wall")
end)
-- (18/12, the ANIMATEUR's pilot measures: the DYNAMIC ENTRY knocks Naruto
-- out into the wall) The final blow flies at 30 to 38 studs/s: at an angle to
-- the house it went under Through.Speed and splatted on the hole it opened.
test("the final blow's flight at an angle into a house still goes through the hole",function()
	local c,a,b=thrown(30.4)
	local ang=math.rad(30)
	b.health=0;b.state="Defeated";b.koFlight={at=c.now};b.root.Anchored=true
	b.reactionVelocity=V.new(math.cos(ang)*30.4,22,math.sin(ang)*30.4)
	for _=1,80 do H.step(c,.01);if b.embedded then break end end
	assert(b.embedded,"the K.O.'d body splatted on the hole it opened")
	assert(#WR.state(c).breaches==1,"no hole")
end)
-- (19/12, the CM's W1) The body in the hole shows from the street: the back
-- in the wall, not the whole body behind it (3.2 studs: a black hole).
test("the body in the hole stays in sight from the street",function()
	local c,a,b=thrown(48)
	for _=1,60 do H.step(c,.01);if b.embedded then break end end
	assert(b.embedded,"not in the wall")
	local inside=b.root.Position.X-10
	assert(inside>.8 and inside<2,"the body's centre "..inside.." studs into the wall: out of sight from the street")
end)
test("a new round takes a body out of the wall",function()
	local c,a,b=thrown(48)
	for _=1,40 do H.step(c,.01);if b.embedded then break end end
	assert(b.embedded,"no body in the wall")
	local Matches=H.load("Server/Matches")
	local fakeSession={combat=c,epoch=1,round=1,origin=V.zero}
	pcall(Matches.resetRound,setmetatable({},{__index=Matches}),fakeSession)
	assert(not b.embedded and b.root.CanCollide==true,"the next round's body is still in the wall")
end)

test("what flies out of the hole: plaster, boards, tiles from high up, more for a bigger hole",function()
	local House=H.load("Client/HouseBreakFX")
	local function rng() local x=.37 return {NextNumber=function() x=(x*9301+.49297)%1 return x end} end
	local small=House.pieces(3.2,V.new(1,0,0),V.new(-1,0,0),rng(),false)
	local big=House.pieces(7,V.new(1,0,0),V.new(-1,0,0),rng(),true)
	assert(#big>#small and #small>=10,"the burst does not grow with the hole")
	local kinds={}
	for _,p in big do kinds[p.kind]=true;assert(p.velocity.X>0,"a piece flies into the wall") end
	assert(kinds.plaster and kinds.board and kinds.tile,"missing pieces: "..table.concat((function() local t={} for k in kinds do table.insert(t,k) end return t end)(),","))
end)

test("the walker: along a wall he runs on it, the jump kicks off it; a stand on it, the kick off",function()
	local Move=H.load("Client/HubMove")
	local m=Move.new()
	local wall={normal=V.new(-1,0,0),part={}}
	-- straight into it: that is the run up it, not along
	assert(Move.sideStart(m,0,{wall=wall,dir=V.new(1,0,0),speed=30,air=true})==nil,"straight in ran along")
	local v=Move.sideStart(m,0,{wall=wall,dir=V.new(.3,0,1).Unit,speed=30,air=true})
	assert(v and v.Z>30 and v.Y>0,"no run along the wall")
	assert(m.side.side==1 or m.side.side==-1)
	local v2,what=Move.sideStep(m,.3,{wall=wall})
	assert(what=="run" and v2.Z>0,"the run along stopped")
	local _,spent=Move.sideStep(m,5,{wall=wall})
	assert(spent=="spent" and m.side==nil and m.leapUsed==false,"the run along never ends")
	assert(Move.sideStart(m,5.1,{wall=wall,dir=V.new(.3,0,1).Unit,speed=30,air=true})==nil,"twice on one jump")
	Move.landed(m)
	assert(Move.sideStart(m,6,{wall=wall,dir=V.new(.3,0,1).Unit,speed=30,air=true}),"the ground did not give it back")
	local kick=Move.sideKick(m,6.2)
	assert(kick and kick.X<0 and kick.Y>0,"the kick off a run along")
	-- standing on it
	Move.standStart(m,7,wall,1)
	assert(m.stand and near(m.stand.look,V.new(0,1,0)),"no stand on the wall")
	assert(near(Move.wallStick(V.new(1,0,0),wall.normal),V.new(0,1,0)),"the walker's stick into the wall is not up")
	local off=Move.standKick(m,7.5)
	assert(off and off.X<0 and m.stand==nil,"no kick off the wall he stood on")
end)

-- (27/11, passe 4) in a street a thrown body goes a little past the ring, to
-- the houses round it; in the arena the edge is where it was
test("a body thrown in a street goes past the ring to the houses; the arena's edge stays",function()
	local c,a=H.duel("Leaf","Mirage")
	local arena=c:reach()
	c.match.radius=30
	assert(c:reach()==30,"a master's ground lost its edge")
	c.match.site={key="Plaza",street=true}
	assert(c:reach()==30+Config.World.StreetOverflow,"the street's ring holds the body")
	local q=c:clamp(V.new(39,3,0))
	assert(math.abs(q.X-39)<1e-3,"a body past the ring was pulled back onto it")
	c.match.radius=nil;c.match.site=nil
	assert(c:reach()==arena,"the arena's edge moved")
end)

-- (27/11, the OUTILLEUR's robot on the walls: the bot stood on a wall at the
-- ground's height up to 8 s, striking the air) standing on a wall is up it;
-- and the bot comes down soon when its opponent is not up there with it
test("no stand at the foot of a wall; the bot comes down when its opponent is not on the wall",function()
	local c,a,b=onWall()
	assert(a.wall and a.wall.mode=="stand","no stand")
	assert(a.root.Position.Y>=c.match.origin.Y+3+Config.Wall.StandMin,"it stood lower than StandMin")
	-- at the foot: refused
	local wall=a.wall
	local saved=a.root.CFrame
	a.root.CFrame=CFrame.new(a.root.Position.X,c.match.origin.Y+3.5,a.root.Position.Z)
	wall.mode="climb"
	assert(Motor.stand(a,c,c.now,{Instance=wall.part,Normal=wall.normal})==false,"it stood at the foot of the wall")
	a.root.CFrame=saved;wall.mode="stand"
	-- the bot on the wall, its opponent on the ground beside it: it comes down
	local AI=H.load("Server/AI")
	a.playerInput=false
	local brain=AI.new(c,a,3)
	brain.openedAt=-math.huge -- (past an easy bot's opening beat)
	b.wall=nil;c:relocate(b,V.new(4,3,3))
	local t=0
	while a.wall and t<3 do brain:update(c.now);H.step(c,.05);t+=.05 end
	assert(not a.wall,"the bot stayed on the wall "..t.." s while its opponent was on the ground")
	assert(t<2.5,"the bot stayed "..t.." s on the wall")
end)

-- (18/12, the CM's pilot « WATCH THE WALL », P4: « un jutsu raté qui
-- rencontre un mur le perce ») Naruto's Rasengan released at the avatar, his
-- back to a house; the AfterImage takes him behind Naruto once the blow is
-- out: the blow runs on into the house and breaks it (it stopped dead, the
-- body 3 studs behind it).
test("a Rasengan the AfterImage dodges runs on into the house behind and breaks it",function()
	local DevHooks=H.load("Server/DevHooks")
	local wall=H.addWall(10)
	wall.attributes.WorldMaterial="house";wall.Material=Enum.Material.Plaster
	local c,naruto,lee=H.duel("Legion","Leaf")
	c:relocate(lee,V.new(7,3,0));c:relocate(naruto,V.new(-2,3,0))
	naruto.root.CFrame=CFrame.lookAt(naruto.root.Position,naruto.root.Position+V.new(1,0,0))
	lee.root.CFrame=CFrame.lookAt(lee.root.Position,lee.root.Position+V.new(-1,0,0))
	naruto.chakra=100;lee.chakra=100
	assert(DevHooks.press(c,naruto,"Technique2",lee.root.Position,nil),"no Rasengan")
	local t,released,dodged,breached=0,false,false,nil
	while t<2.5 do
		H.step(c,.02);t+=.02
		if not released and naruto.bodyState then
			released=true
			assert(DevHooks.press(c,naruto,"Attack",lee.root.Position,nil),"the held Rasengan is not released")
		end
		-- the AfterImage once the blow is on its way (committed). (26/12: his rush is wound up longer, it is on him by the time
		-- it strikes: he goes as it comes)
		if released and not dodged and (naruto.state=="Active" or naruto.state=="Startup" and naruto.root.Position.X>.5) then
			dodged=true
			assert(DevHooks.press(c,lee,"Dodge",lee.root.Position,{chakra=true}),"no AfterImage")
		end
		if not breached and #WR.state(c).breaches>0 then breached=naruto.root.Position end
	end
	assert(dodged,"the blow never came out")
	assert(lee.health>=lee.def.Health-.01,"the Rasengan found him")
	assert(breached,"the Rasengan did not break the house (Naruto stopped at x="..naruto.root.Position.X..")")
	assert(naruto.root.Position.X>6.5,"Naruto did not run on to the wall: x="..naruto.root.Position.X)
end)
-- (19/12, INBOX-CM-LOOKUP2, the CM's takes UP_1 to UP_6 in BackAlley: the
-- ground floor's awning of a house, y 8.5 to 9.8 and 4 studs out of its
-- front, stopped the climb at the head; the body fell, nobody could go up)
-- he swings out round its edge, up onto it, never through it; on top, the
-- stick still into the house, he runs on up the front above it
test("a house's awning over a climb: round its edge and onto it, then on up the front",function()
	H.addWall(10)
	H.clearBoxes()
	local awning=H.addBox(V.new(8,9.15,0),V.new(4,1.3,400),"Solid2")
	local ok,err=pcall(function()
		local c,a,b=H.duel("Leaf","Mirage")
		c:relocate(a,V.new(8,3,0));c:relocate(b,V.new(-60,3,60))
		a.playerInput=true
		a.move=V.zero;H.step(c,.01)
		a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position+V.new(1,0,0))
		a.locomotion=V.new(30,0,0);a.move=V.new(1,0,0)
		H.step(c,.01)
		assert(a.wall and a.wall.mode=="climb","no climb up the house: "..tostring(a.wall and a.wall.mode))
		local function inAwning(p)
			-- (20/12) standing on the wall the body lies flat out from it: its
			-- height there is its width, not its feet to its head
			local lo,hi=p.Y-Motor.standHeight(a)+.1,p.Y+Motor.HEAD-.1
			if a.wall and a.wall.mode=="stand" then lo,hi=p.Y-Motor.BODY_W*.5+.1,p.Y+Motor.BODY_W*.5-.1 end
			return p.X+Motor.BODY_W*.5>6+.05 and p.X-Motor.BODY_W*.5<10 and hi>8.5 and lo<9.8
		end
		local ledged,fell=false,false
		for _=1,200 do
			H.step(c,.01)
			if a.ledge then ledged=true end
			assert(not inAwning(a.root.Position),"the body went into the awning at "..tostring(a.root.Position))
			if ledged and not a.ledge then break end
			if not a.wall and not a.ledge and a.root.Position.Y<6 then fell=true;break end
		end
		assert(ledged and not fell,"it did not get onto the awning (fell: "..tostring(fell)..")")
		local stand=Motor.standHeight(a)
		assert(math.abs(a.root.Position.Y-(9.8+stand))<.3,"not standing on the awning: y="..a.root.Position.Y)
		assert(a.root.Position.X>6 and a.root.Position.X<10,"not on the awning: x="..a.root.Position.X)
		-- the stick still into the house: standing on the awning, or already on
		-- up its front from there
		assert(a.airborne==false or a.wall~=nil,"on the awning and falling")
		local y=a.root.Position.Y
		local climbed=false
		for _=1,60 do H.step(c,.01);if a.wall and a.root.Position.Y>y+1 then climbed=true;break end end
		assert(climbed,"it did not run on up the house from the awning")
		-- the stick let go on the way: he stays standing on the awning
		a.wall=nil;a.wallNext=0
		c:relocate(a,V.new(8,3,0))
		a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position+V.new(1,0,0))
		a.locomotion=V.new(30,0,0);a.move=V.new(1,0,0)
		H.step(c,.01)
		for _=1,200 do H.step(c,.01);if a.ledge then a.move=V.zero end;if a.root.Position.Y>9.8 and not a.ledge and not a.wall then break end end
		for _=1,40 do H.step(c,.01) end
		assert(math.abs(a.root.Position.Y-(9.8+stand))<.3 and a.airborne==false,"let go, he did not stand on the awning: y="..a.root.Position.Y.." airborne="..tostring(a.airborne))
		-- a ceiling with no top to stand on (a deep porch): no vault, a fall
		H.clearBoxes()
		local deep=H.addBox(V.new(4,9.15,0),V.new(12,1.3,400),"Porch")
		c:relocate(a,V.new(8,3,0));a.wall=nil;a.wallNext=0
		a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position+V.new(1,0,0))
		a.locomotion=V.new(30,0,0);a.move=V.new(1,0,0)
		H.step(c,.01)
		local got=false
		for _=1,120 do H.step(c,.01);if a.ledge then got=true end end
		assert(not got,"it got round a porch 12 studs deep")
		assert(not inAwning(a.root.Position) and a.root.Position.Y<8.5,"it went into the porch: "..tostring(a.root.Position).." "..tostring(a.wall and a.wall.mode))
		local _=deep
	end)
	H.clearBoxes()
	local _=awning
	assert(ok,err)
end)

-- (19/12, INBOX-CM-LOOKUP3: hit by Lee's string, the avatar faced him, his
-- back to the wall; his run to it was refused while he turned round) backing
-- into a wall is still no wall run (B1); a player sprinting into it goes up
-- it whichever way he faced, turned to it; the motor says why it refuses
test("backing into a wall: no wall run; a player sprinting into it: up it, turned to it; the refusal named",function()
	H.addWall(10)
	local c,a,b=H.duel("Lion","Leaf")
	c:relocate(b,V.new(-60,3,60))
	local function backTo(sprint)
		a.wall=nil;a.wallNext=0
		c:relocate(a,V.new(8.2,3,0))
		a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position-V.new(1,0,0))
		a.playerInput=true;a.sprinting=sprint;a.move=V.new(1,0,0);a.locomotion=V.new(20,0,0)
	end
	backTo(false)
	assert(Motor.wallRefusal(a,c,c.now)=="facing away from it","the refusal: "..tostring(Motor.wallRefusal(a,c,c.now)))
	assert(not Motor.tryWall(a,c,c.now) and not a.wall,"backing into the wall ran up it")
	backTo(true)
	assert(Motor.wallRefusal(a,c,c.now)==nil,"a sprint into it refused: "..tostring(Motor.wallRefusal(a,c,c.now)))
	assert(Motor.tryWall(a,c,c.now) and a.wall and a.wall.mode=="climb","the sprint did not go up it")
	assert(a.root.CFrame.LookVector.X>.9,"he climbs it his back to it: "..tostring(a.root.CFrame.LookVector))
	-- the other refusals, in words
	backTo(true);a.wallNext=c.now+.3
	assert(string.find(Motor.wallRefusal(a,c,c.now) or "","wallNext",1,true),"the wait is not named")
	backTo(true);a.move=V.zero
	assert(Motor.wallRefusal(a,c,c.now)=="no stick","no stick")
	a.wall=nil
end)

-- (19/12, INBOX-CM-LOOKUP3: in the harness, a body pressed a little into a
-- wall walked through it on its next step; its own box starts inside the
-- wall and does not meet it) the wall is met from the body's centre too
test("a body a little inside a wall: its next step does not cross it",function()
	H.addWall(10)
	local c,a,b=H.duel("Leaf","Mirage")
	c:relocate(b,V.new(-60,3,60))
	for _,x in {8.9,9,9.05,9.2} do
		for _,air in {false,true} do
			c:relocate(a,V.new(x,if air then 4.8 else 3,0));a.airborne=air
			Motor.travel(a,c,V.new(1,0,0),1.2)
			assert(a.root.Position.X<=math.max(x,9)+1e-3,string.format("from x=%.2f (in the air: %s) it went to %.2f",x,tostring(air),a.root.Position.X))
		end
	end
	a.airborne=false
end)

-- (20/12, DEV in Studio: walking up a house's front, the body reached its top
-- and was thrown back into the street, a fall of 28 studs) at the top of a
-- wall with a roof behind it he goes over onto the roof and stands there;
-- a lone wall, no roof: the jump off it as before
test("walked up to a wall's top: over it onto the roof behind; a lone wall, a jump off",function()
	H.clearBoxes()
	local roof=H.addBox(V.new(16,40.5,0),V.new(12,1,400),"Roof")
	local ok,err=pcall(function()
		local c,a=onWall()
		assert(a.wall and a.wall.mode=="stand","not standing on the wall")
		a.move=V.new(1,0,0)
		local ledged,topY=false,nil
		for _=1,600 do
			H.step(c,.01)
			if a.ledge then ledged=true end
			if ledged and not a.ledge then break end
		end
		assert(ledged,"no way over the top: y="..a.root.Position.Y)
		for _=1,30 do H.step(c,.01) end
		local stand=Motor.standHeight(a)
		assert(math.abs(a.root.Position.Y-(41+stand))<.4 and a.root.Position.X>10,"not on the roof: "..tostring(a.root.Position))
		assert(a.airborne==false,"on the roof and falling")
		local _=topY
	end)
	H.clearBoxes()
	local _=roof
	assert(ok,err)
	-- no roof: the jump off the top
	local c,a=onWall()
	a.move=V.new(1,0,0)
	local off=false
	for _=1,600 do H.step(c,.01);if a.ledge then error("a way over a lone wall") end;if not a.wall then off=true;break end end
	assert(off,"never left the lone wall")
end)

-- (31/12, the OUTILLEUR in Studio: « Minato entre dans le mur d'une maison » in the first duel, in the street) Whoever vanishes
-- comes back on this side of the wall his opponent has his back to: the dodge of each, each jutsu that takes him there.
test("the opponent's back to a wall: a flash behind him comes out beside him, never in the wall; far from any wall nothing changes",function()
	local Flow=H.load("Server/ChakraFlow")
	local n=0
	for _,far in {false,true} do
		for name,who in {AfterImage="Leaf",FlyingThunder="Flashstep",Headhunter="Copycat",CrowScatter="Mirage"} do
			for _,gap in {1.2,2,3} do
				H.clearWalls();if not far then H.addWall(10) end
				local c,a,b=H.duel(who,"Lion")
				local o=c.match.origin
				c:relocate(b,V.new(10-gap,3,0)+V.new(0,0,0));c:relocate(a,V.new(10-gap-6,3,0))
				local went=Flow.OnDash[name](c,a,b,6)
				assert(went,name.." does not go");n+=1
				local at=a.root.Position
				if name=="CrowScatter" then assert(math.abs((at-V.new(4-gap,3,0)).Magnitude-6)<.01 or not far,name) end
				if far then
					if name~="CrowScatter" then assert(near(at,V.new(12.6-gap,3,0),.02),name.." far from any wall: "..tostring(at)) end
				else
					assert(at.X<10,string.format("%s, %.1f from the wall: in it (%.1f)",name,gap,at.X))
					if name~="CrowScatter" then
						local d=(at-b.root.Position).Magnitude
						assert(d>1.5 and d<2.7 and at.X>=b.root.Position.X-1.2,string.format("%s, %.1f from the wall: %.1f from him, at %.1f",name,gap,d,at.X))
						assert(a.root.CFrame.LookVector:Dot((b.root.Position-at).Unit)>.99,name.." does not face him")
					end
				end
			end
		end
	end
	-- his jutsu too: each of his four techniques, his opponent held 1.4 from the wall
	for _,who in {"Flashstep","Copycat","Leaf"} do
		H.clearWalls();H.addWall(10)
		local c,a,b=H.duel(who,"Lion")
		local worst,gone=-math.huge,0
		for i=1,4 do
			c:relocate(b,V.new(8.6,3,0));c:relocate(a,V.new(-3,3,0));H.step(c,.05);a.chakra=200;table.clear(a.cooldowns);a.teleportAt=nil
			c:request(a,"Technique"..i)
			for _=1,60 do H.step(c,.02);a.chakra=200;b.health=b.def.Health;worst=math.max(worst,a.root.Position.X) end
			if a.teleportAt then gone+=1 end
		end
		assert(worst<10,who..": in the wall ("..worst..")")
		if who~="Leaf" then assert(gone>0,who.." never vanished: the test says nothing") end
	end
	assert(n==24)
end)
print(("WallCombat: %d passed"):format(passed))
