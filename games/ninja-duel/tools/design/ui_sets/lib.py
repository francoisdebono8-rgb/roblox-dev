import sys,time,math,os;HERE=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,HERE);os.chdir(HERE);os.makedirs(os.path.join(HERE,'out'),exist_ok=True)
import bpy,numpy as np
bpy.ops.wm.read_factory_settings(use_empty=True)
import pz;from pz import samp,fk,matq,yawR,qrot,qm,qmat,IX,mirror,CL
from stage import *
import stage
BODY=dict(np.load('body.npz'))
def look(P,sundir,sky,energy=3.4):
    materials(P);S=np.array(sundir,float);S/=np.linalg.norm(S)
    w=bpy.data.worlds.new('W');bpy.context.scene.world=w;w.use_nodes=True;t=w.node_tree;t.nodes.clear();N=lambda k,**a:mk(t,k,a);L=t.links.new
    g=N('ShaderNodeTexCoord');s=N('ShaderNodeSeparateXYZ');L(g.outputs['Generated'],s.inputs[0]);r=N('ShaderNodeValToRGB');L(s.outputs[2],r.inputs[0]);e=r.color_ramp.elements
    e[0].position=0;e[0].color=(*lin(sky[0][1]),1);e[1].position=1;e[1].color=(*lin(sky[-1][1]),1)
    for p,c in sky[1:-1]:q=e.new(p);q.color=(*lin(c),1)
    mp=N('ShaderNodeMapping');mp.inputs['Scale'].default_value=(1.6,1.6,9);L(g.outputs['Generated'],mp.inputs[0]);no=N('ShaderNodeTexNoise');no.inputs['Scale'].default_value=1.7;no.inputs['Detail'].default_value=3;L(mp.outputs[0],no.inputs[0]);r3=N('ShaderNodeValToRGB');L(no.outputs[0],r3.inputs[0]);e=r3.color_ramp.elements;e[0].position=.56;e[0].color=(0,0,0,1);e[1].position=.60;e[1].color=(.7,.7,.7,1)
    b=N('ShaderNodeMix',data_type='RGBA');L(r3.outputs[0],b.inputs[0]);L(r.outputs[0],b.inputs[6]);b.inputs[7].default_value=(*lin((255,244,220)),1)
    bg=N('ShaderNodeBackground');L(b.outputs[2],bg.inputs[0]);bk=N('ShaderNodeBackground');bk.inputs[0].default_value=(.34,.34,.42,1);bk.inputs[1].default_value=.10
    lp=N('ShaderNodeLightPath');ms=N('ShaderNodeMixShader');L(lp.outputs['Is Camera Ray'],ms.inputs[0]);L(bk.outputs[0],ms.inputs[1]);L(bg.outputs[0],ms.inputs[2]);o=N('ShaderNodeOutputWorld');L(ms.outputs[0],o.inputs[0])
    l=bpy.data.lights.new('Sun','SUN');l.energy=energy;l.angle=.004;l.shadow_maximum_resolution=.0005;l.shadow_filter_radius=2.;o=bpy.data.objects.new('Sun',l);bpy.context.scene.collection.objects.link(o);o.rotation_euler=Vector(M@S).to_track_quat('Z','Y').to_euler()
def put(n,name,t,at,yaw,mir=False,y=0,head=None,face=None,extra=None,ground=True):
    """a clip's pose at a place; head: turns added to the neck; stands on the floor"""
    q,p=samp(name,t)
    if mir:q,p=mirror(q,p)
    q=q.copy()
    for j,a in (extra or {}).items():q[IX[j]]=qm(q[IX[j]],qrot(*a))
    if head:q[IX['Neck']]=qrot(*head)
    P=np.array([at[0],3,at[1]],float);pt=fk(yawR(yaw),P,q,p)
    if ground:
        lo=min((c[1]+(pz.CN*np.array(pz.B[k][5])@r.T)[:,1].min()) for k,(r,c) in enumerate(pt));pt=[(r,c+np.array([0,y-lo,0])) for r,c in pt]
    n.pose([matq(r) for r,c in pt],[c for r,c in pt]);n.pt=pt;n.face(face or dict(eye=1,mouth=.4));return pt
def tails_of(n,wind=(1,0,.4),L_=2.0,c=None):
    """the band's two ends, still, in a light wind"""
    r,c_=n.pt[2];out=[]
    for sg in(-1,1):
        o=c_+r@np.array([.10*sg,.40,1.0]);s=np.linspace(0,L_,9);d=r@np.array([.25*sg,-.2,.9]);w=np.array(wind,float);P=o+np.outer(np.minimum(s,.5),d)+np.outer(np.maximum(0,s-.4),w*.8)+np.array([[0,-.35*x*x*.5+.10*math.sin(3*x+sg),0] for x in s]);v,f=tube(P,np.linspace(.12,.17,9),6,.28);out.append((v,[q for q in f],c or BLUE))
    return mesh('tails',*join(out),bpy.data.materials['Toon'],None,True,.028)
