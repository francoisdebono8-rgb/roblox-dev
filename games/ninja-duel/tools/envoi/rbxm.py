#!/usr/bin/env python3
"""Lire un .rbxm (modèle Roblox binaire) sans Studio, pour contrôler une Accessory avant
de l'envoyer (OUTILLEUR, 21/12, DEC-062). Un envoi crée un asset définitif : une
Accessory sans Handle, sans WrapLayer ou sans attache ne doit pas partir.

Python seul (le LZ4 des fichiers de Studio est décodé ici) ; un fichier compressé en
zstd demande le module `zstandard`.

    python3 tools/envoi/rbxm.py <fichier.rbxm> [<type>]      l'arbre, puis le contrôle
"""
import struct
import sys

# Enum.AccessoryType (Pants = 11 et Jacket = 12 lus dans les Accessory de l'ANIMATEUR, 20/12)
ACCESSORY_TYPES = {0: "Unknown", 1: "Hat", 2: "Hair", 3: "Face", 4: "Neck", 5: "Shoulder", 6: "Front", 7: "Back",
                   8: "Waist", 9: "TShirt", 10: "Shirt", 11: "Pants", 12: "Jacket", 13: "Sweater", 14: "Shorts",
                   15: "LeftShoe", 16: "RightShoe", 17: "DressSkirt", 18: "Eyebrow", 19: "Eyelash"}
LAYERED = {"TShirt", "Shirt", "Pants", "Shorts", "Sweater", "Jacket", "DressSkirt", "LeftShoe", "RightShoe"}


def lz4_block(src, size):
    """Decompresses one LZ4 block (the format Roblox writes its chunks in)."""
    out = bytearray()
    i, n = 0, len(src)
    while i < n:
        token = src[i]
        i += 1
        lit = token >> 4
        if lit == 15:
            while True:
                b = src[i]
                i += 1
                lit += b
                if b != 255:
                    break
        out += src[i:i + lit]
        i += lit
        if i >= n:
            break
        offset = src[i] | (src[i + 1] << 8)
        i += 2
        match = token & 15
        if match == 15:
            while True:
                b = src[i]
                i += 1
                match += b
                if b != 255:
                    break
        match += 4
        start = len(out) - offset
        if offset >= match:
            out += out[start:start + match]
        else:
            for k in range(match):
                out.append(out[start + k])
    if len(out) != size:
        raise ValueError(f"LZ4 : {len(out)} octets au lieu de {size}")
    return bytes(out)


def u32(b, o):
    return struct.unpack_from("<I", b, o)[0]


def chunks(data):
    if data[:8] != b"<roblox!":
        raise ValueError("pas un modèle binaire Roblox (.rbxm)")
    o = 32
    while o < len(data):
        name = data[o:o + 4]
        clen, ulen = u32(data, o + 4), u32(data, o + 8)
        o += 16
        if clen == 0:
            raw = data[o:o + ulen]
            o += ulen
        else:
            comp = data[o:o + clen]
            o += clen
            if comp[:4] == b"\x28\xb5\x2f\xfd":
                import zstandard  # noqa: PLC0415 (only for zstd files)
                raw = zstandard.ZstdDecompressor().decompress(comp, max_output_size=ulen)
            else:
                raw = lz4_block(comp, ulen)
        yield name, raw
        if name == b"END\0":
            break


def _string(b, o):
    n = u32(b, o)
    return b[o + 4:o + 4 + n], o + 4 + n


def _cols(b, o, count, width):
    return [bytes(b[o + j * count + i] for j in range(width)) for i in range(count)], o + count * width


def _i32(x):
    v = struct.unpack(">I", x)[0]
    return (v >> 1) ^ -(v & 1)


def _refs(b, o, count):
    raw, o = _cols(b, o, count, 4)
    acc, out = 0, []
    for x in raw:
        acc += _i32(x)
        out.append(acc)
    return out, o


