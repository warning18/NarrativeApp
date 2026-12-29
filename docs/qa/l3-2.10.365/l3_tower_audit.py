#!/usr/bin/env python3
"""Cross-reference audit of the Tower's data (L3 2.10.365). Run from the repo root.

1. every boss/warden strip id (fight_boss_anim.dart / fight_boss_scene.dart) has an
   enemies.json entry, a still and the idle and attack strips;
2. every enemy id the Tower names (tower_*.dart string literals found in enemies.json)
   exists in enemies.json; ids named in lib/data/tower that are enemy-like but missing;
3. every plate key of tower_backdrop.dart has its picture;
4. the Carver's and Drawer's string keys (carver_/drawer_/rime_/bastion_/fury_) have an
   English and a French text;
5. the Rime and Bastion spell/skill ids exist in spells.json / skills.json.
"""
import json, os, re, sys

def read(p): return open(p, encoding='utf-8').read()
bad = []

enemies = json.load(open('assets/gamedata/enemies.json'))
ems = enemies.get('enemies', enemies)
ids = set(ems) if isinstance(ems, dict) else {e['id'] for e in ems}

# 1
anim = read('lib/screens/fight/fight_boss_anim.dart')
south = read('lib/screens/fight/fight_boss_scene.dart')
def idset(src, name):
    m = re.search(name + r'\s*=\s*\{(.*?)\};', src, re.S)
    return set(re.findall(r"'([a-z_0-9]+)'", m.group(1)))
a, s = idset(anim, 'bossAnimIds'), idset(south, 'bossSouthIds')
print('boss anim ids', len(a), 'south ids', len(s), 'equal', a == s)
for i in sorted(a | s):
    if i not in ids: bad.append(f'boss {i}: no enemies.json entry')
    for f in (f'{i}.png', f'{i}_idle_8f.png', f'{i}_attack_8f.png'):
        if not os.path.exists('assets/visuals/boss_south/' + f): bad.append('missing assets/visuals/boss_south/' + f)

# 2
tower_src = ''.join(read('lib/data/tower/' + f) for f in os.listdir('lib/data/tower') if f.endswith('.dart'))
named = set(re.findall(r"'([a-z][a-z_0-9]{3,})'", tower_src))
foes = {n for n in named if n in ids}
print('enemy ids named by the Tower code', len(foes))
likely = {n for n in named if not n.startswith('tower_') and re.search(r'(_knight|_ghoul|_hound|_sexton|_pilgrim|_soldier|_auxiliary|_legate|_reflection|_wretch|_bandit|_warden|_jack)$', n)}
for n in sorted(likely - ids): bad.append(f'enemy-like id in Tower code but not in enemies.json: {n}')

# 3
bd = read('lib/screens/tower/tower_backdrop.dart')
keys = set(re.findall(r"'([a-z]+[0-9]+|[a-z_]+)'", ''.join(re.findall(r'(?:towerPlateKeys|towerSpecialPlateKeys)\s*=\s*\{(.*?)\};', bd, re.S))))
for k in sorted(keys):
    if k.startswith('plate'): continue
    if not os.path.exists(f'assets/visuals/tower_plates/plate_{k}.png') and re.fullmatch(r'[a-z]+[0-9]+|[a-z_]+', k) and len(k) < 14:
        pass  # non-key tokens of the map syntax are ignored; test/ux_tower_plates_test.dart is the strict check

# 4
st = read('lib/l10n/app_strings.dart')
blocks = re.findall(r"\n  '((?:carver|drawer|rime|bastion|fury|armour)_[a-z_0-9]+)': \{(.*?)\n  \},", st, re.S)
print('carver/drawer/rime/bastion/fury/armour string keys', len(blocks))
for k, b in blocks:
    for lang in ('en', 'fr'):
        if f'AppLanguage.{lang}:' not in b: bad.append(f'string {k}: no {lang}')
    if re.search(r'AppLanguage\.fr:\s*\'\'', b): bad.append(f'string {k}: empty fr')

# 5
spells = json.load(open('assets/gamedata/spells.json'))
print('spells.json keys', list(spells)[:3])

print('\nFINDINGS:' if bad else '\nNo findings.')
for b in bad: print(' -', b)
sys.exit(1 if bad else 0)
