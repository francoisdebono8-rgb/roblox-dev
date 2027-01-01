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
-- (27/12, the DESIGN's run: « têtes coupées droit », on two pages, computer and phone)
test("his hair is whole: the picture rises over its case, what is in the case does not move; the lens steps back for the rest",function()
	local CF=CFrame
	-- the case is as it was for a bare head, whatever the page leaves over it
	for _,over in {0,.12,.35} do local extra,f=FaceCam.room(.6,nil,over);assert(extra==0 and f==1,"a bare head: "..extra.." "..f) end
	for _,far in {1,1.5} do for _,over in {.12,.35} do
		local before=nil
		for tall=.6,1.6,.05 do
			local extra,f=FaceCam.room(tall,far,over)
			assert(extra>=0 and extra<=over and f>=far and f<=far*FaceCam.BACK+1e-6)
			local head=Instance.new("Part");head.Size=Vector3.new(1.2,1.2,1.2);head.CFrame=CF.new(3,4.5,-2)*CF.Angles(0,.7,0)
			local lens,fov=FaceCam.lens(head,nil,-24,f),FaceCam.FOV
			if extra>0 then lens,fov=FaceCam.higher(lens,extra) end
			local W,H=200,200*(1+extra)
			local _,y=FaceCam.project(lens,fov,Vector2.new(W,H),(head.CFrame*CF.new(0,tall,0)).Position)
			-- (as long as there is room for it: over .12 a head of hair 1.6 high is cut, a little)
			if tall<=(if over>.3 then 1.6 else 1.3) then assert(y>=0,string.format("%.2f of hair, cut %.0f px (far %.1f, over %.2f)",tall,-y,far,over)) end
			-- his chin is in the case
			local _,chin=FaceCam.project(lens,fov,Vector2.new(W,H),(head.CFrame*CF.new(0,-.6,0)).Position)
			assert(chin<H*.98,"his chin is out")
			-- never smaller than it has to be
			if extra<over-.02 then assert(f==far,"further for nothing") end
			if before then assert(extra>=before[1]-1e-6 and f>=before[2]-1e-6,"it jumps back") end
			before={extra,f}
		end
	end end
	-- higher: the same place in the case for the head, the chin, the shoulders
	local head=Instance.new("Part");head.Size=Vector3.new(1.2,1.2,1.2);head.CFrame=CF.new(0,4.5,0)
	local lens=FaceCam.lens(head,nil,24)
	for _,extra in {.05,.2,.35} do
		local up,fov=FaceCam.higher(lens,extra)
		for _,at in {Vector3.zero,Vector3.new(0,-.6,0),Vector3.new(.5,.3,0),Vector3.new(-.5,-.7,0),Vector3.new(0,.7,0)} do
			local p=head.CFrame.Position+at
			local x0,y0,s0=FaceCam.project(lens,FaceCam.FOV,Vector2.new(200,200),p)
			local x1,y1,s1=FaceCam.project(up,fov,Vector2.new(200,200*(1+extra)),p)
			assert(math.abs(x1-x0)<4 and math.abs(y1-200*extra-y0)<5 and math.abs(s1/s0-1)<.05,string.format("%.2f higher: %.1f %.1f -> %.1f %.1f",extra,x0,y0,x1,y1-200*extra))
		end
	end
	-- on a body: his hair counts, not his chest, nor a tail of hair down his back
	local model=Instance.new("Model")
	local h=part("Head",Vector3.new(0,4.5,0),model);h.Size=Vector3.new(1.2,1.2,1.2)
	local torso=part("UpperTorso",Vector3.new(0,3,0),model);torso.Size=Vector3.new(2,2,1)
	local hair=part("Handle",Vector3.new(0,5.1,0),model);hair.Size=Vector3.new(1.4,1.1,1.4)
	weld(torso,h,"Motor6D");weld(h,hair)
	local view,overlay={AbsoluteSize=Vector2.new(200,240)},{}
	local cam=setmetatable({view=view,overlay=overlay,over=.35},FaceCam)
	cam:fit(model,FaceCam.collect(model))
	local want=FaceCam.room(1.15,1,.35)
	assert(math.abs(cam.extra-want)<1e-4 and cam.back==1 and want>.1,"his hair is 1.15 over his head's middle: "..cam.extra.." for "..want)
	assert(math.abs(view.Size.Y.Scale-1-cam.extra)<1e-6 and math.abs(view.Position.Y.Scale+cam.extra)<1e-6 and overlay.Size==view.Size and overlay.Position==view.Position,"the drawing is not over the picture")
	-- turned, thrown: the same
	local was=cam.extra
	local turn=CF.new(7,2,1)*CF.Angles(1.1,.4,.3)
	for _,p in {h,torso,hair} do p.CFrame=turn*p.CFrame end
	cam:fit(model,FaceCam.collect(model));assert(math.abs(cam.extra-was)<1e-3,"thrown on his back, his picture jumps")
end)
-- « Cou et épaules nus sous le portrait »
test("his tunic is filmed with his shoulders, not what this screen hides, nor what hangs from his arms",function()
	local model=Instance.new("Model")
	local head=part("Head",Vector3.new(0,4.5,0),model);local torso=part("UpperTorso",Vector3.new(0,3,0),model)
	local arm=part("LeftUpperArm",Vector3.new(-1.5,3,0),model)
	weld(torso,head,"Motor6D");weld(torso,arm,"Motor6D")
	local holder=Instance.new("Model");holder.Name="NinjaOutfit";holder.Parent=model
	local tunic=part("Tunic",Vector3.new(0,3,0),holder);weld(torso,tunic)
	local sleeve=part("Sleeve",Vector3.new(-1.5,3,0),holder);weld(arm,sleeve)
	local ghost=part("Cloth",Vector3.new(0,3,0),holder);ghost.Transparency=1;weld(torso,ghost)
	-- (what this screen alone hides, Client/OutfitDress: read there, no such property here)
	assert(string.find(require("@lune/fs").readFile("src/Client/FaceCam.luau"),"other.Transparency<1 and not unseen(other)\n",1,true),"a piece hidden on this screen shows in the picture")
	local pack=part("Pack",Vector3.new(0,3,1),model);weld(torso,pack)
	local tail=part("Tail",Vector3.new(0,-1,0),holder);weld(torso,tail)
	local got={}
	for _,p in FaceCam.collect(model) do got[p.Name]=true end
	assert(got.Head and got.UpperTorso and got.Tunic,"his tunic is not there")
	-- (01/01/2027, his bust in the duel: shoulders bare) the pieces this screen models for it (Client/OutfitDress) stand apart
	local folder=Instance.new("Folder");folder.Name="NinjaOutfitMesh";folder.Parent=model
	local modelled=part("Top_Main",Vector3.new(0,3,0),folder);weld(torso,modelled)
	local cuff=part("Top_Sleeve",Vector3.new(-1.5,3,0),folder);weld(arm,cuff)
	local now={};for _,p in FaceCam.collect(model) do now[p.Name]=true end
	assert(now.Top_Main and not now.Top_Sleeve,"the tunic modelled on this screen is not filmed")
	assert(not got.Sleeve and not got.Cloth and not got.Pack and not got.LeftUpperArm and not got.Tail,"too much of him")
	local alone={}
	for _,p in FaceCam.collect(model,true) do alone[p.Name]=true end
	assert(alone.Head and not alone.Tunic and not alone.UpperTorso,"alone, his head by itself")
end)
test("someone masked keeps the face he has",function()
	local model=Instance.new("Model");part("Head",Vector3.new(0,4.5,0),model)
	assert(not FaceCam.masked(model))
	local mask=part("MaskLower",Vector3.new(0,4.3,-.5),model);assert(FaceCam.masked(model),"a mask is not seen")
	mask.Transparency=1;assert(not FaceCam.masked(model),"a mask nobody sees")
end)
-- (31/12, seen in Studio: a brown snout on the small round heads, the walker's own eyes on every master in a duel)
test("a small head has thin lines: a lip never wider than its mouth, a mood's own shape stays",function()
	local U=roblox.UDim2
	local plate=part("FaceMouth",Vector3.new(0,4.3,-.6));plate.Size=Vector3.new(.7,.42,.02);plate.CFrame=CFrame.new(0,4.3,-.6)
	local drawing=Instance.new("SurfaceGui");drawing.Name="Drawing";drawing.PixelsPerStud=320;drawing.Parent=plate
	local grit=Instance.new("Frame");grit.Name="Grit";grit.Size=U.fromScale(.34,.2);grit.Parent=drawing
	local lip=Instance.new("UIStroke");lip.Thickness=5;lip.Parent=grit
	local gap=Instance.new("Frame");gap.Name="Gap";gap.Size=U.new(1,-4,0,3);gap.Parent=grit
	assert(FaceCam.per(drawing)==320 and FaceCam.per({})==FaceCam.PER)
	local model=Instance.new("Model");local head=part("Head",Vector3.new(0,4.5,0),model);head.CFrame=CFrame.new(0,4.5,0);part("UpperTorso",Vector3.new(0,3,0),model);plate.Parent=model
	local page=Instance.new("Frame");local overlay=Instance.new("Frame");overlay.Parent=page
	local function cam(side)
		local c=setmetatable({model=model,copies={},plates={{part=plate,drawing=drawing}},view={AbsoluteSize=Vector2.new(side,side)},lens={},overlay=overlay,mirrorAt=0},FaceCam)
		c:draw(c.plates[1]);assert(c:step(1));return c,c.plates[1].holder
	end
	local thick={}
	for _,side in {60,120,480} do
		local c,h=cam(side)
		local g=h:FindFirstChild("Grit");local line=g:FindFirstChildOfClass("UIStroke")
		local mouth=h.Size.Y.Scale*side*g.Size.Y.Scale
		assert(line.Thickness<mouth*.45,string.format("%d px: a lip of %.2f px round a mouth of %.2f",side,line.Thickness,mouth))
		assert(g:FindFirstChild("Gap").Size.Y.Offset>=1 and g:FindFirstChild("Gap").Size.X.Offset<=-1,"the line between his teeth is gone")
		table.insert(thick,line.Thickness)
		-- the lid that moves is copied, and the lines stay thin
		c:step(1.5);assert(math.abs(line.Thickness-thick[#thick])<.01,"copied again, it is thick again")
		-- a mood changes the mouth's shape: its size is the mood's
		c.mood="hit";g.Size=U.fromScale(.5,.6);c.view.AbsoluteSize=Vector2.new(side*2,side*2);c:step(2)
		assert(math.abs(g.Size.X.Scale-.5)<1e-4 and math.abs(line.Thickness/thick[#thick]-2)<.02,"twice as large: "..line.Thickness)
	end
	assert(math.abs(thick[2]/thick[1]-2)<.02 and thick[3]>thick[2],table.concat(thick," "))
	-- a page scaled down scales its lines too: they are not thinned twice
	local s=Instance.new("UIScale");s.Scale=.5;s.Parent=page;local _,h=cam(60)
	assert(math.abs(FaceCam.unit(overlay)-.5)<1e-4 and math.abs(h:FindFirstChild("Grit"):FindFirstChildOfClass("UIStroke").Thickness-thick[1]*2)<.02)
end)
test("who has a face of his own keeps it, even drawn on him after his head was filmed; the others have the DESIGN's",function()
	local model=Instance.new("Model");part("Head",Vector3.new(0,4.5,0),model)
	assert(not FaceCam.keeps(model),"a bare head has none")
	local eye=part("FaceEye",Vector3.new(.2,4.6,-.6),model);assert(not FaceCam.faced(model),"a plate without a drawing")
	local drawing=Instance.new("SurfaceGui");drawing.Name="Drawing";drawing.Parent=eye;assert(FaceCam.faced(model) and FaceCam.keeps(model))
	local again=0
	local c=setmetatable({model=model,copies={{part=model:FindFirstChild("Head")}},plates={},added=true,sketchOf=function() end,sketched=true,clear=function() again+=1 end,watch=function() end},{__index=FaceCam})
	model.Parent=Instance.new("Folder")
	assert(c:recheck(5)==true and again==1,"his own face came late: the other one stays on it")
	c.model,c.added,c.sketched,c.recheckAt=model,true,false,0;assert(c:recheck(9)==false and again==1,"filmed again for nothing")
	-- (01/01/2027, seen on the tournament's table: « You », a drawn face and no head) his picture goes, the drawing with it
	local drawn={Visible=true}
	FaceCam.clear({copies={},plates={},sketch=drawn});assert(drawn.Visible==false,"a face without a head")
end)
print("NinjaDuel face-cam (V7): PASS")
