#!/usr/bin/env python3
"""L'envoi en série (OUTILLEUR, 21/12/2026, DEC-062 / DEC-063).

Un dossier de fichiers faits dans Blender part sur Roblox d'un coup, par
l'assistant de Studio (Roblox_Studio open_cloud_invoke : pas de clé, les droits
que François lui donne). Les numéros obtenus s'écrivent dans
src/Shared/LayeredWear.luau ou src/Shared/DistrictKit.luau, puis la planche se
lance sur ce qui vient d'arriver. Le registre (registre.json, ici) garde chaque
fichier envoyé, par son empreinte : un fichier déjà envoyé ne repart jamais
(un envoi crée un asset définitif sur le compte de François).

Trois sortes de fichiers, données par envoi.json dans le dossier ou par le nom :
  vetement   <Article>__<Nom>__<Type>.fbx (ou .glb) : un vêtement superposé avec ses
             cages (<Nom>_InnerCage, <Nom>_OuterCage). Deux envois : le FBX (source),
             puis l'Accessory faite dans Studio (envoi_studio.luau, NDEnvoi.garment).
  accessoire <Article>__<Nom>__<Type>.rbxm (ou .rbxmx) : une Accessory déjà faite
             (vêtement ou pièce rigide : cheveux, bandeau, gourde). Un envoi.
  piece      kit__<Nom>.fbx (ou .glb) : une pièce du kit de quartier. Un envoi, puis
             les numéros de son mesh et de sa texture lus dans Studio (NDEnvoi.piece).

    python3 tools/envoi/envoi.py plan <dossier> [--createur <userId>]
    python3 tools/envoi/envoi.py appels <dossier>                       les envois à faire, prêts pour open_cloud_invoke
    python3 tools/envoi/envoi.py note <dossier> <fichier> <assetId> [--etape source|final] [--etat Approved]
    python3 tools/envoi/envoi.py studio <dossier> <fichier> <chemin du modèle inséré>   le Luau de l'étape Studio
    python3 tools/envoi/envoi.py ecrire <dossier>                       les numéros dans LayeredWear / DistrictKit
    python3 tools/envoi/envoi.py planche <dossier>                      les commandes de la planche
    python3 tools/envoi/envoi.py combinaisons                           les combinaisons prêtes (tools/tenues/combinaisons.json)
"""
import argparse
import datetime
import hashlib
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import rbxm  # noqa: E402

GAME = os.path.dirname(os.path.dirname(HERE))
REGISTRE = os.path.join(HERE, "registre.json")
WEAR = os.path.join(GAME, "src", "Shared", "LayeredWear.luau")
KIT = os.path.join(GAME, "src", "Shared", "DistrictKit.luau")
STUDIO = os.path.join(HERE, "envoi_studio.luau")
# François's Roblox account (the avatar of the boards, tools/outfitcheck): the
# creator of the uploads. The Studio step says it again (StudioService:GetUserId).
CREATEUR = "10699076432"
MAX_BYTES = 20 * 1024 * 1024  # open_cloud_invoke: 20 MB a file
MODELS = (".fbx", ".glb", ".gltf", ".rbxm", ".rbxmx")
LAYERED = {"TShirt", "Shirt", "Pants", "Shorts", "Sweater", "Jacket", "DressSkirt", "LeftShoe", "RightShoe"}
RIGID = {"Hat", "Hair", "Face", "Neck", "Shoulder", "Front", "Back", "Waist"}
SOLIDS = {"mesh", "box", "none"}
NAME = re.compile(r"^[A-Za-z][A-Za-z0-9_]*$")


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def load(path, default):
    if os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    return default


def save(path, data):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=1)
        f.write("\n")


