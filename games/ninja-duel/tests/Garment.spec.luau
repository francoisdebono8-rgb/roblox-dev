-- (20/12, DEC-061, TENUE-001) The outfits as Roblox's layered clothing: the
-- ANIMATEUR's garments (Shared/LayeredWear: a render mesh and its two cages,
-- or the Accessory he uploaded) built once by Server/Garment, put on with
-- Humanoid:AddAccessory by Server/Outfit; an item with no garment yet keeps
-- its old pieces. Headless (Lune's Roblox instances, the services faked);
-- the fit on a real avatar, bending with him, is the Studio check.
local H=require("./Harness")
local roblox=require("@lune/roblox")
H.envBase.Instance=roblox.Instance
local Instance=roblox.Instance
local Vector3=roblox.Vector3
local CFrame=roblox.CFrame
local Shop=H.load("Shared/Shop")
local LayeredWear=H.load("Shared/LayeredWear")
local Garment=H.load("Server/Garment")
local Outfit=H.load("Server/Outfit")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn)
	if ok then passed+=1;print("PASS "..name) else print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
end

local function body()
	local model=Instance.new("Model")
	for _,name in {"Head","UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","LeftHand","RightHand",
		"LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","LeftFoot","RightFoot"} do
		local p=Instance.new("Part");p.Name=name;p.Size=Vector3.new(1,1.2,1);p.CFrame=CFrame.new(0,3,0);p.Parent=model
	end
	return model
end
local made={}
Garment.deps.meshPart=function(uri)
	table.insert(made,uri)
	local p=Instance.new("MeshPart");p.CanCollide=true;p.CanQuery=true;p.CanTouch=true
	return p
end
local function uploaded(withLayer)
	local model=Instance.new("Model")
	local accessory=Instance.new("Accessory");accessory.Name="FromTheFittingTool";accessory.Parent=model
	local handle=Instance.new("MeshPart");handle.Name="Handle";handle.CanCollide=true;handle.Parent=accessory
	if withLayer then Instance.new("WrapLayer").Parent=handle end
	return model
end
local JACKET={name="NinjaJacket",type="Jacket",mesh="rbxassetid://101",inner="rbxassetid://102",outer="rbxassetid://103",slot="Cloth"}
local PANTS={name="NinjaPants",type="Pants",mesh="rbxassetid://201",inner="rbxassetid://202",outer="rbxassetid://203"}

