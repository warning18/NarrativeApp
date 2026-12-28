#!/usr/bin/env python3
"""The test files a change can break by its WORDS: for every string key that a
diff's lib/ lines add or remove, and every string whose text changed, the
tests that hold the key or one of its texts (old or new, as written or in capitals).
  python3 docs/qa/touched_tests.py <base> <head>   run at the repository's root."""
import re, subprocess, sys, glob
base, head = sys.argv[1:3]; least = int(sys.argv[3]) if len(sys.argv) > 3 else 4
git = lambda *a: subprocess.run(['git', *a], capture_output=True, text=True).stdout
def strings(ref):
    out = {}; key = None
    for line in git('show', f'{ref}:lib/l10n/app_strings.dart').split('\n'):
        m = re.match(r"  '(\w+)': \{", line)
        if m: key = m[1]; out[key] = ''
        elif key: out[key] += line
    return {k: re.findall(r"""'((?:[^'\\]|\\.)*)'|"((?:[^"\\]|\\.)*)\"""", v) for k, v in out.items()}
old, new = strings(base), strings(head)
diff = [l for l in git('diff', base, head, '--', 'lib').split('\n') if re.match(r'[+-][^+-]', l)]
keys = {k for l in diff for k in re.findall(r"'(\w+)'", l) if k in old or k in new}
keys |= {k for k in old.keys() | new.keys() if old.get(k) != new.get(k)}
words = set(keys)
for k in keys:
    for t in old.get(k, []) + new.get(k, []):
        t = max(t); 
        for part in re.split(r'\{\w+\}', t):
            if len(part.strip()) >= least: words.add(part.strip().replace("\\'", "'"))
words |= {w.upper() for w in words - keys}  # the fight's plates write in capitals
files = {f: open(f).read() for f in glob.glob('test/**/*_test.dart', recursive=True)}
hits = {w: [f for f, s in files.items() if re.search(r'(?<!\w)' + re.escape(w) + r'(?!\w)', s)] for w in words}
# A word that many tests hold ("Fight") tells nothing.
hits = {w: fs for w, fs in hits.items() if 0 < len(fs) <= 25}
for f in sorted({f for fs in hits.values() for f in fs}):
    print(f, '#', ', '.join(sorted(w for w in hits if f in hits[w])[:3]))
