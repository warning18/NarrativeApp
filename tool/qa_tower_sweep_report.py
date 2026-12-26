#!/usr/bin/env python3
"""Tables from a Tower sweep (test/qa_tower_sweep_test.dart, TOWER_SWEEP_OUT).

    python3 tool/qa_tower_sweep_report.py sweep.jsonl > report.md

Reads one JSON line a climb and prints markdown: the problems and errors the
sweep found, the win rate and the floor reached by heat, calling and policy,
where the climbs die (floor, kind, foe, affix), the coins and marks, the cards
dealt and taken by table, and the events met.
"""
import collections
import json
import sys


def pct(n, d):
    return '-' if not d else '%.1f%%' % (100.0 * n / d)


def mean(xs):
    xs = list(xs)
    return '-' if not xs else '%.1f' % (sum(xs) / len(xs))


def median(xs):
    xs = sorted(xs)
    return '-' if not xs else str(xs[len(xs) // 2])


def table(head, rows):
    out = ['| ' + ' | '.join(head) + ' |', '|' + '---|' * len(head)]
    out += ['| ' + ' | '.join(str(c) for c in r) + ' |' for r in rows]
    return '\n'.join(out)


def main(path):
    runs = [json.loads(l) for l in open(path) if l.strip()]
    ok = [r for r in runs if 'error' not in r]
    print('Climbs: %d (%d with an error).\n' % (len(runs), len(runs) - len(ok)))

    # problems and errors
    probs = collections.Counter()
    ex = {}
    for r in runs:
        if 'error' in r:
            k = 'ERROR ' + r['error'][:90]
            probs[k] += 1
            ex.setdefault(k, r)
        for p in r['problems']:
            k = p.split(': ', 1)[1][:90] if ': ' in p else p[:90]
            probs[k] += 1
            ex.setdefault(k, r)
    print('## Problems found\n')
    if not probs:
        print('None: no exception, no stuck climb, no impossible number, no '
              'repeated gift, no unresolved gear or check, no run that read '
              'back differently, no reward missing.\n')
    for k, n in probs.most_common():
        r = ex[k]
        print('- %d x `%s` (first: seed %s, heat %s, %s, %s)' %
              (n, k, r['seed'], r['heat'], r['policy'], r['unlocks']))
    print()

    def block(title, sel, key):
        print('## %s\n' % title)
        groups = collections.defaultdict(list)
        for r in sel:
            groups[key(r)].append(r)
        rows = []
        for k in sorted(groups):
            g = groups[k]
            wins = sum(1 for r in g if r['status'] == 'won')
            reach = [r['floorReached'] for r in g]
            rows.append((k, len(g), pct(wins, len(g)), median(reach),
                         pct(sum(1 for x in reach if x >= 20), len(g)),
                         mean(r['marks'] for r in g),
                         mean(r['coinsEarned'] for r in g)))
        print(table(['', 'climbs', 'top won', 'median floor', 'reach 20',
                     'marks', 'coins earned'], rows))
        print()

    greedy = [r for r in ok if r['policy'] == 'greedy']
    block('Greedy bot, by Heat and unlocks', greedy,
          lambda r: 'Heat %d, %s' % (r['heat'], r['unlocks']))
    block('Greedy bot, every unlock, by calling', [
        r for r in greedy if r['unlocks'] == 'all'], lambda r: r['calling'])
    block('Greedy bot, no unlocks, by calling', [
        r for r in greedy if r['unlocks'] == 'none'], lambda r: r['calling'])
    block('Every policy (Heat 0, every unlock)', [
        r for r in ok if r['heat'] == 0 and r['unlocks'] == 'all'],
          lambda r: r['policy'])
    block('Every policy (Heat 0, no unlock)', [
        r for r in ok if r['heat'] == 0 and r['unlocks'] == 'none'],
          lambda r: r['policy'])

    # where they die
    dead = [r for r in greedy if r['status'] == 'dead']
    print('## Where the greedy bot dies\n')
    for unlocks in ('none', 'all'):
        d = [r for r in dead if r['unlocks'] == unlocks and r['heat'] == 0]
        n = sum(1 for r in greedy if r['unlocks'] == unlocks and r['heat'] == 0)
        c = collections.Counter(r['deathFloor'] for r in d)
        print('Heat 0, %s unlocks: the 10 floors that take the most climbs '
              '(of %d climbs)\n' % (unlocks, n))
        print(table(['floor', 'deaths', 'of all climbs', 'kind'], [
            (f, k, pct(k, n),
             next(r['deathKind'] for r in d if r['deathFloor'] == f))
            for f, k in c.most_common(10)]))
        print()
    foes = collections.Counter()
    aff = collections.Counter()
    for r in dead:
        foes[' + '.join(sorted(r['deathFoes']))] += 1
        for a in r['deathAffixes']:
            aff[a] += 1
    print('The 12 foes that end the most greedy climbs (all heats):\n')
    print(table(['foe(s)', 'deaths'], foes.most_common(12)))
    print()
    print('Affixes on the floors that ended a climb: ' + ', '.join(
        '%s %d' % kv for kv in aff.most_common(8)) + '.\n')
    ambush = sum(1 for r in dead if r['deathAmbush'])
    elite = sum(1 for r in dead if r['deathElite'])
    print('Of %d deaths, %s on an ambush floor, %s on an Elite floor.\n' %
          (len(dead), pct(ambush, len(dead)), pct(elite, len(dead))))
    byheat = collections.defaultdict(collections.Counter)
    for r in dead:
        byheat[r['heat']][r['deathFloor']] += 1
    print('Median death floor and the share dying before floor 10, by Heat '
          '(greedy):\n')
    print(table(['Heat', 'deaths', 'median floor', 'before 10'], [
        (h, sum(c.values()),
         median([f for f, k in c.items() for _ in range(k)]),
         pct(sum(k for f, k in c.items() if f < 10), sum(c.values())))
        for h, c in sorted(byheat.items())]))
    print()

    # cards
    print('## Cards dealt and taken (greedy, all heats)\n')
    dealt = collections.Counter()
    took = collections.Counter()
    tables = collections.Counter()
    empty = collections.Counter()
    for r in greedy:
        for o in r['offers']:
            t = o['table'] or 'none'
            tables[t] += 1
            if not o['cards']:
                empty[t] += 1
            for c in o['cards']:
                dealt[(t, c)] += 1
            if o['took']:
                took[(t, o['took'])] += 1
    rows = []
    for (t, c), n in sorted(dealt.items()):
        rows.append((t, c, n, took[(t, c)], pct(took[(t, c)], n)))
    print(table(['table', 'card', 'dealt', 'taken', 'taken of dealt'], rows))
    print()
    print('Tables with no card: ' + ', '.join(
        '%s %d of %d' % (t, empty[t], tables[t]) for t in tables) + '.\n')

    # events
    print('## Events the floors hold (greedy, all heats)\n')
    planned = collections.defaultdict(collections.Counter)
    for r in greedy:
        for e in r['events']:
            if e.get('planned'):
                planned[e['kind']][e['from']] += 1
    total = {k: sum(c.values()) for k, c in planned.items()}
    rows = [(k, total[k], mean([sum(1 for e in r['events']
                                    if e.get('planned') and e['kind'] == k)
                                for r in greedy]),
             ', '.join('%d (%d)' % kv for kv in planned[k].most_common(6)))
            for k in sorted(total)]
    print(table(['event', 'met', 'per climb', 'floors (top 6)'], rows))
    print()
    res = collections.defaultdict(lambda: [0, 0])
    for r in greedy:
        for e in r['events']:
            if not e.get('planned'):
                res[e['kind']][0] += 1
                res[e['kind']][1] += 1 if e['passed'] else 0
    print('Results a choice can see (a rival, a shortcut; a check\'s result '
          'is cleared by the next fight before a choice sees it): ' +
          '; '.join('%s %d, passed %s' % (k, v[0], pct(v[1], v[0]))
                    for k, v in sorted(res.items())) + '.\n')
    print('Falls from a failed check (setbacks) per climb: ' +
          ', '.join('Heat %d %s' % (h, mean(r['setbacks'] for r in greedy
                                            if r['heat'] == h))
                    for h in sorted({r['heat'] for r in greedy})) + '.\n')
    never = [k for k in ('test', 'rival', 'shortcut', 'parley')
             if k not in total]
    print('Floor-event kinds never held: %s. (The merchant and the bargain '
          'open on a landing after the pick and are closed by the bot before '
          'a choice: not seen here.)\n' % (', '.join(never) or 'none'))

    # gambles
    print('## Gamble cards (greedy, all heats)\n')
    g = collections.defaultdict(lambda: [0, 0])
    for r in greedy:
        for x in r['gambles']:
            k = (x['table'], x['outcome'])
            g[k][0] += 1
            g[k][1] += 1 if x['took'] else 0
    tot = collections.Counter()
    for (t, o), v in g.items():
        tot[t] += v[0]
    print(table(['table', 'outcome', 'dealt', 'share', 'taken'], [
        (t, o, v[0], pct(v[0], tot[t]), v[1])
        for (t, o), v in sorted(g.items())]))
    print()

    # coins
    print('## Coins (greedy)\n')
    rows = []
    for heat in sorted({r['heat'] for r in greedy}):
        for unl in ('none', 'all'):
            g = [r for r in greedy if r['heat'] == heat and r['unlocks'] == unl]
            w = [r for r in g if r['status'] == 'won']
            rows.append((heat, unl, mean(r['coinsEarned'] for r in g),
                         mean(r['coinsLeft'] for r in g),
                         mean(r['coinsEarned'] for r in w),
                         mean(r['coinsLeft'] for r in w)))
    print(table(['Heat', 'unlocks', 'earned', 'left unspent',
                 'earned (won)', 'left (won)'], rows))
    print()

    fight_sections(greedy)
    pouch_sections(greedy, ok)


def fight_sections(greedy):
    """Fight length and cost by floor band and kind, and the events' results."""
    fights = [(r, f) for r in greedy for f in r.get('fights', [])]
    if not fights:
        return
    print('## Fights (greedy, every unlock)\n')
    bands = [(1, 3), (4, 6), (7, 10), (11, 15), (16, 20), (21, 99)]
    rows = []
    for heat in sorted({r['heat'] for r, _ in fights}):
        for lo, hi in bands:
            g = [f for r, f in fights if r['heat'] == heat
                 and r['unlocks'] == 'all' and lo <= f['floor'] <= hi]
            if not g:
                continue
            lost = [f for f in g if not f['won']]
            rows.append((heat, '%d-%d' % (lo, hi), len(g),
                         mean(f['rounds'] for f in g),
                         mean(f['lost'] for f in g if f['won']),
                         pct(len(lost), len(g))))
    print(table(['Heat', 'floors', 'fights', 'rounds', 'health lost (won)',
                 'lost'], rows))
    print()
    rows = []
    for kind in ('fight', 'warden', 'boss'):
        g = [f for r, f in fights if f['kind'] == kind and r['unlocks'] == 'all']
        rows.append((kind, len(g), mean(f['rounds'] for f in g),
                     mean(f['lost'] for f in g if f['won']),
                     pct(sum(1 for f in g if not f['won']), len(g))))
    for label, key in (('elite', 'elite'), ('ambush', 'ambush'),
                       ('shortcut', 'shortcut')):
        g = [f for r, f in fights if f[key] and r['unlocks'] == 'all']
        rows.append((label, len(g), mean(f['rounds'] for f in g),
                     mean(f['lost'] for f in g if f['won']),
                     pct(sum(1 for f in g if not f['won']), len(g))))
    print(table(['kind', 'fights', 'rounds', 'health lost (won)', 'lost'], rows))
    print()

    print('## Event results (greedy, every unlock)\n')
    ev = [e for r in greedy if r['unlocks'] == 'all'
          for e in r.get('records', [])]
    rows = []
    checks = [e for e in ev if e['event'] == 'check']
    for ab in sorted({e['ability'] for e in checks}):
        g = [e for e in checks if e['ability'] == ab]
        rows.append(('check ' + ab, len(g), pct(sum(e['passed'] for e in g), len(g)),
                     'dc %s, fell %s' % (mean(e['dc'] for e in g),
                                         mean(e['fell'] for e in g))))
    stores = [e for e in ev if e['event'] == 'store']
    rows.append(('store', len(stores),
                 pct(sum(1 for e in stores if e['bought']), len(stores)),
                 'paid %s, healed %s' % (mean(e['paid'] for e in stores),
                                         mean(e['healed'] for e in stores))))
    sc = [e for e in ev if e['event'] == 'shortcut' and e['taken']]
    rows.append(('shortcut taken', len(sc),
                 pct(sum(1 for e in sc if e.get('won')), len(sc)), 'won'))
    rv = [e for e in ev if e['event'] == 'rival']
    rows.append(('rival', len(rv), pct(sum(e['outrun'] for e in rv), len(rv)),
                 'outrun; won %s' % pct(sum(e['won'] for e in rv), len(rv))))
    pl = [e for e in ev if e['event'] == 'parley']
    rows.append(('parley', len(pl), pct(sum(e['talked'] for e in pl), len(pl)),
                 'talked; passed %s' % pct(sum(e['passed'] for e in pl), len(pl))))
    bg = [e for e in ev if e['event'] == 'bargain']
    rows.append(('bargain', len(bg), pct(sum(e['taken'] for e in bg), len(bg)),
                 'taken'))
    print(table(['event', 'n', 'rate', 'note'], rows))
    print()


def pouch_sections(greedy, ok):
    """Rules 7's pouches (offers carry 'pouch' and 'dealt'): what is dealt,
    what the bot opens and takes from it, the win rate by people and calling,
    and what the climbs take by floor band."""
    offers = [(r, o) for r in greedy for o in r.get('offers', [])]
    pouched = [(r, o) for r, o in offers if 'dealt' in o]
    if not pouched:
        return
    print('## Pouches (greedy)\n')
    dealt = collections.Counter()
    opened = collections.Counter()
    kinds = collections.defaultdict(collections.Counter)
    took = collections.defaultdict(collections.Counter)
    tables = {}
    for r, o in pouched:
        for p in o['dealt']:
            dealt[(o['table'], p)] += 1
            tables[p] = o['table']
        pid = o.get('pouch')
        if pid:
            opened[(o['table'], pid)] += 1
            for c in o['cards']:
                kinds[(o['table'], pid)][c] += 1
            if o['took']:
                took[(o['table'], pid)][o['took']] += 1
    rows = []
    for key in sorted(dealt):
        n = opened[key]
        t = sum(took[key].values())
        rows.append((key[0], key[1], dealt[key], n, pct(n, dealt[key]),
                     pct(t, n),
                     ', '.join('%s %d' % (k, v)
                               for k, v in took[key].most_common(4))))
    print('Dealt, opened by the bot and what it takes from the opened'
          ' pouch (a clan pouch is the clan\'s id).\n')
    print(table(['table', 'pouch', 'dealt', 'opened', 'opened of dealt',
                 'a card taken', 'taken (top 4)'], rows))
    print()
    # the win rate by people and by calling (every unlock)
    for label, key in (('people', 'race'), ('calling', 'calling')):
        rows = []
        for v in sorted({r[key] for r in ok if key in r}):
            g = [r for r in greedy if r.get(key) == v and r['unlocks'] == 'all']
            if not g:
                continue
            rows.append((v, len(g), pct(sum(1 for r in g
                                           if r['status'] == 'won'), len(g)),
                         pct(sum(1 for r in g if r['floorReached'] >= 20),
                             len(g)),
                         median([r['floorReached'] for r in g])))
        print('Every unlock, by %s (all Heats):\n' % label)
        print(table([label, 'climbs', 'top won', 'reach 20', 'median floor'],
                    rows))
        print()
    # what is taken, by floor band
    bands = [(1, 10), (11, 20), (21, 30)]
    rows = []
    for t in ('levelUp', 'loot'):
        for lo, hi in bands:
            g = [o for r, o in pouched if o['table'] == t
                 and lo <= o['floor'] <= hi]
            if not g:
                continue
            c = collections.Counter(o['took'] or 'none' for o in g)
            rows.append((t, '%d-%d' % (lo, hi), len(g),
                         ', '.join('%s %s' % (k, pct(v, len(g)))
                                   for k, v in c.most_common(5))))
    print('What the greedy bot takes, by table and floors:\n')
    print(table(['table', 'floors', 'tables', 'taken'], rows))
    print()


if __name__ == '__main__':
    main(sys.argv[1])
