#!/usr/bin/env python3
"""Per-calling stats of the Tower from sweep climbs (test/qa_tower_sweep_test.dart, greedy, every unlock).

    python3 tool/qa_tower_calling_report.py --off m_off.jsonl --on m_on.jsonl --out docs/qa/tower-calling-2.10.81

Writes <out>/calling_floor.csv (a row per pouches x calling x floor), <out>/calling_heat.csv
(a row per pouches x calling x Heat), <out>/calling_summary.csv (a row per pouches x calling:
the mage question) and prints markdown.

Measured: rounds, fights, who reaches and dies on a floor, the health a won fight cost (net of
heals and potions: the headless fight hands the health back on a loss, so lost fights are left out).
ESTIMATED: damage dealt a round (the foes' base health x the chapter and floor curve x the
calling's scale, no Elite / affix / refight scaling, over the rounds of the won fights: read it to
compare callings, not as an absolute) and minutes per win (the speed sweep's time model).
"""
import argparse
import collections
import csv
import importlib.util
import json
import os
import statistics

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location('speed', os.path.join(HERE, 'qa_tower_speed_report.py'))
speed = importlib.util.module_from_spec(spec)
spec.loader.exec_module(speed)

CALLINGS = ['cleric', 'mage', 'rogue', 'warrior', 'ranger']


def pct(n, d):
    return 100.0 * n / d if d else float('nan')


def ci(p, n):
    """The 95% half-width of a rate of p points over n climbs, in points."""
    if not n or p != p:
        return float('nan')
    q = p / 100.0
    return 196.0 * (q * (1 - q) / n) ** 0.5


def med(xs):
    xs = list(xs)
    return statistics.median(xs) if xs else float('nan')


