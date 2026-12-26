from village import *
def pieces():
    L=[]
    def P(n,f,*a,**k):p=Piece(n);f(p,*a,**k);L.append(p)
    P('HopEntree',hopital_entree);P('HopDrap',hopital_drap);P('Draps',linge);P('ToitJardin',toit_jardin);P('Pots',pots)
    P('StadePorte',stade_porte);P('Nobori1',nobori,26,ROUGE,1,lambda p,c:feuille(p,'uni',c,3.2,.2,LIN));P('Nobori2',nobori,26,BLEU,2,lambda p,c:feuille(p,'uni',c,3.2,.2,LIN));P('Nobori3',nobori,26,OCRE,4,lambda p,c:feuille(p,'uni',c,3.2,.2,NOIR));P('Fanions',fanions)
    P('BainsPorche',bains_porche);P('BainsLanterne',bains_lanterne);P('Vapeur',vapeur)
    P('Cloche',cloche);P('Cible',cible,3);P('Mannequin',mannequin);P('CerfsVolants',cerfs_volants);P('PortailAcademie',portail,24,15,(196,60,44),'tuile_orange',lambda p,c,k=(60,92,140):feuille(p,'uni',c,5.2,.3,k),BLEU,False)
    for n,s,t,c,d in(('Lune',s_lune,'tole_bleue',(214,222,236),(70,104,160)),('Patte',s_patte,'toit_planches',(146,96,60),(134,74,44)),('Marmite',s_marmite,'tuile_corail',(196,60,44),ROUGE),('Bois',s_bois,'tuile_verte',(112,92,62),(76,108,60)),('Fleur',s_fleur,'tuile_corail',(238,214,214),(196,92,134)),('Ruche',s_ruche,'toit_planches',(70,62,74),(66,64,82)),('Vague',s_flamme,'tuile_ardoise',(58,68,104),(54,64,104))):P('Portail'+n,portail,20,14,c,t,s,d)
    for i in range(4):P('Stele%d'%(i+1),stele,i)
    P('Memoire',flamme_memoire);P('Erable',erable);P('LanterneP',lanterne_pierre)
    P('AuventR',auvent);P('AuventB',auvent,16,6,BLEU);P('AuventV',auvent,16,6,VERT);P('AuventO',auvent,14,5,OCRE)
    P('Bol',bol);P('RamenDevant',ramen_devant);P('Brochette',brochette);P('Grill',grill);P('FleursDevant',fleurs_devant);P('EnsKunai',enseigne_kunai);P('EnsFil',enseigne_fil)
    P('Caisses1',caisses,1);P('Caisses2',caisses,3);P('Tonneaux',tonneaux);P('Charrette',charrette);P('CordeLinge',corde_linge);P('CordeLinge2',corde_linge,34,12);P('Parasol',parasol);P('Chat1',chat);P('Chat2',chat,(84,80,88));P('Lierre1',lierre);P('Lierre2',lierre,14,18,7,(226,120,170));P('Pin',pin);P('Panneau',panneau);P('Drapeau',drapeau)
    P('Chiens',chiens);P('GrandeMarmite',marmite);P('Ruches',ruches);P('BuissonV',buisson,5,1.3);P('BuissonF',buisson,6,1.1,(250,206,220));P('HerbesV',herbes,8,30,2.6,2.2);P('RocherV',rocher,12,3.4,.7)
    P('Ponton',ponton);P('Barque',barque);P('Nenuphars',nenuphars);P('Teintures',teintures)
    return L
