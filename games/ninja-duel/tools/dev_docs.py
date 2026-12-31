"""Ce qu'une discussion doit savoir, sans lire les documents en entier (31/12, METH-002).

  python3 tools/dev.py etat [--metier DEV]        HEAD, ce qui a changé depuis ton passage, ce qui t'attend
  python3 tools/dev.py doc DEC-071                le texte d'une décision, d'un ticket, d'une transmission
  python3 tools/dev.py doc racketteur boutique    où c'est écrit ; -n 1 pour lire le premier
  python3 tools/dev.py tickets [P0] [IN_PROGRESS] [mot]
  python3 tools/dev.py rotation [--garder 2026-12-26] [--ecrire]

Rien n'est stocké : les sept documents restent les seuls propriétaires, tout est relu à chaque appel.
"""
from collections import Counter
from pathlib import Path
import datetime
import os
import re
import subprocess
import unicodedata

ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / 'docs'
ACTIVE = DOCS / 'active'
COMMANDS = ('etat', 'doc', 'tickets', 'rotation')
METIERS = ('DEV', 'CM', 'ANIMATEUR', 'DESIGN', 'OUTILLEUR')
COMMON = 'claude/ninja-duel-2026-10-14'
IDENT = re.compile(r'^[A-Z][A-Z0-9]*(?:-[A-Z0-9]+)*-\d{3,8}$')
YEAR = 2026


def plain(text):
    return ''.join(c for c in unicodedata.normalize('NFD', text.lower()) if unicodedata.category(c) != 'Mn')


def read(path):
    return path.read_text(encoding='utf-8')


def date_of(title):
    """The day a transmission or a block of the state was written, or None."""
    m = re.search(r'-(20\d{2})(\d{2})(\d{2})\b', title)
    if m:
        return '-'.join(m.groups())
    for day, month in re.findall(r'\b(\d{1,2})(?:er)?/(\d{1,2})\b', title[:260]):
        if 1 <= int(day) <= 31 and 1 <= int(month) <= 12:
            return f'{YEAR}-{int(month):02d}-{int(day):02d}'
    return None


def starts(lines, bold):
    """Where a section begins: a heading; in the state, a bold line that opens a block."""
    fenced = False
    for i, line in enumerate(lines):
        if line.startswith('```'):
            fenced = not fenced
        if fenced:
            continue
        if re.match(r'^#{1,4} ', line) or (bold and line.startswith('**')):
            yield i


def sections(path):
    lines = read(path).split('\n')
    bold = path.name == 'CURRENT_STATE.md' or path.parent.name == 'etat'
    marks = [i for i in starts(lines, bold)]
    if not marks or marks[0] != 0:
        marks.insert(0, 0)
    for a, b in zip(marks, marks[1:] + [len(lines)]):
        text = '\n'.join(lines[a:b]).rstrip()
        if text.strip():
            yield {'file': path, 'line': a + 1, 'title': lines[a].lstrip('#* ').strip(), 'level': len(lines[a]) - len(lines[a].lstrip('#')),
                   'text': text}


def whole(path, line):
    """A section with its subsections: what an ID owns."""
    lines = read(path).split('\n')
    level = len(lines[line - 1]) - len(lines[line - 1].lstrip('#'))
    if not level:
        return next(s['text'] for s in sections(path) if s['line'] == line)
    for i in range(line, len(lines)):
        m = re.match(r'^(#+) ', lines[i])
        if m and len(m.group(1)) <= level:
            return '\n'.join(lines[line - 1:i]).rstrip()
    return '\n'.join(lines[line - 1:]).rstrip()


def corpus(everything):
    order = sorted(ACTIVE.glob('*.md')) + sorted((DOCS / 'archive/transmissions').glob('*.md')) + sorted((DOCS / 'archive/etat').glob('*.md'))
    rest = [p for p in sorted(DOCS.rglob('*.md')) if p not in order and (everything or 'archive' not in p.relative_to(DOCS).parts)]
    return order + rest + sorted(ROOT.glob('tools/*/README.md'))


