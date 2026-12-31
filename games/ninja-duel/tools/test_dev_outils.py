#!/usr/bin/env python3
"""dev_docs.py and dev_preuves.py: a rotation loses nothing, a proof is taken only when nothing it read has changed."""
from collections import Counter
from pathlib import Path
import os
import re
import sys
import tempfile
import time
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_project_docs as contract  # noqa: E402
import dev_docs as docs  # noqa: E402
import dev_preuves as proofs  # noqa: E402


class Documents(unittest.TestCase):
    def test_every_id_opens_its_own_section(self):
        for name in ('DECISIONS.md', 'MASTER_BACKLOG.md'):
            path = docs.ACTIVE / name
            for line, title in ((i, t) for i, t in enumerate(docs.read(path).split('\n'), 1) if re.match(r'^## [A-Z-]+-\d{3} — ', t)):
                key = title[3:].split(' — ')[0]
                text = docs.whole(path, line)
                self.assertTrue(text.startswith('## ' + key), key)
                self.assertNotRegex(text[4:], r'(?m)^## ')

    def test_the_day_of_a_block(self):
        self.assertEqual(docs.date_of('INBOX-DEV-CHOIX-20261227 — DEV, 26/12'), '2026-12-27')
        self.assertEqual(docs.date_of('**DEV, 1er/12, 4 h : x**'), '2026-12-01')
        self.assertIsNone(docs.date_of('**Build :20anciensIDs câblés. 45/60 essais**'))

    def test_a_rotation_loses_nothing_and_keeps_links(self):
        for name, folder in (('SINCE_LAST_CLAUDE.md', 'transmissions'), ('CURRENT_STATE.md', 'etat')):
            path = docs.ACTIVE / name
            head, stay, leave = docs.cut(path, '2026-12-27')
            blocks = [head, *stay, *(t for month in leave.values() for t in month)]
            count = lambda text: Counter(x for x in text.split('\n') if x.strip())  # noqa: E731
            self.assertEqual(count(docs.read(path)), sum((count(t) for t in blocks), Counter()))
            self.assertTrue(all('PENDING' not in t.split('\n')[0] for month in leave.values() for t in month))
            home = docs.DOCS / 'archive' / folder
            for block in (t for month in leave.values() for t in month):
                for target in re.findall(r'\]\(<?([^)>\s]+)', docs.rebase(block, path, home)):
                    if not re.match(r'[a-zA-Z][\w+.-]*:|#', target):
                        self.assertTrue(Path(os.path.normpath(home / target.split('#')[0])).exists(), target)

    def test_the_page_that_opens_the_state_is_short(self):
        page = re.search(r'^## En une page\n(.*?)(?=^## |^\*\*|\Z)', docs.read(docs.ACTIVE / 'CURRENT_STATE.md'), re.M | re.S)
        self.assertTrue(page and len(page.group(1)) <= contract.PAGE)

    def test_a_note_reaches_who_it_is_for(self):
        title = 'INBOX-DEV-CHOIX-20261227 — DEV → DESIGN, 27/12 : posé (pour DESIGN, CM, OUTILLEUR)'
        self.assertTrue(docs.addressed(title, 'DESIGN') and docs.addressed(title, 'CM'))
        self.assertFalse(docs.addressed(title, 'ANIMATEUR'))


