import re,sys,collections,hashlib
files=[l.strip() for l in open('/tmp/tower_files.txt')]
# also Tower paths in fight + widgets
import glob,os
extra=[f for f in glob.glob('lib/screens/fight/*.dart')+glob.glob('lib/widgets/*.dart') if re.search(r'tower',open(f).read(),re.I) and re.search(r'tower',f,re.I)]
files+= [f for f in glob.glob('lib/screens/fight/fight_tower*.dart')]
files=sorted(set(files))
def norm(line):
    l=line.strip()
    if not l or l.startswith('//') or l.startswith('import ') or l.startswith('part '): return None
    l=re.sub(r'\s+',' ',l)
    return l
W=int(sys.argv[1]) if len(sys.argv)>1 else 8
src={}
for f in files:
    lines=open(f,encoding='utf-8').read().split('\n')
    src[f]=[(i+1,norm(x)) for i,x in enumerate(lines) if norm(x) is not None]
# window hashes
idx=collections.defaultdict(list)
for f,ls in src.items():
    for i in range(len(ls)-W+1):
        win=tuple(x[1] for x in ls[i:i+W])
        # skip trivial windows (mostly brackets)
        if sum(len(x) for x in win)<W*18: continue
        idx[hashlib.md5('\n'.join(win).encode()).hexdigest()].append((f,ls[i][0],ls[i+W-1][0]))
# merge overlapping hits into clone groups: report windows appearing in >=2 distinct places
groups=[]
seen=set()
for h,locs in idx.items():
    if len(locs)<2: continue
    key=tuple(sorted(set((f) for f,_,_ in locs)))
    groups.append(locs)
# collapse: sort by first loc, merge consecutive windows from same pair
pairs=collections.defaultdict(list)
for locs in groups:
    locs=sorted(locs)
    for a in range(len(locs)):
        for b in range(a+1,len(locs)):
            pairs[(locs[a][0],locs[b][0])].append((locs[a][1],locs[a][2],locs[b][1],locs[b][2]))
out=[]
for (fa,fb),hits in pairs.items():
    hits.sort()
    cur=None
    for a0,a1,b0,b1 in hits:
        if cur and a0<=cur[1]+1 and abs((b0-cur[2]))<=6 and b1>=cur[3]:
            cur[1]=max(cur[1],a1); cur[3]=max(cur[3],b1)
        else:
            if cur: out.append((fa,fb)+tuple(cur))
            cur=[a0,a1,b0,b1]
            cur=[a0,a1,b0,b1]
            cur=[a0,a1,b0,b1]
            cur=[a0,a1,b0,b1]
    if cur: out.append((fa,fb)+tuple(cur))
def size(o): return o[3]-o[2]+1
out=[o for o in out if size(o)>=W]
out.sort(key=lambda o:-size(o))
print(len(out),'clone ranges (window',W,')')
for o in out[:60]:
    fa,fb,a0,a1,b0,b1=o
    print(f'{size(o):4d} lines  {fa}:{a0}-{a1}  ~  {fb}:{b0}-{b1}')
