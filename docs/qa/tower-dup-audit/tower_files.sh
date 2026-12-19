cd /home/user/NarrativeApp
{ find lib/screens/tower -name '*.dart'; ls lib/combat/tower_*.dart lib/combat/starters_by_floor.dart lib/providers/tower_*.dart 2>/dev/null; find lib/data/tower -name '*.dart'; ls lib/data/tower_*.dart 2>/dev/null; } | sort -u