# ------------------------------------------------------------------ the batch
def guess(fichier):
    """The entry of a file named by the convention, or None."""
    stem, ext = os.path.splitext(fichier)
    ext = ext.lower()
    parts = stem.split("__")
    if parts[0] == "kit" and len(parts) == 2 and ext in (".fbx", ".glb", ".gltf"):
        return {"fichier": fichier, "sorte": "piece", "nom": parts[1], "solid": "mesh"}
    if len(parts) == 3:
        article, nom, typ = parts
        if ext in (".rbxm", ".rbxmx"):
            return {"fichier": fichier, "sorte": "accessoire", "article": article, "nom": nom, "type": typ}
        if ext in (".fbx", ".glb", ".gltf"):
            return {"fichier": fichier, "sorte": "vetement", "article": article, "nom": nom, "type": typ}
    return None


def entries(dossier):
    """The batch's entries: envoi.json if there is one, else the files named by the convention."""
    manifest = load(os.path.join(dossier, "envoi.json"), None)
    if manifest is not None:
        return manifest.get("lot") or os.path.basename(os.path.normpath(dossier)), list(manifest.get("fichiers", []))
    out = []
    for name in sorted(os.listdir(dossier)):
        if os.path.splitext(name)[1].lower() in MODELS:
            e = guess(name)
            out.append(e or {"fichier": name, "sorte": "?"})
    return os.path.basename(os.path.normpath(dossier)), out


def check(dossier, e):
    """What is wrong with an entry (empty: nothing)."""
    errs = []
    path = os.path.join(dossier, e.get("fichier", ""))
    sorte = e.get("sorte")
    if not os.path.isfile(path):
        return ["fichier absent"]
    ext = os.path.splitext(path)[1].lower()
    if ext not in MODELS:
        errs.append(f"format {ext} : open_cloud_invoke envoie {', '.join(MODELS)}")
    if os.path.getsize(path) > MAX_BYTES:
        errs.append("plus de 20 Mo")
    if sorte not in ("vetement", "accessoire", "piece"):
        return errs + ["sorte inconnue : nommer <Article>__<Nom>__<Type>.fbx|.rbxm ou kit__<Nom>.fbx, ou un envoi.json"]
    if not NAME.match(e.get("nom") or ""):
        errs.append("nom manquant ou invalide (lettres, chiffres, _)")
    if sorte in ("vetement", "accessoire"):
        if not NAME.match(e.get("article") or ""):
            errs.append("article (l'id de la Boutique) manquant")
        typ = e.get("type")
        allowed = LAYERED if sorte == "vetement" else LAYERED | RIGID
        if typ not in allowed:
            errs.append(f"type {typ!r} : {'/'.join(sorted(allowed))}")
        if sorte == "vetement" and ext not in (".fbx", ".glb", ".gltf"):
            errs.append("un vêtement part d'un FBX ou d'un GLB (ses cages dedans)")
        if sorte == "accessoire" and ext not in (".rbxm", ".rbxmx"):
            errs.append("une accessoire faite part en .rbxm")
        elif sorte == "accessoire" and ext == ".rbxm" and not errs:
            # read before it is sent: an asset is for good
            bad, _info = rbxm.controle(path, typ)
            errs += ["contrôle : " + b for b in bad]
    if sorte == "piece":
        if e.get("solid", "mesh") not in SOLIDS:
            errs.append("solid : mesh, box ou none")
        if ext not in (".fbx", ".glb", ".gltf"):
            errs.append("une pièce du kit part d'un FBX ou d'un GLB")
        b = e.get("breakable")
        if b is not None and not (isinstance(b, (int, float)) and b > 0):
            errs.append("breakable : un nombre > 0")
    return errs