def show(text, limit):
    if len(text) <= limit:
        return text
    return text[:limit].rsplit('\n', 1)[0] + f'\n… coupé : {len(text)} caractères en tout (--max {len(text)} pour tout lire)'


def doc(words, number=0, limit=6000, everything=False):
    where = corpus(everything)
    if len(words) == 1 and IDENT.match(words[0].upper()):
        key = words[0].upper()
        found = [s for p in where for s in sections(p) if re.match(r'(?:\W|)*' + re.escape(key) + r'(?![\w-])', s['title'])]
        if found:
            s = found[0]
            print(f"{s['file'].relative_to(ROOT)}:{s['line']}")
            print(show(whole(s['file'], s['line']), limit))
            for other in found[1:4]:
                print(f"aussi : {other['file'].relative_to(ROOT)}:{other['line']}")
            return 0
    wanted = [plain(w) for w in words]
    hits = []
    for rank, path in enumerate(where):
        for s in sections(path):
            title, body = plain(s['title']), plain(s['text'])
            if not all(w in body for w in wanted):
                continue
            score = sum(6 * (w in title) + min(body.count(w), 4) for w in wanted) + (4 if path.parent == ACTIVE else 0)
            hits.append((-score, rank, s['line'], s))
    hits.sort(key=lambda h: h[:3])
    if not hits:
        print('Rien. Essaie moins de mots, ou --tout (toutes les archives).')
        return 1
    if number:
        s = hits[number - 1][3]
        print(f"{s['file'].relative_to(ROOT)}:{s['line']}")
        print(show(s['text'], limit))
        return 0
    for i, (_, _, _, s) in enumerate(hits[:8], 1):
        print(f"{i}. {s['file'].relative_to(ROOT)}:{s['line']} ({len(s['text'])}) {s['title'][:130]}")
    if len(hits) > 8:
        print(f'… {len(hits)} passages en tout')
    return 0


def tickets(filters, limit=40):
    rows = []
    for s in re.finditer(r'^## ([A-Z][A-Z-]*-\d{3}) — ([^\n]+)\n(.*?)(?=^## |\Z)', read(ACTIVE / 'MASTER_BACKLOG.md'), re.M | re.S):
        fields = dict(re.findall(r'^- (\w+): (.+)$', s.group(3), re.M))
        rows.append((fields.get('priority', '?'), fields.get('status', '?'), s.group(1), s.group(2), fields.get('subsystem', '')))
    for f in filters:
        rows = [r for r in rows if f in (r[0], r[1])] if f in ('P0', 'P1', 'P2', 'P3') or f.isupper() and '_' in f or f in ('OPEN', 'PARTIAL', 'DONE', 'BLOCKED', 'DEFERRED', 'REJECTED') \
            else [r for r in rows if plain(f) in plain(' '.join(r))]
    print(f'{len(rows)} tickets', dict(Counter(r[1] for r in rows)))
    for r in sorted(rows)[:limit]:
        print(f'{r[0]} {r[1]:11} {r[2]:14} {r[3][:95]}')
    return 0


def git(*args):
    done = subprocess.run(['git', *args], cwd=ROOT, capture_output=True, text=True, encoding='utf-8', errors='replace')
    return done.stdout.strip() if done.returncode == 0 else ''


def addressed(title, metier):
    """Is this transmission for that trade? « DEV → DESIGN », « (pour DESIGN, CM) », « à tous »."""
    target = title.split('→', 1)[1] if '→' in title else title.split('—', 2)[-1]
    names = {'ANIMATEUR': 'ANIM'}.get(metier, metier)
    return bool(re.search(r'\b' + names + r'\w*', target) or re.search(r'\b(tous|toutes les discussions)\b', target))


def inbox(metier, archives=False):
    paths = [ACTIVE / 'SINCE_LAST_CLAUDE.md'] + (sorted((DOCS / 'archive/transmissions').glob('*.md'), reverse=True) if archives else [])
    for path in paths:
        for s in sections(path):
            if s['title'].startswith('INBOX') and addressed(s['title'], metier) and not re.match(r'INBOX-' + metier[:4], s['title']):
                yield s


