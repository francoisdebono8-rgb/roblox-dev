-- The village's sounds (26/11, passe 3, DEC-055, AMB-001; François : « son
-- ambiance et tout, ça y est pas » ; his choice: a soft music and the
-- street's sounds). Headless: the bank's data and the rules that pick what
-- is heard; hearing them is a Studio check (each sound proven loaded there).
local H=require("./Harness")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
-- (DEV 27/12) The engine's own sound service, stood in for Client/Mixer: groups and sounds as plain objects, what is added is told.
local env=H.envBase
local attributes,changed={},{}
local function thing(class,name)
	local o={ClassName=class,Name=name or class,Volume=1,made={},told={}}
	function o:IsA(c) return c==self.ClassName end
	function o:GetDescendants() local all={};local function walk(x) for _,c in x.made do table.insert(all,c);walk(c) end end;walk(self);return all end
	function o:FindFirstChild(n) for _,c in self.made do if c.Name==n then return c end end return nil end
	function o:add(c) table.insert(self.made,c);for _,fn in self.told do fn(c) end;return c end
	o.ChildAdded={Connect=function(_,fn) table.insert(o.told,fn) end};o.DescendantAdded=o.ChildAdded
	return o
end
local service,world=thing("SoundService"),thing("Workspace")
local me={GetAttribute=function(_,k) return attributes[k] end,GetAttributeChangedSignal=function(_,k) return {Connect=function(_,fn) changed[k]=fn end} end}
local before=env.game
local stand={game={GetService=function(_,n) return if n=="SoundService" then service elseif n=="Players" then {LocalPlayer=me} else before:GetService(n) end},workspace=world,
	Instance={new=function(class) local o=thing(class);return setmetatable({},{__index=o,__newindex=function(t,k,v) if k=="Parent" then v:add(t) else o[k]=v end end}) end}}
-- (what a module asks of the engine is looked for when it runs: the stand-ins are there meanwhile)
local function there(fn)
	local kept={};for k,v in stand do kept[k]=env[k];env[k]=v end
	local ok,got=pcall(fn);for k in stand do env[k]=kept[k] end
	assert(ok,got);return got
end
local Mixer=there(function() return H.load("Client/Mixer") end)
local SoundBank=H.load("Shared/SoundBank")
local HubMap=H.load("Shared/HubMap")
local Soundscape=H.load("Client/Soundscape")