def as_speed_row(r):
    """A sweep climb as a row of the speed model."""
    off = r['offers']
    ev = r['records']
    cnt = lambda f: sum(1 for e in ev if f(e))
    rounds = sum(f['rounds'] for f in r['fights'])
    return {
        'policy': 'base', 'rounds': rounds, 'fights': len(r['fights']),
        'tables_lu': sum(1 for o in off if o['table'] == 'levelUp'),
        'tables_loot': sum(1 for o in off if o['table'] == 'loot'),
        'taken': sum(1 for o in off if o['took']), 'refused': sum(1 for o in off if not o['took']),
        'stat_taken': sum(1 for o in off if o['took'] == 'statPick'),
        'gear_taken': sum(1 for o in off if o['took'] == 'gear'),
        'purse_taken': sum(1 for o in off if o['took'] == 'purse'),
        'gamble_taken': sum(1 for o in off if o['took'] == 'gamble'),
        'pouch_steps': sum(1 for o in off if 'dealt' in o), 'table_rerolls': r.get('rerolls', 0),
        'ev_check': cnt(lambda e: e['event'] == 'check'), 'ev_rival': cnt(lambda e: e['event'] == 'rival'),
        'ev_shortcut': cnt(lambda e: e['event'] == 'shortcut' and e.get('taken')),
        'ev_shortcut_declined': cnt(lambda e: e['event'] == 'shortcut' and not e.get('taken')),
        'ev_parley_talked': cnt(lambda e: e['event'] == 'parley' and e.get('talked')),
        'ev_parley': cnt(lambda e: e['event'] == 'parley'), 'ev_bargain': cnt(lambda e: e['event'] == 'bargain'),
        'ev_store': cnt(lambda e: e['event'] == 'store'),
        'store_buys': sum(len(e['bought']) for e in ev if e['event'] == 'store'),
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--off')
    ap.add_argument('--on')
    ap.add_argument('--out', required=True)
    a = ap.parse_args()
    os.makedirs(a.out, exist_ok=True)
    P = speed.P
    data = {}
    for name, path in (('off', a.off), ('on', a.on)):
        if path:
            data[name] = [json.loads(l) for l in open(path)]
    floor_rows, heat_rows, sum_rows = [], [], []
    for pouch, runs in data.items():
        for calling in CALLINGS:
            mine = [r for r in runs if r['calling'] == calling]
            h0 = [r for r in mine if r['heat'] == 0]
            # per floor, Heat 0 (the plain climb)
            for floor in range(1, 31):
                fs = [f for r in h0 for f in r['fights'] if f['floor'] == floor]
                won = [f for f in fs if f['won']]
                reach = sum(1 for r in h0 if r['floorReached'] >= floor)
                dead = sum(1 for r in h0 if r.get('deathFloor') == floor and r['status'] != 'won')
                wr = sum(f['rounds'] for f in won)
                floor_rows.append(dict(
                    pouches=pouch, calling=calling, heat=0, floor=floor, climbs=len(h0), fights=len(fs),
                    rounds_median=med(f['rounds'] for f in fs), rounds_mean=statistics.mean(f['rounds'] for f in fs) if fs else float('nan'),
                    reach_share=pct(reach, len(h0)), die_share=pct(dead, len(h0)), die_given_reach=pct(dead, reach),
                    dealt_per_round_est=(sum(f['foeHp'] for f in won) / wr) if wr else float('nan'),
                    taken_per_round_net=(sum(f['lost'] for f in won) / wr) if wr else float('nan')))
            # per Heat
            for heat in range(6):
                hs = [r for r in mine if r['heat'] == heat]
                wins = [r for r in hs if r['status'] == 'won']
                fights = [f for r in hs for f in r['fights']]
                mins_all = [speed.model(as_speed_row(r), P, P['rerolls'])[0] / 60 for r in hs]
                heat_rows.append(dict(
                    pouches=pouch, calling=calling, heat=heat, climbs=len(hs), win_rate=pct(len(wins), len(hs)), win_rate_ci95=ci(pct(len(wins), len(hs)), len(hs)),
                    rounds_per_won_climb=statistics.mean(sum(f['rounds'] for f in r['fights']) for r in wins) if wins else float('nan'),
                    rounds_per_fight=statistics.mean(f['rounds'] for f in fights) if fights else float('nan'),
                    minutes_per_win_est=(sum(mins_all) / len(wins)) if wins else float('nan'),
                    median_death_floor=med(r['deathFloor'] for r in hs if r['status'] != 'won' and r.get('deathFloor'))))
            # the mage question (Heat 0)
            fights = [(r, f) for r in h0 for f in r['fights']]
            def band(lo, hi, kind=None):
                g = [f for r, f in fights if lo <= f['floor'] <= hi and (kind is None or (f['kind'] != 'fight') == kind)]
                return statistics.mean(f['rounds'] for f in g) if g else float('nan')
            wonf = [f for r, f in fights if f['won']]
            wr = sum(f['rounds'] for f in wonf)
            killers = collections.Counter()
            for r in h0:
                if r['status'] != 'won':
                    killers[' + '.join(r.get('deathFoes') or [])] += 1
            dead = [r for r in h0 if r['status'] != 'won']
            sum_rows.append(dict(
                pouches=pouch, calling=calling, climbs=len(h0), win_rate=pct(sum(r['status'] == 'won' for r in h0), len(h0)),
                win_rate_ci95=ci(pct(sum(r['status'] == 'won' for r in h0), len(h0)), len(h0)),
                reach_20=pct(sum(1 for r in h0 if r['floorReached'] >= 20), len(h0)),
                reach_20_ci95=ci(pct(sum(1 for r in h0 if r['floorReached'] >= 20), len(h0)), len(h0)),
                rounds_fight_1_10=band(1, 10), rounds_fight_11_20=band(11, 20), rounds_fight_21_30=band(21, 30),
                rounds_boss_warden=band(1, 30, True),
                dealt_per_round_est=(sum(f['foeHp'] for f in wonf) / wr) if wr else float('nan'),
                taken_per_round_net=(sum(f['lost'] for f in wonf) / wr) if wr else float('nan'),
                max_health_median=med(f['max'] for r, f in fights if f['floor'] <= 3),
                median_death_floor=med(r['deathFloor'] for r in dead if r.get('deathFloor')),
                dies_before_10=pct(sum(1 for r in dead if (r.get('deathFloor') or 99) < 10), len(h0)),
                deadliest_foe=(killers.most_common(1)[0][0] + ' (%d)' % killers.most_common(1)[0][1]) if killers else ''))

    def write(name, rows):
        with open(os.path.join(a.out, name), 'w', newline='') as fh:
            w = csv.DictWriter(fh, list(rows[0]))
            w.writeheader()
            for r in rows:
                w.writerow({k: ('%.3f' % v if isinstance(v, float) else v) for k, v in r.items()})
    write('calling_floor.csv', floor_rows)
    write('calling_heat.csv', heat_rows)
    write('calling_summary.csv', sum_rows)
    f = lambda x, d=1: '-' if x != x else '%.*f' % (d, x)
    print('## Per calling, Heat 0 (every unlock, greedy bot)\n')
    print('| pouches | calling | win% | rounds/fight 1-10 | 11-20 | 21-30 | boss+warden | dealt/round (est) | taken/round (net) | max health (floors 1-3) | median death floor | dies before 10 | reaches 20 | deadliest foe |')
    print('|---|---|---|---|---|---|---|---|---|---|---|---|---|---|')
    for r in sum_rows:
        print('| %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s%% | %s ±%s | %s |' % (
            r['pouches'], r['calling'], '%s ±%s' % (f(r['win_rate']), f(r['win_rate_ci95'])), f(r['rounds_fight_1_10']), f(r['rounds_fight_11_20']),
            f(r['rounds_fight_21_30']), f(r['rounds_boss_warden']), f(r['dealt_per_round_est']), f(r['taken_per_round_net']),
            f(r['max_health_median'], 0), f(r['median_death_floor'], 0), f(r['dies_before_10']), f(r['reach_20']), f(r['reach_20_ci95']), r['deadliest_foe']))
    print('\n## Per calling and Heat\n')
    print('| pouches | calling | Heat | climbs | win% | rounds / won climb | rounds / fight | minutes per win (est) | median death floor |')
    print('|---|---|---|---|---|---|---|---|---|')
    for r in heat_rows:
        print('| %s | %s | %d | %d | %s | %s | %s | %s | %s |' % (
            r['pouches'], r['calling'], r['heat'], r['climbs'], '%s ±%s' % (f(r['win_rate']), f(r['win_rate_ci95'])), f(r['rounds_per_won_climb'], 0),
            f(r['rounds_per_fight']), f(r['minutes_per_win_est'], 0), f(r['median_death_floor'], 0)))


if __name__ == '__main__':
    main()
