-- The places of the round village (Shared/RoundVillage), measured in the running
-- game (23/12). After a change of the village: Play, then eval on the SERVER
-- (robloxstudio-mcp eval_server_runtime). One line a place: its floor under it,
-- how far a body can go round it before a wall (its smallest and its mean), and
-- « LOOK » when the floor is not where the place says or the circle is not free.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local R=require(Shared.RoundVillage)
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Exclude
local skip={}
for _,p in game:GetService("Players"):GetPlayers() do if p.Character then table.insert(skip,p.Character) end end
for _,name in {"NinjaDuels","NinjaDuelHub"} do
	local f=workspace:FindFirstChild(name)
	local m=f and f:FindFirstChild("Masters")
	if name=="NinjaDuels" and f then table.insert(skip,f) elseif m then table.insert(skip,m) end
end
params.FilterDescendantsInstances=skip
local function floor(at)
	local hit=workspace:Raycast(at+Vector3.new(0,6,0),Vector3.new(0,-60,0),params)
	return hit and hit.Position.Y or nil
end
local function free(at,most)
	local low,sum=most,0
	for i=1,24 do
		local a=i/24*math.pi*2
		local dir=Vector3.new(math.cos(a),0,math.sin(a))
		local hit=workspace:Raycast(at+Vector3.new(0,3,0),dir*most,params)
		local d=hit and hit.Distance or most
		low=math.min(low,d);sum+=d
	end
	return low,sum/24
end
local out={}
local function say(kind,name,at,radius)
	local y=floor(at)
	local low,mean=free(Vector3.new(at.X,y or at.Y,at.Z),math.max(8,radius or 8))
	local bad=y==nil or math.abs(y-at.Y)>.6 or (radius~=nil and low<radius-1)
	table.insert(out,string.format("%s %-22s x %.0f z %.0f  floor %s (said %.1f)  free %.0f, mean %.0f%s",
		kind,name,at.X,at.Z,if y then string.format("%.1f",y) else "none",at.Y,low,mean,if bad then "  LOOK" else ""))
end
-- (a street or a master is kept from HubMap.Origin, the race and the targets in the world)
local O=require(Shared.HubMap).Origin
local function vec(p,y) return if typeof(p)=="Vector3" then O+p else Vector3.new(p[1],if #p>2 then p[2] else (y or R.GROUND),p[#p]) end
for key,s in R.Streets do say("street",tostring(s.key or key),vec(s.at),s.radius) end
for id,m in R.Masters do say("master",id,vec(m.at)) end
say("race","post",vec(R.Race.start))
for i,r in R.Race.rings do
	local at=Vector3.new(r[1],r[2],r[3])
	local y=floor(at)
	table.insert(out,string.format("ring %d roof %s (said %.0f)%s",i,if y then string.format("%.1f",y) else "none",r[2],if y==nil or math.abs(y-r[2])>4 then "  LOOK" else ""))
end
say("targets","mark",vec(R.Targets.mark))
return table.concat(out,"\n")
