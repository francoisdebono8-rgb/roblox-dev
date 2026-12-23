IRON,BRONZE,SILVER,GOLDR=(176,190,206),(214,140,74),(226,232,240),(255,204,64)
def tag(text,col,size=54):
    """the rank over a head, as the game shows it: a stone of its metal and its name"""
    f=K.font('body_bold',size);d=ImageDraw.Draw(Image.new('RGBA',(1,1)));w=int(d.textlength(text,font=f));L=Image.new('RGBA',(w+size+76,size+40),(0,0,0,0));d=ImageDraw.Draw(L);h=L.height
    d.rounded_rectangle((0,0,L.width-1,h-1),h//2,fill=INK+(235,));r=h//2-9;d.ellipse((9,9,9+2*r,9+2*r),fill=col+(255,));q=r*.52;c=9+r;d.polygon([(c,c-q*1.3),(c+q,c),(c,c+q*1.3),(c-q,c)],fill=INK+(255,));d.text((2*r+30,h/2),text,font=f,fill=CREAM+(255,),anchor='lm');return K.shadowed(L,radius=8,alpha=.5)
