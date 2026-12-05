#!/usr/bin/env python3
"""Weather on vs off, same seeds (test/qa_tower_sweep_test.dart TOWER_SWEEP_WEATHER=live|on, greedy, every unlock, CROSS=1).

    python3 tool/qa_tower_weather_report.py --off live.jsonl --on on.jsonl

Prints markdown: win %, mean floor reached, deaths per band and on the storm floors (5/10/15/20), by Heat and by calling,
with the paired difference (same seed, same calling, same Heat) and its 95% half-width.
"""
import argparse, collections, json, math

CALLINGS = ['cleric', 'mage', 'rogue', 'warrior', 'ranger']
STORMS = (5, 10, 15, 20)


def load(p):
    return {(r['seed'], r['heat'], r['calling']): r for r in map(json.loads, open(p))}


def band(f):
    return 'Stairs 1-10' if f <= 10 else 'Halls 11-20' if f <= 20 else 'Crown 21-30'


def hw(xs):
    n = len(xs)
    m = sum(xs) / n
    v = sum((x - m) ** 2 for x in xs) / (n - 1)
    return m, 1.96 * math.sqrt(v / n)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--off', required=True)
    ap.add_argument('--on', required=True)
    a = ap.parse_args()
    off, on = load(a.off), load(a.on)
    keys = sorted(set(off) & set(on))
    assert len(keys) == len(off) == len(on), (len(keys), len(off), len(on))
    print(f'{len(keys)} paired climbs\n')

    def block(title, sel):
        print(f'### {title}\n')
        print('| group | n | win % off | win % on | diff (pts) ±95% | mean floor off | on | diff ±95% |')
        print('|---|---|---|---|---|---|---|---|')
        for g, ks in sel:
            wo = [100.0 * (off[k]['status'] == 'won') for k in ks]
            wn = [100.0 * (on[k]['status'] == 'won') for k in ks]
            d = [y - x for x, y in zip(wo, wn)]
            fo = [off[k]['floorReached'] for k in ks]
            fn = [on[k]['floorReached'] for k in ks]
            fd = [y - x for x, y in zip(fo, fn)]
            dm, dh = hw(d)
            fm, fh = hw(fd)
            print(f'| {g} | {len(ks)} | {sum(wo)/len(ks):.1f} | {sum(wn)/len(ks):.1f} | {dm:+.2f} ±{dh:.2f} | '
                  f'{sum(fo)/len(ks):.2f} | {sum(fn)/len(ks):.2f} | {fm:+.2f} ±{fh:.2f} |')
        print()

    block('By Heat', [(f'Heat {h}', [k for k in keys if k[1] == h]) for h in range(6)])
    block('By calling (all Heats)', [(c, [k for k in keys if k[2] == c]) for c in CALLINGS])
    for h in (0, 3, 5):
        block(f'By calling, Heat {h}', [(c, [k for k in keys if k[2] == c and k[1] == h]) for c in CALLINGS])

    print('### Deaths per band and storm floors (share of climbs that end there)\n')
    print('| Heat | weather | Stairs 1-10 | Halls 11-20 | Crown 21-30 | f5 | f10 | f15 | f20 |')
    print('|---|---|---|---|---|---|---|---|---|')
    for h in range(6):
        for name, d in (('off', off), ('on', on)):
            ks = [k for k in keys if k[1] == h]
            n = len(ks)
            b = collections.Counter()
            fl = collections.Counter()
            for k in ks:
                r = d[k]
                if r['status'] == 'dead' and r.get('deathFloor'):
                    b[band(r['deathFloor'])] += 1
                    fl[r['deathFloor']] += 1
            print(f'| {h} | {name} | ' + ' | '.join(f'{100.0*b[x]/n:.1f}%' for x in ('Stairs 1-10', 'Halls 11-20', 'Crown 21-30')) +
                  ' | ' + ' | '.join(f'{100.0*fl[s]/n:.1f}%' for s in STORMS) + ' |')
    print()
    print('### Deadliest floors, on vs off (Heat 0-5 pooled, share of all climbs)\n')
    for name, d in (('off', off), ('on', on)):
        fl = collections.Counter(d[k]['deathFloor'] for k in keys if d[k]['status'] == 'dead' and d[k].get('deathFloor'))
        print(f'- {name}: ' + ', '.join(f'f{f} {100.0*c/len(keys):.1f}%' for f, c in fl.most_common(8)))
    print()
    print('### Deadliest foes, on vs off\n')
    for name, d in (('off', off), ('on', on)):
        c = collections.Counter(f for k in keys if d[k]['status'] == 'dead' for f in d[k].get('deathFoes') or [])
        print(f'- {name}: ' + ', '.join(f'{f} {100.0*n/len(keys):.2f}%' for f, n in c.most_common(8)))
    print()
    prob = sum(1 for d in (off, on) for r in d.values() if r['problems'])
    print(f'Climbs with invariant problems: {prob}')


main()
