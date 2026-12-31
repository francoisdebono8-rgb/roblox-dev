"""Quels essais pour cette modification, et ne rejouer que ce qui peut avoir changé (31/12, METH-002).

  python3 tools/dev.py qui Client/HubClient      qui le charge, ce qu'il charge, les essais qui l'ouvrent
  python3 tools/dev.py clip Lion.Sweep           le fichier qui gagne, son export, son script Blender, qui le joue
  python3 tools/dev.py impact [--depuis REV]     les essais que ce changement a pu casser
  python3 tools/dev.py valide [--sans-places]    essais, documents, frontières, lint, quatre places ; douze lignes à la fin
  python3 tools/dev.py valide --tout             sans rien reprendre : avant une publication
  python3 tools/dev.py valide --jour 2027-01-09  les essais comme si on était ce jour-là (tournoi, semaine, rivaux)

Une preuve est reprise seulement si rien de ce que l'essai a ouvert n'a changé : chaque fichier (son contenu), chaque
dossier qu'il a listé, chaque fichier qu'il a cherché sans le trouver, sa commande, luau et lune. Ce qu'il ouvre est relevé
par strace pendant qu'il joue, pas deviné. Sans strace (Mac), tout est rejoué. Un échec n'est jamais gardé.
"""
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import codecs
import datetime
import hashlib
import json
import os
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import time

COMMANDS = ('qui', 'clip', 'impact', 'valide')
ROOT = Path(__file__).resolve().parents[1]
TOP = ROOT.parents[1]
KEEP = Path(os.environ.get('NINJA_TESTS_KEEP') or '~/.cache/ninja-duel-tests').expanduser() / 'preuves'
DAYS = 7
COMMON = 'origin/claude/ninja-duel-2026-10-14'
CALL = re.compile(r'(\w+)\((?:(?:AT_FDCWD|\d+)(?:<([^>]*)>)?, )?"((?:[^"\\]|\\.)*)"(.*)$')
seen = {}


def digest(path):
    """sha1 of a file, remembered for as long as it has not been written again."""
    try:
        info = os.stat(path)
    except OSError:
        return None
    key = (str(path), info.st_mtime_ns, info.st_size)
    if key not in seen:
        seen[key] = hashlib.sha1(Path(path).read_bytes()).hexdigest()
    return seen[key]


def listing(path):
    try:
        return sorted(name for name in os.listdir(path) if name != '__pycache__')
    except OSError:
        return None


def tools():
    found = {}
    for name in ('luau', 'lune'):
        where = os.environ.get(name.upper()) or str(Path.home() / '.ninja-duel-tools' / name)
        found[name] = where if Path(where).is_file() else (shutil.which(name) or '')
    if not all(found.values()):
        raise SystemExit('luau et lune sont nécessaires : bash tests/install_tools.sh')
    return found


def suites():
    """The suites as tests/run.sh lists them: that file stays the only list."""
    for line in (ROOT / 'tests/run.sh').read_text(encoding='utf-8').splitlines():
        if line.startswith('run ') and not line.startswith('run()'):
            words = shlex.split(line)
            yield words[1], words[2:]


def spec_of(command):
    return next((w for w in reversed(command) if w.endswith(('.luau', '.py'))), '')


def opened(log):
    """What a run opened inside the repository: files read, folders listed, names looked for in vain."""
    files, folders, absent, written = set(), set(), set(), set()
    for line in log.read_text(encoding='utf-8', errors='replace').splitlines():
        m = CALL.search(line)
        if not m:
            continue
        base, name, rest = m.group(2) or str(ROOT), m.group(3), m.group(4)
        if '\\' in name:
            name = codecs.escape_decode(name.encode())[0].decode('utf-8', 'replace')
        path = os.path.normpath(os.path.join(base, name))
        if not path.startswith(str(TOP) + os.sep) or '__pycache__' in path:
            continue
        rel = os.path.relpath(path, TOP)
        if re.search(r'O_WRONLY|O_RDWR|O_CREAT', rest):
            written.add(rel)
        elif 'ENOENT' in rest or ('unfinished' in rest and not os.path.exists(path)):
            absent.add(rel)
        elif '= -1' in rest:
            continue
        elif 'O_DIRECTORY' in rest:
            folders.add(rel)
        elif os.path.isfile(path):
            files.add(rel)
    return files - written, folders, absent - written


