-- (19/12, CM, series « YOUR AVATAR CAN DO THIS », docs/reports/cm-serie-avatar-2026-12-19)
-- Client command bar, Studio Play, common place. A shot list on the clock of a
-- sceneFilm take. It generalises NDCM_PILOT_WALL_CAM: the shots are DATA, set
-- by the server in workspace attribute NDShots (a JSON list, see
-- NDCM_SERIES_TAKE), so a new clip needs no new camera code. Run it once; it
-- serves every take until unbound ("NDShotsCam").
--
-- Shot fields (seconds are scene seconds from workspace NDCamT0):
--   from, to, name
--   kind  "front": in front of `who` (avatar / foe), d studs along his facing,
--                  off studs to his right, h studs over his head; looks at his
--                  head + lh. Use off so the other fighter is not in the lens.
--         "two":   side on to the pair: from their midpoint, d studs out on
--                  `side` (1 / -1, 0 = the clearer side), h up, off along the
--                  axis avatar → foe; looks at the midpoint + lh.
--         "anchor": eye / look {x, y, z} in the frame of the starting line
--                  (origin: the pair's midpoint at scene 0; x: to the side,
--                  y: up, z: along avatar → foe).
--         "watch": eye as an anchor's, the lens turned on `who` (avatar, foe,
--                  both) + lh: one shot that follows a run, a climb, a dive
--   d2, fov2  the dolly / zoom at the shot's end (eased); fov (default 60)
--   lock  true: the lens is set on the shot's first frame and stays (a gold
--         flash or a stall then never reads as a jump; P12 of the pilot)
--   rate  0: exact; else the lens follows with this smoothing (per second)
-- Rules kept: the acting body is never filmed from behind (choose `who` and
-- off); a 7-stud bubble needs about 11 studs at fov 64; the local character is
-- kept opaque; a wall between the subject and the lens pulls the lens in.
local RS = game:GetService("RunService")
local HS = game:GetService("HttpService")
pcall(function() RS:UnbindFromRenderStep("NDPilotCam") end)
pcall(function() RS:UnbindFromRenderStep("NDShotsCam") end)
local P = game.Players.LocalPlayer
local cam = workspace.CurrentCamera
local Y = Vector3.yAxis

-- The avatar is the duel's PlayerFighter, not P.Character: on the client
-- P.Character can stay the hub body (19/12, take FLOOR_2 filmed it, outfit
-- invisible) while the server already plays the duel body.
-- (19/12 21 h 58, take SAND2_2) never the hub body: when the duel body was
-- not found for a moment, the lens fell back on P.Character, the player's
-- village avatar, bare, standing in the street (filmed naked, no Chidori). The
-- duel bodies are searched anywhere under NinjaDuels and the last ones kept.
local lastCh, lastBot
-- (20/12, take UP_17) the last take's bodies can still stand under NinjaDuels:
-- NDCM_SERIES_TAKE marks them NDStale before each take, and they are skipped.
local function fresh(name)
	local nd = workspace:FindFirstChild("NinjaDuels")
	if not nd then return nil end
	for _, d in nd:GetDescendants() do
		if d.Name == name and d:IsA("Model") and not d:GetAttribute("NDStale") then return d end
	end
end
local function bodies()
	if not (lastCh and lastCh:IsDescendantOf(workspace) and not lastCh:GetAttribute("NDStale")) then lastCh = fresh("PlayerFighter") end
	if not (lastBot and lastBot:IsDescendantOf(workspace) and not lastBot:GetAttribute("NDStale")) then lastBot = fresh("AIFighter") end
	return lastCh, lastBot
end
local function ease(k) k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function flat(v)
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 1e-3 then f.Unit else Vector3.zAxis
end
local function vec(t) return Vector3.new(t[1] or 0, t[2] or 0, t[3] or 0) end
local function head(m)
	local h = m:FindFirstChild("Head")
	return if h then h.Position else m.HumanoidRootPart.Position + Vector3.new(0, 1.9, 0)
end

-- A solid, visible wall between the subject and the lens pulls the lens in front of it.
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local function clear(look, eye, ignore)
	local list = table.clone(ignore)
	local dir = eye - look
	for _ = 1, 8 do
		params.FilterDescendantsInstances = list
		local hit = workspace:Raycast(look, dir, params)
		if not hit then return eye, false end
		local p = hit.Instance
		if p:IsA("BasePart") and p.CanCollide and p.Transparency < 0.6 then
			return hit.Position - dir.Unit * 0.6, true
		end
		table.insert(list, p)
	end
	return eye, false
end

local shots, raw, lastT0, smooth, lastName, anchor, locked
_G.NDShotLog = {}
local function loadShots()
	local r = workspace:GetAttribute("NDShots")
	if r ~= raw then
		raw = r
		shots = nil
		if type(r) == "string" and r ~= "" then
			local ok, d = pcall(HS.JSONDecode, HS, r)
			if ok then shots = d end
		end
	end
end
local function shotAt(t)
	for i, s in shots or {} do
		if t >= s.from and t < s.to then return s, i end
	end
end
local function opaque(m)
	if not m then return end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = 0 end
	end
end