test("the bank: a playlist per state, every sound measured and levelled",function()
	for _,state in {"forest","konoha","duel","final"} do
		local list=SoundBank.Music[state]
		assert(list and #list>=2,state..": a playlist of two tracks at least")
	end
	local seen={}
	for _,entry in SoundBank.all() do
		local t=entry.sound
		assert(string.match(t.id,"^rbxassetid://%d+$"),entry.key..": an asset id")
		assert(not seen[t.id],entry.key..": the same sound twice in the bank")
		seen[t.id]=true
		assert(type(t.loudness)=="number" and t.loudness>0,entry.key..": its loudness measured")
		assert(t.volume>0 and t.volume<=10,entry.key..": a volume Roblox takes ("..t.volume..")")
		assert(math.abs(t.volume*t.loudness-SoundBank.LEVEL[t.layer])<1e-6 or t.volume==10,entry.key..": brought to its layer's level")
		assert(t.source and t.length and t.length>0,entry.key..": its source and length")
	end
	-- the music stays under the combat's hits (they peak at 100-300)
	for state,list in SoundBank.Music do for _,t in list do assert(t.volume*t.loudness<=80,state..": the music louder than the hits") end end
end)

test("the state: the forest, Konoha, a duel, the final",function()
	assert(Soundscape.state({phase="Selection"},"forest")=="forest")
	assert(Soundscape.state({phase="Selection"},"create")=="forest")
	assert(Soundscape.state({phase="Selection"},nil)=="konoha")
	assert(Soundscape.state({phase="Duel"},"fight")=="duel","the bandit's fight is a duel")
	assert(Soundscape.state({phase="Result",site={street=true}},nil)=="duel")
	assert(Soundscape.state({phase="Duel",site={final=true}},nil)=="final")
	assert(Soundscape.state({phase="Duel",final=true},nil)=="final")
	assert(Soundscape.state({phase="Selection",final=true},nil)=="konoha","after the final, the village again")
	assert(Soundscape.state(nil,nil)=="konoha")
end)

test("the street's ambience: every place has its mix, a duel lowers it",function()
	for _,place in HubMap.Places do
		assert(Soundscape.Mix[place.id],place.id..": no ambience")
		for key in Soundscape.Mix[place.id] do assert(SoundBank.Ambience[key],place.id..": "..key.." is not in the bank") end
	end
	local market=Soundscape.mix("Market","konoha")
	assert(market.walla==1 and market.woods==0,"the market's crowd")
	local duel=Soundscape.mix("Market","duel")
	assert(math.abs(duel.walla-Soundscape.DUEL_STREET)<1e-9,"a duel lowers the street")
	local forest=Soundscape.mix("Market","forest")
	assert(forest.woods==1 and forest.walla==0,"the intro is the woods, wherever")
	assert(Soundscape.mix(nil,"konoha").birds>0,"nowhere: the birds")
end)

test("the fades and the playlists",function()
	assert(Soundscape.ease(0,1,.5,1)==.5)
	assert(Soundscape.ease(.9,1,.5,1)==1,"the fade stops at its target")
	assert(Soundscape.ease(1,0,.25,2)==.5)
	local list={{id="a"},{id="b"},{id="c"}}
	for i=0,9 do assert(Soundscape.draw(list,list[2],i/10)~=list[2],"the same track twice in a row") end
	assert(Soundscape.draw({list[1]},list[1],.5)==list[1],"a lone track plays again")
	assert(Soundscape.draw({},nil,.5)==nil)
end)

-- (DEV 27/12) « SOUND » at 0 left the music, the street and nearly every step and page.
test("the first rope is over everything: the music and the street under it, a sound with no group has one, what is made later too",function() there(function()
	assert(Mixer.setting("NinjaVolume")==1 and Mixer.music()==1 and Mixer.street()==1)
	attributes.NinjaVolume=.5;attributes.NinjaMusicVolume=.4;assert(math.abs(Mixer.music()-.2)<1e-9 and Mixer.street()==.5)
	attributes.NinjaVolume=0;assert(Mixer.music()==0 and Mixer.street()==0,"« Sound » at 0 and the music plays")
	for _,v in {7,"loud",0/0} do attributes.NinjaVolume=v;assert(Mixer.setting("NinjaVolume")==1) end
	attributes.NinjaVolume=-3;assert(Mixer.setting("NinjaVolume")==0)
	-- the village as it is when the client starts: a step without a group, a music with its own
	local step,song=world:add(thing("Sound","Step")),service:add(thing("Sound","Song"));local own=thing("SoundGroup","NinjaMusic");song.SoundGroup=own;own.Volume=.7;service:add(own)
	world:add(thing("Part"))
	attributes.NinjaVolume=.3;Mixer.start()
	local loose=service:FindFirstChild("NinjaSounds");assert(loose and loose.Volume==.3 and step.SoundGroup==loose and song.SoundGroup==own and own.Volume==.7)
	-- then: a sound made in the street, a page's own, the blows' group (Client/StrikeSoundFX makes it at the first blow)
	local door=world:add(thing("Sound","Door"));local page=service:add(thing("Sound","Page"));assert(door.SoundGroup==loose and page.SoundGroup==loose)
	local hits=service:add(thing("SoundGroup","NinjaHits"));assert(hits.Volume==.3,"the blows are at "..hits.Volume)
	attributes.NinjaVolume=0;changed.NinjaVolume();assert(loose.Volume==0 and hits.Volume==0 and own.Volume==.7)
	assert(Mixer.group("NinjaSounds")==loose and #service.made==5,"a group is made twice")
	attributes.NinjaVolume=.6;local other=Mixer.group("NinjaOther");assert(other.Volume==1 and Mixer.LOOSE=="NinjaSounds")
	-- who asks it
	local fs=require("@lune/fs");local scape=fs.readFile("src/Client/Soundscape.luau")
	assert(string.find(scape,"Mixer.music()",1,true) and string.find(scape,"Mixer.street()",1,true) and not string.find(scape,'"NinjaMusicVolume"',1,true))
	assert(string.find(fs.readFile("src/Client/Main.client.luau"),"require(script.Parent.Mixer).start()",1,true))
	table.clear(attributes)
end) end)

print(string.format("NinjaDuel sounds (26/11): %d PASS",passed))
