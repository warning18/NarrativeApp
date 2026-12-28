#!/usr/bin/env python3
"""QA: what of lib/ no screen can reach, only the simulator (SIM), only the
tests (test) or nothing (none). Names, not types: a lead to read, not a proof.
    python3 docs/qa/reach.py .
On 2.10.539 it lists `SIM ... descentStart`: the Descent's rules that no player
had. Members of an extension are not followed (levelAt's helpers are listed)."""
import re,os,sys,collections
root=sys.argv[1]; os.chdir(root)
SIM=re.compile(r'lib/(data/(sim_|autoplay_|sim_combat/)|data/tower/tower_bot|screens/playthrough_simulator|screens/fight_lab)')
ROOT=re.compile(r'lib/(main\.dart|screens/|widgets/|providers/|tutorial/)')
decl=re.compile(r'^(?:@\w+.*\n)*(?:abstract |sealed |final |base |const |late |external )*(?:class|enum|mixin|extension|typedef)\s+(?:type\s+)?(\w+)|^(?!import|export|part|library|//|/\*|\}|\)|\]|\s)[\w<>,?\s.({}\[\]:]*?\b(\w+)\s*(?:=(?!=)|\(|=>|;|<\w+[^>]*>\()|^(?:[\w<>,? ]+ )?get (\w+)',re.M)
units=[];byname=collections.defaultdict(list)
for d,_,fs in os.walk('lib'):
    for f in fs:
        if not f.endswith('.dart'):continue
        p=os.path.join(d,f); t=open(p).read(); 
        clean=re.sub(r'//[^\n]*','',t); clean=re.sub(r"'''.*?'''|\"\"\".*?\"\"\"",'',clean,flags=re.S)
        lines=clean.split('\n'); starts=[]
        for i,l in enumerate(lines):
            if l and re.match(r'[A-Za-z_(]',l) and not re.match(r'(import|export|part|library)\b',l): starts.append(i)
        starts.append(len(lines))
        for a,b in zip(starts,starts[1:]):
            body='\n'.join(lines[a:b]); head=body[:600]
            if head.startswith('('):
                k=0
                for q,ch in enumerate(head):
                    k+=(ch=='(')-(ch==')')
                    if k==0: head=head[q+1:]; break
            m=re.match(r'(?:abstract |sealed |final |base |interface )*(?:class|enum|mixin|extension|typedef)\s+(?:type\s+)?(\w+)',body)
            if m:n=m[1]
            else:
                m=re.search(r'\bget (\w+)',head) or re.search(r'(\w+)\s*(?:<[^>()]*>)?\s*(?:=(?!=)|\(|;)',re.sub(r'^\(\{?.*?\}?\)\s','',head,flags=re.S))
                n=m[1] if m else '?'
            u=dict(n=n,p=p,l=a+1,tok=set(re.findall(r'\b[A-Za-z_]\w*\b',body))-{n},ext=body.startswith('extension'),part='part of' in t[:3000]); units.append(u); byname[n].append(u)
seen=set();st=[u for u in units if (ROOT.match(u['p']) or u['n']=='?') and not SIM.match(u['p'])]
print('#unnamed outside screens',[ (u['p'],u['l']) for u in units if u['n']=='?' and not ROOT.match(u['p'])][:20])
exts=[u for u in units if u['ext']]
for u in st:seen.add(id(u))
while st:
    u=st.pop()
    if SIM.match(u['p']) and False: continue
    for t in u['tok']:
        for v in byname.get(t,()):
            if id(v) in seen or SIM.match(v['p']): continue
            seen.add(id(v)); st.append(v)
simtok=set()
for u in units:
    if SIM.match(u['p']): simtok|=u['tok']
testtok=collections.Counter()
for d,_,fs in os.walk('test'):
    for f in fs:
        if f.endswith('.dart'):
            for t in set(re.findall(r'\b[A-Za-z_]\w*\b',open(os.path.join(d,f)).read())): testtok[t]+=1
for u in sorted(units,key=lambda u:(u['p'],u['l'])):
    if id(u) in seen or SIM.match(u['p']) or u['n'].startswith('_') or u['n']=='?' or u['ext']: continue
    print(('SIM ' if u['n'] in simtok else 'test' if testtok[u['n']] else 'none'),u['p'],u['l'],u['n'],testtok[u['n']])
