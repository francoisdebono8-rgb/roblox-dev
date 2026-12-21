"""Packs model.pkl into a .rbxm: the loader (NDCM_TollMesh) and its data modules."""
import pickle,struct,base64,numpy as np
P=pickle.load(open('model.pkl','rb'));AO=np.load('rodeur_baked.npz');blob=b'';idx=[]
def normals(V,T):
    a,b,c=V[T[:,0]],V[T[:,1]],V[T[:,2]];f=np.cross(b-a,c-a);n=np.zeros_like(V)
    for i in range(3):np.add.at(n,T[:,i],f)
    n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-12)
    # seams of the closed shapes: points at the same place that look the same way share a normal
    k=np.round(V*2000).astype(int);_,inv=np.unique(k,axis=0,return_inverse=True);inv=inv.ravel();s=np.zeros((inv.max()+1,3));np.add.at(s,inv,n);s/=np.maximum(np.linalg.norm(s,axis=1,keepdims=True),1e-12)
    s=s[inv];ok=(s*n).sum(1)>.6;n[ok]=s[ok];return n
MAT={}
for (name,on),(V,C,T) in P.items():
    N=normals(V,T);ao=AO[name];assert len(ao)==len(V),name;cel=np.clip((ao-.42)/.16,0,1);C=C*(.60+.40*cel*cel*(3-2*cel))[:,None]*(.86+.14*ao)[:,None] if name!='Face' else C   # the hollows' shadows baked by Blender
    # one EditableMesh takes 20000 triangles: longer pieces go in slices, normals kept
    for q in range(0,len(T),19000):
        t=T[q:q+19000];u,inv=np.unique(t,return_inverse=True);t=inv.reshape(-1,3);v=V[u];lo,hi=v.min(0),v.max(0);c=(lo+hi)/2;h=np.maximum((hi-lo)/2,1e-4)
        assert len(v)<65536
        b=np.round(((v-c)/h+1)/2*65535).clip(0,65535).astype('<u2').tobytes()+np.round(C[u]).clip(0,255).astype('u1').tobytes()+np.round(N[u]*127).astype('i1').tobytes()+t.astype('<u2').tobytes()
        idx.append((name,on,c,h,len(v),len(t),len(blob),MAT.get(name,'SmoothPlastic')));blob+=b
