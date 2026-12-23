"""One Luau file -> a .rbxm with one ModuleScript."""
import struct,sys
def pack(name,src,out):
    st=lambda s:struct.pack('<I',len(s.encode()))+s.encode();chunk=lambda n,d:n+struct.pack('<III',0,len(d),0)+d
    def refs(a):
        d=[a[0]]+[a[i]-a[i-1] for i in range(1,len(a))];z=[((x<<1)^(x>>31))&0xffffffff for x in d];b=[struct.pack('>I',x) for x in z];return b''.join(bytes(q[k] for q in b) for k in range(4))
    o=b'<roblox!\x89\xff\r\n\x1a\n'+struct.pack('<HiI',0,1,1)+b'\0'*8
    o+=chunk(b'INST',struct.pack('<I',0)+st('ModuleScript')+b'\0'+struct.pack('<I',1)+refs([0]))+chunk(b'PROP',struct.pack('<I',0)+st('Name')+b'\x01'+st(name))+chunk(b'PROP',struct.pack('<I',0)+st('Source')+b'\x01'+st(src))
    o+=chunk(b'PRNT',b'\0'+struct.pack('<I',1)+refs([0])+refs([-1]))+chunk(b'END\0',b'</roblox>');open(out,'wb').write(o)
v=sys.argv[1];pack('NDCM_Hunt_'+v,open('hunt.luau').read(),f'/mnt/user-data/outputs/serie/percepteur/NDCM_Hunt_{v}.rbxm');print('ok',v)