class Proofs(unittest.TestCase):
    def setUp(self):
        self.folder = tempfile.TemporaryDirectory()
        self.old = proofs.TOP, proofs.ROOT
        proofs.TOP = proofs.ROOT = Path(self.folder.name)
        (proofs.TOP / 'src').mkdir()
        for name, text in (('src/a.luau', 'return 1'), ('spec.luau', 'require("./src/a")')):
            (proofs.TOP / name).write_text(text)
        self.record = {'command': ['x'], 'tools': {'lune': '1'}, 'time': time.time(), 'spec': 'spec.luau', 'absent': ['src/c.luau'],
                       'files': {n: proofs.digest(proofs.TOP / n) for n in ('src/a.luau', 'spec.luau')}, 'folders': {'src': ['a.luau']}}

    def tearDown(self):
        proofs.TOP, proofs.ROOT = self.old
        self.folder.cleanup()

    def why(self, **changes):
        return proofs.stale({**self.record, **changes}, ['x'], {'lune': '1'})

    def test_the_same_files_the_same_answer(self):
        self.assertIsNone(self.why())

    def test_a_changed_file_is_played_again(self):
        time.sleep(.01)
        (proofs.TOP / 'src/a.luau').write_text('return 2')
        self.assertEqual(self.why(), 'src/a.luau')

    def test_a_missing_file_that_appears_and_a_removed_one(self):
        (proofs.TOP / 'src/c.luau').write_text('return 3')
        self.assertEqual(self.why(), 'src/c.luau')
        self.assertEqual(self.why(absent=[], folders={'src': ['a.luau', 'b.luau']}), 'src/')

    def test_a_new_module_counts_only_for_who_lists_the_folder(self):
        (proofs.TOP / 'src/new.luau').write_text('return 4')
        self.assertIsNone(self.why())
        (proofs.TOP / 'spec.luau').write_text('fs.readDir("src")')
        files = {**self.record['files'], 'spec.luau': proofs.digest(proofs.TOP / 'spec.luau')}
        self.assertEqual(self.why(files=files), 'src/')

    def test_another_tool_another_command_an_old_proof(self):
        self.assertEqual(self.why(tools={'lune': '2'}), 'commande ou outil')
        self.assertEqual(self.why(command=['y']), 'commande ou outil')
        self.assertEqual(self.why(time=time.time() - 8 * 86400), f'plus de {proofs.DAYS} jours')
        self.assertEqual(self.why(files={'.git/HEAD': '0'}), 'lit Git')

    def test_what_a_run_opened(self):
        base = str(proofs.TOP)
        (proofs.TOP / 'src/é.luau').write_text('return 5')
        log = proofs.TOP / 'trace'
        log.write_text('\n'.join([
            f'1 openat(AT_FDCWD<{base}>, "src/a.luau", O_RDONLY|O_CLOEXEC) = 5<{base}/src/a.luau>',
            f'1 openat(AT_FDCWD<{base}>, "src/\\303\\251.luau", O_RDONLY|O_CLOEXEC <unfinished ...>',
            f'1 openat(AT_FDCWD<{base}>, "src", O_RDONLY|O_CLOEXEC|O_DIRECTORY) = 6<{base}/src>',
            f'1 statx(AT_FDCWD<{base}>, "src/none.luau", AT_STATX_SYNC_AS_STAT, STATX_ALL, 0x7) = -1 ENOENT (No such file)',
            f'1 openat(AT_FDCWD<{base}>, "out.txt", O_WRONLY|O_CREAT|O_TRUNC, 0666) = 7<{base}/out.txt>',
            '1 openat(AT_FDCWD</>, "/etc/hosts", O_RDONLY) = 8</etc/hosts>']), encoding='utf-8')
        self.assertEqual(proofs.opened(log), ({'src/a.luau', 'src/é.luau'}, {'src'}, {'src/none.luau'}))


class Links(unittest.TestCase):
    def test_who_loads_what(self):
        links = proofs.modules()
        self.assertIn('Client/PadPages', links['Client/Main.client'])
        self.assertIn('Client/PadFocus', links['Client/PadPages'])
        self.assertIn('Shared/Config', links['Server/Combat'])

    def test_the_list_of_suites_is_the_one_of_run_sh(self):
        text = (proofs.ROOT / 'tests/run.sh').read_text(encoding='utf-8')
        names = [label for label, _ in proofs.suites()]
        self.assertEqual(len(names), len(re.findall(r'(?m)^run \S+ ', text)))
        self.assertEqual(len(names), len(set(names)))


if __name__ == '__main__':
    result = unittest.main(exit=False, verbosity=0).result
    print(f'NinjaDuel the discussions\' tools: {result.testsRun - len(result.failures) - len(result.errors)} PASS')
    sys.exit(not result.wasSuccessful())
