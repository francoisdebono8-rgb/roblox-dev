-- Client: what is on the screen from the very first frame, and at each change of screen after (26/12, passe
-- commune 6: the village behind the curtain, the ink stroke over a win). A LocalScript named NdArrival put in
-- StarterPlayerScripts of the open place, in Edit, before Play; the place is not saved. Each change with its
-- time; read it in the client's own VM: return table.concat(shared.NdArrival.log,"\n") (`.clear()` starts over).
local Players=game:GetService("Players")
local me=Players.LocalPlayer
local A={log={},t0=os.clock(),frames=0,slow=0}
shared.NdArrival=A
local last={}
local function at() return os.clock()-A.t0 end
local function say(text) if #A.log<900 then table.insert(A.log,string.format("%7.2f  %s",at(),text)) end end
local function note(key,value)
	value=tostring(value)
	if last[key]==value then return end
	last[key]=value
	say(key.." = "..value)
end
A.say=say
function A.clear() table.clear(A.log);table.clear(last);A.t0=os.clock();A.frames=0;A.slow=0 end
local wipe
game:GetService("RunService").RenderStepped:Connect(function(dt)
	A.frames+=1
	if dt>.1 then A.slow+=1;say(string.format("a frame of %.2f s",dt)) end
	local gui=me:FindFirstChildOfClass("PlayerGui")
	note("curtain",gui~=nil and gui:FindFirstChild("NinjaDuelCurtain")~=nil)
	local hub=workspace:FindFirstChild("NinjaDuelHub")
	note("village stands",hub~=nil and hub:GetAttribute("NinjaStands")==true)
	note("way in",me:GetAttribute("NinjaIntro"))
	local c=me.Character
	note("his body",if c==nil or c.Parent==nil then "none" elseif c:GetAttribute("NinjaHubBody") then "village" else "duel ("..c.Name..")")
	-- the ink stroke (Client/UI: `wipe`, alone on its own sheet): its middle, in screens
	if not (wipe and wipe.Parent) then
		local sheet=gui and gui:FindFirstChild("NinjaDuelWipe",true)
		wipe=sheet and sheet:FindFirstChildWhichIsA("Frame")
	end
	if wipe then
		local x=wipe.Position.X.Scale
		note("ink stroke",if not wipe.Visible then "off" elseif math.abs(x-.5)<.25 then "covers" else "passes")
	end
end)
-- how much of the village is there, twice a second
task.spawn(function()
	while true do
		local hub=workspace:FindFirstChild("NinjaDuelHub")
		if hub then
			local parts=0
			for _,d in hub:GetDescendants() do if d:IsA("BasePart") then parts+=1 end end
			if math.abs(parts-(A.parts or 0))>=50 then A.parts=parts;say("the village has "..parts.." parts") end
		end
		task.wait(.5)
	end
end)
