# A solo hunt

Rest owns the whole cycle around the fighting: getting out to the hunting room, noticing it is time to stop, getting home, resting, and going back. While it is in the hunting phase it steps aside and Loot, Engage and Wander do the work.

```mermaid
flowchart TD
  ST([;eohunter profile]) --> HP[Hunting prep:<br/>commands, then scripts]
  HP --> RO[Rally rooms]
  RO --> HS[Hunting scripts, signs]
  HS --> HR[Walk to the hunting room]
  HR --> HU[Hunting:<br/>Engage, Loot, Wander take turns]
  HU --> R{Rest reason?}
  R -- no --> HU
  R -- "fried, wounded, out of mana,<br/>encumbered, dread, poison..." --> FL{Final loot allowed?<br/>not wounded, or<br/>When someone is wounded<br/>allows it}
  FL -- yes --> FLL[Final loot] --> LV
  FL -- no --> LV[Leave: autosneak off,<br/>hunting scripts stopped,<br/>wander stance]
  LV --> FG{Fog set and wanted?}
  FG -- "1-5" --> FOG[Lich's Fog.return]
  FG -- "6 custom" --> CF[Custom return commands,<br/>one per tick]
  FG -- "0 walk" --> WP
  FOG --> WP[Return waypoints]
  CF --> WP
  WP --> RR[Resting room]
  RR --> RP[Resting prep:<br/>commands, then scripts]
  RP --> RS[Rest until ready to hunt,<br/>checked every rest interval]
  RS --> HP
```

- *When someone is wounded* decides the final loot of a wounded rest: **Loot first** (the default) loots when nothing hostile in the room can act; **Leave without looting** and **Leave at once** never do.
- Fog optional: with it on, only a wounded or encumbered rest fogs; the rest walk.
- An unreachable room on the way home sends Rest to a stuck phase that retries before giving up.

## In the code

- **rest.rb** tick, begin_rest, step_leave, step_fog, step_room, step_resting
- **rest.rb** Predicates.rest_reasons

---

[All flows](README.md) · Previous: [The engine tick](01-engine-tick.md) · Next: [Stunned or knocked down](03-stunned.md)
