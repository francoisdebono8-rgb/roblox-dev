-- The face-cam of the duel's HUD (HUD v3; François 15/11: « une image animée
-- du visage »): which parts are filmed, where a face plate is seen through the
-- lens, whether it faces it, its roll, and the drawing mirrored from the real
-- one. Headless (Lune's Roblox instances); the picture is a Studio check.
local H=require("./Harness")
local roblox=require("@lune/roblox")
local Instance=roblox.Instance
local Vector3=roblox.Vector3
local Vector2=roblox.Vector2
-- (Lune's own lookAt faces away: the harness's CFrame has the right one)
local CFrame=H.C
H.envBase.Instance=Instance
H.envBase.UDim2=roblox.UDim2;H.envBase.UDim=roblox.UDim
local FaceCam=H.load("Client/FaceCam")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local function part(name,at,parent)
	local p=Instance.new("Part");p.Name=name;p.CFrame=CFrame.new(at);p.Size=Vector3.new(1,1,1);p.Parent=parent
	return p
end
local function weld(a,b,class)
	local w=Instance.new(class or "WeldConstraint");w.Part0=a;w.Part1=b;w.Parent=a
	return w
end

test("the parts filmed: the head, its hair and what holds to it, the torso; not the arms, the root or the face's plates",function()
	local model=Instance.new("Model")
	local head=part("Head",Vector3.new(0,4.5,0),model)
	local torso=part("UpperTorso",Vector3.new(0,3,0),model)
	local root=part("HumanoidRootPart",Vector3.new(0,2.6,0),model)
	local arm=part("LeftUpperArm",Vector3.new(-1.5,3,0),model)
	local hair=part("Hair",Vector3.new(0,5.1,0),model)
	local band=part("HairBand",Vector3.new(0,5.3,.4),model)
	local eye=part("FaceEye",Vector3.new(.3,4.5,-.6),model)
	local sword=part("Sword",Vector3.new(0,9,0),model)
	weld(torso,head,"Motor6D");weld(root,torso,"Motor6D");weld(torso,arm,"Motor6D")
	weld(head,hair);weld(hair,band);weld(head,eye);weld(hair,sword)
	local list=FaceCam.collect(model)
	local got={}
	for _,p in list do got[p.Name]=true end
	assert(got.Head and got.Hair and got.HairBand and got.UpperTorso,"missing a part of the head")
	assert(not got.LeftUpperArm and not got.HumanoidRootPart and not got.FaceEye and not got.Sword,"filmed what is not the head")
	assert(#FaceCam.collect(Instance.new("Model"))==0,"a model without a head")
	-- (26/12, Client/RankPath) his head by itself: the same but the shoulders
	local alone={}
	for _,p in FaceCam.collect(model,true) do alone[p.Name]=true end
	assert(alone.Head and alone.Hair and alone.HairBand and not alone.UpperTorso and not alone.LeftUpperArm and #FaceCam.collect(model,true)==#list-1,"the head alone")
	-- (26/11, seen in the game) the avatars' new joints: AnimationConstraints, the hair on a RigidConstraint
	local body=Instance.new("Model")
	local head2=part("Head",Vector3.new(0,4.5,0),body)
	local torso2=part("UpperTorso",Vector3.new(0,3,0),body)
	local hair2=part("Handle",Vector3.new(0,5.1,0),body)
	local function joined(a,b,class)
		local a0=Instance.new("Attachment");a0.Parent=a
		local a1=Instance.new("Attachment");a1.Parent=b
		local c=Instance.new(class);c.Attachment0=a0;c.Attachment1=a1;c.Parent=b
	end
	joined(torso2,head2,"AnimationConstraint");joined(head2,hair2,"RigidConstraint")
	local got2={}
	for _,p in FaceCam.collect(body) do got2[p.Name]=true end
	assert(got2.Head and got2.UpperTorso and got2.Handle,"the new joints: the torso or the hair not filmed")
end)

test("a body's late pieces are filmed; between two rounds the last picture stays a moment",function()
	local cam=setmetatable({copies={{part=1}},plates={},liveAt=10},FaceCam)
	assert(cam:holding(12) and not cam:holding(10+FaceCam.HOLD+.1),"the last picture: held, then let go")
	cam.copies={};assert(not cam:holding(10.5),"nothing filmed, nothing to hold")
	-- the bandit: his chest is a piece on a hidden torso
	local model=Instance.new("Model")
	local head=part("Head",Vector3.new(0,4.5,0),model);head.Transparency=1
	local torso=part("UpperTorso",Vector3.new(0,3,0),model);torso.Transparency=1
	local face=part("BanditHead",Vector3.new(0,4.5,0),model)
	local chest=part("BanditUpperTorso",Vector3.new(0,3,0),model)
	local arm=part("BanditLeftUpperArm",Vector3.new(-1.5,3,0),model)
	weld(torso,head,"Motor6D");weld(head,face);weld(torso,chest);weld(torso,arm)
	local got={}
	for _,p in FaceCam.collect(model) do got[p.Name]=true end
	assert(got.BanditHead and got.BanditUpperTorso and not got.BanditLeftUpperArm,"his own head and chest")
end)

test("the lens: in front of the chest, looking at the face; a plate seen where it is, its size, facing, upright",function()
	local head=Instance.new("Part");head.CFrame=CFrame.new(0,4.5,0)
	local torso=Instance.new("Part");torso.CFrame=CFrame.lookAt(Vector3.new(0,3,0),Vector3.new(0,3,-1))
	local lens=FaceCam.lens(head,torso)
	assert(lens.Position.Z<-(FaceCam.DISTANCE-.3) and math.abs(lens.Position.X)<1e-3,"the lens is not in front of him (v2: closer): "..tostring(lens.Position))
	local size=Vector2.new(88,88)
	local x,y,perStud,front=FaceCam.project(lens,FaceCam.FOV,size,head.CFrame.Position)
	assert(front and math.abs(x-44)<1 and math.abs(y-44)<8,"the head is not in the middle: "..x..","..y)
	local xr=FaceCam.project(lens,FaceCam.FOV,size,head.CFrame.Position+Vector3.new(-.3,0,0))
	-- his left (-x when he faces -z) is on the picture's right
	assert(xr>x,"left and right swapped")
	assert(perStud>36 and perStud<55,"(26/11, head and neck) a stud is "..perStud.." px")
	local _,_,_,behind=FaceCam.project(lens,FaceCam.FOV,size,lens.Position+lens.LookVector*-2)
	assert(not behind,"a point behind the lens is drawn")
	-- an eye plate on his face, facing out (-z): seen, upright
	local plate=Instance.new("Part");plate.Size=Vector3.new(.4,.3,.02)
	plate.CFrame=CFrame.lookAt(Vector3.new(.3,4.5,-.9),Vector3.new(.3,4.5,-2))
	assert(FaceCam.facing(plate,lens),"an eye facing the lens is hidden")
	assert(math.abs(FaceCam.roll(plate,lens))<2,"an upright face is rolled: "..FaceCam.roll(plate,lens))
	-- (23/12, F167) thrown on his back, or upside down: still his face in the case
	for _,turn in {80,-70,170} do
		head.CFrame=CFrame.new(0,4.5,0)*CFrame.Angles(math.rad(turn),0,0)
		local thrown=FaceCam.lens(head,torso)
		plate.CFrame=head.CFrame*CFrame.new(.3,0,-.9)
		local px,py=FaceCam.project(thrown,FaceCam.FOV,size,head.CFrame.Position)
		assert(FaceCam.facing(plate,thrown),turn.." degrees: his face is not seen")
		assert(math.abs(px-44)<2 and math.abs(py-44)<9,turn.." degrees: out of the case at "..px..","..py)
	end
	head.CFrame=CFrame.new(0,4.5,0)
	-- the head turned away: hidden
	plate.CFrame=CFrame.lookAt(Vector3.new(.3,4.5,.9),Vector3.new(.3,4.5,2))
	assert(not FaceCam.facing(plate,lens),"the back of the head shows its eyes")
	-- the head tilted 20 degrees: the drawing turns with it
	plate.CFrame=CFrame.lookAt(Vector3.new(.3,4.5,-.9),Vector3.new(.3,4.5,-2))*CFrame.Angles(0,0,math.rad(20))
	assert(math.abs(math.abs(FaceCam.roll(plate,lens))-20)<2,"the tilt is lost: "..FaceCam.roll(plate,lens))
end)

-- (23/12, seen in Studio: the eyes on the headband on a phone, one face of the two in
-- the shade)
test("the drawn face is laid in parts of the case, the light comes from the lens, whichever way he stands",function()
	for turn=0,315,45 do
		local model=Instance.new("Model")
		local head=part("Head",Vector3.new(0,4.5,0),model);head.Size=Vector3.new(1.5,1.5,1.5)
		head.CFrame=CFrame.new(0,4.5,0)*CFrame.Angles(0,math.rad(turn),0)
		part("UpperTorso",Vector3.new(0,3,0),model)
		local view={AbsoluteSize=Vector2.new(80,80)}
		local cam=setmetatable({model=model,copies={},plates={},view=view,lens={},overlay={},cartoon={},cartoonShape="none",mirrorAt=0},FaceCam)
		assert(cam:step(1),"nothing filmed")
		local at,size=cam.cartoon.Position,cam.cartoon.Size
		assert(at.X.Offset==0 and at.Y.Offset==0 and size.X.Offset==0 and size.Y.Offset==0,"laid in pixels: a scaled page moves it")
		assert(math.abs(at.X.Scale-.5)<.03 and math.abs(at.Y.Scale-.5)<.09,turn.." degrees: the face at "..tostring(at))
		assert(size.Y.Scale>.7 and size.Y.Scale<1.1,"the face is not the head's size: "..tostring(size))
		assert(view.LightDirection.Unit:Dot(head.CFrame.LookVector)<-.55,turn.." degrees: his face in the shade")
	end
end)

test("the drawing is mirrored from the real face, and copied again when its shape changes",function()
	local source=Instance.new("Folder")
	local white=Instance.new("Frame");white.Name="White";white.Parent=source
	local iris=Instance.new("Frame");iris.Name="Iris";iris.Parent=white
	local curve=Instance.new("Frame");curve.Name="Curve";curve.ClipsDescendants=true;curve.Parent=source
	local arc=Instance.new("Frame");arc.Name="Arc";arc.Parent=curve
	local line=Instance.new("Frame");line.Name="Line";line.Parent=source
	local copy=Instance.new("Folder")
	local pairs=FaceCam.drawn(source,copy,nil,{})
	white.Size=roblox.UDim2.fromScale(.4,.1);iris.Visible=false;arc.Rotation=12
	assert(FaceCam.mirror(source,pairs),"same shape refused")
	local w2=copy:FindFirstChild("White")
	assert(w2.Size==white.Size and w2:FindFirstChild("Iris").Visible==false,"the lid did not close on the copy")
	-- (26/12, seen in Studio: the mouth copied again 13 times a second) the engine gives the cut box back last, not at its rank
	local box=copy:FindFirstChild("Curve")
	assert(box.ClassName=="CanvasGroup" and box:FindFirstChild("Arc").Rotation==12,"the box that cuts, and what it holds")
	box.Parent=nil;box.Parent=copy
	line.Visible=false;arc.Rotation=20
	assert(FaceCam.mirror(source,pairs),"a copy in another order is taken for another drawing")
	assert(box:FindFirstChild("Arc").Rotation==20 and copy:FindFirstChild("Line").Visible==false,"each piece onto its own copy")
	local tomoe=Instance.new("Frame");tomoe.Parent=iris
	assert(not FaceCam.mirror(source,pairs),"a new drawing (the Sharingan) is not noticed")
	tomoe.Parent=nil;line.Parent=nil
	assert(not FaceCam.mirror(source,pairs),"a piece taken out is not noticed")
end)

-- (DESIGN 20/11, face-cam v2) the six cartoon expressions, the strongest first
test("v2: the expression the duel calls for",function()
	local E=FaceCam.expression
	assert(E({health=50,maxHealth=100,state="Neutral"})==nil,"his own face at rest")
	assert(E({health=50,maxHealth=100,reaction="HitStun"})=="hit","a blow taken")
	assert(E({health=50,maxHealth=100,state="Stunned"})=="guardbreak","a guard broken")
	assert(E({health=0,maxHealth=100})=="ko","K.O.")
	assert(E({health=40,maxHealth=100},"won")=="victory" and E({health=40,maxHealth=100},"lost")=="ko","the result")
	assert(E({health=50,maxHealth=100,techCharge=.4})=="focus","a technique held")
	assert(E({health=20,maxHealth=100})=="rage" and E({health=80,maxHealth=100,awaken=3})=="rage","rage: low or awakened")
	assert(E({health=20,maxHealth=100,reaction="Knockback"})=="hit","a blow wins over rage")
	assert(FaceCam.DISTANCE>=3.2 and FaceCam.DISTANCE<=4.2,"(26/11) head and neck in the case")
	local F=H.load("Shared/Face")
	for _,name in FaceCam.EXPRESSIONS do assert(F.Moods[FaceCam.MOOD[name]],"a mood of the face for "..name) end
end)

print(string.format("NinjaDuel face-cam (HUD v3): %d PASS",passed))

-- (DESIGN 26/11) the manga face over a head Roblox won't draw
test("the cartoon face: its shapes for the six expressions",function()
	local FaceCam=H.load("Client/FaceCam")
	for _,name in FaceCam.EXPRESSIONS do assert(FaceCam.CARTOON[name],"a cartoon for "..name) end
	assert(FaceCam.CARTOON.none and FaceCam.needsCartoon(nil)==false,"none, and no head")
	-- (23/12) in a rage the brows come down towards the nose, struck they go up there
	local function brows(name)
		local holder=Instance.new("Frame")
		FaceCam.drawCartoon(holder,FaceCam.CARTOON[name])
		local at={}
		for _,c in holder:GetChildren() do if c.Name=="Brow" then at[if c.Position.X.Scale<.5 then "left" else "right"]=c.Rotation end end
		return at.left,at.right
	end
	local l,r=brows("rage");assert(l>10 and r<-10,"the rage looks worried: "..l.." "..r)
	l,r=brows("hit");assert(l<-5 and r>5,"struck, he looks angry: "..l.." "..r)
end)

-- (26/12, the DESIGN's V7) the lens beside him, and the drawn face laid on the front of his head
test("the lens round him: each looks to the middle, the drawn face narrows as he turns away",function()
	local model=Instance.new("Model")
	local head=part("Head",Vector3.new(0,4.5,0),model);local torso=part("UpperTorso",Vector3.new(0,3,0),model)
	local straight=FaceCam.lens(head,torso)
	assert((FaceCam.lens(head,torso,0).Position-straight.Position).Magnitude<1e-4,"no turn, another place")
	for turn,side in {[-24]=1,[24]=-1} do
		local lens=FaceCam.lens(head,torso,turn)
		assert(math.abs((lens.Position-head.CFrame.Position).Magnitude-(straight.Position-head.CFrame.Position).Magnitude)<.01,"nearer or further")
		-- where his nose points in the picture: the left case looks right (turn under zero), the right one left
		local x0,_,_,seen=FaceCam.project(lens,FaceCam.FOV,Vector2.new(178,166),head.CFrame.Position)
		local x1=FaceCam.project(lens,FaceCam.FOV,Vector2.new(178,166),head.CFrame.Position+head.CFrame.LookVector*.6)
		assert(seen and (x1-x0)*side>5,"turned by "..turn..", he looks "..(if x1>x0 then "right" else "left"))
		local wide,tall=FaceCam.flat(head,lens)
		assert(math.abs(wide-math.cos(math.rad(24)))<.02 and tall>.98,"its width is not the turn's: "..wide.." "..tall)
	end
	local wide,tall=FaceCam.flat(head,straight);assert(wide>.99 and tall>.98)
end)
test("someone masked keeps the face he has",function()
	local model=Instance.new("Model");part("Head",Vector3.new(0,4.5,0),model)
	assert(not FaceCam.masked(model))
	local mask=part("MaskLower",Vector3.new(0,4.3,-.5),model);assert(FaceCam.masked(model),"a mask is not seen")
	mask.Transparency=1;assert(not FaceCam.masked(model),"a mask nobody sees")
end)
print("NinjaDuel face-cam (V7): PASS")
