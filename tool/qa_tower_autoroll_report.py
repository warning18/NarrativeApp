#!/usr/bin/env python3
"""'Roll for me' off against on, from two runs of test/qa_tower_transitions_test.dart.

    python3 tool/qa_tower_autoroll_report.py OFF_DIR ON_DIR

A round is one effective Confirm. Taps in a fight round: effective Roll Dice + Confirm (the bot rolls once and confirms; no reroll).
Time per round: the animation clock from the round's first tap or wait to the end of its Confirm (the dice roll, the Confirm,
the waits for a button to enable, the dice rolling by themselves with Roll for me on); potions and targets are not in it.
"""
import json, os, statistics, sys

CALLINGS = ['warrior', 'mage', 'rogue', 'cleric', 'ranger']


def load(d):
    out = {}
    for c in CALLINGS:
        p = os.path.join(d, f'{c}-from1.jsonl')
        if os.path.exists(p):
            out[c] = [json.loads(l) for l in open(p)]
    return out


def stats(rows):
    fight_taps = [r for r in rows if r['tap'] in ('roll_dice', 'confirm_roll') and r['kind'] in ('move', 'choice')]
    rounds = sum(1 for r in rows if r['tap'] == 'confirm_roll' and r['kind'] == 'move')
    rolls = sum(1 for r in rows if r['tap'] == 'roll_dice' and r['kind'] == 'move')
    potions = sum(1 for r in rows if r['tap'] == 'potion')
    targets = sum(1 for r in rows if r['tap'] == 'enemy_slot')
    # time in rounds: sum of settle of roll/confirm taps + the waits that are in a fight round
    t = sum(r['settleMs'] for r in rows if r['tap'] in ('roll_dice', 'confirm_roll'))
    waits = [r for r in rows if r['kind'] == 'wait' and r['from'].startswith('fight')]
    tw = sum(r['settleMs'] for r in waits)
    roll_ms = [r['settleMs'] for r in rows if r['tap'] == 'roll_dice']
    conf_ms = [r['settleMs'] for r in rows if r['tap'] == 'confirm_roll']
    auto = [r['settleMs'] for r in waits if r['from'] == 'fight:autoroll']
    opening = [r['settleMs'] for r in waits if r['from'] == 'fight:roll']
    allt = [r for r in rows if r['kind'] in ('choice', 'move')]
    last_floor = max((r['floor'] for r in allt), default=0)
    return dict(rounds=rounds, rolls=rolls, taps=len(fight_taps), potions=potions, targets=targets,
                ms=t + tw, roll=roll_ms, conf=conf_ms, auto=auto, opening=opening, floor=last_floor,
                all_taps=len(allt))


def med(xs):
    return statistics.median(xs) if xs else 0


def main():
    off, on = load(sys.argv[1]), load(sys.argv[2])
    print('| calling | Roll for me | floor reached | rounds | taps in rounds (roll + confirm) | taps a round | animation + waits a round, s | all taps in the climb |')
    print('|---|---|---|---|---|---|---|---|')
    tot = {'off': [0, 0, 0], 'on': [0, 0, 0]}
    for c in CALLINGS:
        for name, d in (('off', off), ('on', on)):
            if c not in d:
                continue
            s = stats(d[c])
            r = max(1, s['rounds'])
            tot[name][0] += s['rounds']
            tot[name][1] += s['taps']
            tot[name][2] += s['ms']
            print(f'| {c} | {name} | {s["floor"]} | {s["rounds"]} | {s["taps"]} | {s["taps"] / r:.2f} | {s["ms"] / r / 1000:.2f} | {s["all_taps"]} |')
    print()
    for name in ('off', 'on'):
        r, t, ms = tot[name]
        print(f'- **{name}**: {r} rounds, {t / max(1, r):.2f} taps a round, {ms / max(1, r) / 1000:.2f} s of animation and waiting a round')
    so = [stats(d) for d in off.values()]
    sn = [stats(d) for d in on.values()]
    print(f'- manual: Roll Dice tap settles in {med([x for s in so for x in s["roll"]]):.0f} ms (median), Confirm {med([x for s in so for x in s["conf"]]):.0f} ms; '
          f'the button is not ready for {med([x for s in so for x in s["opening"]]):.0f} ms (median, {sum(len(s["opening"]) for s in so)} waits) at the round opening')
    print(f'- Roll for me: the dice roll themselves {med([x for s in sn for x in s["auto"]]):.0f} ms (median) after the round opens '
          f'(p90 {sorted([x for s in sn for x in s["auto"]])[int(0.9 * max(0, sum(len(s["auto"]) for s in sn) - 1))] if any(s["auto"] for s in sn) else 0}), '
          f'Confirm {med([x for s in sn for x in s["conf"]]):.0f} ms')


main()