def solid(name,L,ink=.04,mat='Toon',smooth=False):return mesh(name,*join(L),bpy.data.materials[mat],None,smooth,ink)
def bx(lo,hi,c,b=.05):v,f=rbox(np.minimum(lo,hi),np.maximum(lo,hi),b);return v,f,c
def quad(p,c):return np.array(p,float),[(0,1,2,3)],c
def yawed(L,at,deg):
    R=yawR(deg);return [(np.asarray(v)@R.T+np.array([at[0],at[1] if len(at)>2 else 0,at[-1]]),f,c) for v,f,c in L]
TILE=dict(n=9,step=.55,k=5)
def roof(x0,x1,z0,z1,y,h,over,c,c2,flat=False):
    """a tiled roof, gently curved, with its ridge and its rows of tiles"""
    L=[];n=TILE['n'];xm=(z0+z1)/2;rows=int((x1-x0+2*over)/TILE['step'])
    for sd in(-1,1):
        zs=[xm+sd*((z1-z0)/2+over)*u for u in np.linspace(0,1,n)];ys=[y+h*((1-u)**1.35)+.20*u**6 for u in np.linspace(0,1,n)]
        for k in range(n-1):
            a=[(x0-over,ys[k],zs[k]),(x1+over,ys[k],zs[k]),(x1+over,ys[k+1],zs[k+1]),(x0-over,ys[k+1],zs[k+1])];v=np.array(a);v2=v-np.array([0,.22,0]);L.append((np.r_[v,v2],[(0,1,2,3) if sd>0 else (3,2,1,0),(7,6,5,4) if sd>0 else (4,5,6,7),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)],c))
        for i in range(rows+1):
            x=x0-over+TILE['step']*i;P=np.array([[x,ys[k]+.04,zs[k]] for k in range(n)]);v,f=tube(P,[.10]*n,TILE['k'],.8,(1,0,0));L.append((v,f,c2))
    L.append(bx((x0-over-.1,y+h-.05,xm-.24),(x1+over+.1,y+h+.36,xm+.24),c2,.08));return L
def house(w,d,h,wall,wood,rf,rf2,floors=1,door=True,seed=0,win=(60,72,96),glow=False):
    """a timber house on the street, its front on -z ; from 0 to w along x"""
    r=np.random.RandomState(seed);L=[bx((0,0,0),(w,h*floors,d),wall,.06),bx((-.1,0,-.12),(w+.1,1.0,d),wood,.06)]
    for f in range(floors):
        y=h*f
        for x in np.linspace(0,w,max(2,int(w/3.4))+1):L.append(bx((x-.17,y,-.17),(x+.17,y+h,.1),wood,.04))
        L.append(bx((-.15,y+h-.34,-.2),(w+.15,y+h,.1),wood,.04))
        n=max(1,int(w/3.4))
        for i in range(n):
            a=w*i/n+.55;b=w*(i+1)/n-.55
            if f==0 and door and i==n//2:
                L.append(bx((a,0,-.10),(b,3.3,.05),tuple(int(q*.8) for q in wood)));continue
            y0,y1=y+1.7,y+h-.9;L.append(bx((a-.14,y0-.14,-.22),(b+.14,y1+.14,.0),wood,.03));L.append(bx((a,y0,-.28),(b,y1,-.1),(255,214,140) if glow and r.uniform()<.6 else win,.02))
            for g in np.linspace(a,b,4)[1:-1]:L.append(bx((g-.05,y0,-.34),(g+.05,y1,-.2),wood,.01))
            L.append(bx((a,(y0+y1)/2-.05,-.34),(b,(y0+y1)/2+.05,-.2),wood,.01))
        if f<floors-1:L+=[(v+np.array([0,0,0]),q,c) for v,q,c in roof(0,w,-1.1,.6,y+h-.1,.55,.4,rf,rf2)]
    L+=roof(0,w,0,d,h*floors,2.1+.12*d,.9,rf,rf2);return L
