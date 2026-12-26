import subprocess,sys,json,os,re
S='/tmp/claude-0/s/878267362588/scratchpad'; n=os.environ.get('N','story'); D=f'{S}/players/{n}'; J=f'{D}/journal.json'
j=json.load(open(J)) if os.path.exists(J) else {'taps':0,'shots':[]}
def ph(*a): 
    r=subprocess.run(['bash',f'{S}/ph.sh',n,*a],capture_output=True,text=True).stdout
    e=[l for l in r.split('\n') if l.startswith('ERRORS')]
    if e: print(e[0][:200])
    return r
def st(): return open(f'{D}/state').read() if os.path.exists(f'{D}/state') else ''
def shot(name,wait=0):
    i=len(j['shots'])+1; f=f'{i:03d}-{name}'
    ph(*( [f'wait {wait}'] if wait else []),f'shot {f}'); j['shots'].append({'f':f,'taps':j['taps']}); save(); return f
def save(): json.dump(j,open(J,'w'))
def tap(k,wait=32,name=None):
    ph(f'tap {k}' if '@' not in k else 'at '+k[1:].replace(',',' '),f'wait {wait}'); j['taps']+=1; save()
    if name: shot(name)
def fight(verbose=True):
    rounds=0; rr=False
    for i in range(140):
        s=st()
        if 'strip_sheet_close' in s: ph('tap strip_sheet_close','wait 8'); j['taps']+=1
        elif 'colossus_keep@' in s:
            w=''.join(re.findall(r'"(.*)" 192,7\d\d',s)[:1])
            if re.search('vide|Mana|Garde',w) and 'colossus_reroll@' in s and not rr: rr=True; ph('tap colossus_reroll','wait 25')
            else:
                rr=False; rounds+=1; print(rounds,w,re.findall(r'"(\d+/\d+)"',s)[:2]); ph('tap colossus_keep','wait 40')
            j['taps']+=1
        elif 'colossus_roll@' in s: ph('tap colossus_roll','wait 28'); j['taps']+=1
        elif 'foe_turn_skip' in s: ph('wait 15')
        elif 'fight_' in s or 'simple_' in s: ph('wait 12')
        elif 'KEYS' in s and re.search('tower_(step|health_band|ladder|death)',s): break
        else: ph('wait 10')
    print('rounds',rounds,'taps',j['taps']); save()
def show():
    s=st(); print(' '.join(f'"{x}"' for x in re.findall(r'"(.*)" -?\d',s))[:700]); print(' '.join(k for k in re.findall(r'(\S+@\d\S*)',s) if not re.search('ladder|fade|feedback|bookmark|strip|anim|hero_doll|rp_doll_[prnf]|rp_step|calling_tile',k))[:700]); print('taps',j['taps'],'shots',len(j['shots']))
for c in sys.argv[1:]:
    a=c.split()
    if a[0]=='pop': j['shots'].pop(); save()
    elif a[0]=='tap': tap(a[1],int(a[3]) if len(a)>3 else 32,a[2] if len(a)>2 else None)
    elif a[0]=='shot': shot(a[1],int(a[2]) if len(a)>2 else 0)
    elif a[0]=='fight': fight()
    elif a[0]=='raw': ph(*[x.strip() for x in c[4:].split('|')])
show()
