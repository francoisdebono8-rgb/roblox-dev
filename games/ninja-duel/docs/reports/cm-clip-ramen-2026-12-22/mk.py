"""stage (patched for this clip) + scene -> one module, packed with the meshes when asked"""
import sys,re
D='/home/claude/cm/serie/';s=open(D+'j13/stage.luau').read()
def sub(a,b,n=1):
    global s
    assert s.count(a)>=1,a[:60];s=s.replace(a,b)
sub('require(R.NDCM_FilmMesh)','require(R.NDCM_RamenMesh)')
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
n,v=sys.argv[1],sys.argv[2];open(f'all_{n}.luau','w').write(s+open(f'scene_{n}.luau').read())
