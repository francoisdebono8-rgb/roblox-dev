-- (DEV 26/12) The light of the round of one jutsu (Client/LastLight): it comes with the announcement and goes with the last
-- blow, never takes a light someone else holds, gives back exactly what it found. How it looks is a Studio check.
local H=require("./Harness")
local roblox=require("@lune/roblox")
local C3=roblox.Color3
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local env=H.envBase
env.Color3=C3
env.typeof=function(v) return if type(v)=="userdata" then "Color3" else type(v) end
local clock=10
env.os=setmetatable({clock=function() return clock end},{__index=os})
local beats={}
local air={Density=.2,Offset=.1,Color=C3.new(1,1,1),Decay=C3.new(.5,.5,.5),Glare=0,Haze=1}
local day={ClockTime=14.5,Brightness=3,ExposureCompensation=0,Ambient=C3.new(.4,.4,.4),OutdoorAmbient=C3.new(.5,.5,.5),ColorShift_Top=C3.new(1,1,1),ColorShift_Bottom=C3.new(.6,.6,.6)}
local Lighting=table.clone(day);Lighting.FindFirstChildOfClass=function() return air end
local before=env.game
env.game={GetService=function(_,name)
	if name=="Lighting" then return Lighting end
	if name=="RunService" then return {Heartbeat={Connect=function(_,fn) local c={fn=fn};table.insert(beats,c);return {Disconnect=function() c.fn=nil end} end}} end
	return before:GetService(name)
end}
local L=H.load("Client/LastLight")
local World={borrowed=false,applied=0};World.apply=function() World.applied+=1 end
H.loaded=H.loaded or {}
env.require=(function(old) return function(m) if type(m)=="table" and tostring(m.Name or m)=="WorldLook" then return World end return old(m) end end)(env.require or require)
local function run(s) for _=1,math.ceil(s*30) do clock+=1/30;for _,b in beats do if b.fn then b.fn() end end end end
local ROUND={phase="Duel",lastJutsu=true}

test("how much of it: nothing, half way, all of it, and back from where it was",function()
	assert(L.weight(0,true,0)==0 and math.abs(L.weight(L.DOWN/2,true,0)-.5)<1e-6 and L.weight(9,true,0)==1)
	assert(L.weight(0,false,1)==1 and L.weight(9,false,1)==0 and L.weight(0,false,.4)==.4)
end)
test("it comes with the round, and what was there comes back to the last number",function()
	L.render({phase="Duel"});run(.2);assert(Lighting.ClockTime==14.5 and #beats==0,"an ordinary round turns it on")
	L.render(ROUND);run(1);assert(Lighting.ClockTime>14.5 and Lighting.ClockTime<L.LIGHT.ClockTime)
	run(2);assert(math.abs(Lighting.ClockTime-L.LIGHT.ClockTime)<1e-6 and math.abs(air.Haze-L.AIR.Haze)<1e-6)
	L.render(ROUND);run(.1);L.render({phase="Result",lastJutsu=true});run(2)
	for k,v in day do assert(Lighting[k]==v or (type(v)=="number" and math.abs(Lighting[k]-v)<1e-6),k.." is not given back") end
	assert(math.abs(air.Haze-1)<1e-6 and L.state.conn==nil,"it still runs")
end)
test("never dark",function()
	assert(L.LIGHT.Brightness>=2 and L.LIGHT.ClockTime<18 and L.LIGHT.OutdoorAmbient.G>.35)
end)
print("NinjaDuel the light of the last round: "..passed.." PASS")