def what_plays():
    """The tools' own content, and the clock's zone: a page writes the hour of who reads it."""
    zone = time.strftime('%z')
    return {**{k: digest(v) for k, v in tools().items()}, **({} if zone == '+0000' else {'zone': zone})}


def stale(record, command, versions):
    """Why this proof cannot be taken again, or None."""
    if not record:
        return 'jamais joué ici'
    if record['command'] != command or record['tools'] != versions:
        return 'commande ou outil'
    if time.time() - record['time'] > DAYS * 86400:
        return f'plus de {DAYS} jours'
    if any(rel.startswith('.git' + os.sep) for rel in record['files']):
        return 'lit Git'
    for rel, sha in record['files'].items():
        if digest(TOP / rel) != sha:
            return rel
    own = (TOP / record['spec']).read_text(encoding='utf-8') if record['spec'] else ''
    lists = 'readDir' in own or '.names' in own or not record['spec'].endswith('.luau')
    for rel, names in record['folders'].items():
        now = listing(TOP / rel)
        # A module that has just been added is only a name in the harness's table until something requires it.
        if now != names and (lists or now is None or set(names) - set(now)):
            return rel + '/'
    return next((rel for rel in record['absent'] if (TOP / rel).exists()), None)


def recall(label):
    path = KEEP / (label + '.json')
    try:
        return json.loads(path.read_text(encoding='utf-8'))
    except (OSError, ValueError):
        return None


def play(label, command, env, versions, again):
    before = recall(label)
    other_day = 'FAKETIME' in env
    why = 'demandé' if again or other_day else stale(before, command, versions)
    if why is None:
        return {**before, 'taken': True, 'label': label}
    trace = None if other_day else shutil.which('strace')
    real = [w.replace('$LUNE', env['LUNE']).replace('$LUAU', env['LUAU']) for w in command]
    with tempfile.TemporaryDirectory() as folder:
        log = Path(folder) / 'trace'
        head = [trace, '-f', '-qq', '-y', '-e', 'trace=open,openat,stat,newfstatat,statx,access,faccessat,faccessat2', '-o', str(log)] if trace else []
        start = time.time()
        done = subprocess.run(head + real, cwd=ROOT, env=env, capture_output=True, text=True, encoding='utf-8', errors='replace')
        seconds = round(time.time() - start, 1)
        out = (done.stdout or '').strip().splitlines()
        row = {'label': label, 'spec': str((ROOT / spec_of(command)).relative_to(TOP)) if spec_of(command) else '', 'command': command, 'tools': versions,
               'time': time.time(), 'seconds': seconds, 'exit': done.returncode, 'summary': out[-1] if out else ''}
        path = KEEP / (label + '.json')
        if done.returncode:
            if not other_day:
                path.unlink(missing_ok=True)
            row['output'] = (done.stdout or '') + (done.stderr or '')
        elif trace:
            files, folders, absent = opened(log)
            if any(os.stat(TOP / rel).st_mtime >= start for rel in files):
                return {**row, 'taken': False, 'why': why}  # written while it was being read: nothing is proved
            row.update(files={rel: digest(TOP / rel) for rel in sorted(files)}, folders={rel: listing(TOP / rel) for rel in sorted(folders)}, absent=sorted(absent))
            KEEP.mkdir(parents=True, exist_ok=True)
            path.write_text(json.dumps(row), encoding='utf-8')
    return {**row, 'taken': False, 'why': why}


def git(*args):
    return subprocess.run(['git', *args], cwd=TOP, capture_output=True, text=True).stdout.strip()


# --- the modules' own links -------------------------------------------------------------------------------------------

