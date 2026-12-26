# (21/12, ANIMATEUR, TENUE-001, François 20/12 23 h 53: « ce qui compte le plus
# est le rendu texturel des habits sans trop en faire ») The textures of a
# layered garment: a colour map, a normal map (OpenGL, tangent space: Roblox
# reads only that) and a roughness map, for a SurfaceAppearance.
#
# What the studied references do (stylised game clothing: 80.lv breakdowns,
# Roblox's own layered clothing): a fabric that reads as fabric up close (a
# fine weave in the normal map), few folds and in the right places (a fitted
# garment folds little and thin: elbows, the waist above the belt, knees,
# ankles), seams and stitching where two pieces meet, soft shadow in the
# hollows (ambient occlusion, baked), flat colour kept (the anime read):
# nothing painted that fights the game's light.
#
# How, with no painting by hand: the low garment is unwrapped; every texel is
# rasterised back to its 3D point and normal on the template body; the
# garment's own spec says what is where (zones = flat colours, seams = signed
# distances to a line, folds = height bumps); the height is turned into the
# normal map in texture space; Cycles bakes the ambient occlusion.
import bpy, math, os
import numpy as np

SIZE=1024

def unwrap(ob,margin=.012):
	bpy.ops.object.select_all(action='DESELECT')
	ob.select_set(True); bpy.context.view_layer.objects.active=ob
	bpy.ops.object.mode_set(mode='EDIT')
	bpy.ops.mesh.select_all(action='SELECT')
	bpy.ops.uv.smart_project(angle_limit=math.radians(58),island_margin=margin,area_weight=0.0,scale_to_bounds=False)
	try: bpy.ops.uv.pack_islands(rotate=True,margin=margin)
	except Exception: pass
	bpy.ops.object.mode_set(mode='OBJECT')

def raster(ob,size=SIZE):
	"""Per texel: filled, the 3D point and the smooth normal (template space),
	and the island id. Arrays (size,size,...), row 0 = v 0 (Blender's order)."""
	me=ob.data; me.calc_loop_triangles()
	mw=np.array(ob.matrix_world)
	uv=me.uv_layers.active.data
	nv=len(me.vertices)
	co=np.empty(nv*3); me.vertices.foreach_get("co",co); co=co.reshape(-1,3)
	co=co@mw[:3,:3].T+mw[:3,3]
	# smooth normals per vertex (the shading the game draws)
	vn=np.empty(nv*3); me.vertices.foreach_get("normal",vn); vn=vn.reshape(-1,3)
	vn=vn@mw[:3,:3].T; vn/=np.linalg.norm(vn,axis=1,keepdims=True)+1e-9
	P=np.zeros((size,size,3),np.float32); N=np.zeros((size,size,3),np.float32)
	F=np.zeros((size,size),bool)
	for t in me.loop_triangles:
		uvs=np.array([uv[l].uv for l in t.loops])*size
		vi=list(t.vertices)
		x0,y0=np.floor(uvs.min(0)).astype(int); x1,y1=np.ceil(uvs.max(0)).astype(int)
		x0=max(x0,0);y0=max(y0,0);x1=min(x1,size-1);y1=min(y1,size-1)
		if x1<x0 or y1<y0: continue
		xs,ys=np.meshgrid(np.arange(x0,x1+1)+.5,np.arange(y0,y1+1)+.5)
		a,b,c=uvs
		den=(b[1]-c[1])*(a[0]-c[0])+(c[0]-b[0])*(a[1]-c[1])
		if abs(den)<1e-12: continue
		w0=((b[1]-c[1])*(xs-c[0])+(c[0]-b[0])*(ys-c[1]))/den
		w1=((c[1]-a[1])*(xs-c[0])+(a[0]-c[0])*(ys-c[1]))/den
		w2=1-w0-w1
		m=(w0>=-1e-4)&(w1>=-1e-4)&(w2>=-1e-4)
		if not m.any(): continue
		yy,xx=np.nonzero(m); yy+=y0; xx+=x0
		W=np.stack([w0[m],w1[m],w2[m]],1)
		P[yy,xx]=W@co[vi]
		n=W@vn[vi]; N[yy,xx]=n/(np.linalg.norm(n,axis=1,keepdims=True)+1e-9)
		F[yy,xx]=True
	return F,P,N

