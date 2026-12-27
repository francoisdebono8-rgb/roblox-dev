-- (DEV 27/12) What each sound is worth. The ropes of the settings (Client/SettingsPanel) are attributes of the LocalPlayer, 0 to 1
-- (unset: 1):
--   NinjaVolume                              over everything
--   NinjaMusicVolume, NinjaAmbienceVolume    the music and the street, under it (Client/Soundscape writes their groups)
-- « SOUND » at 0 used to leave nearly all of it: the music and the street were set back at every frame, and a step, a page, a door
-- were in no group at all. Every sound without a group joins NinjaSounds; that one and the blows' own (NinjaHits,
-- Client/StrikeSoundFX) follow NinjaVolume.
local Players=game:GetService("Players")
local SoundService=game:GetService("SoundService")
local Mixer={}
Mixer.LOOSE="NinjaSounds"
Mixer.FIRST={"NinjaHits","NinjaSounds"} -- the groups the first rope alone moves

function Mixer.setting(name:string):number
	local me=Players.LocalPlayer
	local v=me and me:GetAttribute(name)
	return if type(v)=="number" and v==v then math.clamp(v,0,1) else 1
end
function Mixer.music():number return Mixer.setting("NinjaMusicVolume")*Mixer.setting("NinjaVolume") end
function Mixer.street():number return Mixer.setting("NinjaAmbienceVolume")*Mixer.setting("NinjaVolume") end
-- A group by its name, made the first time it is asked for.
function Mixer.group(name:string)
	local g=SoundService:FindFirstChild(name)
	if not (g and g:IsA("SoundGroup")) then
		g=Instance.new("SoundGroup");g.Name=name
		if table.find(Mixer.FIRST,name) then g.Volume=Mixer.setting("NinjaVolume") end
		g.Parent=SoundService
	end
	return g
end
function Mixer.adopt(sound) if sound:IsA("Sound") and sound.SoundGroup==nil then sound.SoundGroup=Mixer.group(Mixer.LOOSE) end end
function Mixer.level()
	local v=Mixer.setting("NinjaVolume")
	for _,name in Mixer.FIRST do local g=SoundService:FindFirstChild(name);if g and g:IsA("SoundGroup") then g.Volume=v end end
end
function Mixer.start()
	Mixer.group(Mixer.LOOSE)
	Mixer.level()
	Players.LocalPlayer:GetAttributeChangedSignal("NinjaVolume"):Connect(Mixer.level)
	-- (the blows make their own later)
	SoundService.ChildAdded:Connect(function(c) if c:IsA("SoundGroup") then Mixer.level() end end)
	for _,root in {workspace,SoundService} do
		root.DescendantAdded:Connect(function(d) if d:IsA("Sound") then Mixer.adopt(d) end end)
		for _,d in root:GetDescendants() do if d:IsA("Sound") then Mixer.adopt(d) end end
	end
end
return Mixer
