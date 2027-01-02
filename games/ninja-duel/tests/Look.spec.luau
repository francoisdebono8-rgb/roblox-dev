-- The game's light (Client/WorldLook), QA test of b822ee5 (12/11): the image
-- was burnt white, the world's shadows off. The setting François validated:
-- shadows on, Brightness 2.4, exposure -0.35, darker ambients, a bloom only on
-- what really shines. The built place carries GlobalShadows too (build.py).
local fs=require("@lune/fs")
local passed=0
local function test(name,fn)
 local ok,err=pcall(fn)
 if ok then passed+=1;print("PASS "..name)
 else print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
end
-- (14/11) the values live in Shared/Look (server and client apply them).
local src=fs.readFile("src/Shared/Look.luau")
local function has(want) return string.find(src,want,1,true)~=nil end

-- (20/11, DEC-044, François: « c'est trop sombre ») the daylight that
-- replaces the 12/11 setting: neutral exposure, lifted ambients, shadows on.
test("the look keeps the world's shadows on, in a frank daylight",function()
 for _,want in {"Brightness=2.8,ExposureCompensation=0,GlobalShadows=true","EnvironmentDiffuseScale=.75,EnvironmentSpecularScale=.45,ShadowSoftness=.22",
  "Ambient=rgb(112,104,104),OutdoorAmbient=rgb(156,146,144)"} do
  assert(has(want),"Look.LIGHT no longer sets "..want)
 end
 -- Applied as a whole table on Lighting (each key, written only if it differs).
 assert(has("for k,v in Look.values(studio,village) do set(lighting,k,v) end"),"Look no longer applies LIGHT")
end)

-- (26/11, passe 3, AMB-001) late afternoon, warm, never darker than 20/11
test("the late afternoon: a lower, golden sun, warm air, the ambients never darker",function()
 assert(has("ClockTime=15.6,"),"the sun of the late afternoon")
 assert(has("ColorShift_Top=rgb(255,210,164)"),"a golden sun")
 assert(has("Decay=rgb(214,170,136)"),"an amber horizon")
 -- the fill is not lower than the 20/11 daylight (142,142,156 outdoor; 104,102,114 ambient), summed
 assert(156+146+144>=142+142+156 and 112+104+104>=104+102+114,"the ambients are darker than the daylight of DEC-044")
end)

test("the bloom, grade, air and rays of the daylight (the bloom only on what shines)",function()
 for _,want in {"Intensity=.22,Size=20,Threshold=2.6","Saturation=.24,Contrast=.14,Brightness=.03,TintColor=rgb(255,243,228)","Glare=.22,Haze=.6","Intensity=.05,Spread=.7"} do
  assert(string.find(src,want,1,true),"Look no longer sets "..want)
 end
end)

-- (22/12, the DESIGN's mood board KK3) the village's own end of afternoon: half
-- past four, the haze golden, the ambients and the exposure never under the
-- stadium's (DEC-044); the stadium keeps its higher sun (14/11: the walls' shadow).
test("the village at half past four, golden and never darker; the stadium keeps its sun",function()
 local at=string.find(src,"Look.VILLAGE={",1,true)
 assert(at,"no light of the village's own")
 local v=string.sub(src,at,at+900)
 for _,want in {"ClockTime=16.5,","ExposureCompensation=.22,GlobalShadows=true","Ambient=rgb(134,120,112),OutdoorAmbient=rgb(178,162,152)","ColorShift_Top=rgb(255,198,140)"} do
  assert(string.find(v,want,1,true),"Look.VILLAGE no longer sets "..want)
 end
 assert(178+162+152>=156+146+144 and 134+120+112>=112+104+104,"the village's fill is darker than the stadium's")
 assert(has("Haze=2.3") and has("Intensity=.4,Size=22,Threshold=2.1") and has("Saturation=.14"),"the haze, the lanterns' bloom or the grade of the village")
 assert(has("Look.VILLAGE_Z=-900") and has("return at.Z<Look.VILLAGE_Z"),"where the village's light stops")
 local client=fs.readFile("src/Client/WorldLook.luau")
 assert(string.find(client,"WorldLook.follow()",1,true),"the client no longer follows the camera from one light to the other")
end)

-- (14/11, François: « les lumières n'apparaissent pas au même moment ») one
-- light: the server applies the client's look at its start; its arena build
-- no longer brings another sun; the client holds it on any change, and the
-- menu's studio goes through it.
test("one light: the server's start and arena use the client's look, held on every change",function()
 local main=fs.readFile("src/Server/Main.server.luau")
 assert(string.find(main,'require(Shared:WaitForChild("Look")).apply()',1,true),"the server no longer applies the look at its start")
 local world=fs.readFile("src/Server/World.luau")
 assert(not string.find(world,"ClockTime=14.6",1,true),"the arena brings its own sun again")
 assert(string.find(world,"Look.apply(",1,true),"the arena no longer applies the look")
 local client=fs.readFile("src/Client/WorldLook.luau")
 assert(string.find(client,"GetPropertyChangedSignal(k):Connect(hold)",1,true),"the client no longer holds the look on a change")
 local stage=fs.readFile("src/Client/MenuStage.luau")
 assert(string.find(stage,"WorldLook.setStudio(on)",1,true),"the menu's studio writes the lighting itself again")
end)

-- (26/12, the OUTILLEUR's N5) back from a duel, the ink stroke waits for his body
test("back in Konoha the ink stroke stays over the screen until his body has come, never for long; any other change of screen passes as before",function()
 local src=require("@lune/fs").readFile("src/Client/UI.luau")
 local _,_,sweep=string.find(src,"\n(function UI:sweep%(wait%).-\nend)\n")
 local _,_,comes=string.find(src,"\n(function UI%.comesBack[^\n]* end)\n")
 assert(sweep and comes and string.find(src,"self:sweep(if UI.comesBack(self.lastPhase,data.phase,walks) then UI.bodyless elseif data.phase==\"Duel\" and walks then function() return UI.between(true) end else nil)",1,true),"the screen does not ask")
 local now,plays=0,{}
 local body=false
 local env={os={clock=function() return now end},
  task={spawn=function(fn) fn() end,wait=function(t) now+=t or 1/60;if now>.9 then body=true end end},
  Tween={Create=function(_,_,info,goal) return {Completed={Connect=function(_,fn) table.insert(plays,{at=now,x=goal.Position.X.Scale,done=fn}) end},Play=function() end} end}}
 local R=require("@lune/roblox")
 env.pcall=function(fn) fn();return true end;env.UDim2=R.UDim2;env.Enum=R.Enum;env.TweenInfo={new=function(t,s,d) return {t,s,d} end}
 local UI=require("@lune/luau").load("local UI={HOLD=2.5}\n"..sweep.."\n"..comes.."\nreturn UI",{debugName="sweep",environment=env})()
 UI.__index=UI
 assert(UI.comesBack("Result","Selection",true) and UI.comesBack("Duel","Selection",true),"back from a duel")
 assert(not UI.comesBack("Result","Selection",false) and not UI.comesBack("Selection","Duel",true) and not UI.comesBack("Queue","Selection",true),"a wait for nobody")
 local ui=setmetatable({wipe={}},UI)
 ui:sweep(function() return not body end)
 assert(#plays==1 and plays[1].at>.9 and plays[1].at<1.2 and ui.wipe.Visible==true,"it left before his body came, or long after: "..tostring(plays[1] and plays[1].at))
 assert(ui.sweepHeld==nil,"it is gone, and said to be there: the next change of screen has no stroke")
 plays[1].done();assert(ui.wipe.Visible==false,"it stays")
 -- he never comes
 plays={};now=0;ui:sweep(function() return true end)
 assert(#plays==1 and plays[1].at<=UI.HOLD+.2,"a dark screen for good")
 -- a duel begins meanwhile: the newer stroke has the screen
 plays={};now=0;ui:sweep(function() if now>.5 and not ui.other then ui.other=true;ui:sweep() end return true end)
 assert(#plays==1,"two strokes at once: "..#plays)
 plays={};ui:sweep();assert(#plays==1 and plays[1].x>1.5,"the plain one")
end)
-- (14/11) the first screens load behind a curtain (Client/Curtain).
test("the curtain lifts once the first screens are fetched and the models built (the village dressed)",function()
 local H=require("./Harness")
 local Curtain=H.load("Client/Curtain")
 assert(not Curtain.ready({fetched=false}),"lifted before the first screens were fetched")
 assert(Curtain.ready({fetched=true}),"no models to wait for, yet still down")
 assert(not Curtain.ready({fetched=true,meshes="loading"}),"lifted while the models were built")
 assert(not Curtain.ready({fetched=true,meshes="ready",hub=true,dressed=false}),"lifted before the village was dressed")
 assert(Curtain.ready({fetched=true,meshes="ready",hub=true,dressed=true}))
 assert(Curtain.ready({fetched=true,meshes="failed"}),"a failed build holds the curtain")
 local later=Curtain.later({TEX={a="rbxassetid://1",b="rbxasset://textures/x.dds"}},"shared")
 assert(#later==2 and later[1]=="rbxassetid://1" and later[2]=="shared","the effects' images to fetch after")
 assert(Curtain.MAX<=8,"the curtain may hold too long")
 -- (23/12) the server's first word holds it past MAX: under it was the old roster
 local all={fetched=true,meshes="ready",hub=true,dressed=true}
 local silent=table.clone(all);silent.heard=false
 assert(not Curtain.holds(all,0) and Curtain.holds(silent,Curtain.MAX+1),"it rose before the server's first word")
 silent.heard=true;assert(not Curtain.holds(silent,1),"the server spoke, still down")
 -- (26/12) a server's first player: the village stands before it rises, and he never waits for ever
 local rising={fetched=true,meshes="ready",hub=true,dressed=true,heard=true,stands=false}
 assert(not Curtain.ready(rising) and Curtain.holds(rising,Curtain.MAX+1) and not Curtain.holds(rising,Curtain.STAND),"the village rises in front of him, or a dark screen for ever")
 rising.stands=true;assert(not Curtain.holds(rising,1),"the village stands, still down")
 -- (01/01/2027) and himself: whole, in his own clothes, never the plain boxes they stand on
 rising.himself=false
 assert(not Curtain.ready(rising) and Curtain.holds(rising,Curtain.MAX+1) and not Curtain.holds(rising,Curtain.STAND),"it rises on him half dressed, or never")
 rising.himself=true;assert(not Curtain.holds(rising,1),"he is there, still down")
 -- and the trees he comes among: never plain balls that all change a moment later
 rising.around=false
 assert(not Curtain.ready(rising) and Curtain.holds(rising,Curtain.MAX+1) and not Curtain.holds(rising,Curtain.STAND),"it rises on a forest of plain balls, or never")
 rising.around=true;assert(not Curtain.holds(rising,1),"the forest is there, still down")
 -- and what he stands on: the road, the walls in front of him, before the rest of the village
 rising.ground=false
 assert(not Curtain.ready(rising) and Curtain.holds(rising,Curtain.MAX+1) and not Curtain.holds(rising,Curtain.STAND),"it rises on a brown field, or never")
 rising.ground=true;assert(not Curtain.holds(rising,1),"the road is there, still down")
 local function piece(name,x,size,class) return {Name=name,Position=H.V.new(x,0,0),Size=H.V.new(size,0,0),IsA=function(_,q) return q==(class or "MeshPart") end} end
 local village={piece("a pot at the other end",900,3),piece("a house far off",760,60),piece("the wall",900,600),piece("the road",0,900),piece("a stall",200,12),piece("a box",5,5,"Part")}
 local round=Curtain.round({GetDescendants=function() return village end},H.V.new(0,0,0))
 local names={};for _,p in round do table.insert(names,p.Name) end
 assert(table.concat(names,", ")=="the road, the wall, a stall",table.concat(names,", "))
 assert(not Curtain.holds({fetched=false,heard=true},Curtain.MAX) and not Curtain.holds({fetched=false,heard=false},Curtain.WAIT),"it never ends")
 -- (27/12) sent here for a duel: the village he will not see is not waited for
 assert(not Curtain.away(nil) and not Curtain.away("Selection") and Curtain.away("Queue") and Curtain.away("Pick") and Curtain.away("Duel"),"the village is waited for")
 local main=fs.readFile("src/Client/Main.client.luau")
 assert(string.find(main,"curtain.phase=function() return current.phase end",1,true),"the curtain does not know where he is")
 local at=string.find(main,'require(script.Parent.Curtain).start(',1,true)
 assert(at and at<string.find(main,"local UI=require",1,true),"the curtain is not up first")
 local dress=fs.readFile("src/Client/HubDress.luau")
 assert(not string.find(dress,"task.wait(1)",1,true),"the village is dressed in waves again")
end)

test("the built places have the world's shadows on",function()
 for _,name in {"NinjaDuel","NinjaDuel-Debug","NinjaDuel-QA","NinjaDuel-Capture"} do
  local path="dist/"..name..".rbxlx"
  if fs.isFile(path) then
   local xml=fs.readFile(path)
   local lighting=string.match(xml,'<Item class="Lighting"[^>]*>.-</Properties>')
   assert(lighting and string.find(lighting,'<bool name="GlobalShadows">true</bool>',1,true),name..": GlobalShadows is not on in the built place")
  end
 end
end)

print(string.format("NinjaDuel look (light, QA 12/11): %d PASS",passed))
