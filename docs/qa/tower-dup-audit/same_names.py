import re,collections,glob
files=[l.strip() for l in open('/tmp/tower_files.txt')]+glob.glob('lib/screens/fight/fight_tower*.dart')
files=sorted(set(files))
decl=collections.defaultdict(list)
pat=re.compile(r'^(?:(?:static|final|const|late)\s+)*(?:[A-Za-z_<>?,\[\]\s]+?\s)?(_?[a-zA-Z][A-Za-z0-9_]*)\s*(?:=|\(|=>)',re.M)
top=re.compile(r'^(?!\s)(?:@\w+\s+)*(?:(?:const|final|late)\s+)?(?:[A-Za-z_][A-Za-z0-9_<>?,\.\[\] ]*\s+)?(_?[a-zA-Z][A-Za-z0-9_]*)\s*(=|\()',re.M)
cls=re.compile(r'^(?:abstract\s+|final\s+|sealed\s+|base\s+)*(?:class|enum|mixin|extension type|extension)\s+(_?\w+)',re.M)
for f in files:
    t=open(f,encoding='utf-8').read()
    for m in top.finditer(t):
        n=m.group(1)
        if n in ('if','for','while','switch','return','void','class'): continue
        decl[n].append((f,t[:m.start()].count('\n')+1))
    for m in cls.finditer(t):
        decl[m.group(1)].append((f,t[:m.start()].count('\n')+1))
dup={n:l for n,l in decl.items() if len({f for f,_ in l})>=2}
print(len(dup),'names declared at top level in 2+ Tower files')
for n,l in sorted(dup.items()):
    print(n,' '.join(f'{f.split("lib/")[1]}:{ln}' for f,ln in l))
