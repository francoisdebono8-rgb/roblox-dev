"""python3 export.py <sortie.rbxm> <nom> foret|village|... : the pieces, in Client/MeshKit's packed format, as ModuleScripts (a test place only: nothing of this is in the game)."""
import sys,base64,subprocess,os,json
from forme import *
SURF={'feuillage':('x',14),'feuillage_sombre':('x',14),'herbe':('x',12),'roche_falaise':('y',16),'terre_battue':('z',26),'bois_sombre':('y',9),'bois_miel':('y',9),'bois_clair':('y',9),'bois_laque':('y',9),'toit_planches':('z',9),
 'tuile_ardoise':('z',9),'tuile_brun_rouge':('z',9),'tuile_corail':('z',9),'tuile_ocre':('z',9),'tuile_orange':('z',9),'tuile_verte':('z',9),'tole_bleue':('z',12),'tole_turquoise':('z',12),'enduit_blanc':('y',18),'enduit_creme':('y',18),'enduit_rouge':('y',18),'enduit_gris':('y',18),'dallage':('x',11),'brique':('x',10)}
LISSE={'fumee','feuillage','feuillage_sombre','ecorce','herbe','terre_battue'}
TEINTE={'ecorce':(150,116,92)}
def paquet(nom,mat,V,C,F):
    lo,hi=V.min(0),V.max(0);o=(lo+hi)/2;h=np.maximum((hi-lo)/2,1e-3);q=np.clip(np.round(((V-o)/h+1)/2*65535),0,65535).astype('<u2');assert len(V)<65535,(nom,len(V))
    d=q.tobytes()+np.clip(np.round(C*255),0,255).astype(np.uint8).tobytes()+F.astype('<u2').tobytes();base=mat.split(':')[0]
    M={'uni':'SmoothPlastic','ecorce':'Wood','fumee':'SmoothPlastic'}.get(base,'SmoothPlastic');M=mat.split(':')[1] if ':' in mat else M
    ex=('' if (base in LISSE) else 'flat=true,')+('tex="%s",axis="%s",tile=%g,'%(base,*SURF[base]) if base in SURF else '')
    return '{name="%s",mat="%s",%sboth=%s,%so={%.4f,%.4f,%.4f},h={%.4f,%.4f,%.4f},n=%d,m=%d,d="%s"}'%(nom+'_'+base+('N' if ':' in mat else ''),M,ex,'true' if (base=='uni' and ':' not in mat) else 'false','alpha=.55,' if base=='fumee' else '',*o,*h,len(V),len(F),base64.b64encode(d).decode())
def sortir(p):
    out=[];n=0
    for mat,b in p.bm.items():
        bmesh.ops.triangulate(b,faces=b.faces[:]);L=b.loops.layers.color['c'];b.verts.ensure_lookup_table();base=mat.split(':')[0];key={};V=[];C=[];F=[];t=TEINTE.get(base)
        for f in b.faces:
            r=[]
            for l in f.loops:
                c=tuple(round(x,3) for x in l[L][:3]);k=(l.vert.index,c)
                if k not in key:key[k]=len(V);V.append(tuple(l.vert.co));C.append([c[i]*t[i]/255 for i in range(3)] if t else c)
                r.append(key[k])
            F.append(r)
            if len(F)>=18000:out.append(paquet(p.nom,mat,np.array(V),np.array(C),np.array(F)));n+=len(F);key={};V=[];C=[];F=[]
        if F:out.append(paquet(p.nom,mat,np.array(V),np.array(C),np.array(F)));n+=len(F)
        b.free()
    return out,n
def ecrire(P,dst,nom):
    mods=[[]];size=0;tot={}
    for p in P:
        o,n=sortir(p);tot[p.nom]=n
        for s in o:
            if size+len(s)>180000 and mods[-1]:mods.append([]);size=0
            mods[-1].append('{"%s",%s}'%(p.nom,s));size+=len(s)
    d='/tmp/mon/mods';os.makedirs(d,exist_ok=True)
    for f in os.listdir(d):os.remove(os.path.join(d,f))
    for i,m in enumerate(mods):open(f'{d}/{nom}_{i+1}.luau','w').write('return {'+',\n'.join(m)+'}')
    for q in sys.argv[4:]:open(f'{d}/{nom}_{os.path.basename(q)[:-5]}_POSE.luau','w').write('return function()\n'+open(q).read()+'\nend')
    open('/tmp/mon/rbxm.luau','w').write('''local fs=require("@lune/fs");local r=require("@lune/roblox");local f=r.Instance.new("Folder");f.Name="%s"
for _,n in fs.readDir("%s") do local m=r.Instance.new("ModuleScript");m.Name=string.gsub(n,"%%.luau$","");(m::any).Source=fs.readFile("%s/"..n);m.Parent=f end
fs.writeFile("%s",r.serializeModel({f}))'''%(nom,d,d,dst))
    print(subprocess.run(['lune','run','/tmp/mon/rbxm.luau'],capture_output=True,text=True));print(tot,sum(tot.values()),'tris',len(mods),'modules',os.path.getsize(dst)//1000,'k')
if __name__=='__main__':
    import importlib;m=importlib.import_module('pieces_'+sys.argv[3]);ecrire(m.pieces(),sys.argv[1],sys.argv[2])
