local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Shared=game:GetService("ReplicatedStorage"):WaitForChild("NinjaDuel")
Players.CharacterAutoLoads=false
-- (19/12, audit du code A7: « une erreur au démarrage donne un serveur sans
-- entrée » ; « plusieurs pcall avalent les erreurs sans journal ») Each part
-- of the game starts on its own: one that fails says so in the Output and
-- the others start, the players' entry always connected below.
local function start(what,fn)
	local ok,err=pcall(fn)
	if not ok then warn("[NinjaDuel] start "..what.." failed: "..tostring(err)) end
	return ok
end
local Config=require(game:GetService("ReplicatedStorage").NinjaDuel.Config)
-- (14/11) The game's light before any player joins: what a client receives
-- on joining is already the look it holds (Shared/Look).
start("Look",function() require(Shared:WaitForChild("Look")).apply() end)
local remote=Instance.new("RemoteEvent"); remote.Name="Action"; remote.Parent=Shared
local Matches=require(script.Parent.Matches)
-- Blender-made costume meshes load in the background (Server/LookMeshes).
start("LookMeshes",function() require(script.Parent.LookMeshes).preload() end)
start("ArenaMeshes",function() require(script.Parent.ArenaMeshes).preload() end)
-- (20/12, DEC-061) the layered garments, built once in the background (Server/Garment)
start("Garment",function() task.spawn(function() require(script.Parent.Garment).preload() end) end)
-- (24/12, DEC-070) the village's rivals: a body per skin, built once in the background
start("Rivals",function() require(script.Parent.Rivals).prepare() end)
-- The select screen's fighters, built once with the duel's rig (Server/Portraits).
start("Portraits",function() require(script.Parent.Portraits).start() end)
-- (26/12, NET-002) a duel's snapshots go out as what they change (Shared/Wire)
local wire=require(Shared:WaitForChild("Wire")).server(remote)
local matches=Matches.new(wire)
-- (23/11, passe 1) the rogue ninjas start their fights through the matches
start("Hub.matches",function() require(script.Parent.Hub).matches=matches end)
-- (DEC-038) Konoha: the village the player walks between duels, the masters
-- at home, the proctor's board of duels (Server/Hub). Built before the first
-- player's selection puts him at the gate.
if Config.Hub.Enabled==true then start("Hub",function() require(script.Parent.Hub).start() end) end
-- (27/11 late, ANIMATEUR) the village's people on real R15 bodies (Server/FolkBodies)
if Config.Hub.Enabled==true then start("FolkBodies",function() require(script.Parent.FolkBodies).start() end) end
-- (DEC-037) The masters' path: profiles loaded, saved, kits learned and
-- bought (off while Config.Progression.Enabled is false).
start("Progression",function() require(script.Parent.Progression).start(function(player) matches:kitsLoaded(player) end) end)
-- (19/11, vague 2 DEV 5) the week's exam: titles, the week closed, the cliff
if Config.Exam.Enabled==true then start("WeeklyExam",function() require(script.Parent.WeeklyExam).begin() end) end
-- (20/11, DEC-043) the leaderboards: every board's top 10, every minute
start("Leaderboards",function() require(script.Parent.Leaderboards).begin() end)
-- (04/11) Players online and challenges between them, across the servers.
-- (23/11, step 5, DEC-049) the REPORT button of the test place
start("Reports",function() require(script.Parent.Reports).start() end)
-- (23/11, step 5) the test place's record of each visit (tools/testread)
start("TestLog",function() require(script.Parent.TestLog).start(matches) end)
local lobby=require(script.Parent.Lobby).new(matches)
matches.lobby=lobby
-- (26/11, passe 3, DEC-055) his kit in the street: the moves of the walkers,
-- the blows that land, the challenge by a blow (Server/HubFight)
start("HubFight",function() require(script.Parent.HubFight).start(matches) end)
-- (26/11, passe 3, STORY-001) the Ōtsutsuki waiting in the exam hall
start("StoryPlay",function() require(script.Parent.StoryPlay).start(matches) end)
-- (27/12) a duel fought in the street, told to those who walk by it (Server/Onlookers, Client/Onlooker)
local onlookers=nil
start("Onlookers",function()
	local seen=Instance.new("RemoteEvent");seen.Name="Seen";seen.Parent=Shared
	local line=require(Shared:WaitForChild("Wire")).server(seen)
	seen.OnServerEvent:Connect(function(player,payload) line:request(player,payload,os.clock()) end)
	onlookers=require(script.Parent.Onlookers).new(matches,line)
end)
remote.OnServerEvent:Connect(function(player,payload)
	if wire:request(player,payload,os.clock()) then return end
	matches:request(player,payload)
end)
Players.PlayerAdded:Connect(function(player) matches:selection(player);lobby:track(player) end)
Players.PlayerRemoving:Connect(function(player) lobby:untrack(player);matches:remove(player) end)
for _,player in Players:GetPlayers() do matches:selection(player);lobby:track(player) end
local nextLobby=0
RunService.Heartbeat:Connect(function(dt)
	matches:update(dt,workspace:GetServerTimeNow())
	-- (one that fails says so once and is not asked again: the duels themselves go on)
	if onlookers then
		local ok,err=pcall(onlookers.update,onlookers,workspace:GetServerTimeNow())
		if not ok then onlookers=nil;warn("[NinjaDuel] the duels are no longer told to those who walk by: "..tostring(err)) end
	end
	local t=os.clock()
	if t>=nextLobby then nextLobby=t+.25;lobby:update() end
end)
-- Studio-only playtest hooks (no effect in a live server).
if RunService:IsStudio() and workspace:GetAttribute("NinjaDuelDebug")==true then
	require(script.Parent.DevHooks).install(matches)
end
-- Available only in the separately built native QA place; never in the playable artifact.
if RunService:IsStudio() and workspace:GetAttribute("NinjaDuelQA")==true then
	task.spawn(function() require(script.Parent.NativeQA).run(matches) end)
end
-- The build's identity (issue #45): the same RUNTIME and commit in the GAME,
-- DEV, QA and FILM places of one commit; BUILD differs by profile.
do
	local function stamp(name) local value=Shared:FindFirstChild(name) return value and value.Value or "?" end
	print("[NinjaDuel] BUILD "..Shared.BuildFingerprint.Value.." | RUNTIME "..stamp("RuntimeFingerprint").." | "..stamp("BuildProfile").." @ "..stamp("SourceCommit"))
end
print("[NinjaDuel] Ready — select a fighter and start the duel")