def read(data):
    """(class of each referent, {referent: {property: value}}, {child: parent}) for simple properties."""
    classes, cls, props, parents = {}, {}, {}, {}
    for name, b in chunks(data):
        if name == b"INST":
            cid = u32(b, 0)
            cname, o = _string(b, 4)
            o += 1
            n = u32(b, o)
            ids, _ = _refs(b, o + 4, n)
            classes[cid] = ids
            for r in ids:
                cls[r] = cname.decode()
                props[r] = {}
        elif name == b"PROP":
            cid = u32(b, 0)
            pname, o = _string(b, 4)
            t = b[o]
            o += 1
            ids = classes.get(cid, [])
            vals = None
            if t == 0x01:  # string
                vals = []
                for _ in ids:
                    s, o = _string(b, o)
                    vals.append(s.decode("utf-8", "replace"))
            elif t == 0x03:  # int32
                raw, _ = _cols(b, o, len(ids), 4)
                vals = [_i32(x) for x in raw]
            elif t == 0x12:  # enum
                raw, _ = _cols(b, o, len(ids), 4)
                vals = [struct.unpack(">I", x)[0] for x in raw]
            if vals is not None:
                for r, v in zip(ids, vals):
                    props[r][pname.decode()] = v
        elif name == b"PRNT":
            n = u32(b, 1)
            kids, o = _refs(b, 5, n)
            pars, _ = _refs(b, o, n)
            parents.update(zip(kids, pars))
    return cls, props, parents


def controle(path, expected_type=None):
    """What is wrong with an Accessory file (empty: it can be sent), and what it holds."""
    with open(path, "rb") as f:
        data = f.read()
    try:
        cls, props, parents = read(data)
    except Exception as e:  # noqa: BLE001
        return [f"illisible : {e}"], {}
    kids = {}
    for k, p in parents.items():
        kids.setdefault(p, []).append(k)
    accs = [r for r, c in cls.items() if c == "Accessory"]
    info = {"accessoires": len(accs)}
    if len(accs) != 1:
        return [f"{len(accs)} Accessory dans le fichier (il en faut une)"], info
    acc = accs[0]
    info["nom"] = props[acc].get("Name")
    typ = ACCESSORY_TYPES.get(props[acc].get("AccessoryType"), "?")
    info["type"] = typ
    errs = []
    if expected_type and typ != expected_type:
        errs.append(f"AccessoryType {typ}, attendu {expected_type}")
    handles = [k for k in kids.get(acc, []) if props[k].get("Name") == "Handle"]
    if not handles:
        return errs + ["pas de Handle"], info
    h = handles[0]
    info["handle"] = cls[h]
    if cls[h] not in ("MeshPart", "Part"):
        errs.append(f"le Handle est un {cls[h]}")
    under = kids.get(h, [])
    layers = [k for k in under if cls[k] == "WrapLayer"]
    attachments = [props[k].get("Name") for k in under if cls[k] == "Attachment"]
    info["attaches"] = attachments
    if layers:
        info["ordre"] = props[layers[0]].get("Order")
    if (expected_type or typ) in LAYERED and not layers:
        errs.append("vêtement superposé sans WrapLayer sous le Handle")
    if not any(a and a.endswith("Attachment") for a in attachments):
        errs.append("pas d'attache (…Attachment) sous le Handle")
    return errs, info


def tree(path):
    with open(path, "rb") as f:
        cls, props, parents = read(f.read())
    kids = {}
    for k, p in parents.items():
        kids.setdefault(p, []).append(k)
    out = []

    def walk(r, depth):
        out.append("  " * depth + f"{cls[r]} {props[r].get('Name', '?')!r}")
        for c in kids.get(r, []):
            walk(c, depth + 1)
    for r in kids.get(-1, []):
        walk(r, 0)
    return "\n".join(out)


if __name__ == "__main__":
    print(tree(sys.argv[1]))
    errs, info = controle(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else None)
    print(info)
    print("contrôle : " + ("bon" if not errs else "; ".join(errs)))
    sys.exit(1 if errs else 0)
