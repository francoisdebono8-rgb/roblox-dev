"""stage (patched for this clip) + scene -> one module, packed with the meshes when asked"""
import sys,re
D='/home/claude/cm/serie/';s=open(D+'j13/stage.luau').read()
def sub(a,b,n=1):
    global s
    assert s.count(a)>=1,a[:60];s=s.replace(a,b)
sub('require(R.NDCM_FilmMesh)','require(R.NDCM_ClanMeshB)')
sub('if kind == "hero" and me.gear.AvAngry then me.gear.AvAngry.Transparency = 1 me.gear.AvSad.Transparency = 1 end','if kind == "hero" then for _, n in { "AvAngry", "AvSad", "AvWide", "AvYell" } do if me.gear[n] then me.gear[n].Transparency = 1 end end end')
sub('elseif me.gear.AvAngry then me.gear.AvAngry.Transparency = name == "Angry" and 0 or 1 me.gear.AvSad.Transparency = name == "Sad" and 0 or 1 end','elseif me.gear.AvAngry then for _, n in { "Angry", "Sad", "Wide", "Yell" } do local g = me.gear["Av" .. n] if g then g.Transparency = n == name and 0 or 1 end end end')
i=s.index('-- ---------------------------------------------------------------- props')
s=s[:i]+'''-- a hand brought to a place: the arm's four angles are searched from a start (the same start gives the same arm)
function S.reach(me, side, goal, g)
	local right = side == "R" local sn, en, part = right and "Right" or "Left", right and "RightElbow" or "LeftElbow", right and "RightHand" or "LeftHand"
	local a = g and table.clone(g) or { 80, 0, 0, 24 } local sh, el = me.j[sn], me.j[en]
	local function err() sh.C0, el.C0 = me.rest[sn] * rot(a[1], a[2], a[3]), me.rest[en] * rot(a[4]) return ((S.at(me, part) * C(0, -0.22 * me.k, 0)).Position - goal).Magnitude + 0.0004 * math.abs(a[2]) end
	local best = err()
	for _, st in { 24, 12, 6, 3, 1.5 } do for _ = 1, 3 do for i = 1, 4 do for d = -1, 1, 2 do
		local o = a[i] a[i] = i == 4 and math.clamp(o + d * st, 0, 150) or o + d * st local e = err() if e < best then best = e else a[i] = o end end end end end
	err() return best
end
'''+s[i:]
sub('local WEAR = {','local WEAR = { sand = { gear = "D_", top = Color3.fromRGB(74, 46, 42), legs = Color3.fromRGB(62, 40, 40), skin = Color3.fromRGB(222, 166, 120), hands = Color3.fromRGB(222, 166, 120), faces = { "Calm", "Shock" } },\n\ttide = { gear = "E_", top = Color3.fromRGB(36, 44, 76), legs = Color3.fromRGB(30, 36, 62), skin = Color3.fromRGB(236, 192, 158), hands = Color3.fromRGB(236, 192, 158), faces = { "Calm" } },\n\tstorm = { gear = "F_", top = Color3.fromRGB(44, 34, 72), legs = Color3.fromRGB(34, 28, 54), skin = Color3.fromRGB(150, 102, 74), hands = Color3.fromRGB(150, 102, 74), faces = { "Calm" } },')
sub('for _, n in { "AvAngry", "AvSad", "AvWide", "AvYell" } do','for _, n in { "AvAngry", "AvSad", "AvWide", "AvYell", "AvDizzy", "Swollen" } do')
sub('for _, n in { "Angry", "Sad", "Wide", "Yell" } do','for _, n in { "Angry", "Sad", "Wide", "Yell", "Dizzy" } do')
sub('p.Color, p.Material = Color3.fromRGB(214, 224, 255), Enum.Material.Concrete','p.Color, p.Material = S.chunk or Color3.fromRGB(214, 224, 255), Enum.Material.Concrete')
sub('table.insert(list, { p = p, c = info.c, s = p.Size / k })','if name == "Puff" and S.dust then p.Color = S.dust end table.insert(list, { p = p, c = info.c, s = p.Size / k })')
sub('local fx, G = {}, 42','local fx, G = {}, 42 S.fx = fx')
sub('S.all = {}','S.all = {} for _, n in { "KonohaRogues", "Thugs" } do for _, x in workspace:GetDescendants() do if x.Name == n then x.Parent = nil end end end')
i=s.index('function S.throw(names')
s=s[:i]+'''-- sand in the air: a soft dust and grains that fall (engine particles, slowed with the film)
function S.grit(t0, t1, pos, o)
	o = o or {} local p = Instance.new("Part") p.Transparency, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = 1, true, false, false, false, false p.Size = o.box or V(2, 0.4, 2) p.Parent = stage
	local col, col2, k = Color3.fromRGB(236, 204, 146), Color3.fromRGB(206, 160, 98), o.size or 1
	local function make(n) local e = Instance.new("ParticleEmitter") e.Enabled = false e.Texture = "rbxasset://textures/particles/smoke_main.dds" e.LightInfluence = 0.75 e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-60, 60) e.Shape = Enum.ParticleEmitterShape.Box e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume e.SpreadAngle = Vector2.new(180, 180) e.Name = n e.Parent = p return e end
	local d, g = make("Dust"), make("Grain")
	d.Color, d.Size = ColorSequence.new(col, col2), NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5 * k), NumberSequenceKeypoint.new(0.35, 1.5 * k), NumberSequenceKeypoint.new(1, 2.3 * k) }) d.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(0.25, 0.42), NumberSequenceKeypoint.new(1, 1) })
	d.Lifetime, d.Rate, d.Speed, d.Drag, d.Acceleration = NumberRange.new(0.45, 0.95), o.dust or 45, NumberRange.new(1.5 * (o.speed or 1), 5 * (o.speed or 1)), 3, V(0, 1.2, 0)
	g.Color, g.Size, g.Transparency = ColorSequence.new(col, col2), NumberSequence.new(0.17), NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.8, 0), NumberSequenceKeypoint.new(1, 1) })
	g.Lifetime, g.Rate, g.Speed, g.Acceleration = NumberRange.new(0.35, 0.8), o.grain or 190, NumberRange.new(4 * (o.speed or 1), 13 * (o.speed or 1)), V(0, -46, 0)
	local on = false
	table.insert(fx, function(now)
		local want = now >= t0 and now < t1 local slow = _G.Slow and _G.Slow.k or 1 d.TimeScale, g.TimeScale = slow, slow
		if want or on then local q = type(pos) == "function" and pos(now) or pos if q then p.CFrame = typeof(q) == "CFrame" and q or C(q) end end
		if want ~= on then on = want d.Enabled, g.Enabled = want and (o.dust or 45) > 0, want and (o.grain or 190) > 0 if want and o.burst then d:Emit(o.burst) g:Emit(o.burst * 4) end end
		if now < t0 - 0.6 or now > t1 + 1.2 then if p.Name ~= "off" then p.Name = "off" d:Clear() g:Clear() end else p.Name = "on" end
	end)
end
'''+s[i:]
n,v=sys.argv[1],sys.argv[2];open(f'all_{n}.luau','w').write(s+open(f'scene_{n}.luau').read())
