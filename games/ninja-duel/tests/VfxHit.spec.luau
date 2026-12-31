-- (31/12) The blow that lands (Client/VfxHit), in the modern anime look François chose on 06/11.
-- In Studio Roblox did not serve four of its pictures, and the look he had refused stayed (the star,
-- the white strokes). It no longer waits for them: this plays the start and one blow of each weight
-- with every answer Roblox can give. The look itself is a Studio check.
local H=require("./Harness")
local roblox=require("@lune/roblox")
for _,k in {"Vector3","Vector2","Color3","CFrame","Enum","ColorSequence","ColorSequenceKeypoint","NumberSequence","NumberSequenceKeypoint","NumberRange"} do H.envBase[k]=roblox[k] end
local Vector3=roblox.Vector3
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn)
	if ok then passed+=1;print("PASS "..name) else print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
end

-- One start of the client. `draws`: Roblox lets the game make its own pictures (EditableImage);
-- `serves(id)`: it serves that upload; `shapes`: it serves that mesh.
local made
local function instance(class)
	local o={ClassName=class,attributes={},Parent=nil,emitted=0,Transparency=0,MeshSize=Vector3.one}
	function o:Clone() local c=instance(class);c.Name=self.Name;return c end
	function o:Destroy() self.gone=true;self.Parent=nil end
	function o:SetAttribute(k,v) self.attributes[k]=v end
	function o:Emit(n) self.emitted+=n end
	function o:Clear() end
	function o:IsA(q) return q==self.ClassName or q=="Instance" or (q=="BasePart" and self.ClassName=="MeshPart") end
	function o:GetChildren() return {} end
	function o:ClearAllChildren() end
	table.insert(made,o)
	return o
end
local warned
local function start(draws,serves,shapes,before)
	for path in H.cached do if string.find(path,"Client/Vfx",1,true) then H.cached[path]=nil end end
	made={};warned={}
	local E=H.envBase
	E.Instance={new=instance}
	E.Content={fromUri=function(uri) return {uri=uri} end,fromObject=function(object) return {object=object} end}
	E.warn=function(text) table.insert(warned,text) end
	E.Workspace=nil
	local terrain=instance("Terrain")
	local world={Terrain=terrain,Raycast=function() return {Position=Vector3.new(0,0,0),Instance={IsA=function() return true end,Color=roblox.Color3.new(.7,.6,.5)},Material=nil} end}
	E.RaycastParams={new=function() return {} end}
	local clock=0
	E.os=setmetatable({clock=function() clock+=.2;return clock end},{__index=os})
	E.task={spawn=function(fn) fn() end,delay=function() end,defer=function() end,wait=function() clock+=.25;return .25 end}
	local done={Once=function() end}
	E.game={GetService=function(_,name)
		if name=="Workspace" then return world end
		if name=="ReplicatedStorage" then return {FindFirstChild=function() return nil end} end
		if name=="TweenService" then return {Create=function() return {Play=function() end,Pause=function() end,Cancel=function() end,Completed=done} end} end
		if name=="Debris" then return {AddItem=function() end} end
		if name=="AssetService" then return {
			CreateMeshPartAsync=function(_,content) if not shapes(content.uri) then error("Failed to load mesh") end;return instance("MeshPart") end,
			CreateEditableImage=function(_,o) if not draws then error("not enabled for this experience") end;return {Size=o.Size,WritePixelsBuffer=function() end} end} end
		return {}
	end}
	local Hit=H.load("Client/VfxHit")
	if before then before(Hit) end
	local asked={}
	Hit.check({PreloadAsync=function(_,ids,say) for _,id in ids do table.insert(asked,id);say(id,if serves(id) then roblox.Enum.AssetFetchStatus.Success else roblox.Enum.AssetFetchStatus.Failure) end end})
	return Hit,asked,H.load("Client/VfxMesh"),H.load("Client/VfxKit")
end
local function yes() return true end
local function no() return false end
-- One blow, and what it put in the world: its shapes and its bursts.
local function blow(Hit,weight)
	made={}
	Hit.hit(weight,Vector3.new(0,3,0),{dir=Vector3.new(1,0,0)})
	local shapes,bursts={},{}
	for _,o in made do
		if o.ClassName=="MeshPart" and not o.gone and o.Name then shapes[o.Name]=o end
		if o.ClassName=="ParticleEmitter" then table.insert(bursts,o) end
	end
	return shapes,bursts
end
local UPLOAD="rbxassetid://"

