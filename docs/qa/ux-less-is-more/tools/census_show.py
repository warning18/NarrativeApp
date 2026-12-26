import json,sys
for f in sys.argv[1:]:
    for l in open(f):
        c=json.loads(l);print(f"{c['name']:<26} w{c['words']:>4} n{c['numbers']:>3} i{c['icons']:>3} p{c['pictures']:>2} b{c['buttons']:>3} s{len(c['sizes']):>2} area{c['area']:>3}% behind{c.get('behind',0):>4} scroll{c['scroll']:>5} {c['below'][:3]}")