def modules():
    """{module: the modules it requires}, read in the code now: nothing to refresh."""
    texts = {str(p.relative_to(ROOT / 'src'))[:-5]: p.read_text(encoding='utf-8') for p in (ROOT / 'src').rglob('*.luau')}
    named = {}
    for key in texts:
        named.setdefault(re.sub(r'\.(client|server)$', '', os.path.basename(key)), []).append(key)
    links = {}
    for key, text in texts.items():
        links[key] = set()
        for m in re.finditer(r'require\(([^()]*(?:\([^()]*\))?[^()]*)\)', text):
            words = re.findall(r'[A-Za-z_]\w*', m.group(1))
            found = named.get(words[-1], []) if words else []
            if len(found) > 1:
                side = next((w for w in reversed(words[:-1]) if w in ('Shared', 'Client', 'Server')), key.split('/')[0])
                found = [f for f in found if f.startswith(side + '/')] or found
            links[key].update(found)
    return links


def opening(names):
    """The suites that open these files, from what they really opened; a suite never played here is told apart."""
    wanted = {f'games/ninja-duel/src/{n}.luau' for n in names}
    hit, unknown = [], 0
    for label, _ in suites():
        record = recall(label)
        if not record:
            unknown += 1
        elif wanted & set(record['files']):
            hit.append((label, record['seconds']))
    return hit, unknown


def wrap(names, width=150):
    line, lines = '', []
    for name in names:
        if len(line) + len(name) > width:
            lines.append(line)
            line = ''
        line += name + ' '
    return '\n'.join('  ' + text.rstrip() for text in lines + [line] if text)


def qui(name):
    links = modules()
    keys = [k for k in links if k == name or os.path.basename(k).split('.')[0] == os.path.basename(name).split('.')[0] and (('/' not in name) or k.startswith(name.split('/')[0]))]
    if not keys:
        print('Pas de module de ce nom dans src/')
        return 1
    for key in keys:
        users = sorted(k for k, v in links.items() if key in v)
        print(f'{key} : {len((ROOT / "src" / (key + ".luau")).read_text(encoding="utf-8").splitlines())} lignes')
        print(f' chargé par {len(users)} :\n{wrap(users)}' if users else ' chargé par personne')
        print(f' charge {len(links[key])} :\n{wrap(sorted(links[key]))}')
        hit, unknown = opening([key])
        print(f' ouvert par {len(hit)} essais ({round(sum(s for _, s in hit) / 2)} s à deux) :\n{wrap(label for label, _ in hit)}' + (f'\n ({unknown} essais jamais joués ici : dev.py valide --sans-places les relève)' if unknown else ''))
    return 0


def clip(name):
    """One gesture from its Blender script to the game. The files of an index are laid one over the other: the last one wins."""
    order = []
    for index in ('AuthoredClips', 'AuthoredJutsu'):
        for file in re.findall(r'\b(' + index + r'\w+)\b', (ROOT / f'src/Client/{index}.luau').read_text(encoding='utf-8')):
            if file not in order:
                order.append(file)
    key = re.compile(r'\["(' + re.escape(name) + r'[^"]*)"\]\s*=\s*\{fps=(\d+),frames=(\d+),length=([\d.]+),loop=(\w+)')
    found = {}
    for file in order:
        path = ROOT / f'src/Client/{file}.luau'
        if path.is_file():
            for m in key.finditer(path.read_text(encoding='utf-8')):
                found.setdefault(m.group(1), []).append((file, m.groups()[1:]))
    if not found:
        print('Aucun geste de ce nom (essaie son début : Lion.Parkour)')
        return 1
    if len(found) > 6:
        print(f'{len(found)} gestes :\n' + wrap(sorted(found)))
        return 0
    for full, files in sorted(found.items()):
        file, (fps, frames, length, loop) = files[-1]
        print(f"{full} : {length} s, {frames} images à {fps}{', boucle' if loop == 'true' else ''} · {file}" + (f" (cache {', '.join(f for f, _ in files[:-1])})" if len(files) > 1 else ''))
        for label, folder, suffixes in (('export', 'tools/blender/exports', ('.json',)), ('script', 'tools/blender', ('.py',)), ('joué par', 'src', ('.luau',)), ('essais', 'tests', ('.luau',))):
            names = [str(p.relative_to(ROOT)) for p in sorted((ROOT / folder).rglob('*')) if p.suffix in suffixes and not p.name.startswith('Authored') and re.search(r'["\']' + re.escape(full) + r'["\']', p.read_text(encoding='utf-8', errors='replace'))]
            if names:
                print(f'  {label} : ' + ', '.join(names[-6:]))
    return 0


