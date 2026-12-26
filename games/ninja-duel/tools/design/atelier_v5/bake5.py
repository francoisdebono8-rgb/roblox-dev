# The empty workshop as the camera of the game sees it (Client/Dressing LOOK), wide: put back on its own meshes by projection.
import sys
from scene5 import *
CAM5=((0,15.6,1.52),-1.0,31.5)
W,H,S=int(sys.argv[1]),int(sys.argv[2]),int(sys.argv[3])
wipe();S5=None
shell5();gate5();lintel();yard();z=chest();spools(z);tape((GX1+.02,-4.45,2.5));lamp((7.7,-3.6,FLOOR),.8);dais(4.18)
for o in bpy.data.objects:
    if PIECE.get(o.name)=="Dais": o.location.y=-2.95
sun5();cam((W,H),S,True,None,at=CAM5);bpy.context.scene.camera.data.dof.use_dof=False
bpy.context.scene.cycles.use_denoising=True
shot("r/bake.png");print("OK bake",flush=True)
