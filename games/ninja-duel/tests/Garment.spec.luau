-- (20/12, DEC-061, TENUE-001) The outfits as Roblox's layered clothing: the
-- ANIMATEUR's garments (Shared/LayeredWear: the Accessory he made with the
-- Fitting Tool, uploaded as a Model) loaded once by Server/Garment, put on
-- with Humanoid:AddAccessory by Server/Outfit; an item with no garment yet
-- keeps its old pieces. Headless (Lune's Roblox instances, the service
-- faked); the fit on a real avatar, bending with him, is the Studio check
-- (20/12: a catalog jacket and trousers on the duel body, in guard and
-- knocked down).
local H=require("./Harness")
local roblox=require("@lune/roblox")
H.envBase.Instance=roblox.Instance
local Instance=roblox.Instance
local Vector3=roblox.Vector3
local CFrame=roblox.CFrame
local Shop=H.load("Shared/Shop")
local LayeredWear=H.load("Shared/LayeredWear")
-- (26/12) the method is retired in the game (LayeredWear.RETIRED); its mechanism is still tested
LayeredWear.RETIRED=false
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
local function uploaded(withLayer)
	local model=Instance.new("Model")
	local accessory=Instance.new("Accessory");accessory.Name="FromTheFittingTool";accessory.Parent=model
	local handle=Instance.new("MeshPart");handle.Name="Handle";handle.CanCollide=true;handle.CanQuery=true;handle.CanTouch=true;handle.Parent=accessory
	if withLayer then local w=Instance.new("WrapLayer");w.Name="Jacket_001";w.Parent=handle end
	local at=Instance.new("Attachment");at.Name="BodyFrontAttachment";at.Parent=handle
	-- the weld the Fitting Tool leaves on it (AddAccessory makes its own)
	local weld=Instance.new("Weld");weld.Name="AccessoryWeld";weld.Part0=handle;weld.Parent=handle
	return model
end
local loads={}
local broken={}
Garment.deps.load=function(id)
	table.insert(loads,id)
	if broken[id] then error("not your asset") end
	return uploaded(id~=302)
end
local JACKET={name="NinjaJacket",type="Jacket",asset="rbxassetid://301",slot="Cloth"}
local PANTS={name="NinjaPants",type="Pants",asset="rbxassetid://303"}