def texel_per_stud(ob,size=SIZE):
	me=ob.data; me.calc_loop_triangles(); uv=me.uv_layers.active.data
	A3=0;A2=0
	for t in me.loop_triangles:
		p=[ob.matrix_world@me.vertices[v].co for v in t.vertices]
		A3+=((p[1]-p[0]).cross(p[2]-p[0])).length/2
		u=[uv[l].uv for l in t.loops]
		A2+=abs((u[1][0]-u[0][0])*(u[2][1]-u[0][1])-(u[2][0]-u[0][0])*(u[1][1]-u[0][1]))/2
	return math.sqrt(A2*size*size/max(A3,1e-9))

def bake_ao(ob,path,size=SIZE,samples=24,spec_keep=None):
	scn=bpy.context.scene
	scn.render.engine='CYCLES'
	try: scn.cycles.device='CPU'
	except Exception: pass
	scn.cycles.samples=samples
	img=bpy.data.images.new(os.path.basename(path),size,size,alpha=False,float_buffer=False)
	mat=bpy.data.materials.new(ob.name+"_bake"); mat.use_nodes=True
	nt=mat.node_tree; tn=nt.nodes.new("ShaderNodeTexImage"); tn.image=img
	nt.nodes.active=tn
	old=list(ob.data.materials)
	ob.data.materials.clear(); ob.data.materials.append(mat)
	bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active=ob
	# the bake sees only what renders: the garment, alone (its own hollows)
	hidden=[]
	keep=set(spec_keep or [])
	for o in scn.objects:
		if o is not ob and o.name not in keep and not o.hide_render: o.hide_render=True; hidden.append(o)
	shown=[]
	for nm in keep:
		o=scn.objects.get(nm)
		if o and o.hide_render: o.hide_render=False; shown.append(o)
	scn.render.bake.margin=8
	bpy.ops.object.bake(type='AO')
	for o in hidden: o.hide_render=False
	for o in shown: o.hide_render=True
	ob.data.materials.clear()
	for m in old: ob.data.materials.append(m)
	a=np.empty(size*size*4,np.float32); img.pixels.foreach_get(a)
	return a.reshape(size,size,4)[:,:,0]

def dilate(img,F,steps=10):
	img=img.copy(); F=F.copy()
	for _ in range(steps):
		acc=np.zeros_like(img); cnt=np.zeros(F.shape,np.float32)
		for dy,dx in ((1,0),(-1,0),(0,1),(0,-1),(1,1),(1,-1),(-1,1),(-1,-1)):
			sF=np.roll(np.roll(F,dy,0),dx,1); sI=np.roll(np.roll(img,dy,0),dx,1)
			acc[sF]+=sI[sF] if img.ndim==2 else 0
			if img.ndim==3: acc[sF]+=sI[sF]
			cnt+=sF
		new=(~F)&(cnt>0)
		if img.ndim==2: img[new]=acc[new]/cnt[new]
		else: img[new]=acc[new]/cnt[new][:,None]
		F=F|new
	return img

def save(arr,path,channels=3):
	size=arr.shape[0]
	img=bpy.data.images.new(os.path.basename(path),size,size,alpha=False)
	if arr.ndim==2: rgba=np.dstack([arr,arr,arr,np.ones_like(arr)])
	else: rgba=np.dstack([arr[:,:,:3],np.ones(arr.shape[:2],np.float32)])
	img.pixels.foreach_set(np.clip(rgba,0,1).astype(np.float32).ravel())
	img.filepath_raw=path; img.file_format='PNG'; img.save()
	return path

def srgb_to_lin(c): c=np.asarray(c,np.float32)/255; return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)

