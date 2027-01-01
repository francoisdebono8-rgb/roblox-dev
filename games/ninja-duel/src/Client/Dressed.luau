-- (01/01/2027, François, playing: « sous le premier bandit on voit Lee apparaître puis disparaître […] vérifie tout ce genre de défaut »)
-- Some bodies are only someone once this screen has dressed them: the rogues (Client/KonohaRogueFX), the Ōtsutsuki (Client/BossFX), all
-- who wear the wardrobe (Client/OutfitDress). The first two come into the world unseen (Server/World.unseen), marked; whoever dresses
-- a body says when it is done, and until then no page takes its picture.
--   Dressed.ready(model)   he is as he is to be seen: whole (Client/Arrive), and dressed
--   Dressed.worn(model)    dressed, or what he wears does not come (PATIENCE)
--   Dressed.all(model)     whole and dressed, however long it takes (the game's curtain has its own patience)
--   Dressed.done(thing)    the body, or its clothes, are on
--   Dressed.plain(model)   it cannot be done: the body the server made is shown as it was
local D={KEY="NinjaDressed",MARKS={"NinjaRogueLook","NinjaBoss"}}
D.PATIENCE=3 -- s a picture waits for clothes that do not come
D.asked=setmetatable({},{__mode="k"})
function D.done(thing) thing:SetAttribute(D.KEY,true) end
D.coming=nil -- (Client/Arrive) whether a body has not come whole yet
function D.ready(model,now:number?):boolean
	if not model or (D.coming and D.coming(model)) then return false end
	return D.worn(model,now)
end
local function waits(model):boolean
	for _,mark in D.MARKS do if model:GetAttribute(mark)~=nil and model:GetAttribute(D.KEY)~=true then return true end end
	local holder=model:FindFirstChild("NinjaOutfit")
	return holder~=nil and holder:GetAttribute(D.KEY)~=true
end
function D.all(model):boolean return model~=nil and not (D.coming and D.coming(model)) and not waits(model) end
function D.worn(model,now:number?):boolean
	if not waits(model) then D.asked[model]=nil;return true end
	now=now or os.clock()
	D.asked[model]=D.asked[model] or now
	return now-D.asked[model]>=D.PATIENCE
end
function D.plain(model)
	for _,d in model:GetDescendants() do
		local was=d:GetAttribute("NinjaWas")
		if was==nil then continue end
		if d:IsA("SurfaceGui") then d.Enabled=true else d.Transparency=was end
	end
	D.done(model)
end
return D
