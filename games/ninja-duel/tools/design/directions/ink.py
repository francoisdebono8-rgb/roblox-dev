import OpenEXR,numpy as np,cv2
def load(p):
    f=OpenEXR.File(p,separate_channels=True);o={}
    for q in f.parts:
        for k,v in q.channels.items(): o[k.split(".",1)[1]]=v.pixels
    return o
def sm(x,a,b): t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def layers(p):
    d=load(p);g=lambda n,c:d[[k for k in d if k.lower().replace(" ","").startswith(n) and k.endswith("."+c)][0]].astype(np.float32)
    al=[d[k] for k in d if k.lower().startswith("combined") and k.endswith(".A")][0].astype(np.float32)
    col=np.dstack([g("diffusecolor",c) for c in "RGB"]);lit=g("diffusedirect","R")
    nm=np.dstack([g("normal",c) for c in "XYZ"]);z=[v for k,v in d.items() if k.lower().startswith("depth")][0].astype(np.float32)
    a=np.maximum(al,1e-3)[...,None];col=np.clip(col/a,0,1)**(1/2.2);lit=np.clip(lit/a[...,0],0,1)
    return al,col,lit,nm,np.minimum(z,60)
def lines(al,col,nm,z,w):
    n=cv2.GaussianBlur(nm,(0,0),.8);e=np.zeros(al.shape,np.float32)
    for ch,t in ((n,.55),(col*1.0,.22)):
        gx=cv2.Sobel(ch,cv2.CV_32F,1,0,ksize=3)/4;gy=cv2.Sobel(ch,cv2.CV_32F,0,1,ksize=3)/4;m=np.sqrt((gx**2+gy**2).sum(2));e=np.maximum(e,sm(m,t*.55,t))
    gz=np.sqrt(cv2.Sobel(z,cv2.CV_32F,1,0)**2+cv2.Sobel(z,cv2.CV_32F,0,1)**2)/4;e=np.maximum(e,sm(gz,.12,.3))
    k=cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(w,w));e=cv2.dilate(e,k);return cv2.GaussianBlur(e,(0,0),.7)
def comp(p,bg,shade=(.62,.60,.80),ink=(28,26,34),w=2,out=4,rgba=False):
    al,col,lit,nm,z=layers(p);s=sm(lit,.20,.26)[...,None]
    c=col*(s+(1-s)*np.array(shade,np.float32));ln=lines(al,col,nm,z,w)[...,None];I=np.array(ink,np.float32)/255;c=c*(1-ln)+I*ln
    k=cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(2*out+1,)*2);A=cv2.GaussianBlur(cv2.dilate(al,k),(0,0),.8)[...,None]
    a=al[...,None];c=c*a+I*(1-a)
    if rgba: return (np.dstack([c[...,::-1],A])*255).clip(0,255).astype(np.uint8)
    return ((c*A+np.array(bg)/255*(1-A))[...,::-1]*255).clip(0,255).astype(np.uint8)
def ink_style(p,w=3,out=6):
    # B: brush and paper. Three tones of ink, one red (the headband and the jacket's piping)
    al,col,lit,nm,z=layers(p);s=sm(lit,.18,.24);h,sv,v=cv2.split(cv2.cvtColor(col[...,::-1].copy(),cv2.COLOR_BGR2HSV))
    lum=col@np.array([.3,.59,.11],np.float32)
    white=np.array([.985,.98,.97],np.float32);g1=np.array([.80,.80,.80],np.float32);dk=np.array([.10,.10,.12],np.float32);g2=np.array([.23,.24,.27],np.float32);red=np.array([.91,.294,.235],np.float32);rd=np.array([.66,.17,.14],np.float32)
    dark=(lum<.42)[...,None];blue=((h>200)&(h<250)&(sv>.52)&(lum>.12))[...,None]
    blue=cv2.GaussianBlur(blue[...,0].astype(np.float32),(0,0),.8)[...,None];dark=cv2.GaussianBlur(dark[...,0].astype(np.float32),(0,0),.8)[...,None];s=s[...,None]
    li=white*s+g1*(1-s);da=g2*s+dk*(1-s);re=red*s+rd*(1-s)
    c=li*(1-dark)+da*dark;c=c*(1-blue)+re*blue
    ln=lines(al,col,nm,z,w)[...,None];I=np.array([.09,.094,.11],np.float32);c=c*(1-ln)+I*ln
    k=cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(2*out+1,)*2);A=cv2.GaussianBlur(cv2.dilate(al,k),(0,0),.8)[...,None];a=al[...,None];c=c*a+I*(1-a)
    return (np.dstack([c[...,::-1],A])*255).clip(0,255).astype(np.uint8)
def sticker(im,r=16):
    A=im[...,3].astype(np.float32)/255;pad=r+4;im=cv2.copyMakeBorder(im,pad,pad,pad,pad,cv2.BORDER_CONSTANT);A=im[...,3].astype(np.float32)/255
    k=cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(2*r+1,)*2);O=cv2.GaussianBlur(cv2.dilate(A,k),(0,0),1);c=im[...,:3]*A[...,None]+255*(1-A[...,None]);o=np.dstack([c,O*255]).clip(0,255).astype(np.uint8);return cv2.resize(o,(im.shape[1]-2*pad,im.shape[0]-2*pad),interpolation=cv2.INTER_AREA)
