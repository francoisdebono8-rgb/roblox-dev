"""scene_m.luau = the tools of fight 1's scene (scene_k.luau) + what is seen in fight 2"""
s=open('/home/claude/cm/serie/j24/scene_k.luau').read()
def cut(a,b):i=s.index(a);j=s.index(b,i);return s[i:j]
H='''-- ================================================================ « COUNT THE KUNAI. » (fight 2), read from fight.py / the Blender file
-- X = along the street, Z = toward the lens of a profile. His sand is ours: smooth shapes combed by fine lines, made in Blender.
local D = require(R[_G.FightData or "NDCM_Ep2Data5"]) local E = require(R[_G.FightMesh or "NDCM_Ep2Mesh2"]) local K = D.key
local HOME = _G.FightHome or CFrame.fromMatrix(V(0, 0.46, -3345), V(0, 0, 1), V(0, 1, 0), V(-1, 0, 0))
'''
raw=cut('local raw do','local BODY, LENS')
who=cut('-- ---------------------------------------------------------------- the village','-- what the blade leaves in the air')
a=who.index('local blade, knife, log');who=who[:a]
who=who.replace('string.sub(info.name, 1, 2) == "F_" or string.sub(info.name, 1, 2) == "A_"','string.sub(info.name, 1, 2) == "D_" or string.sub(info.name, 1, 2) == "A_"').replace('local me, foe = S.actor("hero"), S.actor("storm")','local me, foe = S.actor("hero"), S.actor("sand")')
who=who.replace('S.face(c, i % 3 == 0 and "None" or "Angry")','S.face(c, i % 4 == 0 and "Yell" or "Angry")')
who=who.replace('tide = { Color3.fromRGB(150, 190, 255), Color3.fromRGB(140, 170, 235) } }','tide = { Color3.fromRGB(150, 190, 255), Color3.fromRGB(140, 170, 235) } } S.DYE = DYE')
sheet=cut('-- ---------------------------------------------------------------- the papers: our own drawing','local PW = 0.80')
fxh=cut('-- ---------------------------------------------------------------- smoke and fire: Blender','for i, q in D.bursts do')
fxh=fxh.replace('local gone = S.nm == "blade" and t0 < K.blade_ - 0.02 or S.nm == "stab" and t0 < K.stab - 0.4 or o.only and not o.only[S.nm]','local gone = o.only and not o.only[S.nm]')
rays=cut('-- rays of a blow, and a light','local HOT, HOT2').replace('2.4 * (1 - e) ^ 2','1.3 * (1 - e) ^ 2').replace('0.07 * (1 - e) + 0.015','0.05 * (1 - e) + 0.012')
fills=cut('-- the lamps of the street and a soft light','-- ---------------------------------------------------------------- one frame of film')
pose=cut('local function pose_(who','local function act(t)')
new=open('scene_new.luau').read();P=new.split('--@@')
open('scene_m.luau','w').write(H+raw+'local BODY, LENS = 12 + 8 * 15, 28\nlocal cuts = {} for _, q in D.shots do cuts[math.floor(q[2] * D.fps + 0.999)] = true end\nlocal function inShot(t) for _, q in D.shots do if t < q[3] then return q[1], q end end return "end", D.shots[#D.shots] end\nlocal slowk = function() return _G.Slow and _G.Slow.k or 1 end\n'+who+P[1]+sheet+P[2]+fxh+rays+P[3]+fills+P[4]+pose+P[5])
