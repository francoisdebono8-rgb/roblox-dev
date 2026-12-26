-- ShapecastHitbox by its own code, on the bodies as the game draws them: does each drawn blow meet the drawn body, and when? (26/12, DEV)
--   python3 lab/outils-tiers/essais-dev/touch_export.py DIR FIGHT.json ...     (fights recorded by tools/syphodev/fight_rows.luau)
--   lune run lab/outils-tiers/essais-dev/touch.luau DIR OUT.json
local fs=require("@lune/fs");local luau=require("@lune/luau");local serde=require("@lune/serde");local R=require("@lune/roblox");local process=require("@lune/process")
local base="lab/outils-tiers/shapecasthitbox/src/"
local V3,CF=R.Vector3,R.CFrame
local dir=process.args[1]
local clock,deferred,beats=0,{},{}
local boxes={}
local function ray(_,o,d)                                -- the engine's: a box is met on its way in only
	local best,part,normal=2,nil,nil
	for _,b in boxes do
		local lo=b.cf:PointToObjectSpace(o);local ld=b.cf:VectorToObjectSpace(d);local h=b.size/2
		local tn,tf,axis=-math.huge,math.huge,nil;local miss=false
		for _,k in {"X","Y","Z"} do
			if math.abs(ld[k])<1e-9 then if math.abs(lo[k])>h[k] then miss=true end
			else local t1,t2=(-h[k]-lo[k])/ld[k],(h[k]-lo[k])/ld[k];if t1>t2 then t1,t2=t2,t1 end;if t1>tn then tn=t1;axis=k end;tf=math.min(tf,t2) end
		end
		if not miss and tn<=tf and tn>=0 and tn<=1 and tn<best then best=tn;part=b end
	end
	return if part then {Instance=part,Position=o+d*best,Distance=(d*best).Magnitude} else nil
end
local env=setmetatable({Vector3=V3,CFrame=CF,Color3=R.Color3,RaycastParams={new=function() return {FilterDescendantsInstances={}} end},os=setmetatable({clock=function() return clock end},{__index=os}),workspace={Raycast=ray},
	game={GetService=function() return {PostSimulation={Connect=function(_,f) table.insert(beats,f);return {Disconnect=function() end} end}} end},task={defer=function(f,...) table.insert(deferred,{f=f,a=table.pack(...)}) end,spawn=function(f,...) f(...) end,delay=function() end}},{__index=getfenv()})
local cache={}
local function req(n) if cache[n]==nil then cache[n]=luau.load(fs.readFile(n.file),{environment=setmetatable({script=n,require=req},{__index=env}),injectGlobals=false,debugName=n.file})() end;return cache[n] end
local function node(file,name,kids) local n={file=base..file,Name=name,kids=kids or {},GetChildren=function(s) return s.kids end};for _,k in n.kids do k.Parent=n;n[k.Name]=k end;return n end
local root=node("init.luau","ShapecastHitbox",{node("Settings.luau","Settings"),node("Types.luau","Types"),node("Hitbox.luau","Hitbox"),node("Solvers/init.luau","Solvers",{node("Solvers/Attachment.luau","Attachment"),node("Solvers/Raycast.luau","Raycast")}),node("Visualizers/init.luau","Visualizers",{})})
local Shapecast=req(root)
local rows={}
local files=fs.readDir(dir);table.sort(files)
for _,file in files do
	local d=serde.decode("json",fs.readFile(dir.."/"..file))
	table.clear(beats);table.clear(deferred);clock=10
	boxes={};for i,name in d.parts do boxes[i]={Name=name,size=V3.new(table.unpack(d.sizes[i])),cf=CF.new()} end
	local pts={};for i,name in d.names do pts[i]={ClassName="Attachment",Name="DmgPoint",part=name,WorldPosition=V3.zero,GetAttribute=function() end,HasTag=function() return false end};pts[i].Parent=pts end
	local body={GetDescendants=function() return pts end}
	local function pose(f) for i,p in d.frames[f].p do pts[i].WorldPosition=V3.new(p[1],p[2],p[3]) end;for i,b in d.frames[f].b do boxes[i].cf=CF.new(table.unpack(b)) end end
	local touched={};local frame=0
	pose(1);local box=Shapecast.new(body);box:OnHit(function(r,seg) table.insert(touched,{f=frame,part=seg.Instance.part,on=r.Instance.Name}) end);box:HitStart()
	for f=1,#d.frames do
		frame=f-1;clock+=1/60;pose(f);for _,b in beats do b() end;local l=deferred;deferred={};for _,x in l do x.f(table.unpack(x.a,1,x.a.n)) end;l=deferred;deferred={};for _,x in l do x.f(table.unpack(x.a,1,x.a.n)) end
	end
	for k,h in d.hits do
		local from=if k>1 then d.hits[k-1].frame+2 else 0
		local best=nil
		for _,t in touched do if t.f>=math.max(from,h.frame-12) and t.f<=h.frame+6 and (not best or math.abs(t.f-h.frame)<math.abs(best.f-h.frame)) then best=t end end
		-- the nearest the points came to the body around the contact
		local near,who=9,""
		for f=math.max(from,h.frame-3),math.min(#d.frames-1,h.frame+2) do pose(f+1);for i,p in pts do for _,b in boxes do local q=b.cf:PointToObjectSpace(p.WorldPosition);local s=b.size/2;local g=math.sqrt(math.max(0,math.abs(q.X)-s.X)^2+math.max(0,math.abs(q.Y)-s.Y)^2+math.max(0,math.abs(q.Z)-s.Z)^2);if g<near then near=g;who=p.part.." > "..b.Name end end end end
		table.insert(rows,{file=d.file,kit=d.kit,k=k,move=h.move,at=h.frame,touch=best and best.f-h.frame,part=best and best.part,on=best and best.on,near=near,who=who})
	end
end
fs.writeFile(process.args[2],serde.encode("json",rows))
local n,ok,late,never=0,0,0,0
for _,r in rows do n+=1;if r.touch and math.abs(r.touch)<=1 then ok+=1 elseif r.touch then late+=1 elseif r.near<=.15 then ok+=1 else never+=1 end end
print(string.format("%d blows: %d touch within a frame of the contact, %d touch but not then, %d never touch",n,ok,late,never))
for _,r in rows do if not (r.touch and math.abs(r.touch)<=1) and not (not r.touch and r.near<=.15) then print(string.format("  %-26s blow %d %-12s %s",r.file,r.k,r.move or "?",if r.touch then string.format("%+d frames (%s on %s)",r.touch,r.part,r.on) else string.format("nearest %.2f studs (%s)",r.near,r.who))) end end