def plan(dossier, registre=None, createur=CREATEUR):
    """The batch's plan (written to <dossier>/plan.json): each file, its state, its next step."""
    registre = load(REGISTRE, {}) if registre is None else registre
    lot, items = entries(dossier)
    old = load(os.path.join(dossier, "plan.json"), {}).get("fichiers", {})
    out = {"lot": lot, "dossier": os.path.abspath(dossier), "createur": createur, "fichiers": {}}
    for e in items:
        f = e.get("fichier")
        errs = check(dossier, e)
        rec = {"entree": e, "erreurs": errs}
        if not errs:
            digest = sha256(os.path.join(dossier, f))
            rec["sha256"] = digest
            known = registre.get(digest)
            prev = old.get(f, {})
            rec["source"] = prev.get("source") or (known and known.get("etape") == "source" and known) or None
            rec["final"] = prev.get("final") or (known and known.get("etape") == "final" and known) or None
            rec["accessoire"] = prev.get("accessoire")
            rec["lu"] = prev.get("lu")
        rec["suite"] = suite(rec)
        out["fichiers"][f] = rec
    save(os.path.join(dossier, "plan.json"), out)
    return out


def suite(rec):
    """The next step of a file."""
    if rec["erreurs"]:
        return "corriger : " + "; ".join(rec["erreurs"])
    sorte = rec["entree"]["sorte"]
    if sorte == "accessoire":
        return "fait" if rec.get("final") else "envoyer le .rbxm (final)"
    if sorte == "piece":
        if not rec.get("source"):
            return "envoyer le FBX (source)"
        return "fait" if rec.get("lu") else "Studio : insérer la source, lire mesh et texture (studio)"
    if not rec.get("source"):
        return "envoyer le FBX (source)"
    if not rec.get("accessoire"):
        return "Studio : insérer la source, faire l'Accessory (studio), export_rbxm"
    if not rec.get("final"):
        return "envoyer l'Accessory .rbxm (final)"
    return "fait"


# ------------------------------------------------------------------ the uploads
def body(createur, display, description):
    return {"request": {"assetType": "Model", "displayName": display[:50], "description": description[:1000],
                        "creationContext": {"creator": {"userId": str(createur)}}}}


def calls(p):
    """The open_cloud_invoke arguments of every upload still to do."""
    out = []
    for f, rec in p["fichiers"].items():
        e = rec["entree"]
        s = rec["suite"]
        if s.startswith("envoyer le FBX") or s.startswith("envoyer le .rbxm"):
            path = os.path.join(p["dossier"], f)
            etape = "final" if e["sorte"] == "accessoire" else "source"
        elif s.startswith("envoyer l'Accessory"):
            path = rec["accessoire"]
            etape = "final"
        else:
            continue
        display = f"ND {e.get('article', 'kit')} {e['nom']}" + (" source" if etape == "source" else "")
        desc = f"Ninja Duel, lot {p['lot']} ({etape}), {os.path.basename(path)}"
        out.append({"fichier": f, "etape": etape, "method": "POST", "endpoint": "/assets/v1/assets",
                    "body": json.dumps(body(p["createur"], display, desc), ensure_ascii=False),
                    "files": [{"name": "fileContent", "path": path}], "scopes": ["asset:read", "asset:write"]})
    return out


def note(dossier, fichier, asset, etape="source", etat="Approved", registre_path=REGISTRE, now=None):
    """Records an upload: in the plan and in the registry (by the uploaded file's fingerprint)."""
    p = load(os.path.join(dossier, "plan.json"), None)
    if not p or fichier not in p["fichiers"]:
        raise SystemExit(f"{fichier} : pas dans le plan (python3 tools/envoi/envoi.py plan {dossier})")
    rec = p["fichiers"][fichier]
    asset = str(asset).replace("rbxassetid://", "")
    if not asset.isdigit():
        raise SystemExit(f"numéro d'asset invalide : {asset}")
    path = rec["accessoire"] if (etape == "final" and rec["entree"]["sorte"] == "vetement") else os.path.join(p["dossier"], fichier)
    when = now or datetime.datetime.now().isoformat(timespec="seconds")
    info = {"assetId": asset, "etape": etape, "etat": etat, "fichier": os.path.basename(path), "lot": p["lot"],
            "article": rec["entree"].get("article"), "nom": rec["entree"].get("nom"), "date": when}
    rec[etape] = info
    reg = load(registre_path, {})
    digest = sha256(path) if path and os.path.exists(path) else rec.get("sha256")
    reg[digest] = info
    save(registre_path, reg)
    rec["suite"] = suite(rec)
    save(os.path.join(dossier, "plan.json"), p)
    return rec


