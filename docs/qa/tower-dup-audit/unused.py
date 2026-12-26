import re,glob,collections,subprocess
files=[l.strip() for l in open('/tmp/tower_files.txt')]+glob.glob('lib/screens/fight/fight_tower*.dart')
files=sorted(set(files))
lib=''.join(open(f,encoding='utf-8').read() for f in glob.glob('lib/**/*.dart',recursive=True))
test=''.join(open(f,encoding='utf-8').read() for f in glob.glob('test/**/*.dart',recursive=True))
words_lib=collections.Counter(re.findall(r'[A-Za-z_][A-Za-z0-9_]*',lib))
words_test=collections.Counter(re.findall(r'[A-Za-z_][A-Za-z0-9_]*',test))
top=re.compile(r'^(?!\s)(?:@\w+\s+)*(?:(?:const|final|late)\s+)?(?:[A-Za-z_][A-Za-z0-9_<>?,\.\[\] ]*\s+)?([a-zA-Z][A-Za-z0-9_]*)\s*(=|\()',re.M)
cls=re.compile(r'^(?:abstract\s+|final\s+|sealed\s+|base\s+)*(?:class|enum|mixin|extension type)\s+([A-Za-z]\w*)',re.M)
dead=[];testonly=[]
for f in files:
    t=open(f,encoding='utf-8').read()
    names=[(m.group(1),t[:m.start()].count('\n')+1) for m in top.finditer(t) if m.group(1) not in ('if','for','while','switch','return','void')]
    names+=[(m.group(1),t[:m.start()].count('\n')+1) for m in cls.finditer(t)]
    for n,ln in names:
        if n=='main': continue
        c=words_lib[n]
        if c<=1 and words_test[n]==0: dead.append((f,ln,n))
        elif c<=1: testonly.append((f,ln,n,words_test[n]))
print('unused anywhere (declaration only):',len(dead))
for f,ln,n in dead: print(f'  {f}:{ln} {n}')
print('used only by tests:',len(testonly))
for f,ln,n,c in testonly: print(f'  {f}:{ln} {n} (tests: {c})')