test("data: every garment the ANIMATEUR filed is whole (mesh, both cages, its type) and its item is in the shop",function()
	for id,garments in LayeredWear.Items do
		assert(Shop.item(id),id.." is not a shop item")
		assert(#garments>0,id..": no garment")
		for _,g in garments do assert(LayeredWear.complete(g) or g.asset,id.." "..tostring(g.name)..": incomplete") end
	end
	assert(LayeredWear.complete(JACKET),"the test's jacket")
	assert(not LayeredWear.complete({name="X",type="Jacket",mesh="rbxassetid://1",inner="rbxassetid://2"}),"no outer cage passed")
	assert(not LayeredWear.complete({name="X",type="Cape",mesh="rbxassetid://1",inner="rbxassetid://2",outer="rbxassetid://3"}),"an unknown type passed")
	assert(LayeredWear.order(PANTS)<LayeredWear.order(JACKET),"the jacket under the trousers")
end)

test("from its meshes: a Handle of its render mesh, a WrapLayer with both cages, placed by the body's attachment, inert",function()
	local accessory,why=Garment.build(JACKET)
	assert(accessory,"not built: "..tostring(why))
	assert(made[#made]=="rbxassetid://101","the Handle is not its mesh")
	local handle=accessory:FindFirstChild("Handle")
	assert(handle and handle:IsA("MeshPart"),"no MeshPart Handle")
	local layer=handle:FindFirstChildOfClass("WrapLayer")
	assert(layer,"no WrapLayer")
	assert(layer.Order==LayeredWear.ORDER.Jacket,"its layer: "..tostring(layer.Order))
	assert(tostring(layer.ReferenceMeshId)=="rbxassetid://102" and tostring(layer.CageMeshId)=="rbxassetid://103","its cages: "..tostring(layer.ReferenceMeshId).." / "..tostring(layer.CageMeshId))
	local at=handle:FindFirstChildOfClass("Attachment")
	assert(at and at.Name=="BodyFrontAttachment","not placed by the body's front attachment")
	assert(not handle.CanCollide and not handle.CanQuery and not handle.CanTouch and handle.Massless,"the cloth collides or is hit")
	assert(accessory.Name=="NinjaJacket","its name")
end)

test("from his upload: the Fitting Tool's Accessory taken as it is; one with no WrapLayer refused",function()
	Garment.deps.load=function(id) assert(id==301,"asked "..tostring(id));return uploaded(true) end
	local accessory,why=Garment.build({name="UpJacket",type="Jacket",asset="rbxassetid://301"})
	assert(accessory and accessory.Name=="UpJacket","not taken: "..tostring(why))
	assert(not accessory.Handle.CanCollide and accessory.Handle.Massless,"his upload's Handle collides")
	Garment.deps.load=function() return uploaded(false) end
	local none,refused=Garment.build({name="Rigid",type="Jacket",asset="rbxassetid://302"})
	assert(none==nil and string.find(refused,"WrapLayer",1,true),"a rigid accessory taken as layered: "..tostring(refused))
end)

test("worn: the item's garments on his body instead of its pieces; dressed again, they come off; not built yet, the old pieces",function()
	LayeredWear.Items.TopTunicNavy={JACKET}
	LayeredWear.Items.BottomPantsDark={PANTS}
	Garment.templates={};Garment.reasons={}
	local model=body()
	-- not loaded yet: the old pieces, as before
	Outfit.wear(model,{})
	local holder=model:FindFirstChild("NinjaOutfit")
	local tunicPieces=0
	for _,p in holder:GetChildren() do if p:GetAttribute("NinjaItem")=="TopTunicNavy" then tunicPieces+=1 end end
	assert(tunicPieces>0,"no pieces before the garments are built")
	Garment.preload()
	assert(Garment.ready("TopTunicNavy") and Garment.ready("BottomPantsDark"),"not built")
	Outfit.wear(model,{})
	local layered={}
	for _,child in model:GetChildren() do if child:IsA("Accessory") then table.insert(layered,child) end end
	assert(#layered==2,"garments worn: "..#layered)
	for _,a in layered do
		assert(string.sub(a:GetAttribute("NinjaOutfit"),1,8)=="layered:","not marked as his outfit")
	end
	holder=model:FindFirstChild("NinjaOutfit")
	for _,p in holder:GetChildren() do
		local item=p:GetAttribute("NinjaItem")
		assert(item~="TopTunicNavy" and item~="BottomPantsDark","a shell under the garment: "..p.Name)
	end
	-- the client puts no rigid model over a garment (Client/OutfitDress)
	local listed=string.split(holder:GetAttribute("NinjaLayered") or "",",")
	assert(table.find(listed,"TopTunicNavy") and table.find(listed,"BottomPantsDark") and not table.find(listed,Outfit.BASE.feet),"layered for the client: "..tostring(holder:GetAttribute("NinjaLayered")))
	assert(string.find(holder:GetAttribute("NinjaOutfit"),"TopTunicNavy",1,true),"what he wears no longer lists the tunic")
	-- the sandals have no garment: still their pieces
	local sandals=0
	for _,p in holder:GetChildren() do if p:GetAttribute("NinjaItem")==Outfit.BASE.feet then sandals+=1 end end
	assert(sandals>0,"the sandals went with no garment for them")
	-- the colour of its shop item on the garment of that slot
	local item=Shop.item("TopTunicNavy")
	local c=item.colors and item.colors.Cloth
	if c then
		local jacket=model:FindFirstChild("NinjaJacket")
		assert(jacket.Handle.Color==roblox.Color3.fromRGB(c[1],c[2],c[3]),"the jacket not in its colour")
	end
	-- another outfit: the garments come off
	Outfit.wear(model,{top="TopTunicGreen"})
	for _,child in model:GetChildren() do assert(not child:IsA("Accessory"),"an old garment stayed: "..child.Name) end
end)

test("a garment that fails to build: the whole item keeps its pieces, the reason said",function()
	LayeredWear.Items.TopTunicNavy={JACKET,{name="Broken",type="Shirt",mesh="rbxassetid://9",inner="rbxassetid://8",outer="rbxassetid://7"}}
	Garment.templates={};Garment.reasons={}
	Garment.deps.meshPart=function(uri) if uri=="rbxassetid://9" then error("not your asset") end return Instance.new("MeshPart") end
	Garment.preload()
	assert(not Garment.ready("TopTunicNavy"),"half an item worn")
	assert(string.find(Garment.reasons.TopTunicNavy,"Broken",1,true),"no reason: "..tostring(Garment.reasons.TopTunicNavy))
	local model=body()
	Outfit.wear(model,{})
	local pieces=0
	for _,p in model.NinjaOutfit:GetChildren() do if p:GetAttribute("NinjaItem")=="TopTunicNavy" then pieces+=1 end end
	assert(pieces>0,"neither garment nor pieces")
	LayeredWear.Items.TopTunicNavy=nil;LayeredWear.Items.BottomPantsDark=nil
end)

print(("Garment: %d PASS"):format(passed))
