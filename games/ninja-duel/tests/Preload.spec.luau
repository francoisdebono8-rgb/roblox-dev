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

test("every family of split data files is in the list, every file of it, a letter after its number or not",function()
	local known={}
	for _,g in Preload.GROUPS do known[g.name]=if g.shared then "Shared" else "Client" end
	-- not data split in numbered files
	local other={KonohaKK=true,KonohaV=true,Wave=true}
	-- the real files, as the game's folders hold them
	local names={Client={},Shared={}}
	for dir,set in names do for _,file in fs.readDir("src/"..dir) do
		local name=string.match(file,"^(.+)%.luau$")
		if name then table.insert(set,name) end
	end end
	local listed={}
	for _,entry in Preload.list(folder(names.Client),folder(names.Shared)) do
		assert(not listed[entry.module],entry.module.." is loaded twice")
		listed[entry.module]=entry
	end
	local own,files={},0
	for _,g in Preload.GROUPS do if g.own then own[g.name]=0 end end
	for dir,set in names do for _,name in set do
		-- (26/12: 30 files with a letter, AuthoredJutsu45b to 50c, 5 MB, came in one go with the index)
		local base=string.match(name,"^(%a+)%d+%l?$")
		if base and not other[base] then
			assert(known[base]==dir,dir.."/"..name.." is loaded in one go: add its family to Client/Preload.GROUPS")
			if own[base] then
				-- (opened by its own page: not before, and light enough for one frame)
				own[base]+=#fs.readFile("src/"..dir.."/"..name..".luau")
				assert(not listed[name] and own[base]<=Preload.OWN,name..": "..own[base].." bytes in one go")
			else
				assert(listed[name],dir.."/"..name.." is loaded in one go: Preload.list does not see it")
				assert(listed[name].clips==(string.sub(base,1,8)=="Authored"),name..": packed or not?")
				files+=1
			end
		end
	end end
	assert(files>250,"only "..files.." files read")
	-- a file and those cut after it, before the next number (their index's order)
	local order={}
	for _,entry in Preload.list(folder({"AuthoredClips1","AuthoredJutsu1","AuthoredJutsu1b","AuthoredJutsu1c","AuthoredJutsu2","AuthoredJutsu2d"}),folder({})) do table.insert(order,entry.module) end
	assert(table.concat(order," ")=="AuthoredClips1 AuthoredJutsu1 AuthoredJutsu1b AuthoredJutsu1c AuthoredJutsu2","order: "..table.concat(order," "))
end)

test("the DESIGN's screens' data: loaded with their switch, not for nothing without it",function()
	local client=folder({"AuthoredClips1","MeshData1","UiSetData1","AtelierData1","InkArt1","ClothData1"})
	local function names(pages)
		local out={}
		for _,entry in Preload.list(client,folder({}),pages) do table.insert(out,entry.module) end
		return table.concat(out," ")
	end
	assert(names(true)=="AuthoredClips1 MeshData1 UiSetData1 AtelierData1 InkArt1 ClothData1" and names(nil)==names(true),"with them: "..names(true))
	assert(names(false)=="AuthoredClips1 MeshData1","without: "..names(false))
	local loaded={}
	Preload.run(client,folder({}),{pages=false,clock=function() return 0 end,breathe=function() end,load=function(m) table.insert(loaded,m);return {} end})
	assert(table.concat(loaded," ")=="AuthoredClips1 MeshData1","loaded: "..table.concat(loaded," "))
	local main=fs.readFile("src/Client/Main.client.luau")
	local _,_,call=string.find(main,"Preload%)%.run(%b())")
	assert(call and string.find(call,"pages=pages",1,true) and string.find(main,"pages=require(script.Parent.PageKit).enabled()",1,true),"the game does not say which screens it has")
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
