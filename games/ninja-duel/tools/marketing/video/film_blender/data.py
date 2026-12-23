import sys;v=sys.argv[1];t=open('/home/claude/cm/serie/j11/packlive.py').read();exec(t[:t.index("v=sys.argv[1]")]);s=open('fight_data.luau').read()
n='NDCM_Ep1Data'+v;pack(n,s,f'/mnt/user-data/outputs/serie/percepteur/{n}.rbxm');print('ok',n)