test("data: every garment the ANIMATEUR filed is whole (his uploaded Accessory, its type) and its item is in the shop",function()
	for id,garments in LayeredWear.Items do
		assert(Shop.item(id),id.." is not a shop item")
		assert(#garments>0,id..": no garment")
		for _,g in garments do assert(LayeredWear.complete(g),id.." "..tostring(g.name)..": incomplete") end
	end
	assert(LayeredWear.complete(JACKET),"the test's jacket")
	assert(not LayeredWear.complete({name="X",type="Jacket",mesh="rbxassetid://1",inner="rbxassetid://2",outer="rbxassetid://3"}),"meshes and cages passed: a script cannot set a WrapLayer's cages")
	assert(not LayeredWear.complete({name="X",type="Cape",asset="rbxassetid://3"}),"an unknown type passed")
	assert(LayeredWear.order(PANTS)<LayeredWear.order(JACKET),"the jacket under the trousers")
end)

test("from his upload: the Fitting Tool's Accessory taken whole (its WrapLayer), inert, the tool's weld off; one with no WrapLayer refused",function()
	local accessory,why=Garment.build(JACKET)
	assert(accessory and accessory.Name=="NinjaJacket","not taken: "..tostring(why))
	assert(loads[#loads]==301,"not its asset")
	local handle=accessory:FindFirstChild("Handle")
	local layer=handle:FindFirstChildOfClass("WrapLayer")
	assert(layer and layer.Order==LayeredWear.ORDER.Jacket,"its layer: "..tostring(layer and layer.Order))
	assert(handle:FindFirstChild("BodyFrontAttachment"),"its attachment went")
	assert(handle:FindFirstChild("AccessoryWeld")==nil,"the Fitting Tool's weld stayed (AddAccessory makes its own)")
	assert(not handle.CanCollide and not handle.CanQuery and not handle.CanTouch and handle.Massless,"the cloth collides or is hit")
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
	LayeredWear.Items.TopTunicNavy={JACKET,{name="Broken",type="Shirt",asset="rbxassetid://309"}}
	Garment.templates={};Garment.reasons={}
	broken[309]=true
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

test("rigid pieces (DEC-062): hair, headband, gourd come through the same door, placed by their attachment, no WrapLayer asked",function()
	assert(LayeredWear.complete({name="Spiky",type="Hair",asset="rbxassetid://401"}),"a hair refused by the data")
	assert(not LayeredWear.layered({type="Hair"}) and LayeredWear.layered({type="Jacket"}),"layered or rigid")
	Garment.deps.load=function()
		local model=Instance.new("Model")
		local a=Instance.new("Accessory");a.Parent=model
		local h=Instance.new("MeshPart");h.Name="Handle";h.Parent=a
		local at=Instance.new("Attachment");at.Name="HairAttachment";at.Parent=h
		return model
	end
	local hair,why=Garment.build({name="Spiky",type="Hair",asset="rbxassetid://401"})
	assert(hair and hair.Name=="Spiky","a rigid hair refused: "..tostring(why))
	Garment.deps.load=function()
		local model=Instance.new("Model")
		local a=Instance.new("Accessory");a.Parent=model
		local h=Instance.new("MeshPart");h.Name="Handle";h.Parent=a
		return model
	end
	local none,refused=Garment.build({name="Lost",type="Back",asset="rbxassetid://402"})
	assert(none==nil and string.find(refused,"attachment",1,true),"a piece with nothing to be placed by: "..tostring(refused))
end)

test("published for the clients: ReplicatedStorage.NinjaWear[<item>] holds its garments; the shop's preview tries one on its copy",function()
	local storage=Instance.new("Folder")
	Garment.deps.storage=function() return storage end
	Garment.deps.load=function(id) return uploaded(true) end
	LayeredWear.Items.TopTunicNavy={JACKET}
	LayeredWear.Items.BottomPantsDark={PANTS}
	Garment.templates={};Garment.reasons={}
	Garment.preload()
	local wear=storage:FindFirstChild("NinjaWear")
	assert(wear and wear:FindFirstChild("TopTunicNavy") and #wear.TopTunicNavy:GetChildren()==1,"the tunic's garment not published")
	-- the preview (Client/StylePreview): his copy wears the navy tunic, the green one is tried
	local Preview=H.load("Client/StylePreview")
	local copy=Instance.new("Model")
	local worn=wear.TopTunicNavy:GetChildren()[1]:Clone();worn:SetAttribute("NinjaItem","TopTunicNavy");worn.Parent=copy
	local mine=Instance.new("Accessory");mine.Name="HisOwnHat";mine.Parent=copy
	local function templates(id) local f=wear:FindFirstChild(id) return f and f:GetChildren() or nil end
	local done=Preview.layered(copy,{"TopTunicGreen","BottomPantsDark"},templates)
	assert(not copy:FindFirstChild("NinjaJacket") or copy.NinjaJacket:GetAttribute("NinjaItem")~="TopTunicNavy","the tunic he wears stayed under the one tried")
	assert(copy:FindFirstChild("NinjaPants") and copy.NinjaPants:GetAttribute("NinjaItem")=="BottomPantsDark","the trousers not put on the copy")
	assert(copy:FindFirstChild("HisOwnHat"),"one of his own accessories went")
	assert(#done==1 and done[1]=="BottomPantsDark","the ids OutfitDress must leave: "..table.concat(done,","))
	-- tried again: nothing doubled
	Preview.layered(copy,{"TopTunicGreen","BottomPantsDark"},templates)
	local pants=0
	for _,c in copy:GetChildren() do if c:GetAttribute("NinjaItem")=="BottomPantsDark" then pants+=1 end end
	assert(pants==1,"the trousers twice: "..pants)
	LayeredWear.Items.TopTunicNavy=nil;LayeredWear.Items.BottomPantsDark=nil
end)

print(("Garment: %d PASS"):format(passed))
