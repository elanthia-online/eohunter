# The engine tick

Everything eohunter does happens in one loop. Each tick it asks the behaviors, highest priority first, whether they want control. The first one that says yes gets the tick and does one thing. Lower numbers win.

| Priority | Behavior | Wants control for | Runs while muckled |
|---:|---|---|---|
| 0 | Survival | dead, trapped, a deader, prone, a player to pull | yes |
| 5 | Cleanse | aid, poison, disease, stun, webs, hazards | yes |
| 10 | Flee | flee message, hazard, always-flee, boons, crowd |  |
| 15 | Muster | leader: gather the group (45 with strict movement) |  |
| 18 | Bounty | the bounty cycle, in bounties mode |  |
| 20 | Rest | a rest reason, and the whole trip home and back |  |
| 30 | Loot | skin, search, loot, the boxes |  |
| 35 | Loadout | the hunting gear for this room |  |
| 40 | Maintain | spells and buffs kept up |  |
| 50 | Engage | pick a target, run its routine |  |
| 60 | Wander | the next room in the area (Follow, for a follower) |  |

Muckled means stunned, webbed or bound.

```mermaid
flowchart TD
  T([Tick]) --> P{Engine paused?}
  P -- yes --> S([Sleep, next tick])
  P -- no --> M{Muckled?<br/>stunned, webbed, bound}
  M -- yes --> MO[Ask only Survival and Cleanse]
  M -- no --> ALL[Ask every behavior,<br/>priority order]
  MO --> W{First one that<br/>wants control}
  ALL --> W
  W -- none --> I[Idle] --> S
  W -- found --> H{Same holder<br/>as last tick?}
  H -- no --> PR[Tell the old holder it was preempted:<br/>trips pause, final loot stops] --> A
  H -- yes --> A[Holder takes one action]
  A --> Y{Stun lands while<br/>the action waits?}
  Y -- yes --> YI[Action ends :interrupted] --> WD
  Y -- no --> WD[Watchdogs: repeated failures,<br/>commands per window]
  WD --> S
```

- A watchdog trip stops the hunt. With *Go home on a watchdog trip* on and creatures in the room, it starts the return to rest instead; a trip on the way out, or with the room clear, still stops.

## In the code

- **runner.rb** tick, choose, hand_off, yielding?, on_trip
- **eohunter.lic** Base.interrupt
- **behavior.rb** runs_muckled?

---

[All flows](README.md) · Next: [A solo hunt](02-solo-hunt.md)