test("Roblox serves none of the uploads: the blow is there, in the game's own pictures",function()
	local Hit=start(true,no,yes)
	assert(Hit.enabled,"the refused look stays: "..tostring(Hit.checked));assert(#warned==0,warned[1])
	for _,style in {"light","air","flow","launcher","finisher","slam"} do assert(Hit.handles(style),style.." is left to the refused look") end
	assert(not Hit.handles("parry") and not Hit.handles(nil),"a guard keeps its own look")
	local shapes,bursts=blow(Hit,"slam")
	for _,name in {"ND_ShockSphere","ND_WindCone","ND_RingFlat"} do
		local p=assert(shapes[name],name.." is missing")
		assert(p.TextureContent and p.TextureContent.object,name..": a plain ball, without its strokes")
		assert(p.TextureID==nil,name..": still waits for the upload")
	end
	assert(#bursts>=3,"flash, sparks and dust: "..#bursts)
	for _,e in bursts do
		assert(string.sub(e.Texture,1,#UPLOAD)~=UPLOAD,"a burst wears a picture Roblox does not serve: "..e.Texture)
		assert(e.emitted>0,"a burst that never fires")
	end
end)

test("the sparks are strokes along their way, not balls",function()
	local Hit=start(true,no,yes)
	local _,bursts=blow(Hit,"heavy")
	local found=false
	for _,e in bursts do
		if e.Orientation==roblox.Enum.ParticleOrientation.VelocityParallel then
			found=true
			-- (Roblox: above 0 a particle grows along its height, which follows its velocity here)
			for _,k in e.Squash.Keypoints do assert(k.Value>=1,"squash "..k.Value) end
		end
	end
	assert(found,"no spark")
end)

test("the dust keeps its cartoon smoke when Roblox serves it, a plain one when it does not",function()
	for _,served in {true,false} do
		local Hit,asked=start(true,function() return served end,yes)
		assert(#asked==(if served then 1 else 2),"only the smoke is asked for (again once when refused): "..#asked)
		local _,bursts=blow(Hit,"heavy")
		local flip,plain=0,0
		for _,e in bursts do if e.FlipbookLayout then flip+=1;assert(e.Texture==Hit.TEX.smoke) elseif string.find(e.Texture,"smoke_main",1,true) then plain+=1 end end
		assert(flip==(if served then 1 else 0) and plain==(if served then 0 else 1),"served="..tostring(served)..": "..flip.." cartoon, "..plain.." plain")
	end
end)

test("the game may not draw its own pictures: the uploads, when Roblox serves them",function()
	local Hit=start(false,yes,yes)
	assert(Hit.enabled,tostring(Hit.checked))
	local shapes=blow(Hit,"slam")
	assert(shapes.ND_ShockSphere.TextureID==Hit.TEX.streak and shapes.ND_RingFlat.TextureID==Hit.TEX.ringband)
end)

test("neither: the old look, and a blow in the street shows no plain ball",function()
	local Hit=start(false,no,yes)
	assert(not Hit.enabled and not Hit.handles("light"),"a plain ball at every blow")
	assert(#warned==1,"said once in the log: "..#warned)
	local shapes=blow(Hit,"slam")
	assert(not shapes.ND_ShockSphere and not shapes.ND_WindCone and not shapes.ND_RingFlat,"a shape without its picture")
end)

test("a stone that does not come takes nothing else with it; without its sphere there is no blow",function()
	local Hit,_,Mesh=start(true,no,function(uri) return not string.find(uri,"102852927253970",1,true) end)
	assert(Mesh.MESH.ND_Slab3==102852927253970 and not Mesh.built.ND_Slab3)
	assert(Hit.enabled,"one slab missing puts the refused look back: "..tostring(Hit.checked))
	assert(blow(Hit,"slam").ND_ShockSphere)
	local Hit2=start(true,no,function(uri) return not string.find(uri,"75273062070801",1,true) end)
	assert(not Hit2.enabled,"on without its sphere")
end)

test("the one who is struck flashes in the blow's colour and is never a white ghost (CM, 14/11)",function()
	local Hit=start(true,no,yes)
	made={}
	local body=instance("Model")
	Hit.hit("ko",Vector3.new(0,3,0),{dir=Vector3.new(1,0,0),victim=body,tint=roblox.Color3.fromRGB(90,160,255)})
	local flash
	for _,o in made do if o.ClassName=="Highlight" then assert(not flash,"two flashes on one body");flash=o end end
	assert(flash,"no flash")
	assert(flash.FillTransparency>=.7,"the body is painted over: "..flash.FillTransparency)
	assert(flash.FillColor.B>flash.FillColor.R,"not the blow's colour")
end)

test("a calm screen: fewer sparks",function()
	local Hit,_,_,Kit=start(true,no,yes)
	local function sparks()
		local n=0
		local _,bursts=blow(Hit,"heavy")
		for _,e in bursts do n+=e.emitted end
		return n
	end
	Kit.setLow(true)
	local few=sparks()
	Hit=start(true,no,yes)
	assert(few>0 and few<sparks()*.6,"as many on a calm screen: "..few)
end)

test("one line keeps the old look everywhere",function()
	local Hit=start(true,yes,yes,function(Hit) Hit.WANTED=false end)
	assert(not Hit.enabled and not Hit.handles("light") and #warned==0)
end)
print(string.format("NinjaDuel blows that land: %d PASS (headless; the look is a Studio check)",passed))