def changed(since):
    names = set(git('diff', '--name-only', since).splitlines()) | set(git('ls-files', '--others', '--exclude-standard').splitlines())
    return sorted(n for n in names if n)


def impact(since):
    files = changed(since)
    versions = what_plays()
    rows, why = [], Counter()
    for label, command in suites():
        record = recall(label)
        reason = stale(record, command, versions)
        if reason:
            rows.append((label, record['seconds'] if record else None))
            why[reason] += 1
    known = [s for _, s in rows if s is not None]
    print(f'{len(files)} fichier(s) changé(s) depuis {since} ; {len(rows)} essais à rejouer sur {len(list(suites()))}, environ {round(sum(known) / 2)} s à deux'
          + (f' (sans compter {len(rows) - len(known)} jamais joués ici)' if len(known) < len(rows) else ''))
    if len(rows) < 60:
        print(wrap(label for label, _ in rows))
    for reason, n in why.most_common(6):
        print(f'  {n:3} à cause de {reason}')
    return 0


# --- the whole check ----------------------------------------------------------------------------------------------------

def step(name, command, cwd, env):
    start = time.time()
    done = subprocess.run(command, cwd=cwd, env=env, capture_output=True, text=True, encoding='utf-8', errors='replace')
    return name, done.returncode, (done.stdout or '') + (done.stderr or ''), round(time.time() - start)


def calendar(day):
    """The suites on another day: the week's tournament, the week's rivals, the end of a year."""
    try:
        import libfaketime
    except ImportError:
        raise SystemExit('pip install --break-system-packages libfaketime')
    lib = next(Path(libfaketime.__file__).parent.rglob('libfaketime.so.1'))
    return {'LD_PRELOAD': str(lib), 'FAKETIME': f'@{day} 15:00:00', 'FAKETIME_DONT_FAKE_MONOTONIC': '1'}


