"""The schemas BlinkBlox compiles, written from what a duel really sends (26/12, DEV).

    python3 lab/outils-tiers/essais-dev/net_schema.py OUT_DIR [NET.json]      (NET.json: net_record.luau)
OUT_DIR/full.blink   the whole snapshot, a packet each time
OUT_DIR/state.blink  the two fighters as a `state`, which sends only its changes. Fields that rarely move are grouped: a state
                     of 25 fields already makes a module Luau refuses (more than 200 locals)."""
import json
import os
import re
import sys

NAME = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")


class Seen:
    """What one place of the packet has held."""
    def __init__(self): self.n = 0; self.kinds = set(); self.whole = True; self.lo = 1e18; self.hi = -1e18; self.sub = {}; self.item = None

    def see(self, v):
        self.n += 1
        if isinstance(v, bool): self.kinds.add("bool")
        elif isinstance(v, (int, float)): self.kinds.add("num"); self.whole &= float(v).is_integer(); self.lo = min(self.lo, v); self.hi = max(self.hi, v)
        elif isinstance(v, str): self.kinds.add("str")
        elif isinstance(v, dict) and "_v" in v: self.kinds.add("vec")
        elif isinstance(v, list):
            self.kinds.add("list"); self.item = self.item or Seen()
            for x in v: self.item.see(x)
        elif isinstance(v, dict):
            self.kinds.add("struct")
            for k, x in v.items(): self.sub.setdefault(k, Seen()).see(x)


def kind(t, maybe=False, pad=1):
    q = "?" if maybe else ""; tab = "\t" * pad
    if len(t.kinds) != 1: return "unknown" + q
    k = next(iter(t.kinds))
    if k == "num": return (("u16" if t.hi < 60000 else "f64") if t.whole and t.lo >= 0 else ("f64" if t.hi > 1e5 else "f32")) + q
    if k == "list": return kind(t.item, False, pad) + "[0..64]" + q if t.item.n else "unknown" + q
    if k == "struct": return group(t, sorted(n for n in t.sub if NAME.match(n)), pad) + q if t.sub else "unknown" + q
    return {"bool": "boolean", "vec": "vector", "str": "string(0..255)"}[k] + q


def group(t, names, pad): return "struct {\n" + "".join("\t" * (pad + 1) + "%s: %s,\n" % (n, kind(t.sub[n], t.sub[n].n < t.n, pad + 1)) for n in names) + "\t" * pad + "}"


def main(out, net="/tmp/net.json"):
    os.makedirs(out, exist_ok=True); packets = json.load(open(net)); rest, fighter = Seen(), Seen(); moved = {}; pairs = 0
    for i, p in enumerate(packets):
        rest.see({k: v for k, v in p.items() if k not in ("human", "bot", "cup")})
        for side in ("human", "bot"):
            fighter.see(p[side])
            if i:
                pairs += 1; q = packets[i - 1][side]
                for k in set(q) | set(p[side]): moved[k] = moved.get(k, 0) + (q.get(k) != p[side].get(k))
    head = lambda n: 'option ServerOutput = "%s/%s.server.luau"\noption ClientOutput = "%s/%s.client.luau"\noption ManualReplication = true\n\n' % (out, n, out, n)
    event = lambda n, data: "event %s {\n\tFrom: Server,\n\tType: Reliable,\n\tCall: SingleSync,\n\tData: %s\n}\n" % (n, data)
    names = sorted(n for n in fighter.sub if NAME.match(n))
    open(os.path.join(out, "full.blink"), "w").write(head("full") + "struct Fighter " + group(fighter, names, 0)[7:] + "\n\n" + event("Snapshot", "struct {\n\t\thuman: Fighter,\n\t\tbot: Fighter,\n\t\trest: %s,\n\t}" % kind(rest, False, 2)))
    still = [n for n in names if not moved[n]]; often = [n for n in names if moved[n] > .3 * pairs]; rare = [n for n in names if n not in still and n not in often]; half = len(rare) // 2
    shape = {"still": still, "rare": [rare[:half], rare[half:]], "alone": often}
    fields = ["side: u8", "still: " + group(fighter, still, 2)] + ["rare%d: %s" % (i, group(fighter, r, 2)) for i, r in enumerate(shape["rare"])] + ["%s: %s" % (n, kind(fighter.sub[n], fighter.sub[n].n < fighter.n, 2)) for n in often]
    open(os.path.join(out, "state.blink"), "w").write(head("state") + "state Fighters {\n\tRecord: struct {\n" + "".join("\t\t%s,\n" % f for f in fields) + "\t}\n}\n\n" + event("Rest", kind(rest)))
    json.dump(shape, open(os.path.join(out, "shape.json"), "w"))
    print("%d packets, %d fields a fighter: %d never move in the fight, %d move in most packets" % (len(packets), len(names), len(still), len(often)))


if __name__ == "__main__":
    main(*sys.argv[1:3])