def make(ob,spec,out,name,size=SIZE,arm=None):
	"""spec: zones(P,N)->int array, colors=[rgb…], rough=[…], seams=[(d(P,N),s(P,N),side,mask)],
	folds(P,N)->height (studs). Writes <name>_color/_normal/_rough.png; returns paths."""
	unwrap(ob)
	F,P,N=raster(ob,size)
	tps=texel_per_stud(ob,size)
	idx=np.nonzero(F); p=P[idx]; n=N[idx]
	zone=spec["zones"](p,n)
	cols=np.array([np.asarray(c,np.float32)/255 for c in spec["colors"]])
	col=cols[zone]
	rough=np.array(spec.get("rough",[.9]*len(cols)),np.float32)[zone]
	h=np.zeros(len(p),np.float32)
	# the weave: a fine, even crosshatch in world space (same scale everywhere)
	wv=spec.get("weave",.014)    # thread spacing, studs
	g=(np.sin(2*np.pi*(p[:,0]+p[:,2]*.7)/wv)*np.sin(2*np.pi*(p[:,1]-p[:,2]*.7+p[:,0]*.3)/wv))
	h+=.00035*g
	shade=np.ones(len(p),np.float32)
	stitch=np.zeros(len(p),np.float32)
	for d_fn,s_fn,side,mask_fn,thread in spec.get("seams",[]):
		d=d_fn(p,n); s=s_fn(p,n); m=mask_fn(p,n)
		# the seam: a thin groove and its shadow
		gr=np.exp(-(d/.006)**2)*m
		h-=.004*gr; shade*=1-.28*gr
		# the stitching: dashes 2 cm inside the trim
		on=np.exp(-((d-side*.02)/.0032)**2)*(np.sin(2*np.pi*s/.03)>0.15)*m
		stitch=np.maximum(stitch,on)
		h+=.0012*on
	if "folds" in spec: h+=spec["folds"](p,n)
	# colour: flat zone colour, a whisper of low-frequency variation, seams,
	# stitches in thread colour, then the baked occlusion
	lowf=spec.get("lowf",1)*.035*np.sin(p[:,0]*7.3+p[:,1]*3.1)*np.sin(p[:,1]*5.7-p[:,2]*4.3)
	col=col*(1+lowf)[:,None]*shade[:,None]
	thread=np.asarray(spec.get("thread",(70,60,50)),np.float32)/255
	sk=.85*spec.get("stitch",1)
	col=col*(1-stitch[:,None]*sk)+thread[None,:]*stitch[:,None]*sk
	# folds darken a little in their valleys (the eye reads the fold from both maps)
	if "folds" in spec:
		fh=spec["folds"](p,n); col=col*(1+np.clip(fh,-.01,.01)[:,None]*3)
	# images
	C=np.zeros((size,size,3),np.float32); C[idx]=col
	H=np.zeros((size,size),np.float32); H[idx]=h
	R=np.zeros((size,size),np.float32); R[idx]=rough
	ao=bake_ao(ob,os.path.join(out,name+"_ao.png"),size,spec_keep=spec.get("ao_with",["std_cage_deformable"]))
	aoK=spec.get("ao",.55)
	C*= (1-aoK*(1-np.clip(ao,0,1)))[:,:,None]
	# height -> tangent-space normal (OpenGL: +x = +u, +y = +v)
	Hd=dilate(H,F,3)
	gx=(np.roll(Hd,-1,1)-np.roll(Hd,1,1))*.5*tps
	gy=(np.roll(Hd,-1,0)-np.roll(Hd,1,0))*.5*tps
	Fn=F&np.roll(F,1,1)&np.roll(F,-1,1)&np.roll(F,1,0)&np.roll(F,-1,0)
	gx[~Fn]=0; gy[~Fn]=0
	k=spec.get("normal_strength",1.0)
	nx=-gx*k; ny=-gy*k; nz=np.ones_like(nx)
	l=np.sqrt(nx*nx+ny*ny+nz*nz); NM=np.dstack([nx/l*.5+.5,ny/l*.5+.5,nz/l*.5+.5])
	# colour maps are stored as sRGB bytes: the numbers above are already sRGB
	C=dilate(C,F,12); NM=dilate(NM,F,12); R=dilate(R,F,12)
	paths={"color":save(C,os.path.join(out,name+"_color.png")),
		"normal":save(NM,os.path.join(out,name+"_normal.png")),
		"rough":save(R,os.path.join(out,name+"_rough.png"))}
	paths["texel_per_stud"]=round(tps,1)
	paths["filled"]=float(F.mean())
	return paths
