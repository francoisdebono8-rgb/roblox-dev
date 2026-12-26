-- (DESIGN 27/12) Builds a kit on this client, in a TEST PLACE only: nothing here is in the game.
-- Run on a PLAYING client (MeshKit's plastic meshes exist only there), the kit's folder imported in ReplicatedStorage:
--   task.spawn(function() _G.charger("KitForet") end)   60 to 100 s; _G.pret says when
-- _G.poser(name,cf,scale): one more of a piece in _G.propose. _G.avant / _G.avantV (pose_*.luau): as it is, as proposed.
-- Written again from the pass of 26/12 (the pass ran it line by line): run it once and look before relying on it.
local RS=game:GetService("ReplicatedStorage")
local MeshKit=require(game:GetService("Players").LocalPlayer.PlayerScripts.NinjaDuelClient.MeshKit)
_G.bati=_G.bati or {}
-- leaves and grass: the surface's own picture without its shine (the low sun burnt it white)
local MAT={feuillage=true,feuillage_sombre=true,herbe=true}
local function habiller(part,tex)
	local look=tex and RS.NinjaDuel.KonohaV2Surfaces:FindFirstChild(tex)
	if not look then return end
	if MAT[tex] then part.TextureContent=look.ColorMapContent;part.Material=Enum.Material.Fabric
	else look:Clone().Parent=part end
end
function _G.poser(name,cf,scale)
	local pieces=_G.bati[name]
	if not pieces then warn("[monde] no piece "..name);return end
	local s=if typeof(scale)=="Vector3" then scale else Vector3.one*(scale or 1)
	for _,q in pieces do
		local p=q.part:Clone();p.Size=q.part.Size*s;p.CFrame=cf*CFrame.new(q.o*s)
		p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Parent=_G.propose
	end
end
function _G.charger(kit)
	_G.pret=nil
	local folder=RS:WaitForChild(kit,10)
	for _,m in folder:GetChildren() do
		if m.Name:find("_POSE$") then continue end
		for _,pair in require(m) do
			local name,spec=pair[1],pair[2]
			local ok,part=pcall(MeshKit.build,spec)
			if ok and part then
				habiller(part,spec.tex)
				_G.bati[name]=_G.bati[name] or {}
				table.insert(_G.bati[name],{part=part,o=Vector3.new(spec.o[1],spec.o[2],spec.o[3])})
			else warn("[monde]",name,spec.name,part) end
			task.wait()
		end
	end
	for _,m in folder:GetChildren() do if m.Name:find("_POSE$") then _G.pret=require(m)() end end
	_G.pret=_G.pret or true
end
