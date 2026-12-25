# (24/12, his answers: « ombres peintes », « palette de l'animé ») His 31 albedo textures made painted:
# the photo noise flattened into brush areas (edges kept: joints, cracks), the light set in five soft
# bands, a little less saturation, and the anime's tints on the Hokage red, the ochre planks, the cream,
# the hospital's lilac, the orange tiles, the teal sheet. Replaces the muted set of 23/12 (images_vives
# keeps the originals).   python3 konoha_v4_tex.py <out dir> [names…]
import cv2, numpy as np, sys, os
SRC="/tmp/kitv2/x/textures"
TINT={"enduit_rouge":(1.18,.86,.72),"toit_planches":(1.10,.98,.80),"enduit_creme":(1.05,1.0,.90),"enduit_blanc":(1.0,.96,1.05),"tuile_orange":(1.08,.96,.86),"tole_turquoise":(.95,1.04,1.04)}
def anime(name, out):
    im=cv2.imread(os.path.join(SRC,name+"_ALB.png"))            # BGR uint8
    # painted: flatten the photo noise into brush areas, keep the edges (the cracks, the tiles' joints)
    p=cv2.edgePreservingFilter(im, flags=1, sigma_s=40, sigma_r=0.35)
    # cel: the light in 5 soft bands (painted light, not a photo's gradient)
    hsv=cv2.cvtColor(p,cv2.COLOR_BGR2HSV)
    v=hsv[...,2].astype(np.float32)/255
    q=np.round(v*5)/5
    v2=v*0.45+q*0.55
    hsv[...,2]=np.clip(v2*255,0,255).astype(np.uint8)
    hsv[...,1]=np.clip(hsv[...,1].astype(np.float32)*0.88,0,255).astype(np.uint8)
    p=cv2.cvtColor(hsv,cv2.COLOR_HSV2BGR).astype(np.float32)
    t=TINT.get(name,(1,1,1))
    p[...,0]*=t[2]; p[...,1]*=t[1]; p[...,2]*=t[0]
    p = np.clip(p,0,255).astype(np.uint8)
    if name in TILE2:
        p = tile2(p)
    cv2.imwrite(out, p)
# (25/12, the centre's review: a paving stone was as wide as a body's shoulders) the pavings' stones halved:
# the tile repeated 2 x 2 in the same image (his UVs stay)
TILE2 = ("dallage", "dallage_bleu")
def tile2(im):
    h, w = im.shape[:2]
    return cv2.resize(np.tile(im, (2, 2, 1)), (w, h), interpolation=cv2.INTER_AREA)
# (25/12, the quarters' review: his earth streets were a flat cream colour, like paper) a street's packed
# earth: his ground's, painted, lifted toward a pale dust so a street reads against the ground beside it
def street(out):
    im = cv2.imread(os.path.join(SRC, "terre_battue_ALB.png"))
    p = cv2.edgePreservingFilter(im, flags=1, sigma_s=40, sigma_r=0.35).astype(np.float32)
    dust = np.array([150, 196, 226], np.float32)          # BGR
    p = p * .5 + dust * .5
    cv2.imwrite(out, np.clip(p, 0, 255).astype(np.uint8))
if __name__=="__main__":
    if sys.argv[2:] == ["street"]:
        street(os.path.join(sys.argv[1], "uni_rue_terre_ALB.png")); sys.exit()
    os.makedirs(sys.argv[1],exist_ok=True)
    names=sorted(set(f[:-8] for f in os.listdir(SRC) if f.endswith("_ALB.png")))
    for n in (sys.argv[2:] or names):
        anime(n, os.path.join(sys.argv[1], n+"_ALB.png"))
    print(len(names))
