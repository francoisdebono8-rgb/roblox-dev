-- (DEV 26/12, Server/LastJutsu) The light of the round of one jutsu: the afternoon goes down while it is announced, warm and
-- low, the shadows long, and comes back when the round is over. What is there is read when it begins and given back to
-- Client/WorldLook, which holds the world's light; nothing is made, nothing stays. Presentation only, on this client.
local Lighting=game:GetService("Lighting")
local RunService=game:GetService("RunService")
local L={}
L.DOWN,L.BACK=1.8,1.1 -- s
local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
-- (never dark: DEC-044, the two stay readable; his own chakra too)
L.LIGHT={ClockTime=17.55,Brightness=2.5,ExposureCompensation=.04,Ambient=rgb(120,92,96),OutdoorAmbient=rgb(148,112,112),ColorShift_Top=rgb(255,158,92),ColorShift_Bottom=rgb(96,84,132)}
L.AIR={Density=.31,Offset=.16,Color=rgb(236,160,120),Decay=rgb(120,74,110),Glare=.35,Haze=1.5}
-- (pure) How much of it `t` seconds after it began to come (or to go, from `was`).
function L.weight(t:number,on:boolean,was:number):number
	local k=math.clamp(t/(if on then L.DOWN else L.BACK),0,1)
	k=k*k*(3-2*k)
	return if on then was+(1-was)*k else was*(1-k)
end
local function mix(a,b,w) if typeof(a)=="Color3" then return a:Lerp(b,w) end return a+(b-a)*w end
local state={on=false,w=0,was=0,at=0}
L.state=state
local function air() return Lighting:FindFirstChildOfClass("Atmosphere") end
local function hold(yes)
	pcall(function()
		local World=require(script.Parent.WorldLook)
		World.borrowed=yes
		if not yes then World.apply() end
	end)
end
local function paint(w)
	for k,v in L.LIGHT do (Lighting::any)[k]=mix(state.light[k],v,w) end
	local a=air()
	if a and state.air then for k,v in L.AIR do (a::any)[k]=mix(state.air[k],v,w) end end
end
function L.turn(on:boolean)
	if on==state.on then return end
	if on and state.w<=0 then
		-- (someone else holds the light: an ultimate's scene, the menu's studio; it stays his)
		local held=false;pcall(function() local World=require(script.Parent.WorldLook);held=World.borrowed==true or World.studio==true end)
		if held then return end
		state.light={};for k in L.LIGHT do state.light[k]=(Lighting::any)[k] end
		local a=air()
		state.air=nil;if a then state.air={};for k in L.AIR do state.air[k]=(a::any)[k] end end
		hold(true)
	end
	state.on=on;state.was=state.w;state.at=os.clock()
	if not state.conn then
		state.conn=RunService.Heartbeat:Connect(function()
			local w=L.weight(os.clock()-state.at,state.on,state.was)
			if w==state.w then
				if w<=0 then state.conn:Disconnect();state.conn=nil;hold(false) end
				return
			end
			state.w=w;paint(w)
		end)
	end
end
-- What the server says (Client/Main): on from the announcement to the last blow.
function L.render(data)
	L.turn(data~=nil and data.phase=="Duel" and data.lastJutsu==true)
end
return L
