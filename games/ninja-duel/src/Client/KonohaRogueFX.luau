-- The rogue ninjas of Konoha, as this screen sees them (24/11, passe commune 1, DEC-051;
-- the DEV's Server/Thugs: a few rogues stand by the street-duel places and rack the walkers).
-- The server's rogue is a statue nobody sees (a kit's portrait, tagged NinjaThug); here it is
-- drawn as the duel's rig (KonohaFolkFX.rig) in his own body (Client/BanditBody; SetRogue of
-- Shared/OutfitMeshes until it is published), playing the ANIMATEUR's clips (tools/blender/p1_clips.py, AuthoredJutsu20):
--   Rogue.Idle     by the duel place, arms crossed, looking about
--   Rogue.Racket   while he racks THIS walker (the remote NinjaDuel.Racket names him): he turns
--                  to him, leans in, one hand out for the Ryō
--   Rogue.Taunt    the racket panel closes and he is still there: a fight is coming
--   Rogue.Leave    the server takes him away (paid or beaten): a leap back, then he fades
-- Presentation only, on this client; never solid, never queried. Nothing reaches the server.
local RunService=game:GetService("RunService")
local Players=game:GetService("Players")
local Dressed=require(script.Parent.Dressed)

local Rogue={}
Rogue.NEAR=300          -- studs from the camera within which they move
Rogue.LOOK="SetRogue"   -- their look (Shared/OutfitMeshes; never in the shop: outfit_models.NPC_SETS)
-- its colours, slot by slot (tools/blender/wardrobe_models.py SETS.SetRogue)
Rogue.COLORS={HaoriCloth={34,34,40},HaoriUnder={110,30,32},HaoriTrim={150,146,140},WrapPantsCloth={40,40,48},
	WrapPantsWrap={128,122,112},ArmWarmersCloth={52,50,56},WrappedFeetWrap={128,122,112},MaskClothCloth={26,26,30},
	HeadbandScratchedBand={26,26,30},HeadbandScratchedPlate={170,172,178}}
Rogue.SKIN=Color3.fromRGB(214,170,134)
Rogue.ARRIVES=3         -- s a duel's body has to arrive whole on this screen
Rogue.live={}           -- server model -> entry

local function hide(model)
	for _,d in model:GetDescendants() do
		if d:IsA("BasePart") then d.LocalTransparencyModifier=1 end
		if d:IsA("Decal") then d.Transparency=1 end
		-- (26/11, passe 3, seen on the forest's path: two eyes floating where
		-- the bandit stood) the face is drawn on SurfaceGuis (Shared/Face),
		-- which a hidden part still shows
		if d:IsA("SurfaceGui") then d.Enabled=false end
	end
end

-- (19/12) Rogue.Ambush (the ANIMATEUR, AuthoredJutsu44): crouched on the
-- branch, the spring, the fall, lands at this marker, then his guard.
Rogue.AMBUSH_LAND=.84
-- (pure) Rogue.Ambush timed on a drop of `drop` seconds: the clip's time at
-- `t` (its landing when the server lands him), or nil once it has played.
function Rogue.ambushTime(t,drop,length)
	if length<=0 then return nil end
	if t<drop then return math.clamp(t/drop,0,1)*Rogue.AMBUSH_LAND end
	local after=Rogue.AMBUSH_LAND+(t-drop)
	return if after<length then after else nil
