# A member dies

The leader learns of a death from the follower's report. The profile's *When a member dies* and *Bring the body by* settings decide what happens.

```mermaid
flowchart TD
  D([Follower's report says dead]) --> A{When a member dies}
  A -- stop --> STOP([Stop the hunt where we are])
  A -- continue --> CONT([Keep hunting])
  A -- leave --> REST[Rest as usual,<br/>body left behind]
  A -- bring --> FO{Bring by fog only,<br/>and no fog set?}
  FO -- yes --> REST
  FO -- no --> BACK[Go back to the room they died in]
  BACK --> GRP[GROUP them.<br/>A failed GROUP does not stop a drag]
  GRP --> WAY{Next way in the order}
  WAY -- fog --> FR{Fog known and<br/>affordable now?<br/>Custom always is}
  FR -- yes --> FOG[Fog home, body in the group] --> HOME
  FR -- no --> WAY
  WAY -- drag --> DR[Empty both hands,<br/>DRAG name, walk home]
  DR --> BG{Doesn't budge?}
  BG -- yes --> STP[DRAG STOP, hands back] --> WAY
  BG -- no --> ARR[Resting room: DRAG STOP,<br/>hands back] --> HOME
  WAY -- none left --> LEFT[Leave the body,<br/>go home as usual] --> HOME
  HOME([Rest])
```

*Orders: fog then drag (default), drag then fog, fog only, drag only.*

- The default for *When a member dies* is leave.
- A return for a death finishes the room and gives it a final loot first when nobody living is wounded; with someone wounded it goes at once.
- A body in a room with no way to it is left, and the group goes home.

## In the code

- **eohunter.lic** member_died
- **rest.rb** collect_body!, step_collect, next_way, start_drag, step_drag

---

[All flows](README.md) · Previous: [A group rest](05-group-rest.md) · Next: [The bounty cycle](07-bounty-cycle.md)
