#!/usr/bin/env python3
"""Tout ce que le dossier du DESIGN cite est-il dans Git ? (DESIGN 26/12, V8)  python3 tools/design/controle/chemins.py"""
import json,re,subprocess,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[3];D=ROOT/"docs/design/systeme"
suivi=set(subprocess.run(["git","ls-files","."],cwd=ROOT,capture_output=True,text=True).stdout.split("\n"));dossiers={str(p) for f in suivi for p in Path(f).parents}
mods={Path(f).stem.split(".")[0] for f in suivi if f.endswith(".luau")};faute=[];n=0
for f in ("INDEX.md","ECRANS.md","CONTROLE.md"):
    t=(D/f).read_text()
    for q in set(re.findall(r"`([\w./*-]+/[\w./*-]*)`",t))|set(re.findall(r"\]\(([\w./-]+)\)",t)):
        if q.startswith(("claude/","/")) or re.search(r"/\d+$|/B$",q): continue # (une branche, un dossier d'essai, une fraction, une famille de poses)
        n+=1;q_=q.rstrip("/");c=[q_,"docs/design/systeme/"+q_,"docs/design/systeme/maquettes/"+q_,"tools/design/"+q_,"tools/design/atelier_v6/"+q_,"src/"+q_,"src/"+q_+".luau",q_+".spec.luau",q_+".luau"]
        if "*" in q_: ok=any(any(Path(s).match(x) for s in suivi) for x in c)
        else: ok=any(x in suivi or x in dossiers for x in c)
        if not ok: faute.append(f"{f} : {q}")
M=json.loads((D/"maquettes/a-integrer/mesures.json").read_text());S={Path(f).stem for f in suivi if f.startswith("docs/design/systeme/maquettes/a-integrer/") and f.endswith(".svg")}
for m in sorted(S|set(M)):
    for e in (".svg",".jpg"):
        if f"docs/design/systeme/maquettes/a-integrer/{m}{e}" not in suivi: faute.append(f"maquette {m} : {e} absent de Git")
    if m not in M: faute.append(f"maquette {m} : pas de mesures")
    if not m.endswith("-telephone") and m+"-telephone" not in S: faute.append(f"maquette {m} : pas de téléphone")
F=(D/"ECRANS.md").read_text()
for m in sorted(S):
    if not m.endswith("-telephone") and f"`{m}`" not in F: faute.append(f"maquette {m} : pas de fiche dans ECRANS.md")
for q in set(re.findall(r"`(?:Client/|Shared/)?([A-Z][A-Za-z]{4,})`",F)):
    if q not in mods and q!="PageAsk" and not re.search(r"\b"+q+r"\b","".join((ROOT/"src"/s).read_text() if (ROOT/"src"/s).exists() else "" for s in ("Client/PageKit.luau","Client/MenuPoses.luau","Client/InkFlare.luau","Client/InkDuel.luau"))) and not subprocess.run(["grep","-rqw",q,"src"],cwd=ROOT).returncode==0: faute.append(f"ECRANS.md : {q} n'existe pas dans src")
print("\n".join(faute) or f"{n} chemins cités et {len(S)} maquettes : tout est dans Git");sys.exit(1 if faute else 0)
