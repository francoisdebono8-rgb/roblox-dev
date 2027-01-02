-- The first seconds behind a curtain (14/11, François: « toutes les textures
-- n'apparaissent pas au même moment… surtout dans l'écran d'accueil… même au
-- début du match »). Measured in Studio on a first arrival: the roster's
-- fighters, the arena and the player's own avatar came in piece by piece,
-- each mesh and image 0.4 to 1.4 s after it was shown; the village changed
-- in waves for 12 s as its models were built.
--
-- The screen stays dark (the game's name) while ContentProvider fetches what
-- the first screens show and MeshKit builds the models (the village is then
-- dressed in one go, Client/HubDress), MAX seconds at most; then it fades.
-- The effects' images and the replicated assets are fetched after, in the
-- background, so a first impact or a first jutsu shows whole.
-- Presentation only.
local Players=game:GetService("Players")
local TweenService=game:GetService("TweenService")
local Curtain={}
-- (measured 14/11: an 8 s curtain hid the village's models, but 8 s of a
-- dark screen is long; the village is dressed in one go when they are built)
Curtain.MAX=6
Curtain.FADE=.4
-- (23/12, seen in Studio on a slow machine: the curtain rose before the
-- server's first word, on the old roster and its PLAY) it waits for that word,
-- WAIT s at most; past MAX, only that word holds it.
Curtain.WAIT=30
-- (26/12) A server's first player is there before the village is (Server/District raises it in some seconds):
-- it came up under his eyes. The curtain waits for it (the hub's attribute NinjaStands), STAND s at most.
Curtain.STAND=15
-- (01/01/2027, read in Studio: it rose on him in the plain boxes his clothes stand on, for some seconds) and for himself, whole and dressed
-- (`himself`, Client/Dressed: really on him, not the three seconds a page's picture waits), as long. And for the trees he comes among
-- (`around`, Client/HubDress.arrive): it rose on plain balls that all changed a minute and a half later. And for what he stands on and
-- what is in front of him (`ground`, Curtain.round): (02/01/2027, seen in Studio on the day's first visit) it rose on a brown field, the
-- road, the walls and the gate came one after the other over the next minute, behind six thousand pieces of village.
Curtain.LOAD=120 -- (a client that broke on the way shows what it has)
-- What the first screens show (each optional; the menu's set is made of the
-- portraits' copies). Not waited for one after the other: a missing one held
-- the fetch for 3 s each (measured: the assets came at 7.5 s instead of 2 s).
Curtain.FIRST={"NinjaDuelPortraitStage","NinjaDuels"}

-- The ids and instances to fetch for the effects (Client/Effects TEX, the
-- replicated VFX), skipping the engine's own rbxasset:// files.
function Curtain.later(fx,shared)
	local list={}
	for _,id in (fx and fx.TEX) or {} do
		if type(id)=="string" and string.find(id,"^rbxassetid://") then table.insert(list,id) end
	end
	if shared then table.insert(list,shared) end
	return list
end

-- (pure) The village's pieces to have before it rises, the nearest for their size first: all that is NEAR him, and what is BIG (a wall, the
-- road, the gate) up to FAR; MOST of them.
Curtain.NEAR,Curtain.FAR,Curtain.BIG,Curtain.MOST=320,800,90,140
function Curtain.round(root,here)
	local list={}
	for _,d in root:GetDescendants() do
		if d:IsA("MeshPart") then
			local size=d.Size.Magnitude
			local off=(d.Position-here).Magnitude-size/2
			if off<Curtain.NEAR or (off<Curtain.FAR and size>Curtain.BIG) then table.insert(list,{part=d,far=off/math.max(size,4)}) end
		end
	end
	table.sort(list,function(a,b) return a.far<b.far end)
	local out={}
	for i=1,math.min(#list,Curtain.MOST) do out[i]=list[i].part end
	return out
end

-- (27/12) (pure) He was sent to a duel's own server, or his duel has begun: the village is not what he will see, it is not waited for.
function Curtain.away(phase:string?):boolean return phase~=nil and phase~="Selection" end
-- True once nothing is left to wait for (pure: the suite reads it).
function Curtain.ready(state)
	local meshes=state.meshes==nil or state.meshes=="ready" or state.meshes=="failed"
	local dressed=not state.hub or state.dressed==true
	return state.fetched==true and meshes and dressed and state.heard~=false and state.loading~=true and state.stands~=false and state.himself~=false and state.around~=false and state.ground~=false
end
-- Whether it still holds after `t` s (pure). While the client's data loads
-- (Client/Preload: `loading`) it holds, whatever the time: nothing is under it.
function Curtain.holds(state,t)
	if state.loading==true then return t<Curtain.LOAD end
	if t>=Curtain.WAIT or Curtain.ready(state) then return false end
	return t<Curtain.MAX or state.heard==false or ((state.stands==false or state.himself==false or state.around==false or state.ground==false) and t<Curtain.STAND)
end
-- His own body in the village, as he is to be seen.
function Curtain.himself():boolean
	local ok,there=pcall(function()
		local c=Players.LocalPlayer.Character
		return c~=nil and c.Parent~=nil and require(script.Parent.Dressed).all(c)
	end)
	return ok and there==true
end

-- (02/01/2027, seen in Studio, in the place the players get: it rose on grey hair, that turned brown under his eyes) Whether the pictures
-- of what he wears are here too: asked once for each body he takes, once it is whole. `fetch(body)` comes back when they are.
local asking,painted
function Curtain.painted(body,fetch):boolean
	if asking~=body then
		asking,painted=body,nil
		task.spawn(function()
			pcall(fetch,body)
			if asking==body then painted=body end
		end)
	end
	return painted==body
end

function Curtain.start(playerGui,options)
	options=options or {}
	local gui=Instance.new("ScreenGui")
	gui.Name="NinjaDuelCurtain";gui.IgnoreGuiInset=true;gui.DisplayOrder=1000;gui.ResetOnSpawn=false;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
	local back=Instance.new("Frame")
	back.Size=UDim2.fromScale(1,1);back.BackgroundColor3=Color3.fromRGB(14,12,18);back.BorderSizePixel=0;back.Parent=gui
	local title=Instance.new("TextLabel")
	title.AnchorPoint=Vector2.new(.5,.5);title.Position=UDim2.fromScale(.5,.5);title.Size=UDim2.fromScale(.5,.12)
	title.BackgroundTransparency=1;title.Font=Enum.Font.Bangers;title.TextScaled=true
	title.TextColor3=Color3.fromRGB(240,232,214);title.Text="NINJA DUEL";title.Parent=back
	pcall(function() title.FontFace=Font.new("rbxasset://fonts/families/Oswald.json",Enum.FontWeight.Bold) end)
	local stroke=Instance.new("Frame")
	stroke.Name="Stroke";stroke.AnchorPoint=Vector2.new(0,.5);stroke.Position=UDim2.fromScale(.37,.575);stroke.Size=UDim2.new(0,0,0,5)
	stroke.BackgroundColor3=Color3.fromRGB(196,36,36);stroke.BorderSizePixel=0;stroke.Rotation=-1;stroke.Parent=back
	gui.Parent=playerGui
	-- (26/12) it stopped at a phone's notch, the bare street on both sides of it (Client/Glass)
	local glass=nil
	pcall(function()
		glass=require(script.Parent.Glass).sheet(gui,"NinjaDuelCurtainGlass",-1)
		if glass then local g=back:Clone();g:ClearAllChildren();g.Name="Night";g.Parent=glass;glass=g end
	end)
	-- (26/12, the DESIGN's V8) while his screens are on, a brush paints the great gate over it (Client/CurtainInk)
	local ink=nil
	local ok,on=pcall(function() return require(script.Parent.PageKit).enabled() end)
	if ok and on then
		local function plain() title.Visible=true;stroke.Visible=true end
		title.Visible=false;stroke.Visible=false
		back.BackgroundColor3=Color3.fromHex("#141A30");if glass then glass.BackgroundColor3=back.BackgroundColor3 end
		-- (the night at once; what paints over it comes a frame later)
		task.spawn(function()
			task.wait()
			local done,made=pcall(function() return require(script.Parent.CurtainInk).new(back,plain) end)
			if done then ink=made else plain();warn("[Curtain] "..tostring(made)) end
		end)
	end
	local CP=game:GetService("ContentProvider")
	local state={fetched=false,hub=options.hub==true,loading=options.loading==true}
	local left=0
	local function fetch(get)
		left+=1
		task.spawn(function()
			local x=get()
			if x then pcall(function() CP:PreloadAsync({x}) end) end
			left-=1
			if left==0 then state.fetched=true end
		end)
	end
	for _,name in Curtain.FIRST do fetch(function() return workspace:FindFirstChild(name) or workspace:WaitForChild(name,2) end) end
	-- the player's own avatar, when he walks the village (3 s at most)
	if state.hub then
		fetch(function()
			local t=os.clock()
			while not Players.LocalPlayer.Character and os.clock()-t<3 do task.wait(.1) end
			return Players.LocalPlayer.Character
		end)
	end
	task.spawn(function()
		local t0=os.clock()
		local shown,drawn=0,0
		local asked=false
		while true do
			local MeshKit=options.meshKit
			state.meshes=MeshKit and MeshKit.state or nil
			state.dressed=options.hubDress and options.hubDress.dressed
			if options.heard then state.heard=options.heard()==true end
			if state.hub and Curtain.away(options.phase and options.phase()) then state.hub=false;state.stands=nil;state.himself=nil;state.around=nil;state.ground=nil end
			if state.hub then
				local hub=workspace:FindFirstChild("NinjaDuelHub")
				state.stands=hub~=nil and hub:GetAttribute("NinjaStands")==true
				state.himself=Curtain.himself() and Curtain.painted(Players.LocalPlayer.Character,function(body) CP:PreloadAsync({body});task.wait(.1) end)
				state.around=options.hubDress and options.hubDress.around
				local at=Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				if state.ground==nil then state.ground=false
				elseif state.stands and at and not asked then
					asked=true
					local here=at.Position
					task.spawn(function()
						pcall(function() CP:PreloadAsync(Curtain.round(hub,here)) end)
						if state.hub then state.ground=true end
					end)
				end
			end
			-- (its time counts from the end of the loading)
			if state.loading and options.loading~=true then state.loading=false;t0=os.clock() end
			local t=os.clock()-t0
			if not Curtain.holds(state,t) then break end
			-- the brush stroke: the data's real progress, then what is left
			local part=if state.loading then .75*(options.progress or 0) else .75+.25*(1-math.exp(-t/2.5))
			shown=math.max(shown,part);drawn+=(shown-drawn)*.2
			stroke.Size=UDim2.new(.26*drawn,0,0,5)
			if ink then pcall(ink.step,ink,drawn,state,options.progress) end
			task.wait()
		end
		TweenService:Create(back,TweenInfo.new(Curtain.FADE),{BackgroundTransparency=1}):Play()
		TweenService:Create(title,TweenInfo.new(Curtain.FADE),{TextTransparency=1}):Play()
		TweenService:Create(stroke,TweenInfo.new(Curtain.FADE),{BackgroundTransparency=1}):Play()
		if glass then TweenService:Create(glass,TweenInfo.new(Curtain.FADE),{BackgroundTransparency=1}):Play() end
		if ink then
			ink:leave(Curtain.FADE)
			task.spawn(function() while gui.Parent do pcall(ink.step,ink,1);task.wait() end end)
		end
		task.delay(Curtain.FADE+.05,function() gui:Destroy();if glass and glass.Parent then glass.Parent:Destroy() end end)
		-- after: the effects' images and the replicated assets
		pcall(function() CP:PreloadAsync(Curtain.later(options.effects,options.shared)) end)
	end)
	return gui
end

return Curtain
