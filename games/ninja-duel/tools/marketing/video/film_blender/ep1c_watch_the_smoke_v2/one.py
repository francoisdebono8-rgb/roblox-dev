"""one.py scene version : stage + scene -> NDCM_V_<v>.rbxm (one module)"""
import sys,subprocess
sc,v=sys.argv[1:3];subprocess.check_call([sys.executable,'mk.py',sc,v]);a=sys.argv;sys.argv=['x','0'];t=open('/home/claude/cm/serie/j11/packlive.py').read();exec(t[:t.index("v=sys.argv[1]")]);v=a[2]
r=subprocess.run(['stylua','--check',f'all_{sc}.luau'],capture_output=True,text=True);bad=[l for l in (r.stdout+r.stderr).splitlines() if 'error' in l.lower() and 'Diff' not in l];print(bad[:3])
pack('NDCM_V_'+v,open(f'all_{sc}.luau').read(),f'/mnt/user-data/outputs/serie/percepteur/NDCM_V_{v}.rbxm');print('ok',v)
