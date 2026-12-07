#!/usr/bin/env python3
"""Minutes of a Tower climb from the speed sweep's CSV (test/qa_tower_speed_test.dart).

    python3 tool/qa_tower_speed_report.py speed_live.csv [speed_on.csv] --out docs/qa/tower-speed-2.10.79

Prints markdown (tables of climbs by policy and outcome) and writes
<out>/summary.csv (one row a policy x unlocks x pouches x outcome, ready to
chart) and <out>/wins.csv (every won climb with its minutes).

The time model is the assumption list below; every constant can be changed on
the command line (--tap 0.8 --think 5 ...) and the numbers recomputed from the
same CSV, without a new sweep. Rounds, fights, tables, events are MEASURED (the
bot's headless fights and the engine's own records); seconds are ASSUMED.
"""
import argparse
import csv
import collections
import statistics

# seconds
P = dict(
    tap=0.8,          # a tap and its response
    round_anim=2.7,   # UX: a dice round at normal speed, no reroll
    reroll_anim=2.25, # UX: each reroll
    rerolls=1.0,      # rerolls a round (assumed: one; 0 = a player who never rerolls)
    floor_read=1.5,   # looking at the floor before Fight
    transition=0.4,   # a screen change
    think=5.0,        # a table read and weighed (a normal player)
    think_fast=1.5,   # a table taken without weighing (the speed policies)
    pouch_read=1.0,   # a pouch step read
    stat_read=2.0,    # a stat pick read
    gear_read=2.0,    # the gear step read
    gamble_read=1.5,  # a gamble's reveal
    reroll_table=1.2, # a table reroll's wait
    check=1.5, rival=1.5, shortcut=2.0, parley=3.0, bargain=3.0, store=3.0,
)
FAST = {'first', 'speed', 'refuse'}
ORDER = ['base', 'nore', 'skip_purse', 'skip_gamble', 'skip_purse+gamble',
         'skip_purse+gamble+statPick', 'skip_statPick', 'skip_spell',
         'skip_bundle', 'skip_gear', 'speed', 'first', 'refuse']


def model(r, p, rerolls):
    """(seconds, taps, screens) of one climb row."""
    i = lambda k: int(r[k])
    tap = p['tap']
    think = p['think_fast'] if r['policy'] in FAST else p['think']
    rounds, fights = i('rounds'), i('fights')
    c = {}
    taps = 2 * rounds + rerolls * rounds + 3 * fights
    c['dice rounds'] = rounds * (p['round_anim'] + 2 * tap + rerolls * (p['reroll_anim'] + tap))
    c['fight screens'] = fights * (p['floor_read'] + 3 * tap + 3 * p['transition'])
    tables = i('tables_lu') + i('tables_loot')
    taken, refused = i('taken'), i('refused')
    taps += 2 * taken + refused
    c['card tables'] = tables * (think + 2 * p['transition']) + (2 * taken + refused) * tap
    ps = i('pouch_steps')
    taps += ps
    c['pouch steps'] = ps * (p['pouch_read'] * (think / p['think'])) + ps * tap
    st, ge, ga = i('stat_taken'), i('gear_taken'), i('gamble_taken')
    taps += 2 * st + ge + ga
    c['stat, gear, gamble steps'] = st * (p['stat_read'] + 2 * tap) + ge * (p['gear_read'] + tap) + ga * (p['gamble_read'] + tap)
    tr = i('table_rerolls')
    taps += tr
    c['table rerolls'] = tr * (p['reroll_table'] + tap)
    ck, rv = i('ev_check'), i('ev_rival')
    sc, sd = i('ev_shortcut'), i('ev_shortcut_declined')
    pt, pa = i('ev_parley_talked'), i('ev_parley')
    bg, sv, sb = i('ev_bargain'), i('ev_store'), i('store_buys')
    taps += ck + sc + sd + 2 * pt + (pa - pt) + bg + sv + 2 * sb
    c['events'] = (ck * (p['check'] + tap) + rv * p['rival'] + (sc + sd) * (p['shortcut'] + tap)
                   + pt * (p['parley'] + 2 * tap) + (pa - pt) * (2.0 + tap) + bg * (p['bargain'] + tap))
    c['stall'] = sv * (p['store'] + tap) + sb * 2 * tap
    screens = fights + tables + ps + st + sv + ck + sc + sd + pa + bg
    return sum(c.values()), taps, screens, c


def pct(xs, q):
    xs = sorted(xs)
    return xs[min(len(xs) - 1, int(q * len(xs)))] if xs else float('nan')


