-- ================================================================ « JUST ONE HIT. »: the fight, read from the Blender file (NinjaDuel_JustOneHit.blend -> NDCM_FightData)
-- X = right of the picture, Z = toward the lens. The place is one frame: the whole fight can stand in another street.
local D = require(R[_G.FightData or "NDCM_FightData3"])
local HOME = _G.FightHome or CFrame.fromMatrix(V(398, 0, -2406), V(0, 0, 1), UP, V(-1, 0, 0))   -- the back alley, houses at 14.2 on each side
local raw do
	local s, map, n = D.data, {}, 0 local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	for i = 1, 64 do map[string.byte(abc, i)] = i - 1 end
	raw = buffer.create(#s // 4 * 3)
	for i = 1, #s, 4 do local a, b, c, d = string.byte(s, i, i + 3) local v = map[a] * 262144 + map[b] * 4096 + (map[c] or 0) * 64 + (map[d] or 0)
		buffer.writeu8(raw, n, v // 65536) buffer.writeu8(raw, n + 1, v // 256 % 256) buffer.writeu8(raw, n + 2, v % 256) n += 3 end
end
local f32, i16 = buffer.readf32, buffer.readi16
local function turn(o) return i16(raw, o) / 32767, i16(raw, o + 2) / 32767, i16(raw, o + 4) / 32767, i16(raw, o + 6) / 32767 end
local function frameAt(o) return CFrame.new(f32(raw, o), f32(raw, o + 4), f32(raw, o + 8), turn(o + 12)) end
local BODY = 12 + 8 * 15
local cuts = {} for _, q in D.shots do cuts[math.floor(q[2] * D.fps + 0.999)] = true end
S.clock = _G.FightClock or 15.6
for _, m in workspace:GetChildren() do if m:IsA("Model") and game.Players:GetPlayerFromCharacter(m) then m.Parent = nil end end
S.pre = function() local c = game.Players.LocalPlayer.Character if c and c.Parent then c.Parent = nil end end
local me, foe = S.actor("hero"), S.actor("tide") me.m.Name = "me" S.all = { me, foe } S.props = {}
if me.gear.Swollen then me.gear.Swollen.Transparency = 1 end
local hat = foe.gear.Hat local seat = hat:FindFirstChildOfClass("Weld") local onHead = seat.C0 seat:Destroy() hat.Anchored = true local hat0 = hat.Size
do local p = Instance.new("Part") p.Shape = Enum.PartType.Ball p.Size = V(1.36, 1.36, 1.36) p.Color, p.Material = Color3.fromRGB(26, 31, 40), Enum.Material.Fabric p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, true p.Name = "Crown" local h = foe.m.Head p.CFrame = h.CFrame * C(0, 0.34, 0.02) local w = Instance.new("Weld") w.Part0, w.Part1, w.C0 = h, p, C(0, 0.34, 0.02) w.Parent = p p.Parent = foe.m end
-- nothing stands between the lens and them
S.hide = function(x) local p = HOME:PointToObjectSpace(x.Position) return math.abs(p.X) < 13.6 and p.Z > -14 and p.Z < 30 and p.Y > 0.3 and p.Y < 12 and x.Size.Magnitude < 40 and not x:FindFirstAncestor("HuntStage") end
S.dust = Color3.fromRGB(226, 206, 176)
for i, q in D.dust do S.smoke(q[1], HOME * V(q[2], q[3], q[4]), q[5] * (q[7] < 0.5 and 0.42 or 0.62), q[6], 0.62, i + 3) end
-- the shaded side of the alley: a soft light that nobody sees, so the dark outfit stays readable
for _, x in workspace:GetChildren() do if x.Name == "NDFill" then x:Destroy() end end
for _, q in { { 8, 8, 9, 34, 1.5 }, { 11, 5, 7, 26, 1.3 }, { 6, 4.5, 11, 24, 0.7 } } do local p = Instance.new("Part") p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.Transparency, p.Size = "NDFill", true, false, false, 1, V(1, 1, 1) p.CFrame = HOME * C(q[1], q[2], q[3]) p.Parent = workspace
	local l = Instance.new("PointLight") l.Range, l.Brightness, l.Color, l.Shadows = q[4], q[5] * (_G.FightFill or 2), Color3.fromRGB(255, 232, 206), false l.Parent = p end
S.chunk = Color3.fromRGB(206, 190, 160)
for _, q in D.shots do if q[1] == "hit" then S.throw({ "Chunk1", "Chunk2", "Chunk3" }, q[2] + 0.50, 1.6, 12, 71, HOME * V(13.8, 3.8, 0.2), HOME:VectorToWorldSpace(V(-7, 2, 2)), 5, 9, 0, 0.34) end end
local wide = 0 for _, q in D.shots do if q[1] == "feint" then wide = q[2] + 0.20 end end
local function act(t)
	local x = math.clamp(t * D.fps, 0, D.n - 1.001) local i = math.floor(x) local u = x - i if cuts[i + 1] then u = 0 end
	local a, b = i * D.stride, (i + 1) * D.stride
	for k, who in { me, foe } do
		local oa, ob = a + (k - 1) * BODY, b + (k - 1) * BODY
		who.root.CFrame = HOME * frameAt(oa):Lerp(frameAt(ob), u)
		for j = 2, 15 do local name = D.joints[j] local m = who.j[name] if m then local o = 12 + 8 * (j - 1)
			m.C0 = who.rest[name] * CFrame.new(0, 0, 0, turn(oa + o)):Lerp(CFrame.new(0, 0, 0, turn(ob + o)), u) end end
		who.j.Root.C0 = who.rest.Root
	end
	hat.CFrame = HOME * frameAt(a + 2 * BODY):Lerp(frameAt(b + 2 * BODY), u) * (t >= 14.815 and C(0, 0.10, 0) or CFrame.identity) * onHead hat.Size = hat0 * (t >= 14.815 and 1.16 or 1)
	local f = "None" for _, q in D.faces do if t >= q[1] then f = q[2] end end S.face(me, f) S.face(foe, t >= wide and "Shock" or "Calm")
	S.lens = HOME * frameAt(a + 2 * BODY + 20):Lerp(frameAt(b + 2 * BODY + 20), u) S.fov = lerp(f32(raw, a + 2 * BODY + 40), f32(raw, b + 2 * BODY + 40), u)
end
local stop = D.n / D.fps
shot(0, stop, "fight", act, function() return S.lens, S.fov end)
S.clean()
return S.go(stop)
