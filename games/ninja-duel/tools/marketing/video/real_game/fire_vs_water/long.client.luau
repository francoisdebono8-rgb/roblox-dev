-- « FIRE VS WATER. » v3 (client), 25/12: the camera of the long takes. After duels.client.luau (its N.fit, N.body, N.all).
-- N.glide(list): list = { {from, cam, blend}, ... }: the camera FLIES from one picture to the next in `blend` s (0: a cut).
return function()
local N, V = _G.ND, Vector3.new
local Y = V(0, 1, 0)
local body, all = N.body, N.all
function N.glide(list) return { { -99, function(t, a, b, s, dt)
	local i = 1 for k, e in list do if t >= e[1] then i = k end end
	local e = list[i] local p, l, f = e[2](t, a, b, s, dt)
	if i > 1 and (e[3] or 0) > 0 and t < e[1] + e[3] then
		local u = (t - e[1]) / e[3] u = u * u * u * (u * (u * 6 - 15) + 10)
		local q, m, g = list[i - 1][2](t, a, b, s, dt) return q:Lerp(p, u), m:Lerp(l, u), g + (f - g) * u
	end
	return p, l, f
end } } end
local function side(key, o) return function(t, a, b, s, dt) return N.fit(s, key, all(body(a), body(b)), s.q + s.d * (o.d or 0) + Y * (o.h or .04), o, dt) end end
local function bust(p) return { p + V(1.3, 2.9, 0), p + V(-1.3, 2.9, 0), p + V(0, 2.9, 1.3), p + V(0, 2.9, -1.3), p - V(0, 1.6, 0) } end
-- the bodies are put in place a second after they are born: the pictures start from there (g: how far apart they start)
local function good(fn, g) return function(t, a, b, s, dt) local m = (a - b).Magnitude
	if t < 0 and not s.ok then if math.abs(m - (g or 14)) < 1.5 and a.Y < 6 and b.Y < 6 then s.ok = true for _, k in { "ff", "pw", "fc", "ft" } do s[k] = nil end
		local d = V(b.X - a.X, 0, b.Z - a.Z) s.g = d.Magnitude s.d = d.Unit local q = s.d:Cross(Y) s.q = q:Dot(V(-.6, 0, -.8)) < 0 and -q or q s.A = V(a.X, 0, a.Z) s.B = V(b.X, 0, b.Z) end end
	return fn(t, a, b, s, dt) end end
local pairW = good(side("pw", { fov = 50, mx = .80, my = .60, up = .03, k = 7, d = .12, h = .015, min = 9 }))
-- the foe and his line over his head; the foe who weaves
local function foeFace(t, a, b, s, dt) return N.fit(s, "ff", all(bust(s.B + Y * 4.1), { s.B + Y * 10.6 }), -s.d * .85 + s.q * .62 + Y * .01, { fov = 50, mx = .40, my = .56, up = .02, k = 9, min = 9 }, dt) end
local function foeCast(t, a, b, s, dt) return N.fit(s, "fc", all(body(s.B + Y * 4.1, 2), { s.B + Y * 9.5 }), -s.d * .75 + s.q * .8 + Y * .02, { fov = 58, mx = .62, my = .62, up = .1, k = 6, min = 9 }, dt) end
-- between the two, low: it turns with the dragon to the avatar, who goes over it
local function dodge(t, a, b, s, dt) s.y = s.y and s.y + (a.Y - s.y) * (1 - math.exp(-dt * 16)) or a.Y return s.A + s.d * 11.5 + s.q * 5.2 + Y * 2, V(a.X, 3.2 + (s.y - 4) * .66, a.Z), 66 end
local function lookAxis(s) if not s.md then local l = N.pa.CFrame.LookVector s.md = V(l.X, 0, l.Z).Unit local q = s.md:Cross(Y) s.mq = q:Dot(s.q) < 0 and -q or q end end
local function breath(key) return function(t, a, b, s, dt) lookAxis(s) return N.fit(s, key, all(body(a, 1.6), { a + s.md * 4.5 }), s.md * .72 + s.mq * .8 + Y * .02, { fov = 52, mx = .76, my = .52, up = .06, k = 7, min = 8 }, dt) end end
local function face(t, a, b, s, dt) s.f0 = s.f0 or t local l = N.pa.CFrame.LookVector l = V(l.X, 0, l.Z).Unit local r = l:Cross(Y) if r:Dot(s.q) < 0 then r = -r end
	return N.fit(s, "face", body(a, 1.2), l * .95 + r * .35 + Y * .02, { fov = 50, mx = .9, my = math.clamp(.40 + (t - s.f0) * .10, .40, .60), up = -.05, k = 12, min = 5 }, dt) end
N.shots.look = N.glide({ { -99, side("lk", { fov = 60, mx = .86, my = .7, up = .02, k = 8, d = .2, h = .05, min = 9 }) } })
N.shots.A = N.glide({ { -99, pairW }, { -1.2, foeFace, .5 }, { .05, foeCast, .35 }, { .60, dodge, .24 }, { 1.08, side("dn", { fov = 60, mx = .78, my = .70, up = .02, k = 7, d = .4, h = .08 }), .3 } })
N.shots.B = N.glide({ { -99, good(foeCast) }, { .40, breath("mc"), .24 }, { .72, side("cl", { fov = 84, mx = .95, my = .8, up = 0, k = 3.5, d = .4, h = .02 }), .26 } })
N.shots.C = N.glide({ { -99, good(side("ft", { fov = 56, mx = .84, my = .62, up = .05, k = 7, d = .2, h = .02, min = 9 }), 18) }, { 4.72, breath("mc2"), .35 }, { 5.46, side("fin", { fov = 60, mx = .82, my = .62, up = .02, k = 6, d = .3, h = .05 }), .28 }, { 7.0, face, .7 } })
-- the player's side of the duel's screen says YOU, not the account's name
local function you(g) if g:IsA("TextLabel") then local function f() if string.find(string.upper(g.Text), "FORGE") then g.Text = "YOU" end end f() g:GetPropertyChangedSignal("Text"):Connect(f) end end
if not N.you then N.you = true local hud = game.Players.LocalPlayer.PlayerGui.NinjaDuelHUD for _, g in hud:GetDescendants() do you(g) end hud.DescendantAdded:Connect(you) end
return "long takes"
end
