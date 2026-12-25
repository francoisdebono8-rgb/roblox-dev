# François's village v2 as plain shapes for the map (23/12, DEV: the minimap
# still showed the streets of the village before it). Read from his own files:
# his plan (konoha_plan.json: streets, river, ponds, the wall), his houses and
# trees (manifest.json) and the walls of his places as measured in his geometry
# (mesures.json, tools/village/konoha_v2_measure.py), all in
# docs/reports/village/konoha-v2-2026-12-23/. Client/MiniMap draws them.
# It writes src/Shared/RoundMap.luau; run it again after a change of the
# village:   python3 assets/ui/generate_map_round.py
import json,math,os
HERE=os.path.dirname(os.path.abspath(__file__))
SRC=os.path.join(HERE,'..','..','src','Shared')
DOC=os.path.join(HERE,'..','..','docs','reports','village','konoha-v2-2026-12-23')
K,CZ=25/7,-2898                               # his plan is in metres; the village's centre (Shared/DistrictKit)
PIECE=110                                     # a street is cut in pieces this long (studs), a tile of the map each
# a roof's colour on the paper map, by its material: his roofs, a little faded
ROOF={'tuile_ocre':(214,164,84),'tuile_orange':(212,126,66),'tuile_corail':(206,108,84),'tuile_brun_rouge':(158,78,60),
	'tuile_verte':(112,142,92),'tuile_ardoise':(92,100,118),'tole_bleue':(96,134,176),'tole_turquoise':(108,164,164),'toit_planches':(158,146,126)}
DECK=(196,186,168)                            # a flat roof
def load(n): return json.load(open(os.path.join(DOC,n),encoding='utf-8'))
# (24/12) what gave way to the eight places rebuilt that night (Shared/KonohaV2: V.hide, whole
# places by number; V.clear, houses by name), and those places' own footprints (studs in his
# plan: x, y, width, depth, 0 a building, 1 a round one, 2 a walled ground), read from
# tools/blender/konoha_v4.py and Server/District.arenaV4
import re
V2=open(os.path.join(SRC,'KonohaV2.luau'),encoding='utf-8').read()
def listed(key): return re.findall(r'"([^"]+)"',re.search(r'^V\.'+key+r'=\{(.*?)\}',V2,re.M).group(1))
GONE={int(m.group(1)) for m in (re.match(r'LIEU_(\d+)_',n) for n in listed('hide')) if m}
CLEARED=set(listed('clear'))
NEW=[(0,725.7,160,160,1),(-96,725.7,44,44,1),(96,725.7,44,44,1),      # the great round hall and two of its towers
	(-231.1,679.3,170,56,0),(-105.4,478.4,150,52,0),(-105.4,524,110,44,0), # the academy, the hospital's two blocks
	(-423.2,566.4,182,182,1),(-96.1,299,28,16,0),                         # the stadium (25/12: 55 %, V.arena), the ramen stand
	(-555,91.4,160,120,2),(-725.7,196.8,30,22,0)]+[(-555+x,91.4+34*k,28,26,0) for k in (-1,1) for x in (-54,-18,18,54)]   # (25/12) Uchiha 40 south
GATES={33,34,35}                              # the wall's gates: rebuilt where they were, still drawn
plan,man,walls=load('konoha_plan.json'),load('manifest.json'),load('mesures.json')
def world(x,y): return x*K,-y*K+CZ

colours=[]
def colour(c):
    if c not in colours: colours.append(c)
    return colours.index(c)+1
mats={}
for p in man['parts']:
    if p['group'].startswith('maisons'): mats.setdefault(p['name'].split('__')[0],set()).add(p['mat'])
def axis(q):                                  # the house's own x in the world: its turn, clockwise on the map
    w,x,y,z=q
    return math.degrees(math.atan2(-2*(x*y+z*w),1-2*(y*y+z*z)))
roofs=[]
for h in man['houses']:
    if h['name'] in CLEARED: continue
    kinds=[m for m in mats.get(h['name'],()) if m in ROOF]
    x,z=h['c'][0],-h['c'][1]+CZ;w,d=h['size'][0],h['size'][1]
    # his round houses: the small square boxes (28.9 and 32.5 studs), under a cone
    roofs.append((round(x),round(z),round(w),round(d),round(axis(h['q']))%180,colour(ROOF[sorted(kinds)[0]] if kinds else DECK),1 if abs(w-d)<.1 and w<34 else 0))
roofs.sort(key=lambda r:r[1])

