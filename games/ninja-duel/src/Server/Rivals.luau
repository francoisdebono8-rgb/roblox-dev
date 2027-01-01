-- The village's rivals on the server (24/12, DEC-070; the rules, the names and
-- the ladder: Shared/Rivals): their bodies, their builds, how hard they fight.
--   BODY    a plain Roblox avatar in his own skin, at the prodigies' height, in
--           the wardrobe's clothes (Server/Outfit), as a player's: a rival looks
--           like someone who plays, not like the master he learned from. One
--           template per skin, built once in the background (Rivals.prepare);
--           until it is there, he fights in his kit's body.
--   BUILD   the points of his rating spent on his master's tree in its own
--           order: he learned some of it, as the player does.
--   FIGURE  the same body standing in a street of the village (Server/SoloPlay),
--           his name and his rank read by the client (Client/RivalTags).
local Players=game:GetService("Players")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local List=require(Shared.Rivals)
local AvatarBody=require(script.Parent.AvatarBody)
local Face=require(Shared.Face)
local Rivals={templates={},state="none"}

-- A new account's avatar in the skin `rgb` (AvatarBody's "default" look: the
-- standard body and head, the classic face, no hair).
function Rivals.describe(rgb)
	local desc=AvatarBody.descriptionOf(nil,"default")
	if not desc then return nil end
	local c=Color3.fromRGB(rgb[1],rgb[2],rgb[3])
	for _,key in {"HeadColor","TorsoColor","LeftArmColor","RightArmColor","LeftLegColor","RightLegColor"} do
		pcall(function() (desc::any)[key]=c end)
	end
	return desc
end
function Rivals.build(skin)
	local desc=Rivals.describe(List.SKINS[skin])
	if not desc then return nil,"no description" end
	local ok,model=pcall(function() return Players:CreateHumanoidModelFromDescription(desc,Enum.HumanoidRigType.R15) end)
	if not ok or not model then return nil,tostring(model) end
	pcall(AvatarBody.motorize,model)
	pcall(AvatarBody.classicFace,model)
	pcall(AvatarBody.grow,model)
	return model
end
-- Every skin's body, once, one after the other (each call yields).
function Rivals.prepare()
	if Rivals.state~="none" then return end
	Rivals.state="loading"
	task.spawn(function()
		-- (and a copy for the page DUELS, which dresses the picked one itself)
		local shelf=Shared:FindFirstChild("RivalBodies")
		if not shelf then shelf=Instance.new("Folder");shelf.Name="RivalBodies";shelf.Parent=Shared end
		for skin in List.SKINS do
			local model,why=Rivals.build(skin)
			if model then
				Rivals.templates[skin]=model
				pcall(function() local shown=model:Clone();shown.Name="Skin"..skin;Face.onSkin(shown);shown.Parent=shelf end)
			else warn("[Rivals] skin "..skin..": "..tostring(why)) end
		end
		Rivals.state="ready"
	end)
end
function Rivals.template(r)
	return Rivals.templates[r.skin] or select(2,next(Rivals.templates))
end
-- What he wears, as a player's looks (Server/Outfit, Server/Headband).
function Rivals.looks(r) return table.clone(r.look) end

-- His body for a duel: what World.rig returns, or nil (no template yet).
function Rivals.rig(id,parent,kitId,def,cf,name)
	local r=List.of(id)
	local template=r and Rivals.template(r)
	if not template then return nil end
	return AvatarBody.body(template,parent,kitId,def,cf,name,Rivals.looks(r),0)
end

-- (pure) The nodes `points` buy on the kit's tree, in the tree's own order, what
-- each asks for first; never two that exclude each other. `trees`: Server/SkillBuilds.
function Rivals.nodes(kit,points,trees)
	local SB=trees or require(script.Parent.SkillBuilds)
	local tree=SB.tree(kit)
	local out={}
	if not tree then return out end
	local left=points
	for _=1,3 do
		local took=false
		for _,node in tree.Nodes do
			if not table.find(out,node.Id) and (node.Cost or 0)<=left then
				table.insert(out,node.Id)
				if SB.validate(kit,out) then left-=node.Cost;took=true else table.remove(out) end
			end
		end
		if not took then break end
	end
	return out
end
-- His kit for a duel, as Matches:start's `options.bot`: gated like a player's (the
-- techniques he has not learned are not there).
function Rivals.spec(id,rating)
	local r=List.of(id)
	if not r then return nil end
	local nodes=Rivals.nodes(r.kit,List.points(rating))
	local unlocked={}
	for _,node in nodes do unlocked[node]=true end
	return {nodes=nodes,unlocked=unlocked,gated=true}
end
-- How the computer plays him (Server/AI.new's `level`), his kit counted.
function Rivals.tune(rating,kit) return require(script.Parent.AI).between(List.strength(rating,kit)) end

-- A dressed body held still in the village: anchored, nobody bumps into it, no Humanoid.
local function still(model,hum,root)
	root.Anchored=true
	for _,p in model:GetDescendants() do if p:IsA("BasePart") then p.CanCollide=false;p.CanTouch=false end end
	model:SetAttribute("Avatar",nil)
	if hum then pcall(function() hum:Destroy() end) end
	pcall(Face.onSkin,model)
	return model,root
end
-- He stands in the village: his body at `cf` (his root's frame), held still, with
-- no Humanoid (the client moves his joints), his number read by the client.
function Rivals.figure(id,holder,cf,row)
	local r=List.of(id)
	if not r then return nil end
	local def=require(Shared.Fighters)[r.kit]
	local model,hum,root=Rivals.rig(id,holder,r.kit,def,cf,"Rival_"..id)
	if not model then return nil end
	still(model,hum,root)
	model:SetAttribute("NinjaRival",id)
	model:SetAttribute("NinjaRivalRating",row and row.rating or r.rating)
	return model,root
end
-- (31/12) Someone of the village who is no rival, in the same body and from the same wardrobe: `who` {skin, look} (the
-- tournament's examiner: Shared/Rivals.PROCTOR). nil until the bodies are made.
function Rivals.person(who,holder,cf,name,kit)
	local template=Rivals.template(who)
	local def=require(Shared.Fighters)[kit]
	if not template or not def then return nil end
	local model,hum,root=AvatarBody.body(template,holder,kit,def,cf,name,Rivals.looks(who),0)
	if not model then return nil end
	if not model.PrimaryPart then model.PrimaryPart=root end
	-- (01/01, DESIGN) his own face, drawn like the masters' (Shared/Face), in place of the classic one
	if who.face then
		local head=model:FindFirstChild("Head")
		for _,c in head:GetChildren() do if c:IsA("Decal") then c:Destroy() end end
		local spec=table.clone(who.face);spec.skin=head.Color
		for _,key in {"iris","irisDark","brow","lash"} do local c=spec[key];if type(c)=="table" then spec[key]=Color3.fromRGB(c[1],c[2],c[3]) end end
		Face.build(model,spec)
	end
	return still(model,hum,root)
end

return Rivals
