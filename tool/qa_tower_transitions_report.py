#!/usr/bin/env python3
"""Tables of the Tower's transitions from test/qa_tower_transitions_test.dart's JSONL (one per calling).

    python3 tool/qa_tower_transitions_report.py DIR   # DIR holds <calling>-from1.jsonl, fight-resume.jsonl

Prints markdown: a table per step type (taps by kind, ms until the screen is steady), taps per floor, the waits, the
resume checks, the flags and the 10 worst moments. Times are the animation clock (virtual ms, 50 ms resolution).
"""
import collections, glob, json, os, statistics, sys

CALLINGS = ['warrior', 'mage', 'rogue', 'cleric', 'ranger']


def load(d):
    out = {}
    for c in CALLINGS:
        p = os.path.join(d, f'{c}-from1.jsonl')
        if os.path.exists(p):
            out[c] = [json.loads(l) for l in open(p)]
    return out


def q(xs, p):
    xs = sorted(xs)
    return xs[min(len(xs) - 1, int(len(xs) * p))] if xs else 0


def step_of(r):
    """The step type a row belongs to: the screen it leaves, the tap named."""
    t = r['tap']
    f = r['from']
    if t in ('roll_dice',):
        return 'fight: roll the dice'
    if t == 'confirm_roll' and f.startswith('fight'):
        return 'fight: confirm (the round plays)'
    if t == 'potion':
        return 'fight: a potion'
    if t == 'enter_battle':
        return 'pre-battle: enter'
    if t == 'tower_fight':
        return 'floor stand: Fight'
    if t == 'victory_return':
        return 'victory: Return'
    if t == 'defeat_continue':
        return 'defeat: Continue'
    if t.startswith('tower_pouch_'):
        return 'pouch step: open a pouch'
    if t.startswith('tower_card_'):
        return 'offer: tap a card'
    if t == 'tower_take':
        return 'offer: Take'
    if t == 'tower_refuse':
        return 'offer: refuse'
    if t == 'tower_confirm':
        return 'offer: Confirm'
    if t == 'gear_replace_yes':
        return 'gear step: put on'
    if t.startswith('tower_door_'):
        return 'door step: ' + ('pick a door' if t != 'tower_door_take' else 'take it')
    if t.startswith('stat_pick'):
        return 'level up: ' + ('pick a stat' if t == 'stat_pick_offer_0' else 'take')
    if t == 'level_up_back':
        return 'level up: back arrow'
    if t == 'chest_take':
        return 'spoils: take'
    if t in ('tower_continue',) and f == 'start':
        return 'start screen: Continue climb'
    if t == 'menu_tower':
        return 'main menu: Tower'
    if t.startswith('tower_event_') or t.startswith('tower_parley') or t.startswith('tower_bargain') or \
            t.startswith('tower_shortcut') or t.startswith('tower_merchant') or t == 'tower_continue':
        return 'event: ' + t.replace('tower_', '')
    if t.startswith('choice_card') or t in ('rp_next', 'rp_start', 'tower_climb'):
        return 'creation: ' + t
    return t