AREAS = (('src/Client', 'client'), ('src/Server', 'serveur'), ('src/Shared', 'partagé'), ('tests', 'essais'), ('docs/design', 'maquettes'),
         ('docs', 'documents'), ('tools', 'outils'), ('assets', 'images'))


def etat(metier='DEV', offline=False, archives=False):
    if not offline:
        subprocess.run(['git', 'fetch', '-q', 'origin', COMMON], cwd=ROOT, capture_output=True, timeout=120)
    head, remote = git('rev-parse', '--short', 'HEAD'), git('rev-parse', '--short', 'origin/' + COMMON)
    behind, ahead = git('rev-list', '--count', f'HEAD..origin/{COMMON}') or '?', git('rev-list', '--count', f'origin/{COMMON}..HEAD') or '?'
    dirty = len(git('status', '--porcelain').splitlines())
    print(f"HEAD {head} ({git('log', '-1', '--format=%cd', '--date=format:%d/%m %H:%M')}) · branche commune {remote} · {behind} commit(s) de retard, {ahead} d'avance"
          + (f' · {dirty} fichier(s) modifié(s)' if dirty else ''))
    page = re.search(r'^## En une page\n(.*?)(?=^## |^\*\*|\Z)', read(ACTIVE / 'CURRENT_STATE.md'), re.M | re.S)
    if page:
        print(page.group(1).strip())
    mark = Path(git('rev-parse', '--git-common-dir') or '.git')
    mark = (mark if mark.is_absolute() else (ROOT / mark)) / f'nd-passage-{metier}'
    last = mark.read_text().strip() if mark.is_file() else ''
    if last and git('cat-file', '-t', last) == 'commit':
        log = git('log', '--format=%h %an · %s', f'{last}..HEAD').splitlines()
        print(f'\nDepuis ton passage ({last[:8]}) : {len(log)} commit(s)')
        areas = Counter()
        for name in git('diff', '--name-only', last, 'HEAD', '--', '.').splitlines():
            local = name.split('ninja-duel/', 1)[-1]
            areas[next((label for start, label in AREAS if local.startswith(start)), 'autres')] += 1
        if areas:
            print('  ' + ', '.join(f'{label} {n}' for label, n in areas.most_common()))
    else:
        log = git('log', '-6', '--format=%h %an · %s').splitlines()
        print('\nDerniers commits')
    for line in log[:10]:
        print('  ' + line[:150])
    if mark.parent.is_dir():
        mark.write_text(git('rev-parse', 'HEAD') + '\n')
    waiting = list(inbox(metier, archives))
    print(f'\nPour {metier} : {len(waiting)} transmission(s)' + ('' if archives else ' récentes (--archives : aussi les anciennes)'))
    for s in waiting[:12]:
        print(f"  {s['title'].split(' — ')[0]} ({len(s['text'])}) {' — '.join(s['title'].split(' — ')[1:])[:110]}")
    print('\nLire : dev.py doc ID | dev.py doc mots | dev.py tickets P0 | dev.py qui Client/Module | dev.py impact')
    return 0


def rebase(text, path, home):
    """Relative links keep pointing at the same file once the text has moved."""
    def link(m):
        target = m.group(2)
        if re.match(r'[a-zA-Z][a-zA-Z0-9+.-]*:|#|/', target):
            return m.group(0)
        name, _, anchor = target.partition('#')
        moved = Path(*[os.pardir] * len(home.relative_to(DOCS).parts)) / Path(*path.parent.relative_to(DOCS).parts) / name
        parts = []
        for part in moved.parts:
            if part == '..' and parts and parts[-1] != '..':
                parts.pop()
            else:
                parts.append(part)
        return m.group(1) + '/'.join(parts) + ('#' + anchor if anchor else '') + m.group(3)
    return re.sub(r'(\]\(<?)([^)>\s]+)(>?\))', link, text)


