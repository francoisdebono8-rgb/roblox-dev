--!nocheck
-- (DESIGN 27/12) The sewn garments (Client/Cloth) on the one body: measured on it, closed at the waist and the elbow,
-- and the same garment in a whole outfit.
local H=require("./Harness")
local O=H.load("Shared/OutfitMeshes")
local before={};for model,list in O.Models do before[model]=list end
local rows={}
for i=1,99 do
	local ok,m=pcall(H.load,"Client/ClothData"..i)
	if not ok or not m then break end
	for _,row in m do table.insert(rows,row) end
end
assert(#rows>30,"the garments are there: "..#rows)
local function span(p) return p.o[2]-p.h[2],p.o[2]+p.h[2] end
local by={}
for _,row in rows do
	local model,on,slot,p=table.unpack(row)
	assert(before[model],model.." is a garment of the wardrobe")
	assert(O.Ref[on],on.." is a part of the body")
	assert(not p.std,"sewn on the one body, not on Roblox's standard sizes")
	by[model]=by[model] or {};by[model][on]=by[model][on] or {}
	local lo,hi=span(p);local b=by[model][on]
	b.lo=math.min(b.lo or 9,lo);b.hi=math.max(b.hi or -9,hi)
end
for model,parts in by do
	-- the chest's cloth and the hips' overlap round the waist (.65 over the hips' centre, .5 under the chest's)
	local chest,hips=parts.UpperTorso,parts.LowerTorso
	assert(chest and hips and hips.hi>=.65+.25 and chest.lo<=-.5-.12,model..": the back stays closed when he bends")
	for _,side in {"Left","Right"} do
		local up,low=parts[side.."UpperArm"],parts[side.."LowerArm"]
		-- a long sleeve goes past the elbow, or OutfitDress.skinChain leaves it stiff; a short one stops before
		if low then assert(up and up.lo<-.55,model..": its long sleeve bends") elseif up then assert(up.lo>-.55,model..": its short sleeve stops before the elbow") end
	end
end
print("Cloth.spec: "..#rows.." pieces, six garments on the one body: PASS")
