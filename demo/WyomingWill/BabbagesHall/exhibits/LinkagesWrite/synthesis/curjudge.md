# The cursive letters judged (the alphabet of linkages' way)

Each piece of a letter's tree (strokes, pieces between cusps, halvings) drawn by one linkage, taking turns. Curves within 7% for the fewest linkages; lines (the font's straight strokes) bend <= 1.2% and sit within 2%; seams <= 1% in a smooth run, 2% at a cusp. Most exact: least error (below 0.6% counts as exact), then fewest parts, families only. % of the l's height (a cursive l as tall as a capital). The old exhibit's cursive (cursive_pick.py) for comparison.

| letter | fewest: pens, parts, worst | its linkages | most exact: pens, parts, error | its linkages | one linkage | old exhibit, sloppy / very good |
|---|---|---|---|---|---|---|
| a | 2, 8, 6.31% | the old exhibit's 8-bar, arm | 3, 9, 0.48% | Hoecken's slider x3 | 9.8% (four-bar), fails | 3 pens 16 bars / 5 pens 28 bars |
| b | 3, 7, 4.11% | Hoecken's slider x2, arm | 5, 17, 0.61% | Hoecken's slider x4, Watt I | 16.3% (four-bar), fails | 4 pens 16 bars / 8 pens 34 bars |
| c | 1, 3, 1.93% | four-bar | 3, 9, 0.27% | Hoecken's slider x2, four-bar | 1.6% (Watt I) | 1 pens 6 bars / 4 pens 16 bars |
| d | 2, 4, 5.69% | four-bar, arm | 5, 15, 0.48% | Hoecken's slider x5 | - | 3 pens 14 bars / 6 pens 32 bars |
| e | 1, 3, 1.58% | four-bar | 3, 9, 0.26% | Hoecken's slider x3 | 1.1% (Stephenson I) | 2 pens 10 bars / 3 pens 18 bars |
| f | 3, 9, 5.88% | Hoecken's slider x2, four-bar | 5, 15, 0.65% | Hoecken's slider x4, four-bar | 29.9% (four-bar), fails | 4 pens 16 bars / 9 pens 40 bars |
| g | 3, 7, 3.55% | Hoecken's slider x2, arm | 4, 12, 0.52% | Hoecken's slider x4 | - | 3 pens 14 bars / 8 pens 40 bars |
| h | 4, 12, 3.15% | Hoecken's slider x3, four-bar | 6, 20, 0.58% | Hoecken's slider x4, four-bar, Stephenson I | - | 3 pens 16 bars / 8 pens 36 bars |
| i | 2, 4, 5.47% | arm, four-bar | 3, 7, 0.62% | Hoecken's slider x2, arm | - | 3 pens 14 bars / 4 pens 18 bars |
| j | 3, 7, 3.35% | Hoecken's slider x2, arm | 6, 16, 0.62% | Hoecken's slider x4, arm, four-bar | - | 4 pens 16 bars / 8 pens 36 bars |
| k | 4, 10, 6.11% | four-bar x2, Hoecken's slider, arm | 6, 20, 0.85% | Hoecken's slider x3, four-bar x2, Watt I | - | 3 pens 18 bars / 9 pens 44 bars |
| l | 2, 6, 1.48% | four-bar, Hoecken's slider | 4, 12, 0.94% | Hoecken's slider x4 | 17.0% (the old exhibit's 6-bar), fails | 3 pens 12 bars / 4 pens 22 bars |
| m | 4, 10, 5.07% | Hoecken's slider x3, arm | 5, 15, 0.55% | Hoecken's slider x3, four-bar x2 | - | 4 pens 24 bars / 8 pens 36 bars |
| n | 3, 9, 1.14% | Hoecken's slider x3 | 4, 12, 0.55% | Hoecken's slider x2, four-bar x2 | - | 3 pens 20 bars / 5 pens 20 bars |
| o | 1, 5, 5.84% | Watt I | 3, 9, 0.52% | Hoecken's slider x2, four-bar | 5.8% (Watt I) | 2 pens 10 bars / 6 pens 26 bars |
| p | 3, 7, 2.78% | Hoecken's slider, arm, four-bar | 5, 15, 0.74% | Hoecken's slider x4, four-bar | - | 3 pens 14 bars / 5 pens 30 bars |
| q | 3, 7, 3.03% | arm, Hoecken's slider, four-bar | 6, 18, 0.57% | Hoecken's slider x5, four-bar | - | 3 pens 14 bars / 10 pens 40 bars |
| r | 2, 6, 4.06% | Watt's linkage, Hoecken's slider | 4, 12, 0.41% | Hoecken's slider x3, four-bar | 10.1% (Watt I), fails | 3 pens 12 bars / 4 pens 16 bars |
| s | 2, 6, 3.17% | Hoecken's slider, four-bar | 4, 12, 0.32% | Hoecken's slider x2, four-bar x2 | - | 2 pens 10 bars / 4 pens 18 bars |
| t | 3, 9, 2.66% | Watt's linkage x2, Hoecken's slider | 4, 12, 0.48% | Hoecken's slider x4 | - | 4 pens 16 bars / 5 pens 28 bars |
| u | 2, 4, 4.89% | four-bar, arm | 3, 9, 0.36% | Hoecken's slider x3 | - | 2 pens 14 bars / 6 pens 26 bars |
| v | 2, 4, 5.12% | four-bar, arm | 3, 9, 0.48% | Hoecken's slider x3 | - | 4 pens 16 bars / 5 pens 22 bars |
| w | 3, 5, 4.04% | arm x2, Hoecken's slider | 3, 9, 0.40% | Hoecken's slider x3 | - | 3 pens 16 bars / 5 pens 30 bars |
| x | 2, 8, 6.24% | Watt I, four-bar | 4, 12, 0.65% | Hoecken's slider x4 | - | 4 pens 18 bars / 7 pens 30 bars |
| y | 3, 9, 4.89% | Hoecken's slider x2, four-bar | 6, 18, 0.64% | Hoecken's slider x5, four-bar | - | 4 pens 20 bars / 10 pens 42 bars |
| z | 2, 4, 5.45% | arm, four-bar | 3, 11, 0.69% | Hoecken's slider x2, Stephenson I | 20.8% (four-bar), fails | 3 pens 14 bars / 5 pens 28 bars |
| **all** | **65 pens, 173 parts** | | **110 pens, 334 parts** | | | 80 pens 386 bars / 161 pens 756 bars |

Linkages at fewest, by family: hoecken 27, fourbar 17, arm 15, watt 3, sixbar 2, eightbar-old 1.

Linkages at most exact, by family: hoecken 87, fourbar 17, sixbar 4, arm 2.
