"""The ranking numbers, in our titles' letters: solid digits and a # with an ink plate
behind, cut by one blade stroke. Run inside Blender; writes num_raw.npz for the packer."""
import bpy,bmesh,os,numpy as np
bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene
font=bpy.data.fonts.load(os.path.join(HERE,'titles_font_black.ttf'));out={}
def glyph(ch,extrude,offset,bevel,cut=False):
    c=bpy.data.curves.new('g','FONT');c.body=ch;c.font=font;c.size=2.2;c.extrude=extrude;c.offset=offset;c.bevel_depth=bevel;c.resolution_u=6
    try:c.variation=None
    except Exception:pass
    o=bpy.data.objects.new('g',c);sc.collection.objects.link(o);bpy.context.view_layer.update();e=o.evaluated_get(bpy.context.evaluated_depsgraph_get());m=e.to_mesh();m.calc_loop_triangles()
    w=float(o.dimensions.x);h=max(x.co.y for x in m.vertices);V_,T_=[],[]
    for part in ((1,-1) if cut else (0,)):                       # one blade stroke: the top half slides along it
        b=bmesh.new();b.from_mesh(m)
        if part:
            n=(-.16,1.,0.);bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],plane_co=(w/2,h*.50+part*.028,0),plane_no=n,clear_inner=part>0,clear_outer=part<0)
        bmesh.ops.triangulate(b,faces=b.faces[:]);b.verts.index_update();k=sum(len(x) for x in V_);V_.append(np.array([[q.co.x+(.085 if part>0 else 0),q.co.y+(.014 if part>0 else 0),q.co.z] for q in b.verts]).reshape(-1,3));T_.append(np.array([[q.index for q in f.verts] for f in b.faces]).reshape(-1,3)+k);b.free()
    v,t=np.vstack(V_),np.vstack(T_);e.to_mesh_clear();bpy.data.objects.remove(o);return v,t,w
names=[]
for ch in '0123456789#':
    v,t,w=glyph(ch,.13,0.,.014,True);p,q,_=glyph(ch,.09,.075,.0);k='H' if ch=='#' else ch
    out['v'+k],out['t'+k],out['p'+k],out['q'+k],out['w'+k]=v,t,p,q,np.array([w]);names.append((ch,len(v),len(p),round(w,2)))
np.savez_compressed(os.path.join(HERE,'num_raw.npz'),**out);result={'glyphs':names}
