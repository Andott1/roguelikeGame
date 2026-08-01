---
type: decision-gate
status: unresolved
updated: 2026-08-01
tags:
  - open-question
  - discussion-required
---

# Open design questions

These questions are copied from Section 43 of the canonical GDD. They remain intentionally unanswered. Prototype values are test fixtures and must not be cited as decisions.

1. Is optional aim bias valuable, or does it create an expectation of full twin-stick control?
2. Is six Foci the right simultaneous maximum once formulas average five sockets?
3. Does dual-purpose Aether make collection satisfying or overly dominant?
4. Is the 40% uncollected conversion forgiving enough without eliminating routing?
5. Can temporary ice geometry support reliable navigation at horde density?
6. Should Overload behavior belong only to chassis, or can Runes replace it?
7. How much player reaction damage preserves consequence without recreating unfair-feeling self-deaths?
8. Do Catalyst Wells improve movement variety or distract from material play?
9. Is a full arena expansion at Surges 5 and 9 more legible than small topology changes every wave?
10. How many Masterwork clues should be explicit before discovery loses its pleasure?

## Prototype fixtures currently used

| Question | Fixture—not decision |
|---|---|
| Aim | Mouse/right-stick bias exists |
| Focus cap | Six |
| Aether | Pickup grants XP and currency |
| Uncollected conversion | 40%; Temper 3 caps it at 25% |
| Ice | Field slow and visible state; hard navigation geometry is not final |
| Overload | Chassis-labeled effect; Runes can listen with `On Overload` |
| Player reaction damage | 20%; Kest uses 45% |
| Catalyst Wells | Not implemented until discussion |
| Arena expansion | Rings expand after Surges 4 and 8 |
| Masterwork clues | Codex supports proof-based reveal, exact reveal pacing unfinished |

## Resolution protocol

When a question is discussed:

1. Record evidence and the selected answer in [[docs/DECISION_LOG]].
2. Update the GDD’s affected sections.
3. Replace the fixture in code.
4. Update [[docs/IMPLEMENTATION_MATRIX]].
5. Add verification criteria before marking it resolved.

