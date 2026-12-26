# The end page after a fall with potions left (2.10.531, PR #1963)

Taken in the app at 8f9cdeb1f: a warrior lost on floor 12, 3 potions left. `sheet.png` shows five of them side by side.

| Phone | Advice, 0 potions | Advice, 3 potions | Buttons |
|---|---|---|---|
| 384x832, FR and EN | 2 lines | 2 lines | same place, in view |
| 360x640, text 1.3, FR and EN | 3 lines | 2 lines | same place, in view |

The new line is never cut, and pushes nothing off: it takes as much room as the old advice, or one line less. At 360x640 with text 1.3 the marks earned and Details need a scroll, as they did before.

Seen on the way, not from this change: at 360x640, "Back to the menu" sits over the tower's lit windows and is hard to read (UX).