b64=base64.b64encode(blob).decode();CH=180000;ch=[b64[i:i+CH] for i in range(0,len(b64),CH)]
rows=',\n'.join('\t{name="%s",on="%s",c=Vector3.new(%.5f,%.5f,%.5f),h=Vector3.new(%.5f,%.5f,%.5f),n=%d,m=%d,at=%d,mat="%s"}'%(n,o,*c,*h,a,b,at,m) for n,o,c,h,a,b,at,m in idx)
loader='''-- The Tollkeeper (the clip's original villain), his purse and its coin: meshes
-- modelled by tools/blender/rodeur_model.py, in Blender. An original character:
-- one mesh per bone, each in the frame of its own joint (M.Bones).
-- load() builds them once on this client (yields); parts(name) gives the templates.
local AS=game:GetService("AssetService")
local M={ready=false,log={},T={}}
M.Index={
'''+rows+'''
}
M.Bones={{"LowerTorso",false,Vector3.new(0.0000,3.0500,0.0000)},{"UpperTorso","LowerTorso",Vector3.new(0.0000,0.2000,0.0000)},{"Head","UpperTorso",Vector3.new(0.0000,1.5000,-0.0200)},{"LeftUpperArm","UpperTorso",Vector3.new(-0.6500,1.2350,0.0000)},{"LeftLowerArm","LeftUpperArm",Vector3.new(-0.0200,-1.0000,0.0000)},{"LeftHand","LeftLowerArm",Vector3.new(0.0000,-0.9200,0.0000)},{"LeftUpperLeg","LowerTorso",Vector3.new(-0.2700,-0.0800,0.0000)},{"LeftLowerLeg","LeftUpperLeg",Vector3.new(0.0000,-1.3000,0.0000)},{"LeftFoot","LeftLowerLeg",Vector3.new(0.0000,-1.2800,0.0000)},{"RightUpperArm","UpperTorso",Vector3.new(0.6500,1.2350,0.0000)},{"RightLowerArm","RightUpperArm",Vector3.new(0.0200,-1.0000,0.0000)},{"RightHand","RightLowerArm",Vector3.new(0.0000,-0.9200,0.0000)},{"RightUpperLeg","LowerTorso",Vector3.new(0.2700,-0.0800,0.0000)},{"RightLowerLeg","RightUpperLeg",Vector3.new(0.0000,-1.3000,0.0000)},{"RightFoot","RightLowerLeg",Vector3.new(0.0000,-1.2800,0.0000)}}
local B64={} do local a="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/" for i=1,64 do B64[string.byte(a,i)]=i-1 end end
local function decode()
	local out,o=buffer.create('''+str(len(blob))+'''),0
	local size=buffer.len(out)
	for k=1,'''+str(len(ch))+''' do
		local s=require(script:WaitForChild(string.format("D%02d",k)))
		for i=1,#s,4 do
			local a,b,c,d=string.byte(s,i,i+3)
			local x=bit32.bor(bit32.lshift(B64[a] or 0,18),bit32.lshift(B64[b] or 0,12),bit32.lshift(B64[c] or 0,6),B64[d] or 0)
			if o<size then buffer.writeu8(out,o,bit32.rshift(x,16)) end
			if o+1<size then buffer.writeu8(out,o+1,bit32.band(bit32.rshift(x,8),255)) end
			if o+2<size then buffer.writeu8(out,o+2,bit32.band(x,255)) end
			o+=3
		end
		task.wait()
	end
	return out
end
local function make(raw,s)
	local em for _=1,8 do local ok,e=pcall(function() return AS:CreateEditableMesh({}) end) if ok and e then em=e break end task.wait(0.6) end
	if not em then error("EditableMesh refused "..s.name) end
	local n,at=s.n,s.at
	local v,c,q=table.create(n),table.create(n),table.create(n)
	local pc,pn,pt=at+n*6,at+n*9,at+n*12
	for i=0,n-1 do
		v[i]=em:AddVertex(Vector3.new((buffer.readu16(raw,at+i*6)/65535*2-1)*s.h.X,(buffer.readu16(raw,at+i*6+2)/65535*2-1)*s.h.Y,(buffer.readu16(raw,at+i*6+4)/65535*2-1)*s.h.Z))
		c[i]=em:AddColor(Color3.fromRGB(buffer.readu8(raw,pc+i*3),buffer.readu8(raw,pc+i*3+1),buffer.readu8(raw,pc+i*3+2)),1)
		local w=Vector3.new(buffer.readi8(raw,pn+i*3),buffer.readi8(raw,pn+i*3+1),buffer.readi8(raw,pn+i*3+2))
		q[i]=em:AddNormal(w.Magnitude>0 and w.Unit or Vector3.yAxis)
	end
	for k=0,s.m-1 do
		local a,b,d=buffer.readu16(raw,pt+k*6),buffer.readu16(raw,pt+k*6+2),buffer.readu16(raw,pt+k*6+4)
		local ok,f=pcall(function() return em:AddTriangle(v[a],v[b],v[d]) end)
		if ok and f then em:SetFaceColors(f,{c[a],c[b],c[d]}) em:SetFaceNormals(f,{q[a],q[b],q[d]}) end
	end
	local p
	local ok,r,content=pcall(function() return AS:CreateDataModelContentAsync(Content.fromObject(em)) end)
	if ok and r==Enum.CreateContentResult.Success and content then p=AS:CreateMeshPartAsync(content) em:Destroy() else p=AS:CreateMeshPartAsync(Content.fromObject(em)) table.insert(M.log,"live "..s.name) end
	p.Name,p.Color,p.Material,p.Size=s.name,Color3.new(1,1,1),Enum.Material[s.mat],s.h*2
	p.Anchored,p.CanCollide,p.CanQuery,p.CanTouch,p.Massless=true,false,false,false,true
	return p
end
function M.load()
	if M.ready then return "ready" end
	local raw=decode()
	for i,s in M.Index do
		local ok,p=pcall(make,raw,s)
		if ok then M.T[i]=p else table.insert(M.log,tostring(p)) end
		task.wait()
	end
	M.ready=true
	return string.format("%d/%d %s",#M.T,#M.Index,table.concat(M.log,", "))
end
function M.each(fn) for i,s in M.Index do if M.T[i] then fn(s,M.T[i]) end end end
return M
'''
src=[('NDCM_TollMesh',loader)]+[('D%02d'%(i+1),'return "%s"'%c) for i,c in enumerate(ch)]
def chunk(n,d): return n+struct.pack('<III',0,len(d),0)+d
def st(s): s=s.encode();return struct.pack('<I',len(s))+s
def refs(a):
    d=[a[0]]+[a[i]-a[i-1] for i in range(1,len(a))];z=[((x<<1)^(x>>31))&0xffffffff for x in d];b=[struct.pack('>I',x) for x in z];return b''.join(bytes(q[k] for q in b) for k in range(4))
import glob,os
roots=[len(src)+i for i,_ in enumerate(sorted(glob.glob('mods/*.luau')))];src+=[(os.path.basename(f)[:-5],open(f).read()) for f in sorted(glob.glob('mods/*.luau'))]   # the whole scene in one file
n=len(src);ids=list(range(n))
o=b'<roblox!\x89\xff\r\n\x1a\n'+struct.pack('<HiI',0,1,n)+b'\0'*8
o+=chunk(b'INST',struct.pack('<I',0)+st('ModuleScript')+b'\0'+struct.pack('<I',n)+refs(ids))
o+=chunk(b'PROP',struct.pack('<I',0)+st('Name')+b'\x01'+b''.join(st(a) for a,_ in src))+chunk(b'PROP',struct.pack('<I',0)+st('Source')+b'\x01'+b''.join(st(b) for _,b in src))
o+=chunk(b'PRNT',b'\0'+struct.pack('<I',n)+refs(ids)+refs([-1]+[-1 if i in roots else 0 for i in range(1,n)]))+chunk(b'END\0',b'</roblox>')
open('NDCM_TOLL_ROVER.rbxm','wb').write(o);open('NDCM_TollMesh.luau','w').write(loader);print(len(o),n,len(idx),len(loader))
