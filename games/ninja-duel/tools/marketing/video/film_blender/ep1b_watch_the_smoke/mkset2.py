"""his village around the fight's place on the north avenue, turned so that the street runs along +x and the place is at x=100"""
import bpy,os,math,sys
from mathutils import Matrix,Vector
SG=float(sys.argv[2]) if len(sys.argv)>2 else 1.
PL=(0.,float(sys.argv[1]) if len(sys.argv)>1 else 330.)
bpy.ops.wm.open_mainfile(filepath=os.path.abspath('village.blend'));sc=bpy.context.scene
T=Matrix.Translation((100,0,0))@Matrix.Rotation(math.pi/2*SG,4,'Z')@Matrix.Translation((-PL[0],-PL[1],0))
dg=bpy.context.evaluated_depsgraph_get()
for o in list(sc.objects):
    if o.type not in('MESH','CURVE'):bpy.data.objects.remove(o);continue
    m=o.matrix_world.copy();o.parent=None;o.matrix_world=T@m
bpy.context.view_layer.update();k=0
for o in list(sc.objects):
    b=[o.matrix_world@Vector(c) for c in o.bound_box];lo=[min(v[i] for v in b) for i in range(2)];hi=[max(v[i] for v in b) for i in range(2)];d=math.hypot(max(lo[0]-100,0,100-hi[0]),max(lo[1],0,-hi[1]))
    if d>520:bpy.data.objects.remove(o);k+=1
bpy.data.orphans_purge(do_recursive=True)
near=sorted(((round((o.matrix_world@Vector(o.bound_box[0])).x),round(o.matrix_world.translation.y),o.name,[round(v) for v in o.dimensions]) for o in sc.objects if 'maison' in o.name.lower() or 'mais' in (o.users_collection[0].name if o.users_collection else '')),key=lambda a:abs(a[0]-100)+abs(a[1]))[:16]
print('dropped',k,'kept',len(sc.objects));[print(n) for n in near]
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('street.blend'),compress=True)
