from film import *
for a in(me,foe):
    P=[np.array([c for r,c in a.parts(t)]) for t in np.arange(0,END,1/60)];P=np.array(P);v=np.linalg.norm(np.diff(P,axis=0),axis=2)*60;ac=np.linalg.norm(np.diff(P,2,axis=0),axis=2)*60
    print(a.who,'fastest',[(round(i/60,2),B[j][4],int(v[i,j])) for i,j in sorted({(int(i),int(v[i].argmax())) for i in np.argsort(-v.max(1))[:14]})])
    k=[(round(i/60+1/60,2),B[int(ac[i].argmax())][4],int(ac[i].max())) for i in range(len(ac)) if ac[i].max()>34];print('  jolts',k)
    F=[]                                                               # feet that slide on the ground
    for i in range(len(P)-1):
        for j in(13,14):
            if P[i,j,1]<.34 and P[i+1,j,1]<.34 and v[i,j]>7:F.append((round(i/60,2),B[j][4],int(v[i,j])))
    print('  slides',F);print('  under the floor',[(round(i/60,2),B[int(P[i,:,1].argmin())][4],round(P[i,:,1].min(),2)) for i in range(len(P)) if P[i,:,1].min()<.02][:30])
