import re,sys,collections,hashlib,glob
files=[l.strip() for l in open('/tmp/tower_files.txt')]+glob.glob('lib/screens/fight/fight_tower*.dart')
files=sorted(set(files))
W=int(sys.argv[1])
KW=set('if else for while return final const var void int double bool String List Map Set null true false new this super class static required await async switch case default break continue in is as try catch throw late dynamic'.split())
def norm(line):
    l=line.strip()
    if not l or l.startswith('//') or l.startswith('import ') or l.startswith('///'): return None
    l=re.sub(r"'[^']*'","S",l); l=re.sub(r'"[^"]*"',"S",l); l=re.sub(r'\b\d+(\.\d+)?\b','N',l)
    l=re.sub(r'[A-Za-z_][A-Za-z0-9_]*',lambda m:m.group(0) if m.group(0) in KW else 'x',l)
    l=re.sub(r'\s+',' ',l)
    return l
src={}
for f in files:
    ls=[(i+1,norm(x)) for i,x in enumerate(open(f,encoding='utf-8').read().split('\n'))]
    src[f]=[(i,x) for i,x in ls if x]
idx=collections.defaultdict(list)
for f,ls in src.items():
    for i in range(len(ls)-W+1):
        win=[x for _,x in ls[i:i+W]]
        if sum(len(x) for x in win)<W*14 or len(set(win))<W*0.6: continue
        idx[hashlib.md5('\n'.join(win).encode()).hexdigest()].append((f,ls[i][0],ls[i+W-1][0]))
pairs=collections.defaultdict(set)
for locs in idx.values():
    if len(locs)<2 or len(locs)>6: continue
    locs=sorted(locs)
    for a in range(len(locs)):
        for b in range(a+1,len(locs)):
            if locs[a][0]==locs[b][0] and abs(locs[a][1]-locs[b][1])<W: continue
            pairs[(locs[a][0],locs[b][0])].add((locs[a][1],locs[a][2],locs[b][1],locs[b][2]))
out=[]
for k,hits in pairs.items():
    hits=sorted(hits);cur=None
    for a0,a1,b0,b1 in hits:
        if cur and a0<=cur[1]+2 and b0<=cur[3]+2 and b0>=cur[2]-2:
            cur[1]=max(cur[1],a1);cur[3]=max(cur[3],b1)
        else:
            if cur: out.append(k+tuple(cur))
            cur=[a0,a1,b0,b1]
    if cur: out.append(k+tuple(cur))
out=[o for o in out if o[3]-o[2]+1>=W]
out.sort(key=lambda o:-(o[3]-o[2]))
seen=set()
print(len(out),'structural clone ranges, window',W)
for fa,fb,a0,a1,b0,b1 in out[:70]:
    print(f'{a1-a0+1:4d}  {fa.replace("lib/","")}:{a0}-{a1}  ~  {fb.replace("lib/","")}:{b0}-{b1}')