local function compute(s, t, A, B, Ah, Bh, ignore)
	local k = ease((t - s.from) / math.max(0.01, s.to - s.from))
	local d = (s.d or 10) + ((s.d2 or s.d or 10) - (s.d or 10)) * k
	local fov = (s.fov or 60) + ((s.fov2 or s.fov or 60) - (s.fov or 60)) * k
	local h, lh, off = s.h or 0, s.lh or 0, s.off or 0
	if s.kind == "front" then
		local X, Xh = A, Ah
		if s.who == "foe" then X, Xh = B, Bh end
		local f, r = flat(X.CFrame.LookVector), flat(X.CFrame.RightVector)
		return Xh + f * d + r * off + Y * h, Xh + Y * lh, fov
	elseif s.kind == "two" then
		local M = (A.Position + B.Position) / 2
		local u = flat(B.Position - A.Position)
		local n = Vector3.new(-u.Z, 0, u.X)
		local side = s.side or 0
		local look = M + Y * lh + u * (s.lookOff or 0)
		if side == 0 then -- the side whose lens a wall pulls in least
			local e1, hit1 = clear(look, M + n * d + u * off + Y * h, ignore)
			local e2, hit2 = clear(look, M - n * d + u * off + Y * h, ignore)
			side = if (not hit1) or (hit2 and (e1 - look).Magnitude >= (e2 - look).Magnitude) then 1 else -1
		end
		return M + n * (d * side) + u * off + Y * h, look, fov
	elseif s.kind == "anchor" and anchor then
		local o, x, z = anchor.o, anchor.x, anchor.z
		local function at(v) return o + x * v.X + Y * v.Y + z * v.Z end
		local e = vec(s.eye)
		if s.eye2 then e = e:Lerp(vec(s.eye2), k) end
		return at(e), at(vec(s.look)), fov
	elseif s.kind == "watch" and anchor then
		-- (20/12, LOOK UP in HallAlley, François: « tout doit être bien visible
		-- sans coupure ») a lens set in the starting line's frame like an anchor,
		-- that turns to keep `who` (avatar / foe / both) in sight: the run, the
		-- whole climb and the dive in one shot
		local o, x, z = anchor.o, anchor.x, anchor.z
		local e = vec(s.eye)
		if s.eye2 then e = e:Lerp(vec(s.eye2), k) end
		local subject = if s.who == "foe" then Bh elseif s.who == "both" then (Ah + Bh) / 2 else Ah
		return o + x * e.X + Y * e.Y + z * e.Z, subject + Y * lh, fov
	end
	return nil
end

RS:BindToRenderStep("NDShotsCam", Enum.RenderPriority.Last.Value + 10, function(dt)
	local t0 = workspace:GetAttribute("NDCamT0")
	if not t0 then return end
	loadShots()
	if t0 ~= lastT0 then
		lastT0, smooth, lastName, anchor, locked = t0, nil, nil, nil, {}
		lastCh, lastBot = nil, nil
		_G.NDShotLog = {}
	end
	local t = workspace:GetServerTimeNow() - t0
	local last = shots and shots[#shots]
	if not last or t > last.to then return end
	local ch, bot = bodies()
	opaque(ch)
	if not (ch and bot and ch:FindFirstChild("HumanoidRootPart") and bot:FindFirstChild("HumanoidRootPart")) then
		if #_G.NDShotLog == 0 or _G.NDShotLog[#_G.NDShotLog].lost == nil then table.insert(_G.NDShotLog, { t = t, lost = true }) end
		return
	end
	local A, B = ch.HumanoidRootPart, bot.HumanoidRootPart
	local Ah, Bh = head(ch), head(bot)
	-- (UP_4) not before scene 0.05 either: an anchor taken on the last take's
	-- bodies put every anchor shot 10 studs off (the lens on empty ground)
	if not anchor and t >= 0.05 then
		local z = flat(B.Position - A.Position)
		anchor = { o = (A.Position + B.Position) / 2 * Vector3.new(1, 0, 1) + Vector3.new(0, A.Position.Y - 3, 0), z = z, x = Vector3.new(-z.Z, 0, z.X) }
	end
	local s, i = shotAt(math.max(t, 0))
	if not s then return end
	local ignore = { ch, bot }
	if P.Character and P.Character ~= ch then table.insert(ignore, P.Character) end -- (UP_4) the hub body parked in the place
	-- (UP_13) the client's dressing of the houses (timber frames, trims: NinjaDuelHubDress)
	-- stands 1 stud off a façade: every lens on a body against it was pulled onto it
	local dress = workspace:FindFirstChild("NinjaDuelHubDress")
	if dress then table.insert(ignore, dress) end
	local eye, look, fov
	if s.lock and locked[i] then
		eye, look = locked[i].eye, locked[i].look
		local k = ease((t - s.from) / math.max(0.01, s.to - s.from))
		fov = (s.fov or 60) + ((s.fov2 or s.fov or 60) - (s.fov or 60)) * k
	else
		eye, look, fov = compute(s, math.max(t, 0), A, B, Ah, Bh, ignore)
		if not eye then return end
		local pulled
		eye, pulled = clear(look, eye, ignore)
		-- (FLOOR_4) not before scene 0.05: until the scene places the fighters
		-- the bodies still stand where the last take left them
		if s.lock and t >= 0.05 then locked[i] = { eye = eye, look = look } end
		if pulled and (#_G.NDShotLog == 0 or _G.NDShotLog[#_G.NDShotLog].pulled ~= s.name) then
			table.insert(_G.NDShotLog, { t = t, pulled = s.name })
		end
	end
	local target = CFrame.lookAt(eye, look)
	local rate = s.rate or 0
	if lastName ~= (s.name or i) or not smooth or rate == 0 then smooth = target else smooth = smooth:Lerp(target, math.clamp(dt * rate, 0, 1)) end
	lastName = s.name or i
	if #_G.NDShotLog == 0 or t - (_G.NDShotLog[#_G.NDShotLog].t or -1) > 0.15 then
		table.insert(_G.NDShotLog, { t = t, shot = s.name, by = ch:GetFullName(), A = A.Position, B = B.Position, LA = A.CFrame.LookVector, LB = B.CFrame.LookVector })
	end
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = smooth
	cam.Focus = CFrame.new(eye)
	cam.FieldOfView = fov
end)
return "NDShotsCam armed"
