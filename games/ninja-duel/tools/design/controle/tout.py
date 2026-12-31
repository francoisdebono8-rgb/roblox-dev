#!/usr/bin/env python3
"""Tous les écrans contre leur maquette, d'un coup, ordinateur et téléphone, sans Studio (DESIGN 31/12, convergence bêta).
Depuis games/ninja-duel : python3 tools/design/controle/tout.py [écran ...]   -> /tmp/controle/tout.txt, et une planche par écran."""
import subprocess,sys,os,re
P=[l.split() for l in """affiche affiche
combat combat
victoire victoire
defaite perdu ND_UI_CAS=classe
passage-de-rang victoire ND_UI_CAS=rang
progression chemin
nouvelle nouvelle
niveau niveau
annonces annonce
defi invitation
combattants combattants ND_UI_CAS=dessin
duels duels
joueurs enligne ND_UI_CAS=dessin
classement classement ND_UI_CAS=dessin
dojo-apprise techniques ND_UI_CAS=apprise
dojo-style techniques ND_UI_CAS=style
dojo-arts techniques ND_UI_CAS=arts
dojo techniques ND_UI_CAS=neuve
chargement chargement
dialogue dialogue
premier-combat combat ND_UI_CAS=ecole ND_UI_LECON=guard
creation creation ND_UI_CAS=dessin
choix-maitre modele
choix-maitre-arrivee modele ND_UI_CAS=arrivee
choix choix
tournoi tournoi ND_UI_CAS=maquette
inscription inscription ND_UI_CAS=maquette
marche marche
achat marche ND_UI_ETAPE=achat
achat-fait marche ND_UI_ETAPE=fait
boutique boutique
confirmation question
erreur question ND_UI_CAS=erreur
verrouille question ND_UI_CAS=verrou
reglages reglages
commandes commandes""".split("\n")]
only=set(sys.argv[1:]);out=[]
for m,s,*e in P:
    if only and m not in only: continue
    env=dict(os.environ,**dict(x.split("=") for x in e))
    for suf,size in(("","1600x900"),("-telephone","844x390t")):
        r=subprocess.run([sys.executable,"tools/design/controle/comparer.py",m+suf,f"{s}@{size}"],capture_output=True,text=True,env=env)
        L=(r.stdout+r.stderr).strip().split("\n");head=L[0]
        ok="0 point" in head;out.append(("OK   " if ok else "VOIR ")+head)
        print(out[-1],flush=True)
        if not ok:
            for l in L[1:]:
                if l.startswith(("ABSENT","ÉCART")) or "Error" in l: out.append("     "+l);print(out[-1],flush=True)
open("/tmp/controle/tout.txt","w").write("\n".join(out))
