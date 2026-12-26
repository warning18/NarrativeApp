#!/usr/bin/env python3
"""The three ways a Tower fight is played, from three runs of test/qa_tower_transitions_test.dart.

    python3 tool/qa_tower_fight_modes_report.py OFF_DIR ON_DIR FAST_DIR

OFF = Roll Dice and Confirm by hand, ON = "Roll for me", FAST = fast rounds. Same seed, five callings; the climbs end on
different floors, so the modes are compared per fight and per round, not in total. A fight runs from the Enter tap to
the Return (or the defeat's Continue); a round is one effective Confirm. Time is the animation clock plus the waits for a
button, no thinking; the taps are only those that change the game. The bot rolls once and confirms, drinks a potion
under half health, picks a target when the game asks.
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


def fights(rows):
    out, cur = [], None
    for r in rows:
        if r['tap'] == 'enter_battle':
            cur = dict(taps=0, ms=r['settleMs'], rounds=0, potions=0, floor=r['floor'], waits=0)
            continue
        if cur is None:
            continue
        if r['tap'] in ('victory_return', 'defeat_continue'):
            cur['won'] = r['tap'] == 'victory_return'
            out.append(cur)
            cur = None
            continue
        if r['kind'] == 'resume':
            continue
        cur['ms'] += r['settleMs']
        if r['kind'] == 'wait':
            cur['waits'] += r['settleMs']
        elif r['tap'] in ('roll_dice', 'confirm_roll', 'potion', 'enemy_slot'):
            cur['taps'] += 1
            if r['tap'] == 'confirm_roll':
                cur['rounds'] += 1
            if r['tap'] == 'potion':
                cur['potions'] += 1
    return out


def main():
    names = ['off (by hand)', 'on (Roll for me)', 'fast rounds']
    dirs = sys.argv[1:4]
    print('| mode | climbs: floors reached | fights | rounds | taps a fight | taps a round | seconds a fight | seconds a round | fights fast rounds played alone |')
    print('|---|---|---|---|---|---|---|---|---|')
    for name, d in zip(names, dirs):
        runs = load(d)
        fs = [f for rows in runs.values() for f in fights(rows)]
        floors = ', '.join(str(max((r['floor'] for r in rows if r['kind'] in ('choice', 'move')), default=0)) for rows in runs.values())
        rounds = sum(f['rounds'] for f in fs) if name != 'fast rounds' else 0  # rounds that play themselves are not tapped, so not counted
        taps = sum(f['taps'] for f in fs)
        ms = sum(f['ms'] for f in fs)
        alone = sum(1 for f in fs if f['taps'] == 0)
        print(f'| {name} | {floors} | {len(fs)} | {rounds or "n/a"} | {taps / max(1, len(fs)):.1f} | '
              f'{taps / rounds:.2f} | ' if rounds else f'| {name} | {floors} | {len(fs)} | n/a | {taps / max(1, len(fs)):.1f} | n/a | ', end='')
        print(f'{ms / max(1, len(fs)) / 1000:.1f} | {ms / rounds / 1000:.2f} | {alone} |' if rounds else f'{ms / max(1, len(fs)) / 1000:.1f} | n/a | {alone} |')
    print()
    # fast rounds: the fights it played alone, and the ones it handed back
    runs = load(dirs[2])
    fs = [f for rows in runs.values() for f in fights(rows)]
    alone = [f for f in fs if f['taps'] == 0]
    handed = [f for f in fs if f['taps'] > 0]
    if fs:
        print(f'- fast rounds: {len(alone)} of {len(fs)} fights played with no tap at all (median {statistics.median([f["ms"] for f in alone]) / 1000 if alone else 0:.1f} s); '
              f'{len(handed)} handed back to the player (hurt or danger; median {statistics.median([f["taps"] for f in handed]) if handed else 0:.0f} taps, '
              f'{statistics.median([f["ms"] for f in handed]) / 1000 if handed else 0:.1f} s)')


main()
