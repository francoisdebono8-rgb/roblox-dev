-- What the same packets weigh if only what changed is sent, with a few lines of ours and no schema (26/12, DEV)
--   lune run lab/outils-tiers/essais-dev/net_changes.luau      (after net_record.luau: /tmp/net.json)
local fs=require("@lune/fs");local serde=require("@lune/serde")
local P=serde.decode("json",fs.readFile("/tmp/net.json"))
local function vlq(n) local k=1;while n>=128 do n=n//128;k+=1 end;return k end
local function size(x,key)
	local t=type(x)
	if t=="nil" then return 1 elseif t=="boolean" then return 2 elseif t=="number" then return 9 elseif t=="string" then return (if key then 0 else 1)+vlq(#x)+#x end
	if x._v then return 13 end
	local n=0;for _ in x do n+=1 end;local s=1+vlq(n)
	if n==#x then for _,v in x do s+=size(v) end else for k,v in x do s+=size(tostring(k),true)+size(v) end end
	return s
end
local function same(a,b) if type(a)~=type(b) then return false end;if type(a)~="table" then return a==b end;for k,v in a do if not same(v,b[k]) then return false end end;for k in b do if a[k]==nil then return false end end;return true end
local function changes(new,old,deep)
	local out,gone={},nil
	for k,v in new do local o=old[k];if not same(v,o) then if deep and type(v)=="table" and type(o)=="table" and not v._v and #v==0 and #o==0 then out[k]=changes(v,o,deep) else out[k]=v end end end
	for k in old do if new[k]==nil then gone=gone or {};table.insert(gone,k) end end
	if gone then out._gone=gone end
	return out
end
local function mean(f) local s=0;for i=2,#P do s+=f(P[i],P[i-1]) end;return s/(#P-1) end
print(string.format("today: %.0f bytes",mean(function(p) return size(p) end)))
print(string.format("only the fields that changed: %.0f",mean(function(p,q) return size({human=changes(p.human,q.human),bot=changes(p.bot,q.bot),rest=changes(p,q)})-size(p.human)-size(p.bot) end)))
local function strip(p) local o={};for k,v in p do if k~="human" and k~="bot" then o[k]=v end end;return o end
local function deep(p,q) return {h=changes(p.human,q.human,true),b=changes(p.bot,q.bot,true),r=changes(strip(p),strip(q),true)} end
print(string.format("only what changed, inside the groups too: %.0f",mean(function(p,q) return size(deep(p,q)) end)))
-- which clocks make it change every time
local count={}
for i=2,#P do local d=deep(P[i],P[i-1]);local function walk(t,path) for k,v in t do if type(v)=="table" and not v._v then walk(v,path.."."..k) else count[path.."."..k]=(count[path.."."..k] or 0)+size(tostring(k),true)+size(v) end end end;walk(d,"") end
local l={};for k,v in count do table.insert(l,{k,v/#P}) end;table.sort(l,function(a,b) return a[2]>b[2] end)
for i=1,24 do print(string.format("   %-34s %.0f",l[i][1],l[i][2])) end
