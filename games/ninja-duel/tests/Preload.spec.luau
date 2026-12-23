-- (23/12, F231) The client's heavy data in slices (Client/Preload), and the
-- village models built only when asked for (Client/MeshKit, Client/HubDress).
local H=require("./Harness")
local fs=require("@lune/fs")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local Preload=H.load("Client/Preload")

local function folder(names)
	local set={}
	for _,n in names do set[n]=true end
	return {FindFirstChild=function(_,n) return if set[n] then n else nil end}
end

test("every file is loaded once, in the order of the indexes, and the frame is given back between them",function()
	local client=folder({"AuthoredClips1","AuthoredClips2","AuthoredClips3","AuthoredJutsu1","HubMeshData1","HubMeshData2"})
	local shared=folder({"OutfitMeshData1"})
	local now,breaths,loaded,seen=0,0,{},{}
	local n,failed=Preload.run(client,shared,{
		clock=function() return now end,breathe=function() breaths+=1 end,
		load=function(m) now+=.03;table.insert(loaded,m);if m=="HubMeshData1" then error("broken") end;return {} end,
		progress=function(p) table.insert(seen,p) end})
	assert(table.concat(loaded," ")=="AuthoredClips1 AuthoredClips2 AuthoredClips3 AuthoredJutsu1 HubMeshData1 HubMeshData2 OutfitMeshData1","order: "..table.concat(loaded," "))
	assert(n==6 and failed==1,"a broken file stopped the others")
	assert(breaths==7,"the frame was not given back after each long file ("..breaths..")")
	assert(seen[#seen]==1,"the progress never ends")
	for i=2,#seen do assert(seen[i]>=seen[i-1],"the progress goes back") end
	-- quick files share a slice
	now=0;breaths=0
	Preload.run(client,shared,{clock=function() return now end,breathe=function() breaths+=1 end,load=function() now+=.004;return {} end})
	assert(breaths<=2,"a breath per small file ("..breaths..")")
end)

test("a packed clip gives the same poses, for a quarter of the memory",function()
	local Authored=H.load("Client/AuthoredMotion")
	local tried=0
	for _,name in {"Flashstep.Knockdown","Lion.Light1","Lion.Idle"} do
		local clip=Authored.data[name]
		if clip then
			tried+=1
			local copy=table.clone(clip);copy.joints=table.clone(clip.joints)
			local rows=0
			for joint,list in copy.joints do if type(list)=="table" then rows+=#list end end
			assert(rows>0,name.." has no rows")
			Preload.packClips({copy})
			for joint,list in copy.joints do assert(type(list)=="buffer",joint.." was left a table") end
			Authored.data["Packed."..name]=copy
			for _,t in {0,clip.length*.37,clip.length} do
				local a,b=Authored.sample(name,t),Authored.sample("Packed."..name,t)
				for joint,cf in a do
					local other=b[joint]
					assert(other,joint.." is lost")
					assert((cf.Position-other.Position).Magnitude<1e-3 and (cf.LookVector-other.LookVector).Magnitude<1e-4 and (cf.UpVector-other.UpVector).Magnitude<1e-4,name.."/"..joint.." moved")
				end
			end
			Authored.data["Packed."..name]=nil
		end
	end
	assert(tried>=2,"no clip to try")
end)

test("every family of split data files is in the list (a new one is loaded in slices too)",function()
	local known={}
	for _,g in Preload.GROUPS do known[g.name]=if g.shared then "Shared" else "Client" end
	-- not data split in numbered files
	local other={KonohaKK=true,KonohaV=true,Wave=true}
	for _,dir in {"Client","Shared"} do
		local count={}
		for _,file in fs.readDir("src/"..dir) do
			local base=string.match(file,"^(%a+)%d+%.luau$")
			if base then count[base]=(count[base] or 0)+1 end
		end
		for base,n in count do
			assert(other[base] or known[base]==dir,dir.."/"..base.."1.."..n.." is loaded in one go: add it to Client/Preload.GROUPS")
		end
	end
end)

test("the curtain holds while the data loads, and never for ever",function()
	local Curtain=H.load("Client/Curtain")
	local all={fetched=true,meshes="ready",hub=true,dressed=true,heard=true}
	local loading=table.clone(all);loading.loading=true
	assert(not Curtain.ready(loading) and Curtain.holds(loading,Curtain.WAIT+1),"it rose on an unloaded client")
	assert(not Curtain.holds(loading,Curtain.LOAD),"a broken client stays in the dark")
	loading.loading=false;assert(not Curtain.holds(loading,0),"the data is there, still down")
end)

test("François's village: only the old models it asks for are built",function()
	local MeshKit=H.load("Client/MeshKit")
	local HubDress=H.load("Client/HubDress")
	local data={Kunai={},TreeA={},TreeB={},House={},Lantern={}}
	local late={TreeA=true,TreeB=true,House=true,Lantern=true}
	local function q(pass,names,ready,demand) return table.concat(MeshKit.queue(pass,names,data,late,ready or {},demand)," ") end
	assert(q(1,nil,nil,true)=="Kunai" and q(2,nil,nil,true)=="","the whole old village is built")
	assert(q(2,nil,nil,false)=="House Lantern TreeA TreeB","the old village without its models")
	assert(q(2,{"TreeA","TreeB"},{TreeB={}},true)=="TreeA","asked for by name, or already built")
	-- what the village asks for: what stands there, its stand-in, once each
	local function unit(dress,fallback) return {IsA=function(_,c) return c=="Model" end,GetAttribute=function(_,k) return if k=="Dress" then dress elseif k=="DressFallback" then fallback else nil end} end
	local root={GetDescendants=function() return {unit("TreeA"),unit("TreeA"),unit("Gone","TreeB"),unit("Kunai")} end}
	local kit={Data=data,has=function(n) return n=="Kunai" end}
	assert(table.concat(HubDress.asked(root,kit)," ")=="TreeA TreeB","asked: "..table.concat(HubDress.asked(root,kit)," "))
end)

print("NinjaDuel loading in slices: "..passed.." PASS")