def main():
    d = sys.argv[1]
    sim = sys.argv[2] if len(sys.argv) > 2 else None
    runs = load(d)
    rows = [dict(r, calling=c) for c, rs in runs.items() for r in rs if r['kind'] != 'wait' and r['kind'] != 'resume']
    waits = [dict(r, calling=c) for c, rs in runs.items() for r in rs if r['kind'] == 'wait']
    resumes = [dict(r, calling=c) for c, rs in runs.items() for r in rs if r['kind'] == 'resume']
    print('## Climbs\n')
    print('| calling | floor reached | taps | choices | moves | virtual time (min) | ended |')
    print('|---|---|---|---|---|---|---|')
    for c, rs in runs.items():
        tp = [r for r in rs if r['kind'] in ('choice', 'move')]
        ch = sum(r['kind'] == 'choice' for r in tp)
        floors = max((r['floor'] for r in rs if r['kind'] in ('choice', 'move')), default=0)
        tms = rs[-1]['at'] / 60000 if rs else 0
        end = open(os.path.join(d, f'{c}-from1.txt')).read().strip().split('\n')[-1][:60] if os.path.exists(os.path.join(d, f'{c}-from1.txt')) else ''
        print(f'| {c} | {floors} | {len(tp)} | {ch} | {len(tp) - ch} | {tms:.1f} | {end} |')
    print('\n## Per step\n')
    by = collections.defaultdict(list)
    for r in rows:
        by[step_of(r)].append(r)
    print('| step (tap) | n | kind | until the screen changes, ms (median / p90) | until steady, ms (median / p90 / max) | flags |')
    print('|---|---|---|---|---|---|')
    for st, rs in sorted(by.items(), key=lambda kv: -sum(r['settleMs'] for r in kv[1])):
        kinds = collections.Counter(r['kind'] for r in rs)
        fc = [r['firstChangeMs'] for r in rs if r.get('firstChangeMs', -1) >= 0]
        sm = [r['settleMs'] for r in rs]
        nfl = sum(1 for r in rs if r.get('flags'))
        print(f'| {st} | {len(rs)} | {", ".join(f"{k} {v}" for k, v in kinds.items())} | '
              f'{statistics.median(fc) if fc else 0:.0f} / {q(fc, .9):.0f} | {statistics.median(sm):.0f} / {q(sm, .9):.0f} / {max(sm)} | {nfl} |')
    print('\n## Taps per floor (all callings)\n')
    pf = collections.defaultdict(lambda: [0, 0, 0, 0])
    for r in rows:
        if r['kind'] not in ('choice', 'move') or r['floor'] == 0:
            continue
        a = pf[(r['calling'], r['floor'])]
        a[0 if r['kind'] == 'choice' else 1] += 1
        a[2] += 0
    fl = collections.defaultdict(list)
    for (c, f), (ch, mv, _, _) in pf.items():
        fl[f].append((ch, mv))
    print('| floor | climbs reaching it | choices (mean) | moves (mean) | moves in fights (mean) |')
    print('|---|---|---|---|---|')
    fight_moves = collections.defaultdict(list)
    for c in runs:
        for f in {r['floor'] for r in rows if r['calling'] == c}:
            fight_moves[f].append(sum(1 for r in rows if r['calling'] == c and r['floor'] == f and r['kind'] == 'move'
                                      and r['tap'] in ('roll_dice', 'confirm_roll')))
    for f in sorted(fl):
        ch = statistics.mean(x[0] for x in fl[f])
        mv = statistics.mean(x[1] for x in fl[f])
        print(f'| {f} | {len(fl[f])} | {ch:.1f} | {mv:.1f} | {statistics.mean(fight_moves[f]):.1f} |')

    if sim:
        FIGHT_TAPS = ('roll_dice', 'confirm_roll', 'potion', 'tower_fight', 'enter_battle', 'victory_return')
        mv_rounds = sum(1 for r in rows if r['tap'] == 'confirm_roll' and r['from'].startswith('fight'))
        rolls = sum(1 for r in rows if r['tap'] == 'roll_dice')
        per_round = (rolls + mv_rounds) / max(1, mv_rounds)
        nonfight = collections.defaultdict(lambda: [0, 0])
        floors_seen = collections.defaultdict(set)
        for r in rows:
            if r['kind'] in ('choice', 'move') and r['tap'] not in FIGHT_TAPS and r['floor'] >= 1:
                nonfight[r['calling']][0 if r['kind'] == 'choice' else 1] += 1
            if r['floor'] >= 1:
                floors_seen[r['calling']].add(r['floor'])
        ch_pf = sum(v[0] for v in nonfight.values()) / max(1, sum(len(v) for v in floors_seen.values()))
        mv_pf = sum(v[1] for v in nonfight.values()) / max(1, sum(len(v) for v in floors_seen.values()))
        settle = {t: statistics.median([r['settleMs'] for r in rows if r['tap'] == t]) for t in ('roll_dice', 'confirm_roll', 'victory_return', 'tower_fight', 'enter_battle')}
        first = {}
        for l in open(sim):
            r = json.loads(l)
            if r['status'] == 'won' and r['calling'] not in first:
                first[r['calling']] = r
        print('\n## A full climb (simulator, the first winning seed per calling, live rules, every unlock) with the widget\'s costs\n')
        print(f'Measured in the app: {per_round:.2f} moves a fight round (a Roll dice tap and its rerolls, then Confirm), '
              f'{ch_pf:.1f} choices and {mv_pf:.1f} moves a floor outside the fights (pouch, offer, gear, doors, events, level up), '
              f'3 moves of fight overhead (Fight, Enter, Return). Medians of the animation clock: roll {settle["roll_dice"]:.0f} ms, confirm '
              f'{settle["confirm_roll"]:.0f} ms, Return {settle["victory_return"]:.0f} ms, Fight {settle["tower_fight"]:.0f} ms, Enter {settle["enter_battle"]:.0f} ms.\n')
        print('| calling | seed | fights | rounds | decisions the bot made | est. taps (choices + moves) | est. animation time, min |')
        print('|---|---|---|---|---|---|---|')
        for c in CALLINGS:
            r = first.get(c)
            if not r:
                continue
            n = len(r['fights'])
            rounds = sum(f['rounds'] for f in r['fights'])
            floors = r['floorsCleared']
            fmoves = 3 * n + per_round * rounds
            ch = ch_pf * floors
            mv = mv_pf * floors + fmoves
            t_ms = rounds * (settle['roll_dice'] * (per_round - 1) + settle['confirm_roll']) + n * (settle['tower_fight'] + settle['enter_battle'] + settle['victory_return'])
            print(f'| {c} | {r["seed"]} | {n} | {rounds} | {r["decisions"]} | {ch + mv:.0f} ({ch:.0f} + {mv:.0f}) | {t_ms / 60000:.1f} |')
    print('\n## Waits the player sits through\n')
    for w in sorted(waits, key=lambda w: -w['settleMs'])[:8]:
        print(f'- {w["calling"]} floor {w["floor"]}: {w["note"]}: {w["settleMs"]} ms')
    if not waits:
        print('- none (no disabled button waited on)')
    for r in rows:
        if 'leaveMs' in r:
            pass
    leave = [(r['calling'], r['floor'], r['leaveMs']) for r in rows if 'leaveMs' in r]
    if leave:
        print(f'- the fight screen takes {statistics.median(x[2] for x in leave):.0f} ms (median), {max(x[2] for x in leave)} ms (max) to leave after Return ({len(leave)} fights)')
    print('\n## Flags\n')
    flagged = [r for r in rows if r.get('flags')]
    cnt = collections.Counter((step_of(r), f.split(':')[0][:48] if f.startswith('floor number') else f) for r in flagged for f in r['flags'])
    for (st, f), n in cnt.most_common(30):
        print(f'- {st}: {f} ({n}x)')
    if not flagged:
        print('- none')
    print('\n## Back and resume\n')
    for r in resumes:
        print(f'- {r["calling"]} on {r["from"]} (floor {r["floor"]}): {"same" if r["same"] else "DIFFERENT"}: {r["note"]}')
    p = os.path.join(d, 'fight-resume.jsonl')
    if os.path.exists(p):
        for l in open(p):
            r = json.loads(l)
            if r['kind'] == 'resume':
                print(f'- fight (first roll): {"same" if r["same"] else "DIFFERENT"}: {r["note"]}')
    print('\n## The 10 worst moments (longest until steady, a tap, not a wait)\n')
    print('| # | calling | floor | step | ms until steady | screens seen |')
    print('|---|---|---|---|---|---|')
    worst = sorted([r for r in rows if r['kind'] in ('choice', 'move')], key=lambda r: -r['settleMs'])[:10]
    for i, r in enumerate(worst, 1):
        print(f'| {i} | {r["calling"]} | {r["floor"]} | {step_of(r)} | {r["settleMs"]} | {" > ".join(r["screens"])} |')


main()
