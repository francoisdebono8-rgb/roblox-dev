-- BlinkBlox's own generated modules, on what a duel really sent (26/12, DEV): bytes, KB/s, and what the client reads back
--   lune run lab/outils-tiers/essais-dev/net_blink.luau DIR [NET.json]
-- (DIR: net_schema.py's two schemas, compiled there by the archive's `lune run src/CLI -- FILE.blink -y`)
local luau=require("@lune/luau");local fs=require("@lune/fs");local serde=require("@lune/serde");local task=require("@lune/task");local process=require("@lune/process")
local dir=process.args[1]
local P=serde.decode("json",fs.readFile(process.args[2] or "/tmp/net.json"));local shape=serde.decode("json",fs.readFile(dir.."/shape.json"))
local function real(x) if type(x)~="table" then return x end;if x._v then return vector.create(x._v[1],x._v[2],x._v[3]) end;local o={};for k,v in x do o[k]=real(v) end;return o end
for i,p in P do P[i]=real(p) end
local function rest(p) local o={};for k,v in p do if k~="human" and k~="bot" and k~="cup" then o[k]=v end end;return o end
-- a false Roblox, server or client side; what is fired is copied, as the engine would
local sent,clock={}, 100
local player=newproxy(true);getmetatable(player).__index={Name="P1",UserId=1,Parent={},IsDescendantOf=function() return true end,IsA=function(_,c) return c=="Player" end}
local function signal() local fns={};return {Connect=function(_,f) table.insert(fns,f);return {Disconnect=function() end} end,Once=function(_,f) table.insert(fns,f) end,Fire=function(_,...) for _,f in fns do f(...) end end,Wait=function() end} end
local function out(b,inst) local c=buffer.create(buffer.len(b));buffer.copy(c,0,b);table.insert(sent,{b=c,i=table.clone(inst or {})}) end
local remotes={}
local function remote(class) local r={Name=class,ClassName=class,attributes={},OnServerEvent=signal(),OnClientEvent=signal()};function r:IsA(c) return c==class end;function r:FireClient(_,b,i) out(b,i) end;function r:FireAllClients(b,i) out(b,i) end;function r:FireServer() end;function r:SetAttribute(k,v) self.attributes[k]=v end;function r:GetAttribute(k) return self.attributes[k] end;function r:GetAttributeChangedSignal() return signal() end;return r end
local function load(name,server)
	local services={Players={MaxPlayers=12,PreferredPlayers=12,PlayerAdded=signal(),PlayerRemoving=signal(),LocalPlayer=player,GetPlayers=function() return {player} end},
		RunService={IsRunning=function() return true end,IsServer=function() return server end,IsClient=function() return not server end,IsStudio=function() return true end,Heartbeat=signal(),RenderStepped=signal(),PreSimulation=signal(),PostSimulation=signal()},
		ReplicatedStorage={FindFirstChild=function(_,n) return remotes[n] end,WaitForChild=function(_,n) return remotes[n] end}}
	local env=setmetatable({game={GetService=function(_,n) return services[n] end,PlaceId=0},task=task,shared={},_G={},os=setmetatable({clock=function() return clock end},{__index=os}),script={Name=name,GetActor=function() end,GetFullName=function() return name end},Vector3={new=vector.create,zero=vector.zero},
		typeof=function(x) if x==player then return "Instance" end;local t=typeof(x);return if t=="vector" then "Vector3" else t end,Instance={new=function(k) local r=remote(k);return setmetatable({},{__index=r,__newindex=function(t,i,v) if i=="Name" then remotes[v]=t end;rawset(t,i,v) end}) end}},{__index=getfenv()})
	return luau.load(fs.readFile(dir.."/"..name),{debugName=name,environment=env,injectGlobals=false})()
end
local function total() local n=0;for _,s in sent do n+=buffer.len(s.b) end;return n end
local function near(a,b) if type(a)~=type(b) then return false end;if type(a)=="number" then return math.abs(a-b)<=1e-3*math.max(1,math.abs(a)) end;if type(a)=="vector" then return vector.magnitude(a-b)<1e-2 end;if type(a)=="table" then for k,v in a do if not near(v,b[k]) then return false end end;return true end;return a==b end
do -- the whole snapshot each time
	local Net=load("full.server.luau",true);local t=os.clock()
	for _,p in P do Net.Snapshot.Fire(player,{human=p.human,bot=p.bot,rest=rest(p)});Net.StepReplication() end
	local ms=(os.clock()-t)*1000/#P;local bytes=total()/#P
	local C=load("full.client.luau",false);local got={};C.Snapshot.On(function(v) table.insert(got,v) end)
	local wire;for n,r in remotes do if string.find(n,"RELIABLE") and not string.find(n,"UNRELIABLE") then wire=r end end
	for _,s in sent do wire.OnClientEvent:Fire(s.b,s.i) end
	local same=0;for i,v in got do if near(P[i].human,v.human) and near(P[i].bot,v.bot) and near(rest(P[i]),v.rest) then same+=1 end end
	print(string.format("the whole snapshot as a buffer: %.0f bytes, %.1f KB/s; %.3f ms to write; read back the same: %d of %d",bytes,bytes*30/1024,ms,same,#P))
end
do -- only what changed
	table.clear(sent);table.clear(remotes);local Net=load("state.server.luau",true)
	for n,r in remotes do if string.find(n,"RELIABLE") and not string.find(n,"UNRELIABLE") then local b=buffer.create(1);buffer.writeu8(b,0,1);r.OnServerEvent:Fire(player,b,{}) end end
	local function record(f,side) local r={side=side,still={}};for _,k in shape.still do r.still[k]=f[k] end;for i,g in shape.rare do local t={};for _,k in g do t[k]=f[k] end;r["rare"..(i-1)]=t end;for _,k in shape.alone do r[k]=f[k] end;return r end
	local first=0
	for i,p in P do
		clock+=1/30
		if i==1 then Net.Fighters.Add(1,record(p.human,1));Net.Fighters.Add(2,record(p.bot,2)) else Net.Fighters.Update(1,record(p.human,1));Net.Fighters.Update(2,record(p.bot,2)) end
		Net.Rest.Fire(player,rest(p));Net.StepReplication();if i==1 then first=total() end
	end
	local bytes=(total()-first)/(#P-1);print(string.format("only what changed, as a buffer: %d bytes first, then %.0f, %.1f KB/s",first,bytes,bytes*30/1024))
end
