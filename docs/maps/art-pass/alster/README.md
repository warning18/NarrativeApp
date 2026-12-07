# Alster in the flat style

The second town of the maps' art pass, after Saltmouth (v2.10.234).

| Picture | Shows |
|---|---|
| `alster-night-412-en.jpg` | Night, 412 px, English: the Town view and the plan zoomed in, today then new |
| `alster-night-320-fr.jpg` | Night, 320 px, French: the same |

Alster has what Saltmouth did not: most of its districts not yet found, and
a river through the middle. Two things changed in the flat drawing for it,
and they apply to Saltmouth too:

- **A district not found yet** is filled with the town's dark block tone,
  not with open land, so the town keeps its shape inside its wall (in the
  first try the town looked hollow).
- **The river runs on through districts not found yet**: it is seen from
  afar, and a river that stopped at a district's edge read as a mistake.
  Streets and houses there stay hidden.

## Timings

Build and paint of a frame in the test runner, today's drawing and the new
one on the same machine. Not a phone; they only compare the two.

| | pan, median | pan, worst | zoom, median | zoom, worst |
|---|---|---|---|---|
| today, 412 | 10.3 ms | 20.3 ms | 11.9 ms | 23.2 ms |
| new, 412 | 10.7 ms | 18.9 ms | 10.0 ms | 21.7 ms |
| today, 320 | 11.1 ms | 21.0 ms | 10.1 ms | 18.4 ms |
| new, 320 | 9.6 ms | 20.5 ms | 7.7 ms | 24.0 ms |

Level within this machine's spread.
