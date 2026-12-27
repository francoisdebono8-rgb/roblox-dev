#!/usr/bin/env python3
"""The lint gate of SyphoDev's roblox-code skill (Selene), kept to what is a bug in Ninja Duel.

Selene was run on src/ on 19/11 with the Roblox standard library (tools/syphodev/selene_roblox_std.py):
132 errors and 10 283 warnings. Nearly all of them are the project's style (several
statements on a line, shadowing) or false positives of the generated library (`assert`
with one argument, `Vector3.yAxis:Cross`). The ten `if_same_then_else` were read and are
deliberate. One finding was a real bug: a multiple assignment from a single if-expression,

    local targets,rate=if c then wallRunTargets(...) else wallTargets(...)

Luau keeps ONE value from an if-expression, so `rate` was always nil (VelmoraMotionEngine,
the wall pose). This gate looks for that pattern, and (21/12) for a field that shares the name of a
function of its class:

    function Leap.flight(...) end ... self.flight=nil ... if self.flight then

A field left nil gives the class's function back (__index), so the test is always true:
the village's chakra leap failed every frame that way. And (27/12) for a sign that is not plain ASCII between the
brackets of a pattern:

    string.gsub(text,"%s*[•▪]%s*",", ")

A Lua pattern reads bytes: the set holds the three bytes of each sign, and one « • » gave three commas on the
village's goal (« the Loudmouth, , , the Ramen Stand »). It needs no Selene and no network:

    python3 tools/syphodev/lint_src.py          (from games/ninja-duel; in tests/run.sh)
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2] / "src"
# `local a,b = if ...` or `a,b = if ...` whose right side is a single if-expression (no
# second top-level value, which would itself start with `if` or follow a top-level comma).
MULTI = re.compile(r"^\s*(local\s+)?[A-Za-z_][\w.]*\s*(,\s*[A-Za-z_][\w.]*\s*)+=\s*if\b(?P<rhs>.*)$")


def top_level_comma(s):
    depth = 0
    quote = None
    for ch in s:
        if quote:
            if ch == quote:
                quote = None
            continue
        if ch in "\"'":
            quote = ch
        elif ch in "([{":
            depth += 1
        elif ch in ")]}":
            depth -= 1
        elif ch == "," and depth == 0:
            return True
    return False


def scan():
    found = []
    for path in sorted(ROOT.rglob("*.luau")):
        for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            code = line.split("--", 1)[0]
            m = MULTI.match(code)
            if m and not top_level_comma(m.group("rhs")):
                found.append(f"{path.relative_to(ROOT.parent)}:{n}: several names take ONE value "
                             f"from an if-expression: {code.strip()[:120]}")
    return found


# Fields always given a value before they are read: the shared name does no harm there.
SHARED_OK = {("HubClient.luau", "barText"), ("Leaderboard.luau", "kitTabs"), ("StoryScene.luau", "lines"),
             ("DevChallengeFilm.luau", "plan"), ("DevSceneFilm.luau", "plan")}


def shared_names():
    """A field `self.x` assigned in a class (X.__index=X) that also has a function `x`."""
    found = []
    for path in sorted(ROOT.rglob("*.luau")):
        text = path.read_text(encoding="utf-8")
        for cls in set(re.findall(r"^(\w+)\.__index\s*=\s*\1\b", text, re.M)):
            names = set(re.findall(r"^function " + cls + r"[.:](\w+)", text, re.M))
            for name in sorted(names):
                m = re.search(r"\bself\." + name + r"\s*=(?!=)", text)
                if m and (path.name, name) not in SHARED_OK:
                    line = text.count("\n", 0, m.start()) + 1
                    found.append(f"{path.relative_to(ROOT.parent)}:{line}: self.{name} has the name of "
                                 f"{cls}.{name}: left nil, it gives the function back")
    return found


# A set of a pattern that holds a sign of several bytes, in a call that reads patterns.
WIDE = re.compile(r"\b(?:gsub|gmatch|match|find)\s*\(|:(?:gsub|gmatch|match|find)\s*\(")
SET = re.compile(r"\[[^\]\n]*[^\x00-\x7F][^\]\n]*\]")


def wide_sets():
    """A pattern with a non-ASCII sign between brackets: it is matched byte by byte."""
    found = []
    for path in sorted(ROOT.rglob("*.luau")):
        for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            if line.lstrip().startswith("--") or not WIDE.search(line):
                continue
            for text in re.findall(r'"((?:[^"\\]|\\.)*)"', line.split(" -- ", 1)[0]):
                if SET.search(text):
                    found.append(f"{path.relative_to(ROOT.parent)}:{n}: a sign of several bytes between brackets, "
                                 f"read byte by byte: {text[:60]}")
    return found


TWICE = re.compile(r"^function ([A-Za-z_]\w*(?:\.\w+)*[.:]\w+)\s*\(", re.M)


def twins():
    """The same function written twice in a module: the last one silently takes the first one's place."""
    found = []
    for path in sorted(ROOT.rglob("*.luau")):
        text = path.read_text(encoding="utf-8")
        first = {}
        for m in TWICE.finditer(text):
            name = m.group(1).replace(":", ".")
            line = text.count("\n", 0, m.start()) + 1
            if name in first:
                found.append(f"{path.relative_to(ROOT.parent)}:{line}: {name} is already written line {first[name]}")
            first.setdefault(name, line)
    return found


if __name__ == "__main__":
    double = twins()
    for b in double:
        print(b)
    if double:
        print(f"FAIL {len(double)} function(s) written twice in the same module")
        sys.exit(1)
    print("PASS no function is written twice in a module of src/")
    wide = wide_sets()
    for b in wide:
        print(b)
    if wide:
        print(f"FAIL {len(wide)} pattern(s) with a sign that is not ASCII between brackets")
        sys.exit(1)
    print("PASS no pattern reads a sign byte by byte in src/")
    shared = shared_names()
    for b in shared:
        print(b)
    if shared:
        print(f"FAIL {len(shared)} field(s) with the name of a function of their class")
        sys.exit(1)
    print("PASS no field takes the name of a function of its class in src/")
    bad = scan()
    for b in bad:
        print(b)
    if bad:
        print(f"FAIL {len(bad)} multiple assignment(s) from a single if-expression "
              "(write an if statement that assigns every name)")
        sys.exit(1)
    print("PASS no multiple assignment from a single if-expression in src/ (Selene's unbalanced_assignments)")
