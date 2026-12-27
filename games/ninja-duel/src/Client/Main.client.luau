local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
local shared=game:GetService("ReplicatedStorage"):WaitForChild("NinjaDuel")
local remote=shared:WaitForChild("Action")
-- (14/11) The first seconds behind a curtain while the first screens load
-- (Client/Curtain): nothing comes in piece by piece.
local heard=false -- the server's first word came (the curtain waits for it)
local hubOn=false
pcall(function() local Config=require(shared:WaitForChild("Config"));hubOn=Config.Hub~=nil and Config.Hub.Enabled==true end)
-- (23/12, F231) the curtain first, then the client's data in slices behind it
-- (Client/Preload): it was all loaded before the curtain, in one go
local curtain={heard=function() return heard end,hub=hubOn,shared=shared,loading=true,progress=0}
pcall(function() require(script.Parent.Curtain).start(player:WaitForChild("PlayerGui"),curtain) end)
do
	local ok,why=pcall(function()
		-- (26/12) the DESIGN's screens' data only with their switch
		local pages=true
		pcall(function() pages=require(script.Parent.PageKit).enabled() end)
		require(script.Parent.Preload).run(script.Parent,shared,{pages=pages,progress=function(p) curtain.progress=p end})
	end)
	if not ok then warn("[NinjaDuel] Preload: "..tostring(why)) end
end
-- (each big step gives the frame back: a slow machine is never stopped)
pcall(function() curtain.meshKit=require(script.Parent.MeshKit) end);task.wait()
pcall(function() curtain.effects=require(script.Parent.Effects) end);task.wait()
pcall(function() curtain.hubDress=require(script.Parent.HubDress) end);task.wait()
-- (26/12, the DESIGN asks when) with his new screens on, the dressing room is made ready behind the
-- curtain as well, a piece a frame: opened before it was, it took ten seconds on a busy machine
pcall(function() if require(script.Parent.PageKit).enabled() then require(script.Parent.Dressing).warm() end end)
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Health,false); game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Chat,false); game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end)
-- (Audit B01) Key names as printed on this keyboard (AZERTY: ZQSD to move,
-- A to dodge), before any text that names a key is built.
pcall(function()
	local UIS=game:GetService("UserInputService")
	require(shared:WaitForChild("Controls")).useLayout(function(code) return UIS:GetStringForKeyCode(code) end)
end)
local UI=require(script.Parent.UI)
task.wait()
local Input=require(script.Parent.Input)
local TouchControls=require(script.Parent.TouchControls)
local Camera=require(script.Parent.Camera)
local Presentation=require(script.Parent.Presentation)
task.wait()
local presentation=Presentation.new()
local camera=Camera.new(); local current={phase="Selection",epoch=0}; local ui; local input
camera.presentation=presentation
local mouse=player:GetMouse()
-- (Debug places) Flight recorder, client half: every packet sent, the
-- presses the client itself let go of (Input.dropped) and slow frames, kept
-- on the player as the attribute NdFlightClient (JSON, refreshed each second).
local flight=nil
if workspace:GetAttribute("NinjaDuelDebug")==true then
	flight={sent={},frames={},started=os.clock()}
	Input.dropped={}
	local HttpService=game:GetService("HttpService")
	local worst,count,sum,since=0,0,0,os.clock()
	RunService.Heartbeat:Connect(function(dt)
		worst=math.max(worst,dt);count+=1;sum+=dt
		local now=os.clock()
		if now-since>=1 then
			table.insert(flight.frames,{t=math.floor((now-flight.started)*10)/10,fps=math.floor(count/(now-since)),worst=math.floor(worst*1000)})
			while #flight.frames>90 do table.remove(flight.frames,1) end
			worst,count,sum,since=0,0,0,now
			local dropped={}
			for _,d in Input.dropped do table.insert(dropped,{t=math.floor((d.t-flight.started)*100)/100,name=d.name,why=d.why}) end
			pcall(function() player:SetAttribute("NdFlightClient",HttpService:JSONEncode({sent=flight.sent,frames=flight.frames,dropped=dropped,now=math.floor((now-flight.started)*100)/100})) end)
		end
	end)