# ------------------------------------------------------------------ the Studio step
def studio(dossier, fichier, source):
    """The Luau to run in Studio's Edit (execute_luau) for one file whose source was inserted at `source`."""
    p = load(os.path.join(dossier, "plan.json"), None)
    rec = p["fichiers"][fichier]
    e = rec["entree"]
    with open(STUDIO, encoding="utf-8") as f:
        module = f.read()
    module = module.rsplit("return NDEnvoi", 1)[0]
    if e["sorte"] == "vetement":
        call = (f'local spec={{name="{e["nom"]}",type="{e["type"]}"'
                + (f',order={int(e["ordre"])}' if e.get("ordre") else "")
                + (f',attachment="{e["attache"]}"' if e.get("attache") else "") + "}\n"
                + f'local r=NDEnvoi.garment("{source}",spec)\n')
    else:
        call = f'local r=NDEnvoi.piece("{source}")\n'
    call += ('r.userId=game:GetService("StudioService"):GetUserId()\n'
             'pcall(function() game:GetService("ChangeHistoryService"):SetWaypoint("NDEnvoi") end)\n'
             'return game:GetService("HttpService"):JSONEncode(r)\n')
    return module + call


def lu(dossier, fichier, result, accessoire=None):
    """Records what the Studio step returned (the Accessory .rbxm written, or the piece's ids)."""
    p = load(os.path.join(dossier, "plan.json"), None)
    rec = p["fichiers"][fichier]
    data = json.loads(result) if isinstance(result, str) else result
    if not data.get("ok"):
        raise SystemExit("étape Studio en échec : " + str(data.get("why")))
    rec["lu"] = data
    if accessoire:
        bad, _info = rbxm.controle(accessoire, rec["entree"].get("type"))
        if bad:
            raise SystemExit("l'Accessory exportée ne passe pas le contrôle : " + "; ".join(bad))
        rec["accessoire"] = os.path.abspath(accessoire)
    rec["suite"] = suite(rec)
    save(os.path.join(dossier, "plan.json"), p)
    return rec


# ------------------------------------------------------------------ writing the numbers
def lua_str(s):
    return '"' + str(s).replace("\\", "\\\\").replace('"', '\\"') + '"'


def garment_line(e, asset):
    fields = [f"name={lua_str(e['nom'])}", f"type={lua_str(e['type'])}", f"asset={lua_str('rbxassetid://' + asset)}"]
    if e.get("ordre"):
        fields.append(f"order={int(e['ordre'])}")
    if e.get("slot"):
        fields.append(f"slot={lua_str(e['slot'])}")
    return "{" + ",".join(fields) + "}"


NOTE = re.compile(r"^\t-- \([^)]*envoi en série[^)]*\)[^\n]*\n", re.M)


def write_entry(src, table, key, entry, note_line):
    """Puts `entry` (the key's lines, tab-indented) inside `<table>={ ... }`.

    An existing entry of the key (one line, or a block closed by a tab and `},`) is
    replaced in place, keeping the comments above it; only the chain's own note line
    just above it is renewed. A new key goes at the end of the table, with its note."""
    head = table + "={"
    start = src.find(head)
    if start < 0:
        raise ValueError(f"{table} introuvable")
    if src.startswith(head + "}", start):
        src = src[:start + len(head)] + "\n" + src[start + len(head):]
    inner_start = start + len(head)
    inner_end = re.compile(r"^}", re.M).search(src, inner_start).start()
    inner = src[inner_start:inner_end]
    block = re.compile(r"^\t" + re.escape(key) + r"=\{(?:[^\n]*\},\n|\n.*?^\t\},?\n)", re.M | re.S)
    m = block.search(inner)
    note = "\t" + note_line + "\n"
    if m:
        before = inner[:m.start()]
        lines = before.splitlines(keepends=True)
        if lines and NOTE.match(lines[-1]):
            before = "".join(lines[:-1])
        inner = before + note + entry + inner[m.end():]
    else:
        if inner and not inner.endswith("\n"):
            inner += "\n"
        inner = inner + note + entry
    return src[:inner_start] + inner + src[inner_end:]