def f(x, d=1):
    return '-' if x != x else ('%.*f' % (d, x))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('csvs', nargs='+')
    ap.add_argument('--out')
    for k, v in P.items():
        ap.add_argument('--' + k.replace('_', '-'), type=float, default=v)
    a = ap.parse_args()
    p = {k: getattr(a, k) for k in P}
    rows = []
    for path in a.csvs:
        rows += list(csv.DictReader(open(path)))
    groups = collections.defaultdict(list)
    for r in rows:
        groups[(r['pouch'], r['unlocks'], r['policy'])].append(r)
    summary = []
    wins_out = []
    for (pouch, unlocks, policy), g in sorted(groups.items()):
        for outcome in ('all', 'won', 'dead'):
            h = [r for r in g if outcome == 'all' or r['status'] == outcome]
            if not h:
                continue
            m1 = [model(r, p, p['rerolls'])[:3] for r in h]
            m0 = [model(r, p, 0.0)[:3] for r in h]
            mins1 = [m[0] / 60 for m in m1]
            mins0 = [m[0] / 60 for m in m0]
            summary.append(dict(
                pouch=pouch, unlocks=unlocks, policy=policy, outcome=outcome,
                n=len(h), win_rate=100.0 * sum(r['status'] == 'won' for r in g) / len(g),
                floor_mean=statistics.mean(int(r['floor']) for r in h),
                rounds_mean=statistics.mean(int(r['rounds']) for r in h),
                fights_mean=statistics.mean(int(r['fights']) for r in h),
                taps_mean=statistics.mean(m[1] for m in m1),
                screens_mean=statistics.mean(m[2] for m in m1),
                min_p10=pct(mins1, .1), min_median=statistics.median(mins1),
                min_p90=pct(mins1, .9), min_mean=statistics.mean(mins1),
                min_r0_median=statistics.median(mins0),
                min_per_win=(sum(mins1) / max(1, sum(r['status'] == 'won' for r in h)))
                if outcome == 'all' else float('nan')))
        for r, m in zip(g, [model(r, p, p['rerolls'])[:3] for r in g]):
            if r['status'] == 'won':
                wins_out.append(dict(r, minutes=m[0] / 60, taps=m[1], screens=m[2]))
    if a.out:
        import os
        os.makedirs(a.out, exist_ok=True)
        keys = list(summary[0])
        with open(a.out + '/summary.csv', 'w', newline='') as fh:
            w = csv.DictWriter(fh, keys)
            w.writeheader()
            w.writerows(summary)
        if wins_out:
            with open(a.out + '/wins.csv', 'w', newline='') as fh:
                w = csv.DictWriter(fh, list(wins_out[0]))
                w.writeheader()
                w.writerows(wins_out)
    print('Assumptions (seconds): ' + ', '.join('%s %g' % (k, v) for k, v in p.items()) + '\n')
    for pouch in sorted({s['pouch'] for s in summary}):
        for unlocks in ('all', 'none'):
            print('## pouches %s, %s unlocks\n' % (pouch, unlocks))
            print('| policy | n | win% | floor | rounds | taps | screens | min median (p10-p90) | min a win (median) | min a death (median) | min r=0 (median) | min per win |')
            print('|---|---|---|---|---|---|---|---|---|---|---|---|')
            sel = [s for s in summary if s['pouch'] == pouch and s['unlocks'] == unlocks]
            for pol in ORDER:
                al = next((s for s in sel if s['policy'] == pol and s['outcome'] == 'all'), None)
                if not al:
                    continue
                wo = next((s for s in sel if s['policy'] == pol and s['outcome'] == 'won'), None)
                de = next((s for s in sel if s['policy'] == pol and s['outcome'] == 'dead'), None)
                print('| %s | %d | %s | %s | %s | %s | %s | %s (%s-%s) | %s | %s | %s | %s |' % (
                    pol, al['n'], f(al['win_rate']), f(al['floor_mean']), f(al['rounds_mean'], 0),
                    f(al['taps_mean'], 0), f(al['screens_mean'], 0), f(al['min_median']),
                    f(al['min_p10']), f(al['min_p90']),
                    f(wo['min_median']) if wo else '-', f(de['min_median']) if de else '-',
                    f(al['min_r0_median']), f(al['min_per_win'])))
            print()
    # the fastest winning climbs
    wins_all = [w for w in wins_out if w['unlocks'] == 'all']
    wins_all.sort(key=lambda w: w['minutes'])
    # where the time of a win goes, and who wins fastest
    print('## Where the minutes of a won climb go (base policy, every unlock)\n')
    print('| pouches | dice rounds | fight screens | card tables | pouch steps | stat/gear/gamble | table rerolls | events | stall | total min (mean) |')
    print('|---|---|---|---|---|---|---|---|---|---|')
    for pouch in sorted({s['pouch'] for s in summary}):
        wn = [r for r in groups[(pouch, 'all', 'base')] if r['status'] == 'won']
        if not wn:
            continue
        comps = [model(r, p, p['rerolls'])[3] for r in wn]
        keys = ['dice rounds', 'fight screens', 'card tables', 'pouch steps', 'stat, gear, gamble steps', 'table rerolls', 'events', 'stall']
        tot = [sum(c[k] for k in keys) for c in comps]
        cells = ['%.1f min (%.0f%%)' % (statistics.mean(c[k] for c in comps) / 60, 100 * statistics.mean(c[k] for c in comps) / statistics.mean(tot)) for k in keys]
        print('| %s | %s | %.1f |' % (pouch, ' | '.join(cells), statistics.mean(tot) / 60))
    print()
    print('## Who wins fastest (base policy, every unlock): minutes of play for one win\n')
    print('| pouches | calling | climbs | win% | median min of a win | p10 | min of play per win (all climbs) |')
    print('|---|---|---|---|---|---|---|')
    for pouch in sorted({s['pouch'] for s in summary}):
        for c in sorted({r['calling'] for r in rows}):
            g = [r for r in groups[(pouch, 'all', 'base')] if r['calling'] == c]
            if not g:
                continue
            ms = [model(r, p, p['rerolls'])[0] / 60 for r in g]
            wm = [model(r, p, p['rerolls'])[0] / 60 for r in g if r['status'] == 'won']
            print('| %s | %s | %d | %s | %s | %s | %s |' % (
                pouch, c, len(g), f(100.0 * len(wm) / len(g)), f(statistics.median(wm) if wm else float('nan')),
                f(pct(wm, .1)), f(sum(ms) / max(1, len(wm)))))
    print()
    # the one lever of the player's own: weighing a table
    print('## What a player can still save: the time spent weighing the tables\n')
    print('The same won climbs of the base policy, with the tables read in %.1f s instead of %.1f s '
          '(taking the bot-like pick at a glance) and, as a lower bound, no dice reroll at all '
          '(the headless fight does not change: it is time only, not a simulated outcome).\n' % (p['think_fast'], p['think']))
    print('| pouches | median min of a win | at a glance (think %.1f s) | at a glance, no reroll |' % p['think_fast'])
    print('|---|---|---|---|')
    for pouch in sorted({s['pouch'] for s in summary}):
        wn = [r for r in groups[(pouch, 'all', 'base')] if r['status'] == 'won']
        if not wn:
            continue
        fast = dict(p, think=p['think_fast'])
        m0 = statistics.median(model(r, p, p['rerolls'])[0] / 60 for r in wn)
        m1 = statistics.median(model(dict(r, policy='speed'), p, p['rerolls'])[0] / 60 for r in wn)
        m2 = statistics.median(model(dict(r, policy='speed'), p, 0.0)[0] / 60 for r in wn)
        print('| %s | %.1f | %.1f | %.1f |' % (pouch, m0, m1, m2))
    print()
    print('## Shortcuts taken and the minutes of a win (base policy, every unlock)\n')
    print('| shortcuts taken in the climb | wins | median fights | median rounds | median minutes |')
    print('|---|---|---|---|---|')
    wn = [w for w in wins_out if w['policy'] == 'base' and w['unlocks'] == 'all']
    for k in range(0, 4):
        g = [w for w in wn if (int(w['ev_shortcut']) == k if k < 3 else int(w['ev_shortcut']) >= 3)]
        if g:
            print('| %s | %d | %.0f | %.0f | %.1f |' % (('%d' % k) if k < 3 else '3+', len(g),
                  statistics.median(int(w['fights']) for w in g), statistics.median(int(w['rounds']) for w in g),
                  statistics.median(w['minutes'] for w in g)))
    print()
    print('## The fastest winning climbs (every unlock)\n')
    print('| seed | pouches | policy | calling | race | minutes | rounds | fights | taps | screens | tables taken/refused | rerolls |')
    print('|---|---|---|---|---|---|---|---|---|---|---|---|')
    for w in wins_all[:10]:
        print('| %s | %s | %s | %s | %s | %.1f | %s | %s | %d | %d | %s/%s | %s |' % (
            w['seed'], w['pouch'], w['policy'], w['calling'], w['race'], w['minutes'],
            w['rounds'], w['fights'], w['taps'], w['screens'], w['taken'], w['refused'], w['table_rerolls']))
    print()
    # by calling, wins
    print('## Won climbs by calling (every unlock, base policy)\n')
    print('| pouches | calling | wins | win% of climbs | minutes median (p10-p90) | rounds median |')
    print('|---|---|---|---|---|---|')
    for pouch in sorted({s['pouch'] for s in summary}):
        for c in sorted({r['calling'] for r in rows}):
            g = [r for r in groups[(pouch, 'all', 'base')] if r['calling'] == c]
            wn = [w for w in wins_out if w['pouch'] == pouch and w['unlocks'] == 'all' and w['policy'] == 'base' and w['calling'] == c]
            if not g:
                continue
            mins = [w['minutes'] for w in wn]
            print('| %s | %s | %d | %s | %s (%s-%s) | %s |' % (
                pouch, c, len(wn), f(100.0 * len(wn) / len(g)), f(statistics.median(mins) if mins else float('nan')),
                f(pct(mins, .1)), f(pct(mins, .9)),
                f(statistics.median(int(w['rounds']) for w in wn) if wn else float('nan'), 0)))
    print()


if __name__ == '__main__':
    main()
