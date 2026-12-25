-- (25/12, seen in Studio: the fight screen stopped drawing half way, every frame, on
-- `Players.LocalPlayer` in a file that never declares Players; no test runs that line)
-- Every script of src/ is compiled and the names it takes from nowhere are read in the
-- bytecode: only Luau's and Roblox's own may be there.
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local KNOWN={}
for name in string.gmatch([[
	assert error getfenv getmetatable ipairs loadstring newproxy next pairs pcall print rawequal rawget rawlen rawset
	select setfenv setmetatable tonumber tostring type typeof unpack xpcall _G _VERSION require
	bit32 buffer coroutine debug math os string table task utf8 vector
	game workspace script plugin shared warn tick time wait delay spawn elapsedTime settings UserSettings version printidentity
	Enum Instance Vector2 Vector3 Vector2int16 Vector3int16 CFrame Color3 BrickColor UDim UDim2 Rect Ray Region3 Region3int16
	NumberRange NumberSequence NumberSequenceKeypoint ColorSequence ColorSequenceKeypoint TweenInfo Random DateTime Font Faces Axes
	PhysicalProperties PathWaypoint RaycastParams OverlapParams CatalogSearchParams DockWidgetPluginGuiInfo SharedTable Content Path2DControlPoint
	RotationCurveKey FloatCurveKey Secret CellId SecurityCapabilities
]],"%S+") do KNOWN[name]=true end

-- The names a compiled chunk imports (its constants of kind 4), read function by function.
local function imports(code)
	local b=buffer.fromstring(code)
	local at=0
	local function u8() at+=1;return buffer.readu8(b,at-1) end
	local function varint()
		local out,shift=0,0
		while true do
			local c=u8();out=bit32.bor(out,bit32.lshift(bit32.band(c,127),shift));shift+=7
			if c<128 then return out end
		end
	end
	local version=u8()
	assert(version>=4 and version<=9,"bytecode version "..version)
	local types=u8()
	local strings={}
	for i=1,varint() do local n=varint();strings[i]=buffer.readstring(b,at,n);at+=n end
	if types==3 then while u8()~=0 do varint() end end
	local found={}
	for _=1,varint() do
		at+=4                                  -- stack, parameters, upvalues, vararg
		u8();at+=varint()                      -- flags, type information
		local size=varint();at+=size*4
		local k={}
		for i=0,varint()-1 do
			local kind=u8()
			if kind==1 then at+=1 elseif kind==2 then at+=8 elseif kind==3 then k[i]=strings[varint()]
			elseif kind==4 then
				local id=buffer.readu32(b,at);at+=4
				local name=k[bit32.band(bit32.rshift(id,20),1023)]
				if name then found[name]=true end
			elseif kind==5 then for _=1,varint() do varint() end
			elseif kind==6 then varint() elseif kind==7 then at+=16
			elseif kind==8 then for _=1,varint() do varint();at+=4 end
			elseif kind~=0 then error("constant kind "..kind) end
		end
		for _=1,varint() do varint() end       -- the functions inside
		varint();varint()                      -- line, name
		if u8()==1 then
			local gap=u8()
			at+=size+(bit32.rshift(size-1,gap)+1)*4
		end
		if u8()==1 then
			for _=1,varint() do varint();varint();varint();at+=1 end
			for _=1,varint() do varint() end
		end
	end
	return found
end
local function strangers(source)
	local out={}
	for name in imports(luau.compile(source,{optimizationLevel=1,debugLevel=1})) do if not KNOWN[name] then table.insert(out,name) end end
	table.sort(out)
	return out
end

-- the check itself: it sees one, and only one
local one=strangers("local a=Players.LocalPlayer\nlocal Shared=game.Parent\nprint(a,Shared,Vector3.new(1,2,3),math.floor(2))\nreturn function() return a end")
assert(#one==1 and one[1]=="Players","it does not see an undeclared name: "..table.concat(one,", "))
print("PASS an undeclared name is seen")

local bad,n={},0
for _,dir in {"Client","Server","Shared"} do
	for _,file in fs.readDir("src/"..dir) do
		if string.match(file,"%.luau$") and not string.match(file,"MeshData") then
			n+=1
			for _,name in strangers(fs.readFile("src/"..dir.."/"..file)) do table.insert(bad,dir.."/"..file..": "..name) end
		end
	end
end
assert(n>250,"only "..n.." scripts read")
assert(#bad==0,"names nobody declared:\n  "..table.concat(bad,"\n  "))
print("PASS no script of src/ reads a name nobody declared ("..n.." scripts)")
print("NinjaDuel undeclared names: 2 PASS")