def ecrire(dossier, wear_path=WEAR, kit_path=KIT, today=None):
    """Writes every finished article of the batch into LayeredWear.Items and every read piece into DistrictKit.Pieces."""
    p = load(os.path.join(dossier, "plan.json"), None)
    today = today or datetime.date.today().strftime("%d/%m")
    articles, pieces, waiting = {}, {}, []
    for f, rec in p["fichiers"].items():
        e = rec["entree"]
        if rec["suite"] != "fait":
            waiting.append(f)
            continue
        if e["sorte"] in ("vetement", "accessoire"):
            articles.setdefault(e["article"], []).append((e, rec["final"]["assetId"]))
        elif e["sorte"] == "piece":
            pieces[e["nom"]] = (e, rec["lu"])
    done = []
    if articles:
        with open(wear_path, encoding="utf-8") as fh:
            src = fh.read()
        for article, items in articles.items():
            # an article goes in whole: every garment of it in this batch is uploaded
            if any(r["entree"].get("article") == article and r["suite"] != "fait" for r in p["fichiers"].values()):
                continue
            lines = [garment_line(e, a) for e, a in sorted(items, key=lambda x: (int(x[0].get("ordre") or 0), x[0]["nom"]))]
            entry = "\t" + article + "={\n" + "".join("\t\t" + l + ",\n" for l in lines) + "\t},\n"
            src = write_entry(src, "LayeredWear.Items", article, entry,
                              f"-- ({today}, envoi en série, lot {p['lot']}) tools/envoi/registre.json")
            done.append(article)
        with open(wear_path, "w", encoding="utf-8") as fh:
            fh.write(src)
    if pieces:
        with open(kit_path, encoding="utf-8") as fh:
            src = fh.read()
        for name, (e, data) in pieces.items():
            fields = [f"mesh={lua_str(data['mesh'])}"]
            if data.get("texture"):
                fields.append(f"texture={lua_str(data['texture'])}")
            fields.append(f"solid={lua_str(e.get('solid', 'mesh'))}")
            if e.get("wall"):
                fields.append("wall=true")
            if e.get("breakable"):
                fields.append(f"breakable={e['breakable']}")
            src = write_entry(src, "DistrictKit.Pieces", name, "\t" + name + "={" + ",".join(fields) + "},\n",
                              f"-- ({today}, envoi en série, lot {p['lot']}) tools/envoi/registre.json")
            done.append(name)
        with open(kit_path, "w", encoding="utf-8") as fh:
            fh.write(src)
    return done, waiting


def planche(dossier):
    """The board's commands for the batch's articles (tools/tenues/README.md)."""
    p = load(os.path.join(dossier, "plan.json"), None)
    arts = sorted({r["entree"]["article"] for r in p["fichiers"].values()
                   if r["entree"].get("sorte") in ("vetement", "accessoire") and r["suite"] == "fait"})
    lines = ["python3 tools/robots/inject.py --server outfitbodies   # Serveur",
             "python3 tools/robots/inject.py tenueboard              # Client : _G.NDTenueBoard.sun()"]
    for a in arts:
        lines.append(f'_G.NDOutfitBodies.board({{item="{a}"}})   # puis boardState() "prêt", 18 captures, '
                     f"planche_superposee.py <captures> {a}")
    for c in combinaisons():
        if c["prete"]:
            lines.append(c["appel"] + "   # combinaison")
    if any(r["entree"].get("sorte") == "piece" and r["suite"] == "fait" for r in p["fichiers"].values()):
        lines.append("pièces du kit : la planche du quartier (tools/quartiers/README.md), l'après sur les angles figés")
    return "\n".join(lines)


COMBOS = os.path.join(GAME, "tools", "tenues", "combinaisons.json")