def lantern(p,s=.42,c=(236,92,56)):
    L=[];n=14;R=[.45,.86,1.,1.,.86,.45];Y=[.95,.62,.2,-.2,-.62,-.95];V=[]
    for y,r in zip(Y,R):
        for j in range(n):a=2*math.pi*j/n;V.append((p[0]+s*r*math.cos(a),p[1]+s*y,p[2]+s*r*math.sin(a)))
    F=[(i*n+(j+1)%n,i*n+j,(i+1)*n+j,(i+1)*n+(j+1)%n) for i in range(5) for j in range(n)]+[tuple(range(n)),tuple(range(5*n,6*n))[::-1]];L.append((np.array(V),F,c))
    L.append(bx((p[0]-.2*s*2,p[1]+s*.9,p[2]-.2*s*2),(p[0]+.4*s,p[1]+s*1.15,p[2]+.4*s),(52,42,44),.02));L.append(bx((p[0]-.4*s,p[1]-s*1.15,p[2]-.4*s),(p[0]+.4*s,p[1]-s*.9,p[2]+.4*s),(52,42,44),.02));return L
def garland(a,b,n,sag,s=.42):
    a,b=np.array(a,float),np.array(b,float);u=np.linspace(0,1,22);P=a+(b-a)*u[:,None];P[:,1]-=sag*4*u*(1-u);v,f=tube(P,[.035]*22,4);L=[(v,f,(48,40,46))]
    for i in range(n):k=(i+.5)/n;p=a+(b-a)*k;p[1]-=sag*4*k*(1-k)+s*1.25;L+=lantern(p,s)
    return L
def blob(p,r,c,seed,sq=.8):
    q=np.random.RandomState(seed);n=9;m=14;V=[]
    ph=q.uniform(0,6,6)
    for i in range(n):
        t=math.pi*(i+.02)/(n-1+.04)
        for j in range(m):a=2*math.pi*j/m;k=1+.13*math.sin(3*a+ph[0]+2*t)+.10*math.sin(5*a+ph[1]-3*t)+.06*math.sin(7*t+ph[2]);V.append((p[0]+r*k*math.sin(t)*math.cos(a),p[1]+r*k*sq*math.cos(t),p[2]+r*k*math.sin(t)*math.sin(a)))
    F=[(i*m+j,i*m+(j+1)%m,(i+1)*m+(j+1)%m,(i+1)*m+j) for i in range(n-1) for j in range(m)];return np.array(V),F,c
def tree(p,h,seed,cs=((74,140,84),(98,164,92))):
    q=np.random.RandomState(seed);x,z=p;P=np.array([[x,-.2,z],[x+.2,h*.3,z],[x-.15,h*.55,z+.1],[x+.1,h*.8,z]]);v,f=tube(P,[h*.075,h*.055,h*.045,h*.03],8);L=[(v,f,(112,78,58))]
    for k in range(7):a=k*2.4;r=h*q.uniform(.17,.25);L.append(blob((x+h*.23*math.cos(a)*(k>0),h*(.80+.10*(k%3))+q.uniform(-.3,.3),z+h*.20*math.sin(a)*(k>0)),r,cs[k%len(cs)],seed+k))
    return L
def shoot(name,w,h,eye,at,fov,spp=10,png=False,roll=0):
    cam=bpy.data.objects.get('lens') or stage.camera();aim(cam,eye,at,fov,roll);engine(w,h,spp);S=bpy.context.scene
    if png:S.render.film_transparent=True;S.render.image_settings.file_format='PNG';S.render.image_settings.color_mode='RGBA'
    else:S.render.film_transparent=False
    S.render.filepath=os.path.join(HERE,'out',name);t=time.time();bpy.ops.render.render(write_still=True);print('SHOT',name,'%.0fs'%(time.time()-t),flush=True)
SKYDAY=[(0,(255,226,178)),(.06,(250,216,176)),(.20,(190,214,206)),(.45,(116,180,200)),(1,(70,132,176))]
LATE=dict(cool=(.50,.44,.66),cool2=(.80,.74,.84),warm=(1.14,1.02,.84),rim=(1.,.78,.46),rimk=.5,cut=.17,hi=.70)
def gaze(n,target,w=1.,mx=78):
    """turns the drawn head towards a point, no further than a neck goes"""
    (Rh,cc),(Rc,_)=n.pt[2],n.pt[1];pv=cc+Rh@np.array([0,-.5537,0]);d=np.asarray(target,float)-cc;d/=np.linalg.norm(d);f=-Rc[:,2];an=math.degrees(math.acos(max(-1,min(1,d@f))))
    if an>mx:v=d-f*(d@f);v/=np.linalg.norm(v)+1e-9;d=f*math.cos(math.radians(mx))+v*math.sin(math.radians(mx))
    up=np.array([0,1.,0]);z=-d;x=np.cross(up,z);x/=np.linalg.norm(x);T=np.stack([x,np.cross(z,x),z],1);q=pz.slerp(matq(Rh),matq(T),w);R=qmat(q);n.pt[2]=(R,pv-R@np.array([0,-.5537,0]));n.pose([matq(r) for r,c in n.pt],[c for r,c in n.pt])
