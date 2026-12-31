-- (DEV 31/12, the OUTILLEUR's line 33: 292k of a street duel's 415k triangles are shadows) Which pieces of the village pay for them.
-- Client datamodel, in Play, the lens still (a street duel is best). One kind of piece at a time stops casting a shadow, Roblox's own
-- counters are read, it is put back: nothing is changed, nothing is saved. A kind: its folder, then its material (« …__bois_sombre »).
-- Read the last lines: what each kind costs, the dearest first; then what the trims of the houses cost all together.
local Stats=game:GetService("Stats")
local Run=game:GetService("RunService")
local IMAGES,SETTLE,MOST=8,4,40
local function read()
	local t,d,s,c=0,0,0,0
	for _=1,SETTLE do Run.RenderStepped:Wait() end
	for _=1,IMAGES do
		Run.RenderStepped:Wait()
		t+=Stats.ShadowsTriangleCount;d+=Stats.ShadowsDrawcallCount;s+=Stats.SceneTriangleCount;c+=Stats.SceneDrawcallCount
	end
	return t/IMAGES,d/IMAGES,s/IMAGES,c/IMAGES
end
local kinds={}
for _,p in workspace:GetDescendants() do
	if p:IsA("BasePart") and p.CastShadow and p.Transparency<1 then
		local folder=p:FindFirstAncestorOfClass("Folder")
		local kind=(folder and folder.Name or "workspace").." / "..(string.match(p.Name,"__([%w_]+)") or p.Name)
		kinds[kind]=kinds[kind] or {};table.insert(kinds[kind],p)
	end
end
local function off(list,fn) for _,p in list do p.CastShadow=false end;local ok,a,b,c,d=pcall(fn);for _,p in list do p.CastShadow=true end;return a,b,c,d,ok end
local out={}
local t0,d0,s0,c0=read()
table.insert(out,string.format("as it is: shadows %.0fk triangles, %.0f draws; the scene %.0fk, %.0f",t0/1000,d0,s0/1000,c0))
local rows={}
local names={};for k,list in kinds do table.insert(names,{k,#list}) end
table.sort(names,function(a,b) return a[2]>b[2] end)
for i=1,math.min(#names,MOST) do
	local list=kinds[names[i][1]]
	local t,d=off(list,read)
	table.insert(rows,{names[i][1],#list,t0-t,d0-d})
end
table.sort(rows,function(a,b) return a[3]>b[3] end)
for i=1,math.min(#rows,18) do local r=rows[i];table.insert(out,string.format("%-44s %5d pieces  %7.1fk triangles  %4.0f draws",r[1],r[2],r[3]/1000,r[4])) end
-- the beams, the windows, the signs of the houses, flat against a wall that casts its own shadow
local trims={}
for k,list in kinds do
	if string.find(k,"maisons",1,true) or string.find(k,"templates",1,true) then
		local mat=string.match(k,"/ (.+)$") or ""
		if not (string.find(mat,"^tuile") or string.find(mat,"^enduit") or string.find(mat,"^tole") or string.find(mat,"^brique") or string.find(mat,"^roche") or string.find(mat,"^feuillage")) then for _,p in list do table.insert(trims,p) end end
	end
end
local t,d=off(trims,read)
table.insert(out,string.format("the houses' trims, all together: %d pieces, %.1fk triangles, %.0f draws",#trims,(t0-t)/1000,d0-d))
local said=table.concat(out,"\n");print(said);return said