end
local function send(action,extra)
	if flight and action~="Move" then
		table.insert(flight.sent,{t=math.floor((os.clock()-flight.started)*100)/100,a=action,phase=current.phase})
		while #flight.sent>120 do table.remove(flight.sent,1) end
	end
	local payload={action=action,epoch=current.epoch}
	if current.phase=="Duel" and action~="Move" then
  payload.clientTime=workspace:GetServerTimeNow()
  -- Sample intent at the press, not at the previous 80 ms movement tick.
  if input then payload.direction=input:direction(workspace.CurrentCamera);payload.sprint=input.sprinting end
 end
	if action=="Move" then payload.direction=extra; payload.locked=camera.locked; payload.sprint=input and input.sprinting or false
		-- (DEC-031) Free with the mouse: the body faces where the player looks
		-- (shift lock). Free with the pad (user 03/11, his own play: strikes
		-- thrown at the air behind him): the body faces where it goes, and the
		-- blows turn to the opponent (Combat soft lock).
		-- (B1) only the player's own lens: not the round's intro, a K.O. or an
		-- ultimate's sequence (the body turned its back to follow the intro).
		if not camera.locked and not (input and (input.pad or input.touch)) and camera:steers(current) then
			local look=workspace.CurrentCamera.CFrame.LookVector*Vector3.new(1,0,1)
			if look.Magnitude>.05 then payload.look=look.Unit end
		elseif not camera.locked then payload.look=false end
	elseif type(extra)=="table" then for k,v in extra do payload[k]=v end
	-- (Audit 04/11) the seal jutsu aim too (Minato's trap goes where he points).
	elseif action=="Tool" or string.match(action,"^Technique") or string.match(action,"^Seal%d") then
		local gamepad=input and (input.pad or input.touch)
		mouse.TargetFilter=player.Character
		local hit=if gamepad and current.bot then current.bot.position else mouse.Hit.Position
		if gamepad and action=="Technique1" and current.human and current.human.fighterId=="Flashstep" then hit-=Vector3.new(0,2.8,0) end
		local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root and (hit-root.Position).Magnitude<=140 then payload.aim=hit end
	end
	remote:FireServer(payload)
	-- (Audit 04/11) watching a tournament match: the body is the AI's, no guess.
	if current.phase=="Duel" and not current.spectate and (action=="Attack" or action=="Heavy") then presentation:predictStrike(action,current) end
	if current.phase=="Duel" and not current.spectate and (action=="Dodge" or action=="Jump" or action=="PadJump") then presentation:predictMove(action,current) end
end
ui=UI.new(player:WaitForChild("PlayerGui"),send)
task.wait()
-- (23/12) no roster before the server says so: with the village on, he never picks from it on arrival
if hubOn then ui.selection.Visible=false end
-- (DESIGN 18/12) the ink identity over every screen (Client/InkSkin)
pcall(function() require(script.Parent.InkSkin).start() end)
-- (23/12) names and titles keep their size beside the rest on a wide screen (Client/TextFit)
pcall(function() require(script.Parent.TextFit).start() end)
-- (23/12) the gamepad's gold ring, only with a gamepad in hand (Client/PadFocus)
pcall(function() require(script.Parent.PadFocus).start() end)
-- (04/11) Players online and challenges between them (Server/Lobby).
local lobbyPanel=nil
pcall(function() lobbyPanel=require(script.Parent.LobbyPanel).new(ui,shared:WaitForChild("Lobby",20),UI.kit) end)
ui.lobbyPanel=lobbyPanel -- (Client/DuelBoard opens it)
-- (04/11) The Prodigy Tournament: bracket, spectator banner, champion (Server/Tournament).
local cupScreen=require(script.Parent.CupScreen).new(ui,send,UI.kit)
ui.cupScreen=cupScreen -- (Client/DevTour)
-- (24/12, DEC-070) every page answers to a pad (Client/PadFocus.page): the button it
-- starts on, L1 and R1 for its tabs; and the pad's own names (Shared/Controls.usePad)
pcall(function()
	local Focus=require(script.Parent.PadFocus)
	local function of(get,main,tabs) Focus.page(function() local p=get();return p and p.root and p.root.Visible and p.root or nil end,main,tabs) end
	of(function() return ui.duelBoard end,function() return ui.duelBoard.mainButton or ui.duelBoard.close end,function(step) ui.duelBoard:turn(step) end)
	of(function() return ui.duelBoard and ui.duelBoard.path or nil end,function() return ui.duelBoard.path.button end)
	of(function() return ui.duelBoard and ui.duelBoard.leaf or nil end,function() local part=ui.duelBoard.leaf.part;return part and part.button end,function(step) ui.duelBoard:turn(step) end)
	of(function() return ui.shopPanel end,nil,function(step) ui.shopPanel:turn(step) end)
	of(function() return ui.shopPanel and ui.shopPanel.market or nil end,function() return ui.shopPanel.market:first() end,function(step) ui.shopPanel:turn(step) end)
	of(function() return ui.shopPanel and ui.shopPanel.shop or nil end,function() return ui.shopPanel.shop:first() end,function(step) ui.shopPanel:turn(step) end)
	of(function() return ui.treePanel end,nil,function(step) ui.treePanel:turn(step) end)
	of(function() return ui.wardrobe end)
	of(function() return ui.outfitPanel end)
	of(function() return ui.creator end)
	of(function() return ui.creator and ui.creator.leaf or nil end,function() return ui.creator.leaf.button end,function(step) ui.creator.leaf:turn(step) end)
	of(function() return ui.leaderboard end,function() return ui.leaderboard.close end)
	of(function() return ui.settings end)
	of(function() return ui.settings and ui.settings.page or nil end,function() return ui.settings.page:first() end)
	of(function() return ui.cupEntry end)
	of(function() return ui.cupEntry and ui.cupEntry.page or nil end,function() local part=ui.cupEntry.page.part;return part and part.button end,function(step) ui.cupEntry.page:turn(step) end)
	of(function() return ui.controlsSheet end,function() return ui.controlsSheet.close end)
	of(function() return ui.controlsSheet and ui.controlsSheet.page or nil end,function() local part=ui.controlsSheet.page.part;return part and part.button end,function(step) local part=ui.controlsSheet.page.part;if part and part.next then part:next(step) end end)
	of(function() return cupScreen end,function() return if cupScreen.championCard.Visible then cupScreen.championAgain else cupScreen.primary end)
	of(function() return cupScreen.page or nil end,function() local part=cupScreen.page.part;return part and part.button end)
	of(function() return ui.chooser or nil end,function() local part=ui.chooser.part;return part and part.button end)
	Focus.page(function() return if ui.lobbyPanel and ui.lobbyPanel:shown() then ui.lobbyPanel.overlay else nil end,function() return ui.lobbyPanel.closeButton end)
	Focus.page(function() return if ui.result.Visible then ui.result else nil end,function() return ui.rematchButton end)
	local UIS=game:GetService("UserInputService")
	local Controls=require(shared.Controls)
	local function named() if UIS.GamepadEnabled then Controls.usePad(function(code) return UIS:GetStringForKeyCode(code) end) end end
	named();UIS.GamepadConnected:Connect(function() pcall(named) end)
end)
-- (B1 lot 3) the controls sheet's EFFECTS switch also calms the lens.
ui.onEffects=function(low) camera.calm=low end
ui.lockWord=function() return camera:lockWord(os.clock()) end
-- The roster's fighters stand in a 3D set the menu camera films (Client/MenuStage).
if ui.menuStage then camera.menuShot=function() return ui.menuStage:shot() end end
-- (27/12) the page where two players choose stands over the street, when there is one
camera.stays=function() return ui.chooser~=nil and ui.chooser~=false and ui.chooser:shown() and workspace:FindFirstChild("NinjaDuelHub")~=nil end
-- Debug/QA places only: the Studio dev panel (F6, DevClient). While it is open
-- Input sees a non-Duel state, so no combat binding fires behind the panel.
local dev
input=Input.new(send,function() return if dev and dev.panelOpen then dev.blocked else current end,function() camera:setLocked(not camera.locked);send("Move",input:direction(workspace.CurrentCamera)) end,camera)
-- (Audit 04/11) phones and tablets: their own controls (none existed).
local touch=nil
pcall(function()
	touch=TouchControls.new(input,send,function() return current end,function() camera:setLocked(not camera.locked);send("Move",input:direction(workspace.CurrentCamera)) end,camera)
end)
-- Disable the default movement controller; server receives finite normalized intent.
local playerModule=player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")
local controlModule=require(playerModule):GetControls()
controlModule:Disable()
-- (DEC-038) Konoha between duels: the walk, the masters, the proctor's board.
local hubClient=nil
-- (26/11, passe 3, AMB-001) the music and the street's ambience
local soundscape=nil
pcall(function() require(script.Parent.Mixer).start() end)
pcall(function() soundscape=require(script.Parent.Soundscape).new():start() end)
-- (27/11, passe 4, the OUTILLEUR's robot: a 145 ms frame in a street duel,
-- all of it in the sound engine, the first time a house broke) The sounds of
-- the blows, the swings and the houses breaking are loaded once, early, in
-- the background, not on their first play.
task.delay(3,function()
	local ids={}
	local function add(id) if type(id)=="string" and string.find(id,"^rbxassetid://") and not table.find(ids,id) then table.insert(ids,id) end end
	pcall(function() for _,id in require(script.Parent.HouseBreakFX).SOUND do add(id) end end)
	pcall(function() local S=require(script.Parent.StrikeSoundFX);add(S.Whoosh.id);add(S.Swish.id) end)
	pcall(function() for _,spec in require(script.Parent.HubFightClient).SOUNDS do add(if type(spec.id)=="number" then "rbxassetid://"..spec.id else spec.id) end end)
	local list={}
	for _,id in ids do local s=Instance.new("Sound");s.SoundId=id;table.insert(list,s) end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
	for _,s in list do s:Destroy() end
end)
-- (27/11, the CM's written scenes) nobody else in the picture while one plays
pcall(function() require(script.Parent.SceneClear).start() end)
-- (23/12) the leaves, awnings and roof edges out of every lens's way
pcall(function() require(script.Parent.DecorFade).start() end)
-- (18/12, the CM's pilot, P3) a fighter's line in the game's manga bubble
pcall(function() require(script.Parent.SayBubble).start(UI.kit) end)
-- (18/12, JOUEUR-004) his profile does not save: one line says so
pcall(function() require(script.Parent.ProfileNotice).start() end)
-- (27/11, passe 3) the street duel's edge, drawn on the ground (Client/StreetRing)
local streetRing=nil
pcall(function() streetRing=require(script.Parent.StreetRing).new() end)
-- (23/12) a failure here is the whole village gone (the old roster in its
-- place): it was swallowed in silence, it is said in the console now
local hubOk,hubWhy=pcall(function()
	local HubClient=require(script.Parent.HubClient)
	if HubClient.enabled() then
		hubClient=HubClient.new(ui,camera,send,controlModule)
		-- (23/11, passe 1) a rogue stops him: the DESIGN's racket panel
		-- (Server/Thugs on NinjaDuel.Racket: the offer, or false to close it)
		task.spawn(function()
			local remote=game:GetService("ReplicatedStorage"):WaitForChild("NinjaDuel"):WaitForChild("Racket",30)
			if remote then remote.OnClientEvent:Connect(function(r) pcall(hubClient.racket,hubClient,if type(r)=="table" then r else nil) end) end
		end)
		ui.onBoardClose=function() hubClient:closeBoard() end
		-- (14/11) the village in its Blender models, as they get built
		pcall(function() require(script.Parent.HubDress).start() end)
		-- (DESIGN 19/12, passe 5) Konoha's own marks: signs, noren, lanterns
		pcall(function() require(script.Parent.KonohaInk).start() end)
		-- (20/11) the merit aura on the duel bodies too
		pcall(function() require(script.Parent.DuelAuras).start() end)
		-- (DEC-040) the ninja outfit's modelled pieces on every avatar
		task.spawn(function() pcall(function() require(script.Parent.OutfitDress).start() end) end)
		-- (21/11, DEC-047) the things to do alone in Konoha: the rooftop race,
		-- the kunai targets, the inspiration's challenge (Client/SoloView)
		pcall(function() require(script.Parent.SoloView).new(UI.kit,ui.gui,send,function() return hubClient.active and not hubClient.board end):start() end)
		-- (24/12) the village's own pages, for a pad
		pcall(function()
			local Focus=require(script.Parent.PadFocus)
			local function of(get,main) Focus.page(function() local p=get();return p and p.root and p.root.Visible and p.root or nil end,main) end
			of(function() return hubClient.eight end,function() return hubClient.eight.close end)
			of(function() return hubClient.map end,function() return hubClient.map.closeBig end)
			of(function() return hubClient.racketPanel end,function() return hubClient.racketPanel.buttons.fight end)
			of(function() return hubClient.story end,function() return hubClient.story.nextButton end)
			Focus.page(function() return if hubClient.card and hubClient.card.Visible then hubClient.card else nil end,function() return hubClient.primary end)
			Focus.page(function() return if hubClient.ink and hubClient.menuOpen and hubClient.ink.panel.Visible then hubClient.ink.panel else nil end,function() return hubClient.ink.rows.duels.row end)
		end)
		-- (24/12, DEC-070) the rivals of his ladder standing in the streets
		pcall(function()
			local holder=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
			local function chakra() return hubClient.ink and hubClient.ink.chakra or UI.kit.palette.gold end
			local tags=require(script.Parent.RivalTags).new(UI.kit,holder,function() return hubClient.active end,function() return hubClient.kits and hubClient.kits.ladder end,chakra,
				function(list) if hubClient.map and hubClient.map.people then hubClient.map:people(list,chakra()) end end):start()
			hubClient.rivalAt=function(id) return tags:where(id) end
			hubClient.rivalBody=function(id) return tags:body(id) end
		end)
		-- (14/11) the players met in the village: a name tag, CHALLENGE
		if lobbyPanel then
			pcall(function()
				require(script.Parent.HubPlayers).new(UI.kit,function(payload) lobbyPanel:send(payload) end,function() return hubClient.active end):start()
			end)
		end
	end
end)
if not hubOk then warn("[NinjaDuel] the village did not start on this client: "..tostring(hubWhy)) end
local hubTold=nil
-- (26/12, NET-002: Shared/Wire) whole snapshots, out of what the server says has changed
require(shared:WaitForChild("Wire")).on(remote,function(data)
	heard=true
	if data.epoch<(current.epoch or 0) then return end
	if data.epoch~=current.epoch or data.phase~=current.phase then input:resync() end
	-- (05/11, user on the pad) The lock is the player's choice: it used to drop
	-- back to free at every round (each round is a new epoch), and the lens
	-- swapped rigs under him until he pressed R3 again.
	data.gamepad=input.pad
	data.touch=input.touch==true
	data.sealPage=input:sealPage()
	-- (05/11) R1 held on a pad: the jutsu row lights up (what □ △ ○ × will cast).
	data.jutsuPage=input.pad==true and input.modifier==true and not data.sealPage
	-- (05/11) the chakra button held alone (pad L2, keyboard Z): the row names
	-- what it infuses (UI, Shared/ChakraMoves).
	data.chakraPage=if input.pad then input.chakraPad==true and not input.modifier else input.chakra==true and not input.sealKey
	current=data; presentation.receivedAt=os.clock(); presentation:impacts(data,camera)
	if hubClient then
		-- (27/12) an error there was swallowed, at each packet: it is said, once
		local ok,why=pcall(hubClient.render,hubClient,data)
		if not ok and why~=hubTold then hubTold=why;warn("[NinjaDuel] the village's screen: "..tostring(why)) end
	end
	if soundscape then pcall(soundscape.render,soundscape,data) end
	-- (26/12, Server/LastJutsu) the round of one jutsu is fought at the end of the day
	pcall(function() require(script.Parent.LastLight).render(data) end)
	if streetRing then pcall(streetRing.render,streetRing,data) end
	-- (13/11, the shop) a thrown blade wears its thrower's look.
	pcall(function() require(script.Parent.Effects).setLooks(data) end)
	ui:render(data)
	if lobbyPanel then lobbyPanel:render(data) end
	cupScreen:render(data)
	-- (23/12, drawn, tools/ui: his buttons over the controls' sheet, over the settings;
	-- seen in Studio: over the last blow, when there is nothing left to press)
	if touch then touch.hudOff=(ui.hud~=nil and ui.hud.Visible==false) or ui:overDuel() or (data.ko~=nil and data.ko~=false);touch:render(data) end
	if data.phase=="Duel" and data.serverNow then presentation:noteSnapshot(workspace:GetServerTimeNow()-data.serverNow) end
end)
local nextMove=0
local lastDir,lastSprint,lastLook=nil,nil,nil
local lastSentAt=0
RunService:BindToRenderStep("NinjaDuelCamera",Enum.RenderPriority.Camera.Value,function(dt)
	-- Last moment before the frame is drawn: the replicated roots have their
	-- final positions for this frame, so the smoothed bodies and the camera agree.
	presentation:smoothStep(current,dt)
	presentation:update(current,dt)
	-- (27/11, the OUTILLEUR's human robot: CONTROLS open in a duel, the
	-- cursor held at the centre could not reach CLOSE) a sheet over the duel
	-- (the controls, the settings) frees the cursor like the dev panel
	camera.menuOpen=(dev~=nil and dev.panelOpen==true) or ui:overDuel()
	input:leave(current.phase=="Duel" and ui:takesKeys())
	mouse.TargetFilter=player.Character
	camera:update(current,dt)
	-- (HUD v3) the two heads filmed live in their cases (Client/FaceCam)
	if current.phase=="Duel" or current.phase=="Result" then
		local mine=player.Character
		local folder=mine and mine.Parent
		local theirs=Presentation.opponent(current,folder)
		if not mine and theirs and theirs.Parent and current.human then mine=theirs.Parent:FindFirstChild(current.human.id or "") end
		pcall(ui.faceCams,ui,current,mine,theirs)
	end
	-- (DEC-030 Partie 1, responsiveness) The stick goes out the frame it
	-- changes, not on the next 80 ms tick (that alone cost up to 80 ms on every
	-- start, stop and turn); the tick stays as a heartbeat.
	if current.phase=="Duel" and current.spectate then
		presentation.inputDir=Vector3.zero;presentation.lead=nil;presentation.prediction=nil
	elseif current.phase=="Duel" then
		local dir=input:direction(workspace.CurrentCamera)
		presentation.inputDir=dir;presentation.inputSprint=input.sprinting
		presentation:observeStick(os.clock())
		local flatLook=workspace.CurrentCamera.CFrame.LookVector*Vector3.new(1,0,1)
		local turned=not camera.locked and camera:steers(current) and flatLook.Magnitude>.05 and (lastLook==nil or (flatLook.Unit-lastLook).Magnitude>.06)
		local changed=lastDir==nil or (dir-lastDir).Magnitude>.15 or input.sprinting~=lastSprint or turned
		if (changed and os.clock()-lastSentAt>=1/30) or os.clock()>=nextMove then
			lastSentAt=os.clock()
			nextMove=os.clock()+0.08;lastDir=dir;lastSprint=input.sprinting
			if flatLook.Magnitude>.05 then lastLook=flatLook.Unit end
			send("Move",dir)
		end
	end
end)
-- Studio-only diagnostics channel (created by the server's DevHooks).
if RunService:IsStudio() then
	task.spawn(function()
		local log=shared:WaitForChild("NinjaDuelDevLog",10) or game:GetService("ReplicatedStorage"):WaitForChild("NinjaDuelDevLog",10)
		if not log then return end
		game:GetService("LogService").MessageOut:Connect(function(message,kind)
			if kind==Enum.MessageType.MessageError or kind==Enum.MessageType.MessageWarning then log:FireServer("log",string.sub(message,1,400)) end
		end)
		-- Smoothness probe: per rendered frame, the apparent acceleration of each
		-- fighter's head (what the eye follows) and root. A visual jump shows up
		-- as an acceleration spike.
		local probe={frames=0,headSpikes=0,rootSpikes=0,headMax=0,rootMax=0}
		local track={}
		local trace={}
		RunService:BindToRenderStep("NinjaDuelProbe",Enum.RenderPriority.Camera.Value+1,function(dt)
			if current.phase~="Duel" or dt<=0 then return end
			local folder=player.Character and player.Character.Parent
			for _,model in {player.Character,Presentation.opponent(current,folder)} do
				for _,partName in {"Head","HumanoidRootPart"} do
					local part=model and model:FindFirstChild(partName)
					if part then
						local key=model.Name..partName
						local st=track[key] or {}
						local p=part.Position
						if model==player.Character and #trace<90 and partName=="Head" then
							local vr=presentation:visualRoot("human")
							local root=model:FindFirstChild("HumanoidRootPart")
							local lt=model:FindFirstChild("LowerTorso")
							local joint=lt and lt:FindFirstChild("Root") or (root and root:FindFirstChild("Root"))
							table.insert(trace,string.format("H%.2f off%.2f lt%.2f tf%.2f",(p-(st.p or p)).Magnitude,vr and root and (vr-root.Position).Magnitude or -1,
								lt and root and (lt.Position-root.Position).Magnitude or -1,joint and joint.Transform.Position.Magnitude or -1))
						end
						if st.p then
							local v=(p-st.p)/dt
							if st.v then
								local acc=(v-st.v).Magnitude/dt
								local head=partName=="Head"
								if head then probe.frames+=1 end
								if acc>900 and v.Magnitude<150 then
									if head then probe.headSpikes+=1 else probe.rootSpikes+=1 end
								end
								if head then probe.headMax=math.max(probe.headMax,acc) else probe.rootMax=math.max(probe.rootMax,acc) end
							end
							st.v=v
						end
						st.p=p;track[key]=st
					end
				end
			end
		end)
		log.OnClientEvent:Connect(function(kind)
			if kind=="probe" then
				local out=table.clone(probe);out.trace=table.concat(trace," ")
				log:FireServer("info",{probe=out})
				probe={frames=0,headSpikes=0,rootSpikes=0,headMax=0,rootMax=0};trace={}
				return
			end
			if kind=="info" then
				local cam=workspace.CurrentCamera
				local gui={}
				local hud=player.PlayerGui:FindFirstChild("NinjaDuelHUD")
				if hud then
					for _,g in hud:GetDescendants() do
						if g:IsA("GuiObject") and #gui<40 and (g.Parent==hud or (g.Parent and g.Parent.Parent==hud)) then
							table.insert(gui,string.format("%s vis=%s pos=%s size=%s",g:GetFullName():sub(-40),tostring(g.Visible),tostring(g.AbsolutePosition),tostring(g.AbsoluteSize)))
						end
					end
				end
				log:FireServer("info",{presented=presentation.presented,camera=cam.CFrame,fov=cam.FieldOfView,focus=camera.focus,mode=camera.mode,boomAngle=camera.boomAngle,distance=camera.distance,viewport=cam.ViewportSize,gui=table.concat(gui," || ")})
			end
		end)
	end)
end
-- The normal build has no DevClient module, so this stays inert there.
local devModule=RunService:IsStudio() and script.Parent:FindFirstChild("DevClient")
if devModule then
	task.spawn(function()
		local ok,err=pcall(function()
			dev=require(devModule).install({player=player,input=input,presentation=presentation,camera=camera,ui=ui,state=function() return current end,send=send,hub=function() return hubClient end})
		end)
		if not ok then warn("[NinjaDuel] dev panel unavailable: "..tostring(err)) end
	end)
end
curtain.loading=false
send("Ready")
print("[NinjaDuel] Client ready")
