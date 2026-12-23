-- CONTROLS (23/12, Client/ControlsSheet): the keys of the device in hand, in plain
-- words; his fighter's strings, key after key. Headless: the words and the room they
-- take; the page is drawn by tools/ui (scene « touches »).
local H=require("./Harness")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local Sheet=H.load("Client/ControlsSheet")
local Controls=H.load("Shared/Controls")
local graphs=H.load("Shared/MoveGraphs")
local KITS={"Leaf","Lion","Legion","GentleFist","Sand","Copycat","Mirage","Flashstep"}

test("each device reads its own keys, none another's",function()
	for _,device in {"keys","pad","touch"} do
		local n=0
		for _,g in Sheet.groups(device) do
			assert(#g.rows>=4,device..": "..g.title.." has "..#g.rows.." rows")
			for _,r in g.rows do
				n+=1
				assert(type(r.key)=="string" and r.key~="" and r.say~="",device..": a move without its key")
				if device=="touch" then
					for _,word in {"WASD","LMB","RMB","CTRL","SHIFT","SPACE","□","△","R1","L1","L2"} do assert(not r.key:find(word,1,true),"a phone told "..r.key) end
				end
			end
		end
		assert(n>=20,device..": "..n.." moves only")
	end
	-- the words on a phone's buttons are the ones it shows
	local touch=require("@lune/fs").readFile("src/Client/TouchControls.luau")
	for act,word in Sheet.TOUCH do assert(touch:find('"'..word..'"',1,true),act..": no button says "..word) end
	for act in Sheet.TOUCH do assert(Controls.KeyLabel[act] and Controls.PadLabel[act],act.." is not an action") end
end)

test("the strings: what his kit has, in keys then in words",function()
	for _,kit in KITS do
		local graph=graphs[kit]
		for _,device in {"keys","pad","touch"} do
			local list=Sheet.combos(graph,device)
			assert(#list>=4,kit..": "..#list.." strings")
			local air=0
			for _,c in list do
				assert(#c.keys==2 and c.keys[1]:sub(1,#Sheet.key(device,"Light"))==Sheet.key(device,"Light") and c.say~="",kit..": a string without its keys")
				if c.air then air+=1 end
			end
			local routes=graph.routes or {}
			assert(air==(if routes.airDown then 1 else 0)+(if routes.airSide then 1 else 0)+(if routes.airUp then 1 else 0),kit..": the air's strings")
		end
	end
	local sand=Sheet.combos(graphs.Sand,"keys")
	for _,c in sand do assert(c.say~="Step back, throw","Gaara has no retreat") end
end)

test("everything stands in its column, on both layouts",function()
	for name,L in Sheet.LAYOUT do
		for _,device in {"keys","pad","touch"} do
			local groups=Sheet.groups(device)
			local C=L.cols
			local cw=math.floor((L.W-2*L.pad-(#groups-1)*C.gap)/#groups)
			for _,g in groups do
				assert(C.y+C.head+10+#g.rows*C.row<=L.combos.y+2,name..", "..device..": "..g.title.." runs into the strings")
				for _,r in g.rows do assert(cw-math.min(Sheet.cap(r.key,C.cap),math.floor(cw*.56))-12>=95,name..": no room for « "..r.say.." »") end
			end
			for _,kit in KITS do
				local list=Sheet.combos(graphs[kit],device)
				local rows=math.ceil(#list/L.combos.cols)
				local foot=L.combos.y+L.combos.head+10+rows*L.combos.row
				assert(foot<=(if L.jutsu then L.jutsu.y+4 else L.H-4),name..", "..kit..": the strings end at "..foot)
				local bw=math.floor((L.W-2*L.pad-(L.combos.cols-1)*C.gap)/L.combos.cols)
				for _,c in list do
					local w=6;for _,k in c.keys do w+=Sheet.cap(k,C.cap)+6 end
					assert(bw-w>=100,name..", "..kit..", "..device..": no room for « "..c.say.." » ("..(bw-w)..")")
				end
			end
		end
		if L.jutsu then assert(L.jutsu.y+L.jutsu.head+10+3*L.jutsu.row<=L.village and L.village+L.cols.row<=L.H-8,"the jutsu and the village's keys") end
	end
end)

print(string.format("ControlsSheet: %d passed",passed))