halls=[(round(x),round(-y+CZ),round(w),round(d),0,k) for x,y,w,d,k in NEW]
for w in walls:
    if w['n'] in GONE and w['n'] not in GATES: continue
    kind={'round':1,'hall':0,'walls':2}[w['kind']]
    halls.append((round(w['x']),round(w['z']),round(w['w']),round(w['d']),round(w['deg'])%180,kind))
halls.sort(key=lambda h:-(h[5]==2))           # the walled grounds first, what stands in them over them

def pieces(points,width):
    out=[]
    for a,b in zip(points,points[1:]):
        (ax,az),(bx,bz)=world(*a),world(*b);L=math.hypot(bx-ax,bz-az);n=max(1,math.ceil(L/PIECE))
        for i in range(n):
            u=(i+.5)/n;out.append((round(ax+(bx-ax)*u),round(az+(bz-az)*u),round(L/n+width*.36),round(width),round(math.degrees(math.atan2(bz-az,bx-ax)))%180))
    return out
streets,rings=[],[]
for r in sorted(plan['rues'],key=lambda r:r['sol']=='dallage'):
    paved=1 if r['sol']=='dallage' else 0;w=r['largeur']*K
    if 'cercle' in r:
        cx,cy,rad=r['cercle']
        if paved: x,z=world(cx,cy);rings.append((round(x),round(z),round(rad*K,1),round(w,1),paved))
        else:                                 # the round walk by the wall: in straight pieces, the river passes under them
            n=math.ceil(2*math.pi*rad*K/90);streets+=[p+(paved,) for i in range(n) for p in pieces([(cx+rad*math.cos(2*math.pi*(i+k)/n),cy+rad*math.sin(2*math.pi*(i+k)/n)) for k in (0,1)],w)]
    else: streets+=[p+(paved,) for p in pieces(r['points'],w)]
inside=[p for p in plan['riviere']['points']]
river=[p for p in pieces(inside,plan['riviere']['largeur']*K) if math.hypot(p[0],p[1]-CZ)<plan['rayon_mur']*K-10]
ponds=[(round(world(x,y)[0]),round(world(x,y)[1]),round(r*K)) for x,y,r in plan['eaux']]

def clumps(points,cell,base,grow):
    cells={}
    for x,z in points: cells.setdefault((math.floor(x/cell),math.floor(z/cell)),[]).append((x,z))
    return [(round(sum(a for a,_ in l)/len(l)),round(sum(b for _,b in l)/len(l)),round(base+grow*math.sqrt(len(l)))) for l in cells.values()]
TIDY=set(load('tidy.json')['drop'])          # (25/12, the ANIMATEUR's konoha_v4_tidy.py) the trees that went
trees=[(p['p'][0],-p['p'][1]+CZ) for i,p in enumerate(man['placements']) if p['t'].startswith('arbre') and i not in TIDY]
woods=clumps(trees,44,4,8)

def lines(l,per):
    return ',\n'.join('\t'+','.join('{'+','.join(map(str,r))+'}' for r in l[i:i+per]) for i in range(0,len(l),per))
out=os.path.join(SRC,'RoundMap.luau')
open(out,'w',encoding='utf-8').write(f"""-- GENERATED by assets/ui/generate_map_round.py. Do not edit by hand.
-- François's village v2 as plain shapes, for Client/MiniMap (world studs, turns in degrees):
-- R.Roofs {{x, z, width, depth, turn, colour, 1 = a round house}}, R.Colors the roofs' colours,
-- R.Halls his places {{x, z, width, depth, turn, 0 a building, 1 a round one, 2 a walled ground}},
-- R.Streets and R.River {{x, z, length, width, turn}} (a street: + 1 = paved), R.Rings the round
-- streets {{x, z, radius, width, 1 = paved}}, R.Ponds and R.Woods {{x, z, radius}}, R.Wall its radius.
local R={{}}
R.Wall={round(plan['rayon_mur']*K)}
R.Colors={{
{lines(colours,8)}
}}
R.Roofs={{
{lines(roofs,8)}
}}
R.Halls={{
{lines(halls,8)}
}}
R.Streets={{
{lines(streets,8)}
}}
R.Rings={{
{lines(rings,8)}
}}
R.River={{
{lines(river,8)}
}}
R.Ponds={{
{lines(ponds,12)}
}}
R.Woods={{
{lines(woods,12)}
}}
return R
""")
print(os.path.relpath(out,os.getcwd()),len(roofs),'roofs',len(halls),'halls',len(streets),'streets',len(rings),'rings',len(river),'river',len(ponds),'ponds',len(woods),'woods',os.path.getsize(out),'bytes')