def valide(again=False, places=True, day=None):
    where = tools()
    versions = what_plays()
    env = {**os.environ, 'LUAU': where['luau'], 'LUNE': where['lune']}
    if day:
        env.update(calendar(day))
        places = False
    out = ROOT / ('dist/valide-' + day if day else 'dist/valide')
    out.mkdir(parents=True, exist_ok=True)
    start, lines, bad = time.time(), [], 0
    head = f"{git('rev-parse', '--short', 'HEAD')}{' + modifications' if git('status', '--porcelain') else ''}"
    with ThreadPoolExecutor(max_workers=2) as pool:
        rows = list(pool.map(lambda s: play(s[0], s[1], env, versions, again), suites()))
    failed = [r for r in rows if r['exit']]
    taken = sum(r['taken'] for r in rows)
    lines.append(f'Essais : {len(rows) - len(failed)}/{len(rows)} passent ({len(rows) - taken} joués, {taken} repris) en {round(time.time() - start)} s')
    (out / 'essais.log').write_text('\n'.join(f"{r['label']:18} {'FAIL' if r['exit'] else 'repris' if r['taken'] else 'PASS'} {r['seconds']:7} s  {r['summary']}" for r in rows) + '\n', encoding='utf-8')
    for r in failed:
        (out / f"echec-{r['label']}.txt").write_text(r['output'], encoding='utf-8')
        words = [w for w in r['output'].splitlines() if re.match(r'(FAIL|.*[Ee]rror)', w)][:3]
        lines.append(f"  FAIL {r['label']} : " + ' | '.join(w.strip()[:160] for w in words or [r['summary'][:200]]))
    checks = [step('Documents', [sys.executable, 'tools/check_project_docs.py'], ROOT, env), step('Frontières', [sys.executable, 'tools/check_architecture.py'], TOP, env),
              step('Lint', [sys.executable, 'tools/syphodev/lint_src.py'], ROOT, env)]
    for name, code, text, _ in checks:
        bad += bool(code)
        lines.append(f"{name} : {'PASS' if not code else 'FAIL ' + ' | '.join([t for t in text.splitlines() if t.strip() and not t.startswith('PASS')][:4])[:400]}")
    if places and not failed and not bad:
        proof = out / 'preuve.json'
        listed = re.findall(r"\('(?:lune|luau)','(tests/[^']+)'\)", (ROOT / 'build.py').read_text(encoding='utf-8'))
        by = {spec_of(r['command']): r for r in rows}
        if not git('status', '--porcelain') and all(spec in by for spec in listed):
            proof.write_text(json.dumps({'tree': git('rev-parse', 'HEAD^{tree}'), 'commit': git('rev-parse', 'HEAD'), 'at': datetime.datetime.now(datetime.timezone.utc).isoformat(timespec='seconds'),
                                         'suites': {spec: {'exit': 0, 'summary': by[spec]['summary']} for spec in listed}}), encoding='utf-8')
            env['NINJA_TESTS_PROOF'] = '' if again else str(proof)
        for flag, name in ((None, 'NinjaDuel'), ('--debug', 'NinjaDuel-Debug'), ('--qa', 'NinjaDuel-QA'), ('--capture', 'NinjaDuel-Capture')):
            _, code, text, seconds = step(name, [sys.executable, 'build.py'] + ([flag] if flag else []), ROOT, env)
            (out / f'place-{name}.log').write_text(text, encoding='utf-8')
            bad += bool(code)
            manifest = json.loads((ROOT / f'dist/{name}.json').read_text(encoding='utf-8')) if not code else {}
            lines.append(f"Place {name} : " + (f"{manifest['sha256'][:12]}, jeu {manifest['runtimeFingerprint'][:12]}, {seconds} s" if not code else 'FAIL ' + text.strip().splitlines()[-1][:200]))
        _, code, text, _ = step('Isolation', [sys.executable, '-m', 'unittest', 'tests.test_build_isolation'], ROOT, env)
        bad += bool(code)
        lines.append('Isolation : ' + ('PASS' if not code else 'FAIL ' + text.strip().splitlines()[-1][:200]))
    ok = not failed and not bad
    lines.insert(0, f"{'BON' if ok else 'PAS BON'} · {head} · {round(time.time() - start)} s" + (f' · comme le {day}' if day else '' if places else ' · places non construites'))
    text = '\n'.join(lines)
    (out / 'resume.txt').write_text(text + '\n', encoding='utf-8')
    print(text + f'\nDétail : {out.relative_to(ROOT)}/')
    return 0 if ok else 1


def arguments(sub):
    q = sub.add_parser('qui', help='qui charge un module, ce qu’il charge, les essais qui l’ouvrent')
    q.add_argument('module')
    c = sub.add_parser('clip', help='un geste, de son script Blender au jeu')
    c.add_argument('nom')
    i = sub.add_parser('impact', help='les essais que ce changement a pu casser')
    i.add_argument('--depuis', default=COMMON)
    v = sub.add_parser('valide', help='tout le contrôle d’un commit, en douze lignes')
    v.add_argument('--tout', action='store_true', help='ne rien reprendre (avant une publication)')
    v.add_argument('--jour', help='AAAA-MM-JJ : les essais ce jour-là')
    v.add_argument('--sans-places', action='store_true', help='pendant qu’on travaille')


def run(args):
    if args.command == 'qui':
        return qui(args.module)
    if args.command == 'clip':
        return clip(args.nom)
    if args.command == 'impact':
        return impact(args.depuis)
    return valide(args.tout, not args.sans_places, args.jour)