end
-- (pure) Which clip he plays and from when: the state, the time it began, now.
-- (19/12) "ambush" (the forest's bandit, Server/Forest.ambush): the leap
-- stretched over his drop of `drop` seconds, the hard landing, then the
-- taunt; `len` gives a clip's length.
-- (19/12) "snatch" (a thief, Server/Thieves.snatch): the drop on the walker,
-- the blow (`hit` s), the leap off over the roofs (`flee` s): `drop` is then
-- the table {drop, hit, flee}.
function Rogue.clipAt(state,since,now,drop,len)
	local function length(name) local l=len and len(name) or 0;return if type(l)=="number" then l else 0 end
	if state=="snatch" then
		local t=now-since
		local d=type(drop)=="table" and drop or {}
		local fall,hit,flee=d.drop or .84,d.hit or .67,d.flee or .8
		if t<fall then
			local at=Rogue.ambushTime(t,fall,length("Rogue.Ambush"))
			if at then return "Rogue.Ambush",at end
			local leap=length("Parkour.Leap")
			return if leap>0 then "Parkour.Leap" else "Rogue.Taunt",math.min(.999,t/fall)*math.max(leap,0)
		end
		if t<fall+hit then
			return if length("Rogue.Heavy")>0 then "Rogue.Heavy" else "Rogue.Taunt",t-fall
		end
		local leap=length("Parkour.Leap")
		return "Parkour.Leap",math.min(.999,(t-fall-hit)/flee)*leap
	end
	if state=="ambush" then
		local t=now-since
		drop=drop or .75
		-- (19/12) his own drop from the branch, when the ANIMATEUR's clip is there
		local at=Rogue.ambushTime(t,drop,length("Rogue.Ambush"))
		if at then return "Rogue.Ambush",at end
		if length("Rogue.Ambush")>0 then return "Rogue.Taunt",t-drop-(length("Rogue.Ambush")-Rogue.AMBUSH_LAND) end
		if t<drop then
			local leap=length("Parkour.Leap")
			if leap>0 then return "Parkour.Leap",math.min(.999,t/drop)*leap end
			return "Rogue.Taunt",0
		end
		local land=length("Parkour.LandHard")
		if land>0 and t<drop+land then return "Parkour.LandHard",t-drop end
		return "Rogue.Taunt",t-drop-land
	end
	if state=="racket" then return "Rogue.Racket",now-since end
	if state=="taunt" then return "Rogue.Taunt",now-since end
	if state=="leave" then return "Rogue.Leave",now-since end
	return "Rogue.Idle",now+since
end
-- (pure) The street key a server rogue stands for ("Thug_<key>").
function Rogue.keyOf(name)
	return string.match(tostring(name or ""),"^Thug_(.+)$")
end

function Rogue.start()
	if Rogue.started then return end
	Rogue.started=true
	task.spawn(function()
		local RS=game:GetService("ReplicatedStorage")
		local shared=RS:WaitForChild("NinjaDuel",30)
		if not shared then return end
		local okC,Config=pcall(require,shared:WaitForChild("Config",10))
		if okC and Config and Config.Hub and Config.Hub.Enabled~=true then return end
		local okD,Dress=pcall(require,script.Parent.OutfitDress)
		local okA,Authored=pcall(require,script.Parent.AuthoredMotion)
		local okF,Folk=pcall(require,script.Parent.KonohaFolkFX)
		local okB,Bandit=pcall(require,script.Parent.BanditBody)
		if not (okD and okA and okF and Authored.has("Rogue.Idle")) then return end
		local colors={}
		for slot,c in Rogue.COLORS do colors[slot]=Color3.fromRGB(c[1],c[2],c[3]) end
		local folder=Instance.new("Folder");folder.Name="KonohaRogues";folder.Parent=workspace

		local function joints(model)
			local j={}
			for _,d in model:GetDescendants() do if d:IsA("Motor6D") then j[d.Name]=d end end
			return j
		end
		local MOTOR={Right="RightShoulder",Left="LeftShoulder"}
		local function pose(j,p)
			if not p then return end
			for name,cf in p do
				local m=j[MOTOR[name] or name]
				if m then m.Transform=cf end
			end
		end
		local function fade(entry,alpha)
			-- (01/01/2027) not before he is in his own body: bare, he is a dark mannequin
			entry.alpha=alpha
			if not entry.dressed then alpha=1 end
			for _,d in entry.rig:GetDescendants() do
				if d:IsA("BasePart") and d.Name~="HumanoidRootPart" then d.LocalTransparencyModifier=alpha end
				-- (26/11, passe 3, seen on the forest's path: the beaten bandit
				-- gone, his two eyes still floating there) the face goes with him
				if d:IsA("Decal") then d.LocalTransparencyModifier=alpha end
			end
		end

		local function add(model)
			if Rogue.live[model] or not model:IsA("Model") or not model:GetAttribute("NinjaThug") then return end
			local root=model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
			if not root then return end
			local dark=Color3.fromRGB(34,34,40)
			local rig=Folk.rig(Rogue.SKIN,dark,dark)
			rig.Name="Rogue_"..model.Name
			local entry={server=model,rig=rig,root=rig.PrimaryPart,j=joints(rig),key=Rogue.keyOf(model.Name),
				at=root.CFrame,state="idle",since=math.random()*3}
			Rogue.live[model]=entry
			fade(entry,0)
			rig.Parent=folder
			local function dressed()
				if entry.dressed then return end
				entry.dressed=true
				fade(entry,entry.alpha or 0)
			end
			task.spawn(function()
				-- (22/12) his own body; the old look only until it is published
				local ok,n=pcall(function() return if okB then Bandit.wear(rig) else 0 end)
				if not (ok and n>0) and rig.Parent then pcall(Folk.dress,rig,Dress,{Rogue.LOOK},colors) end
				dressed()
			end)
			task.delay(Folk.PATIENCE,dressed)
			hide(model)
			-- (19/12, Server/Thieves) the one who robbed THIS walker, where he hides
			if model:GetAttribute("NinjaWanted")==(Players.LocalPlayer and Players.LocalPlayer.UserId) then
				local tag=root:FindFirstChild("ThugTag")
				for _,l in (tag and tag:GetChildren() or {}) do if l:IsA("TextLabel") and l.Text=="WANTED" then l.Text="HAS YOUR RYŌ" end end
			end
			-- (31/12) with the DESIGN's screens, what is written over him is in the street's letters
			local function tagged(tag) pcall(function() require(script.Parent.StreetInk).tag(tag) end) end
			tagged(root:FindFirstChild("ThugTag"))
			model.DescendantAdded:Connect(function(d)
				if d.Name=="ThugTag" then task.defer(tagged,d) end
				if d:IsA("BasePart") then d.LocalTransparencyModifier=1 end
				if d:IsA("SurfaceGui") then d.Enabled=false end
			end)
			model.AncestryChanged:Connect(function(_,parent)
				if parent then return end
				-- the server took him away: a leap back, then gone
				-- (19/12) a thief at the end of his flight is just gone
				local flying=entry.state=="snatch"
				entry.state,entry.since="leave",os.clock()
				entry.vanish=flying
				task.delay(if flying then .3 else (Authored.length("Rogue.Leave") or .9)+.35,function()
					Rogue.live[model]=nil
					rig:Destroy()
				end)
			end)
		end
		-- (26/11, passe 2, seen in Studio: the forest's bandit and the rackets'
		-- rogues fought as the prodigy whose moves they use, green jumpsuit and
		-- all) A duel's body the server marks NinjaRogueLook (Matches.forestFight,
		-- thugFight) wears the rogue's look here: the prodigy's costume pieces
		-- hidden, the body in the rogue's colours, the rogue's modelled pieces on.
		local BODY={Head=true,UpperTorso=true,LowerTorso=true,LeftUpperArm=true,RightUpperArm=true,LeftLowerArm=true,RightLowerArm=true,
			LeftHand=true,RightHand=true,LeftUpperLeg=true,RightUpperLeg=true,LeftLowerLeg=true,RightLowerLeg=true,LeftFoot=true,RightFoot=true,HumanoidRootPart=true}
		-- (27/11, François: « l'adversaire est buggé, sa tenue », seen in his
		-- Play: the forest's bandit was a headband, a hood and clothes with no
		-- head, no hands, and the prodigy's pieces coming back) The prodigy's
		-- sculpted body (Server/LookMeshes) hides the R15 parts by their
		-- Transparency; hiding the sculpted pieces by LocalTransparencyModifier
		-- left no body at all, and the body's fades (BodyViews, the lenses)
		-- gave them back. Here the R15 parts are shown and the sculpted pieces
		-- hidden, both by their own Transparency on this screen, held there.
		local dressedDuel=setmetatable({},{__mode="k"})
		local held=setmetatable({},{__mode="k"})
		local function hold(part,value)
			local watched=held[part]~=nil
			held[part]=value
			if part.Transparency~=value then part.Transparency=value end
			if watched then return end
			pcall(function()
				part:GetPropertyChangedSignal("Transparency"):Connect(function()
					if part.Transparency~=held[part] then part.Transparency=held[part] end
				end)
			end)
		end
		Rogue.hold=hold
		-- the rogue's old look, pieces of the wardrobe on a dark body (until his own is published)
		local function dressOld(model)
			local dark=Color3.fromRGB(34,34,40)
			for _,d in model:GetDescendants() do
				if d:IsA("BasePart") then
					if not BODY[d.Name] then hold(d,1)
					elseif d.Name=="HumanoidRootPart" then continue
					else
						hold(d,0)
						d.Color=if d.Name=="Head" or d.Name=="LeftHand" or d.Name=="RightHand" then Rogue.SKIN else dark
					end
				elseif d:IsA("SurfaceGui") then d.Enabled=false
				elseif d:IsA("Decal") then d.Transparency=1 end
			end
			task.spawn(function() pcall(Folk.dress,model,Dress,{Rogue.LOOK},colors);Dressed.done(model) end)
		end
		-- (22/12) in his own body: nothing of the kit's seen, his own pieces on as soon as they are loaded
		local function dressDuel(model)
			if dressedDuel[model] then return end
			dressedDuel[model]=true
			if not (okB and Bandit.on()) then dressOld(model) return end
			local function mask()
				for _,d in model:GetDescendants() do
					if d:IsA("BasePart") and d.Name~="HumanoidRootPart" then hold(d,1)
					elseif d:IsA("SurfaceGui") then d.Enabled=false
					elseif d:IsA("Decal") then d.Transparency=1 end
				end
			end
			mask()
			task.spawn(function()
				-- (01/01/2027) he is dressed as he arrives: the last of his bones may still be on their way
				local t0=os.clock()
				while model.Parent and not Bandit.whole(model) and os.clock()-t0<Rogue.ARRIVES do task.wait() end
				if not model.Parent then return end
				mask()
				local ok,n=pcall(Bandit.wear,model)
				if ok and n>0 then Dressed.done(model) elseif model.Parent then dressOld(model) end
			end)
		end
		-- His pieces made ahead: the first rogue met does not wait for them.
		if okB then task.spawn(function() pcall(Bandit.prepare) end) end
		task.spawn(function()
			while true do
				task.wait(.4)
				local duels=workspace:FindFirstChild("NinjaDuels")
				-- (27/11, the OUTILLEUR's human robot: frames of 0.45 s at
				-- irregular times) the duels' bodies only (Duel_n.<fighter>),
				-- not every effect's part under them, every 0.4 s
				if duels then
					for _,duel in duels:GetChildren() do
						for _,d in duel:GetChildren() do
							if d:IsA("Model") and d:GetAttribute("NinjaRogueLook") and not dressedDuel[d] then pcall(dressDuel,d) end
						end
					end
				end
			end
		end)
		local function scan(node) for _,d in node:GetDescendants() do if d:IsA("Model") and d:GetAttribute("NinjaThug") then add(d) end end end
		scan(workspace)
		workspace.DescendantAdded:Connect(function(d)
			if d:IsA("Model") then task.defer(function()
				if not d.Parent then return end
				if d:GetAttribute("NinjaThug") then add(d) elseif d:GetAttribute("NinjaRogueLook") then dressDuel(d) end
			end) end
		end)

		-- the racket: the server names the rogue who stops this walker
		local remote=shared:WaitForChild("Racket",30)
		if remote then
			remote.OnClientEvent:Connect(function(offer)
				local now=os.clock()
				for _,e in Rogue.live do
					if type(offer)=="table" and offer.id==e.key and e.state~="leave" then
						if e.state~="racket" then e.state,e.since="racket",now end
					elseif e.state=="racket" then
						e.state,e.since="taunt",now
					end
				end
			end)
		end

		local acc=0
		RunService.Heartbeat:Connect(function(dt)
			acc+=dt
			if acc<1/30 then return end
			acc=0
			local now=os.clock()
			local cam=workspace.CurrentCamera
			local eye=cam and cam.CFrame.Position or Vector3.zero
			local me=Players.LocalPlayer and Players.LocalPlayer.Character
			local mine=me and me:FindFirstChild("HumanoidRootPart")
			-- (26/11, DEC-054) the forest's bandit waits only for a player still
			-- walking to him (Server/Forest): in his duel the duel's body is him,
			-- after it he is beaten, before (in the village) nobody meets him
			local stage=Players.LocalPlayer and Players.LocalPlayer:GetAttribute("NinjaIntro")
			for model,e in Rogue.live do
				if model:GetAttribute("NinjaForestBandit") then
					-- (19/12) his drop in front of the walker (Server/Forest.ambush) too
					local gone=stage~="forest" and stage~="ambush"
					if gone~=e.gone then
						e.gone=gone
						fade(e,if gone then 1 else 0)
						local r=model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
						local tag=r and r:FindFirstChild("ThugTag")
						if tag then tag.Enabled=not gone end
					end
				end
				if e.state~="leave" and model.Parent then
					local r=model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
					if r then e.at=r.CFrame end
					-- (19/12, Server/Forest.ambush) the forest's bandit drops from his tree
					local dropAt=model:GetAttribute("NinjaAmbushAt")
					-- (19/12, Server/Thieves.snatch) a thief on a walker
					local snatchAt=model:GetAttribute("NinjaSnatchAt")
					if type(snatchAt)=="number" then
						local since=os.clock()-(workspace:GetServerTimeNow()-snatchAt)
						if e.state~="snatch" or math.abs((e.since or 0)-since)>.5 then e.state,e.since="snatch",since end
						e.dropTime={drop=tonumber(model:GetAttribute("NinjaSnatchDrop")) or .84,hit=tonumber(model:GetAttribute("NinjaSnatchHit")) or .67,
							flee=tonumber(model:GetAttribute("NinjaSnatchFlee")) or .8}
					elseif type(dropAt)=="number" then
						local since=os.clock()-(workspace:GetServerTimeNow()-dropAt)
						if e.state~="ambush" or math.abs((e.since or 0)-since)>.5 then e.state,e.since="ambush",since end
						e.dropTime=tonumber(model:GetAttribute("NinjaAmbushTime")) or .75
					elseif e.state=="ambush" then
						e.state,e.since="idle",math.random()*3
					end
				end
				if (e.at.Position-eye).Magnitude<Rogue.NEAR or not e.placed then
					e.placed=true
					local cf=e.at
					if (e.state=="racket" or e.state=="taunt") and mine then   -- he faces his mark
						local to=Vector3.new(mine.Position.X,cf.Position.Y,mine.Position.Z)
						if (to-cf.Position).Magnitude>.5 then cf=CFrame.lookAt(cf.Position,to) end
					end
					e.root.CFrame=cf
					if e.state=="taunt" and now-e.since>(Authored.length("Rogue.Taunt") or 1.1)+1.5 then e.state,e.since="idle",math.random()*3 end
					local clip,t=Rogue.clipAt(e.state,e.since,now,e.dropTime,function(name) return Authored.length(name) end)
					pcall(function() pose(e.j,Authored.sample(clip,t)) end)
					if e.state=="leave" and e.vanish then
						fade(e,math.clamp((now-e.since)/.25,0,1))
					elseif e.state=="leave" then
						local puff=.6
						fade(e,math.clamp((now-e.since-puff)/.3,0,1))
					end
				end
			end
		end)
	end)
end

return Rogue
