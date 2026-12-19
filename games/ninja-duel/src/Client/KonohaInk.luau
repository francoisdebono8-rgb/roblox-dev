-- (DESIGN 19/12, passe commune 5, DEC-057) Konoha's own marks, the ink
-- identity of the interface (version 2) carried into the village, on this
-- screen only (the server's village is untouched, Server/Hub):
--   * the shop signs: painted, not printed. Oswald Bold in warm cream on
--     the dark wood, a small red Duel's Seal stamped at their left, as a
--     brush signature (Bangers was the comic's font);
--   * the noren: one indigo of Konoha for every shop's cloth (the anime's
--     shop curtains), the seal painted in cream on the middle panel;
--   * the paper lanterns: warm red paper, the seal painted on both faces in
--     ink, so the street's light carries the game's mark.
-- No leaf, no fan, no kanji (HUB_DRESS: no logos; DESIGN 14/11: no kanji
-- icons): the only mark is Ninja Duel's own seal. The ANIMATEUR's models
-- keep their own colours; these marks sit on the village's boxes, which
-- stay where his models are drawn (Client/HubDress), so the seal shows on
-- them too. Pure parts: tests/InkStreet.spec.luau.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local okA,UIAssets=pcall(function() return require(Shared.UIAssets) end)
local Logic=require(script.Parent.InkLogic)

local K={}
K.SIGN_TEXT=Color3.fromRGB(236,226,206)    -- warm cream, never screen white
K.NOREN=Color3.fromRGB(38,52,84)            -- Konoha's indigo cloth
K.PAPER=Color3.fromRGB(196,62,46)           -- the lanterns' red paper
K.TITLE=Font.new("rbxasset://fonts/families/Oswald.json",Enum.FontWeight.Bold)
local function id(name) return okA and UIAssets.id and UIAssets.id(name) or nil end

-- ------------------------------------------------------------------ pure
-- Whether a cloth keeps its own colour (Ichiraku's white and red, a
-- banner's red): only the shops' blue noren take the indigo.
function K.isShopNoren(color:Color3):boolean
	local r,g,b=color.R*255,color.G*255,color.B*255
	return b>r+25 and b>g+10 and r<140
end
-- The middle of a row of noren panels (`list` {{at: Vector3}}): the one
-- nearest their centre, the one the seal goes on; nil for none.
function K.middle(list:{any}):any
	if #list==0 then return nil end
	local sum=Vector3.zero
	for _,e in list do sum+=e.at end
	local c=sum/#list
	local best,dist=nil,math.huge
	for _,e in list do local d=(e.at-c).Magnitude;if d<dist then best,dist=e,d end end
	return best
end

-- ------------------------------------------------------------------ marks
local function seal(parent,face,color,size)
	local asset=id("nd_emblem_blades")
	if not asset then return end
	local d=Instance.new("Decal");d.Name="KonohaSeal";d.Face=face;d.Texture=asset;d.Color3=color
	d.Transparency=.08;d.Parent=parent
	return d
end
function K.sign(gui)
	if gui:GetAttribute("KonohaInk") then return end
	gui:SetAttribute("KonohaInk",true)
	for _,t in gui:GetChildren() do
		if t:IsA("TextLabel") then
			pcall(function() t.FontFace=K.TITLE end)
			t.TextColor3=K.SIGN_TEXT
			t.Size=UDim2.fromScale(.76,.78);t.Position=UDim2.fromScale(.2,.11)
			local asset=id("nd_emblem_blades")
			if asset and not gui:FindFirstChild("Seal") then
				local img=Instance.new("ImageLabel");img.Name="Seal";img.BackgroundTransparency=1;img.Image=asset
				img.ImageColor3=Logic.SEAL;img.SizeConstraint=Enum.SizeConstraint.RelativeYY
				img.Size=UDim2.fromScale(.7,.7);img.Position=UDim2.fromScale(.04,.15);img.Parent=gui
			end
		end
	end
end
function K.noren(model)
	local list={}
	for _,p in model:GetChildren() do
		if p:IsA("BasePart") and p.Name=="Noren" and K.isShopNoren(p.Color) then
			p.Color=K.NOREN
			table.insert(list,{part=p,at=p.Position})
		end
	end
	local mid=K.middle(list)
	if mid and not mid.part:FindFirstChild("KonohaSeal") then
		-- the thin side of the cloth faces the street: its two broad faces
		local s=mid.part.Size
		local a,b=if s.X<s.Z then Enum.NormalId.Right else Enum.NormalId.Front,if s.X<s.Z then Enum.NormalId.Left else Enum.NormalId.Back
		seal(mid.part,a,K.SIGN_TEXT);seal(mid.part,b,K.SIGN_TEXT)
	end
end
function K.lantern(part)
	if part:FindFirstChild("KonohaSeal") then return end
	part.Color=K.PAPER
	-- its axis is turned upright: the round sides face Front/Back and Top/Bottom
	seal(part,Enum.NormalId.Front,Logic.INK);seal(part,Enum.NormalId.Back,Logic.INK)
end
function K.dress(root)
	local n=0
	for _,d in root:GetDescendants() do
		if d:IsA("SurfaceGui") then
			local t=d:FindFirstChildOfClass("TextLabel")
			if t and t.Font==Enum.Font.Bangers then pcall(K.sign,d);n+=1 end
		elseif d:IsA("BasePart") then
			if d.Name=="Lantern" and d.Shape==Enum.PartType.Cylinder then pcall(K.lantern,d);n+=1 end
		elseif d:IsA("Model") then
			if d:FindFirstChild("Noren") then pcall(K.noren,d);n+=1 end
		end
	end
	return n
end
-- Waits for the village (Server/Hub's NinjaDuelHub) and marks it.
function K.start()
	if K.started then return end
	K.started=true
	task.spawn(function()
		local root=workspace:WaitForChild("NinjaDuelHub",120)
		if not root then return end
		task.wait(2)
		K.count=K.dress(root)
	end)
end

return K
