#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Read-only bilingual documentation checks; no network access.
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
command -v python3 >/dev/null || { echo 'FAIL: Python 3 is required for documentation tests.' >&2; exit 1; }
python3 - "$ROOT" <<'PY'
import re
import sys
from pathlib import Path
from urllib.parse import urlsplit, unquote

root = Path(sys.argv[1]).resolve()
errors = []
def fail(message):
    errors.append(message)

required = ('README', 'AGENTS', 'CONTRIBUTING', 'SECURITY')
for name in required:
    for suffix in ('.md', '.es.md'):
        if not (root / (name + suffix)).is_file():
            fail('Missing required document: ' + name + suffix)
if not (root / 'docs/INDEX.md').is_file():
    fail('Missing documentation index')
english = sorted(p for p in root.glob('*.md') if not p.name.endswith('.es.md'))
english += sorted(p for p in (root / 'docs').rglob('*.md') if 'es' not in p.relative_to(root / 'docs').parts)
spanish = set(root.glob('*.es.md')) | set((root / 'docs/es').rglob('*.md'))
pairs = {}
for en in english:
    es = (en.with_name(en.stem + '.es.md') if en.parent == root else root / 'docs/es' / en.relative_to(root / 'docs'))
    pairs[en] = es
    if not es.is_file():
        fail(f'Missing Spanish counterpart: {es.relative_to(root)}')
for es in sorted(spanish - set(pairs.values())):
    fail(f'Missing English counterpart: {es.relative_to(root)}')

# Repository convention: triple-backtick fenced blocks and inline links.
fence = re.compile(r'^```([^\n]*)\n(.*?)^```[ \t]*$', re.M | re.S)
link = re.compile(r'\]\(([^\s)]+)\)|\b(?:href|src)=["\']([^"\']+)["\']')

def inspect(p):
    text = p.read_text(encoding='utf-8')
    blocks = fence.findall(text)
    prose = fence.sub('', text)
    if re.search(r'^```', prose, re.M):
        fail(f'Unmatched fence: {p.relative_to(root)}')
    destinations = []
    for match in link.finditer(prose):
        target = next(x for x in match.groups() if x is not None)
        u = urlsplit(target)
        if u.scheme or u.netloc or not u.path:
            continue
        dest = (p.parent / unquote(u.path)).resolve()
        if not (dest == root or root in dest.parents) or not dest.exists():
            fail(f'Invalid local link: {p.relative_to(root)} -> {target}')
        destinations.append(dest)
    return blocks, destinations

for en, es in pairs.items():
    if not es.is_file():
        continue
    a, al = inspect(en)
    b, bl = inspect(es)
    if a != b:
        fail(f'Code blocks differ: {en.relative_to(root)} / {es.relative_to(root)}')
    if es not in al or en not in bl:
        fail(f'Missing reciprocal language link: {en.relative_to(root)}')
    for dest in al:
        if dest in spanish and dest != es:
            fail(f'English document links to Spanish content: {en.relative_to(root)} -> {dest.relative_to(root)}')
    for dest in bl:
        if dest in pairs and dest != en:
            fail(f'Spanish document links to English content: {es.relative_to(root)} -> {dest.relative_to(root)}')

if errors:
    for error in errors:
        print('FAIL:', error, file=sys.stderr)
    sys.exit(1)
print(f'PASS: {len(pairs)} bilingual documentation pairs; code blocks, language selectors and local links.')
PY
