#!/usr/bin/env python3
"""L3 metrics of a Tower sweep (test/qa_tower_sweep_test.dart) as markdown.

    cat live_*.jsonl > all.jsonl
    python3 docs/qa/l3-2.10.338/l3_tower_metrics.py all.jsonl > metrics.md

Per heat and calling: climbs, win %, mean / median / P90 / max floor reached,
death floors, the foes and floors that kill most, events per climb (ambush
expected from the fight roll, rival, merchant stores, check, shortcut, parley).
"""
import collections
import json
import statistics
import sys

COND_CHANCE = 0.25  # battlefield_condition.dart _battlefieldConditionChance
AMBUSH_SHARE = 0.25  # one of ambush, dark, high ground, shrine by day


def pct(n, d):
    return '-' if not d else '%.1f%%' % (100.0 * n / d)


def table(head, rows):
    out = ['| ' + ' | '.join(head) + ' |', '|' + '---|' * len(head)]
    out += ['| ' + ' | '.join(str(c) for c in r) + ' |' for r in rows]
    return '\n'.join(out)


def q(xs, p):
    xs = sorted(xs)
    return xs[min(len(xs) - 1, int(p * len(xs)))] if xs else 0


def main(path):
    runs = [json.loads(l) for l in open(path) if l.strip()]
    print('Climbs: %d, with an error: %d, with a problem: %d.\n' % (
        len(runs), sum('error' in r for r in runs),
        sum(bool(r.get('problems')) for r in runs)))

    print('## Reach by heat\n')
    rows = []
    for h in sorted({r['heat'] for r in runs}):
        rs = [r for r in runs if r['heat'] == h]
        fl = [r['floorReached'] for r in rs]
        rows.append((h, len(rs), pct(sum(r['status'] == 'won' for r in rs), len(rs)),
                     '%.1f' % statistics.mean(fl), q(fl, .5), q(fl, .9), max(fl),
                     '%.1f' % statistics.mean(
                         [r['deathFloor'] for r in rs if r['status'] != 'won'] or [0])))
    print(table(['heat', 'climbs', 'win', 'mean floor', 'median', 'P90', 'max',
                 'mean death floor'], rows))

    print('\n## Reach by calling and heat (mean floor / win %)\n')
    cs = sorted({r['calling'] for r in runs})
    hs = sorted({r['heat'] for r in runs})
    rows = []
    for c in cs:
        row = [c]
        for h in hs:
            rs = [r for r in runs if r['calling'] == c and r['heat'] == h]
            row.append('%.1f / %s' % (statistics.mean(r['floorReached'] for r in rs),
                                      pct(sum(r['status'] == 'won' for r in rs), len(rs))))
        rs = [r for r in runs if r['calling'] == c]
        row.append('%.2f' % statistics.mean(r['floorReached'] for r in rs))
        rows.append(row)
    print(table(['calling'] + ['H%d' % h for h in hs] + ['all'], rows))

    print('\n## Where climbs die (all heats; heats 0-3)\n')
    for label, sel in (('heats 0-3', lambda r: r['heat'] <= 3), ('heat 0', lambda r: r['heat'] == 0), ('heat 3', lambda r: r['heat'] == 3)):
        dead = [r for r in runs if sel(r) and r['status'] != 'won']
        n = len([r for r in runs if sel(r)])
        fl = collections.Counter(r['deathFloor'] for r in dead)
        print('**%s** (%d climbs, %d deaths): ' % (label, n, len(dead)) + ', '.join(
            'floor %d %s' % (f, pct(c, n)) for f, c in fl.most_common(8)) + '\n')
    dead = [r for r in runs if r['heat'] <= 3 and r['status'] != 'won']
    foes = collections.Counter()
    for r in dead:
        for f in r.get('deathFoes') or []:
            foes[f] += 1
    print('Foes that kill most (heats 0-3): ' + ', '.join(
        '%s %d' % (f, c) for f, c in foes.most_common(10)) + '\n')
    kinds = collections.Counter(r.get('deathKind') for r in dead)
    print('Death by floor kind: ' + ', '.join('%s %s' % (k, pct(c, len(dead))) for k, c in kinds.most_common()) + '\n')
    bands = collections.Counter()
    for r in dead:
        f = r['deathFloor']
        bands['1-3' if f <= 3 else '4-9' if f <= 9 else '10-19' if f <= 19 else '20-29' if f <= 29 else '30'] += 1
    print('Death floor spread: ' + ', '.join('%s: %s' % (b, pct(bands[b], len(dead))) for b in ['1-3', '4-9', '10-19', '20-29', '30']) + '\n')

    print('## Events per climb\n')
    rows = []
    for h in hs:
        rs = [r for r in runs if r['heat'] == h]
        n = len(rs)
        amb_exp = sum(sum(1 for f in r['fights'] if f['floor'] >= 4) for r in rs) / n * COND_CHANCE * AMBUSH_SHARE
        planned = lambda k: sum(1 for r in rs for e in r['events'] if e['kind'] == k and e.get('planned')) / n
        rec = lambda k: sum(1 for r in rs for x in r['records'] if x.get('event') == k) / n
        rival_first = min([e['from'] for r in rs for e in r['events'] if e['kind'] == 'rival' and e.get('planned')] or [0])
        shops = sum(1 for r in rs for x in r['records'] if x.get('event') == 'store' and x['floor'] not in (10, 19, 20)) / n
        rows.append((h, '%.2f' % amb_exp, '%.2f' % planned('rival'), '%.2f' % rec('store'), '%.2f' % shops,
                     '%.2f' % planned('test'), '%.2f' % planned('shortcut'),
                     '%.2f' % planned('parley'), '%.2f' % rec('bargain'), rival_first))
    print(table(['heat', 'ambush (expected, floors 4+)', 'rival', 'stores (any shop)', 'stores off floors 10/19/20', 'check', 'shortcut', 'parley', 'bargain', 'first rival floor'], rows))
    ambush_early = sum(1 for r in runs for f in r['fights'] if f['floor'] <= 3 and f['ambush'])
    rival_early = sum(1 for r in runs for e in r['events'] if e['kind'] == 'rival' and e.get('planned') and e['from'] <= 3)
    print('\nForced ambush fights on floors 1-3: %d. Rival events planned from floors 1-3: %d.' % (ambush_early, rival_early))
    fl = collections.Counter(e['from'] for r in runs for e in r['events'] if e['kind'] == 'rival' and e.get('planned'))
    print('Rival floors: ' + ', '.join('%d: %d' % (f, c) for f, c in sorted(fl.items())))
    st = collections.Counter(x['floor'] for r in runs for x in r['records'] if x.get('event') == 'store')
    print('\nStore floors: ' + ', '.join('%d: %d' % (f, c) for f, c in sorted(st.items())))


if __name__ == '__main__':
    main(sys.argv[1])
