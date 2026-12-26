-- What one duel sends to its player, second by second (26/12, DEV): lune run lab/outils-tiers/essais-dev/net_record.luau [OUT.json]
-- A watched match of the tournament, two computers for twenty seconds, the server's own code. Sizes are those of the engine's
-- remotes as the community measured them (a number 9 bytes, a Vector3 13, a text its length and 2, a field its name): an
-- estimate, before any compression.
local H=require("../../../tests/Harness")
local fs=require("@lune/fs");local process=require("@lune/process");local serde=require("@lune/serde")
local clock=2000
H.workspace.GetServerTimeNow=function() return clock end
local timers={}
H.envBase.task={delay=function(t,fn,...) table.insert(timers,{at=clock+t,fn=fn,args=table.pack(...)}) end,spawn=function() end,defer=function() end,wait=function() return 0 end}
local function runTimers() local due={};for i=#timers,1,-1 do if timers[i].at<=clock then table.insert(due,1,table.remove(timers,i)) end end;for _,t in due do t.fn(table.unpack(t.args,1,t.args.n)) end end
local baseNew=H.envBase.Instance.new
H.envBase.Instance={new=function(class) local x=baseNew(class);if class=="Folder" then function x:ClearAllChildren() table.clear(self.children) end end;return x end}
local World=H.load("Server/World")
World.arena=function() end
World.rig=function(parent,def,cf,name) return H.buildRig(parent,def,cf,name) end
local Matches=H.load("Server/Matches")
local packets={}
local m=Matches.new({FireClient=function(_,_,data) table.insert(packets,data) end});m.tournament.rng={NextNumber=function() return .5 end}
local player={UserId=1,Name="P1",DisplayName="P1",Parent=H.Players}
m:selection(player)
local s=m.sessions[player]
local function send(action,extra) s.bucket.tokens=100;s.lastLifecycle=-10;local p={action=action,epoch=s.epoch};for k,v in extra or {} do p[k]=v end;m:request(player,p) end
local function step(t) for _=1,math.ceil(t*60) do clock+=1/60;m:update(1/60,clock);runTimers() end end
send("CupStart",{player="Leaf"})
for _=1,7 do
	if not packets[#packets].cup.next.mine then break end
	send("CupFight");for _=1,2 do step(3);s.finish(s.human,s.bot);step(3.2) end;send("CupBracket")
end
send("CupFight");assert(s.spectate,"no watched match");step(6)
packets={};step(20)
local V3=typeof(H.V.new(0,0,0))
local function vlq(n) local k=1;while n>=128 do n=n//128;k+=1 end;return k end
local function size(x,key)
	local t=typeof(x)
	if t=="nil" then return 1 elseif t=="boolean" then return 2 elseif t=="number" then return 9 elseif t=="string" then return (if key then 0 else 1)+vlq(#x)+#x
	elseif t=="Vector3" or t==V3 then return 13 elseif t=="CFrame" then return 20 elseif t=="Color3" then return 13
	elseif t=="table" then
		local n=0;for _ in x do n+=1 end;local z=1+vlq(n)
		if n==#x then for _,v in x do z+=size(v) end else for k,v in x do z+=size(tostring(k),true)+size(v) end end
		return z
	end
	return 5
end
local total,big,by=0,0,{}
for _,p in packets do local z=size(p);total+=z;big=math.max(big,z);for k,v in p do by[k]=(by[k] or 0)+size(k,true)+size(v) end end
print(string.format("%d snapshots in 20 s, %.0f bytes each (%.0f at most): %.0f KB/s for one player",#packets,total/#packets,big,total/20/1024))
local l={};for k,v in by do table.insert(l,{k=k,v=v/#packets}) end;table.sort(l,function(a,b) return a.v>b.v end)
for i=1,6 do print(string.format("  %-14s %.0f",l[i].k,l[i].v)) end
local function plain(x) local t=typeof(x);if t=="table" then local n=0;for _ in x do n+=1 end;local o={};if n==#x and n>0 then for i,v in x do o[i]=plain(v) end else for k,v in x do o[tostring(k)]=plain(v) end end;return o elseif t=="Vector3" or t==V3 then return {_v={x.X,x.Y,x.Z}} elseif t=="number" then return if x~=x or x==math.huge or x==-math.huge then 0 else x elseif t=="boolean" or t=="string" then return x end;return tostring(x) end
local out={};for i,p in packets do out[i]=plain(p) end
fs.writeFile(process.args[1] or "/tmp/net.json",serde.encode("json",out))