def cut(path, keep_from):
    """(what stays, {month: what leaves}): blocks in their order, untouched."""
    lines = read(path).split('\n')
    state = path.name == 'CURRENT_STATE.md'
    marks = [i for i in starts(lines, state) if (state or lines[i].startswith('## '))]
    head = lines[:marks[0]]
    stay, leave, day = [], {}, None
    for a, b in zip(marks, marks[1:] + [len(lines)]):
        title = lines[a]
        day = date_of(title) or day
        keeps = title.startswith('## En une page') or (day or '9999') >= keep_from or 'PENDING' in title
        (stay if keeps else leave.setdefault((day or keep_from)[:7], [])).append('\n'.join(lines[a:b]).rstrip('\n'))
    return '\n'.join(head).rstrip('\n'), stay, leave


def rotation(keep_from, write=False):
    problems = 0
    for name, folder, label in (('SINCE_LAST_CLAUDE.md', 'transmissions', 'Transmissions'), ('CURRENT_STATE.md', 'etat', 'État du jeu, blocs datés')):
        path, home = ACTIVE / name, DOCS / 'archive' / folder
        before = read(path)
        head, stay, leave = cut(path, keep_from)
        moved = sum(len(t) for blocks in leave.values() for t in blocks)
        kept = [line for line in before.split('\n') if line.strip()]
        after = [line for t in [head, *stay, *(t for blocks in leave.values() for t in blocks)] for line in t.split('\n') if line.strip()]
        lost = Counter(kept) - Counter(after)
        print(f'{name} : {len(before)} caractères ; reste {len(stay)} blocs, part {sum(map(len, leave.values()))} ({moved} caractères) ; lignes perdues : {sum(lost.values())}')
        problems += sum(lost.values())
        if not write or lost:
            continue
        home.mkdir(parents=True, exist_ok=True)
        for month, blocks in leave.items():
            target = home / (month + '.md')
            title = f'# {label}, {month} — archives\n\nTexte d’origine sorti de [{name}](../../active/{name}) ; seuls les liens sont adaptés. Chercher : `python3 tools/dev.py doc mots`.'
            old = read(target).split('\n\n', 2)[2].rstrip('\n') if target.is_file() else ''
            text = '\n\n'.join(rebase(t, path, home) for t in blocks)
            target.write_text(title + '\n\n' + text + ('\n\n' + old if old else '') + '\n', encoding='utf-8')
        path.write_text('\n\n'.join(t for t in [head, *stay] if t) + '\n', encoding='utf-8')
    return 1 if problems else 0


def arguments(sub):
    e = sub.add_parser('etat', help='ce qu’il faut savoir en arrivant')
    e.add_argument('--metier', choices=METIERS, default='DEV')
    e.add_argument('--hors-ligne', action='store_true')
    e.add_argument('--archives', action='store_true', help='aussi les transmissions rangées')
    d = sub.add_parser('doc', help='une décision, un ticket, une transmission, ou des mots')
    d.add_argument('mots', nargs='+')
    d.add_argument('-n', type=int, default=0, help='lire le énième passage trouvé')
    d.add_argument('--max', type=int, default=6000)
    d.add_argument('--tout', action='store_true', help='chercher aussi dans toutes les archives')
    t = sub.add_parser('tickets', help='le backlog en lignes')
    t.add_argument('filtres', nargs='*')
    r = sub.add_parser('rotation', help='range l’ancien dans docs/archive, sans rien perdre')
    r.add_argument('--garder', default=(datetime.date.today() - datetime.timedelta(days=5)).isoformat(), help='AAAA-MM-JJ : ce qui est plus ancien part')
    r.add_argument('--ecrire', action='store_true')


def run(args):
    if args.command == 'etat':
        return etat(args.metier, args.hors_ligne, args.archives)
    if args.command == 'doc':
        return doc(args.mots, args.n, args.max, args.tout)
    if args.command == 'tickets':
        return tickets(args.filtres)
    if args.command == 'rotation':
        return rotation(args.garder, args.ecrire)
    return None