def articles_in_wear(wear_path=WEAR):
    """The article ids in LayeredWear.Items."""
    with open(wear_path, encoding="utf-8") as f:
        src = f.read()
    start = src.find("LayeredWear.Items={")
    end = re.compile(r"^}", re.M).search(src, start).start()
    return set(re.findall(r"^\t([A-Za-z][A-Za-z0-9_]*)=\{", src[start:end], re.M))


def lua_value(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return str(v)
    if isinstance(v, str):
        return lua_str(v)
    if isinstance(v, list):
        return "{" + ",".join(lua_value(x) for x in v) + "}"
    if isinstance(v, dict):
        return "{" + ",".join(f"{k}={lua_value(x)}" for k, x in v.items()) + "}"
    raise TypeError(v)


def combinaisons(wear_path=WEAR, combos_path=COMBOS):
    """Every combination of combinaisons.json: ready (all its articles uploaded) or what it waits for, and its board call."""
    have = articles_in_wear(wear_path)
    out = []
    for c in load(combos_path, {}).get("combinaisons", []):
        missing = [a for a in c.get("articles", []) if a not in have]
        opts = {"name": c["nom"], "items": c.get("articles", [])}
        if c.get("vetements"):
            opts["garments"] = c["vetements"]
        out.append({"nom": c["nom"], "prete": not missing, "manque": missing,
                    "appel": f"_G.NDOutfitBodies.board({lua_value(opts)})"})
    return out


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sub = ap.add_subparsers(dest="cmd", required=True)
    a = sub.add_parser("plan"); a.add_argument("dossier"); a.add_argument("--createur", default=CREATEUR)
    a.add_argument("--registre", default=REGISTRE)
    a = sub.add_parser("appels"); a.add_argument("dossier")
    a = sub.add_parser("note"); a.add_argument("dossier"); a.add_argument("fichier"); a.add_argument("asset")
    a.add_argument("--etape", default="source", choices=("source", "final")); a.add_argument("--etat", default="Approved")
    a.add_argument("--registre", default=REGISTRE)
    a = sub.add_parser("studio"); a.add_argument("dossier"); a.add_argument("fichier"); a.add_argument("source")
    a = sub.add_parser("lu"); a.add_argument("dossier"); a.add_argument("fichier"); a.add_argument("resultat")
    a.add_argument("--accessoire")
    a = sub.add_parser("ecrire"); a.add_argument("dossier")
    a = sub.add_parser("planche"); a.add_argument("dossier")
    sub.add_parser("combinaisons")
    args = ap.parse_args(argv)
    if args.cmd == "plan":
        p = plan(args.dossier, registre=load(args.registre, {}), createur=args.createur)
        for f, rec in p["fichiers"].items():
            print(f"{f} : {rec['suite']}")
    elif args.cmd == "appels":
        p = load(os.path.join(args.dossier, "plan.json"), None) or plan(args.dossier)
        print(json.dumps(calls(p), ensure_ascii=False, indent=1))
    elif args.cmd == "note":
        rec = note(args.dossier, args.fichier, args.asset, args.etape, args.etat, registre_path=args.registre)
        print(f"{args.fichier} : {rec['suite']}")
    elif args.cmd == "studio":
        print(studio(args.dossier, args.fichier, args.source))
    elif args.cmd == "lu":
        rec = lu(args.dossier, args.fichier, args.resultat, args.accessoire)
        print(f"{args.fichier} : {rec['suite']}")
    elif args.cmd == "ecrire":
        done, waiting = ecrire(args.dossier)
        print("écrit : " + (", ".join(done) or "rien"))
        if waiting:
            print("en attente : " + ", ".join(waiting))
    elif args.cmd == "planche":
        print(planche(args.dossier))
    elif args.cmd == "combinaisons":
        for c in combinaisons():
            print(("PRÊTE  " + c["appel"]) if c["prete"] else f"attend {', '.join(c['manque'])} : {c['nom']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
