# Saltmouth in the flat style (v2.10.234)

The first town of the maps' art pass, as the user picked it: smooth shapes,
flat colours, one ink line, pixel marks for the party, the padlock and the
"?". The other towns keep the earlier drawing until their own PR
(`cityChartFlatTowns` in `lib/widgets/city_chart/city_chart_flat.dart`).

| Picture | Shows |
|---|---|
| `saltmouth-412-en.jpg` | 412 px, English: the Town view and the plan zoomed in, today then new |
| `saltmouth-320-fr.jpg` | 320 px, French: the same |

Kept from before: the lanterns, stalls, boats and trees, the hour's wash,
the holders' crests, the story pins, the names and their plates.

## Timings

Time to build and paint a frame in the test runner on this machine, today's
drawing and the new one run one after the other. **Not a phone**: no device
or slow-phone profile is available here, so these only compare the two.

| | pan, median | pan, worst | zoom, median | zoom, worst |
|---|---|---|---|---|
| today, 412 | 8.5 ms | 19.9 ms | 8.2 ms | 22.2 ms |
| new, 412 | 8.2 ms | 24.9 ms | 8.7 ms | 32.1 ms |
| today, 320 | 9.1 ms | 22.2 ms | 7.6 ms | 23.0 ms |
| new, 320 | 10.3 ms | 24.7 ms | 8.8 ms | 19.3 ms |

The medians are level within the run-to-run spread of this machine (about a
millisecond); the worst frames differ both ways. Nothing here says the new
drawing is slower or faster. A device run is still owed.

## UX's two answers (in this PR)

`saltmouth-night-412-en-ux.jpg`: the Night view with both, the Town view and
the plan zoomed in. The two sheets above were taken before these answers.

- **Night's sea** is the ink palette's `inkDark` (`202E37`), not an indigo:
  the indigo sat too close to the night sky's violet.
- **A held district** has no tint: its blocks keep their own tone and an
  outline 2 px wide in the holder's colour runs round it, in all three
  looks (`cityChartHolderOutline`).
