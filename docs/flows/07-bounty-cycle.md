# The bounty cycle

In `;eohunter bounties` mode a Bounty behavior sits above Rest and drives the guild errands. It hands control to a hunt when the task needs one, and takes it back when the hunt ends.

```mermaid
flowchart TD
  CK{Check the task} -->|"a type set to hand back"| RM[Remove it] --> CK
  CK -->|"none, cooldown running"| WC{Keep hunting on?}
  WC -- yes --> KH[Hunt the default profile<br/>until the cooldown ends] --> CK
  WC -- no --> WH[Wait at home] --> CK
  CK -->|"none"| GET[Get a task] --> CK
  CK -->|"hunt: cull, dangerous,<br/>skin, gem, bandit, rescue,<br/>an heirloom to loot"| SH[Choose a profile:<br/>letter whose names match,<br/>bandits profile, or default]
  SH --> HUNT[Hunt with the profile,<br/>narrowed to the creature]
  HUNT --> DONE{Task done?}
  DONE -- no --> HUNT
  DONE -- yes --> CLR[Clear the room and<br/>finish looting first] --> RH[Rest home, hunt ends]
  RH --> TW
  CK -->|"turn in"| FH{"fill_head on, mind under 95%,<br/>no hunt filled it?"}
  FH -- yes --> FHH["Hunt the default profile<br/>until the head is full"] --> TW
  FH -- no --> TW[Heal first if dying]
  TW --> BR["Planar and order brooch.<br/>Over the cap: one reducer,<br/>wait at home"] --> TI[Turn in]
  TI --> BA{"basic?"}
  BA -- yes --> BK
  BA -- no --> NX{Next bounty cooldown?}
  NX -- yes --> HM["Home: heal, sell"]
  NX -- no --> GN[Get the next task] --> HM
  HM --> BK[Bank] --> CK
  CK -->|"guard, forage, a spawned rescue,<br/>furrier, jeweler, herbalist"| ERR[That errand's own steps] --> CK
  CK -->|"failed"| FAIL[Report the failure] --> NX
```

- Skin and gem tasks go to the shop after the hunt (the selling script), then back to the check, rather than straight to the turn-in.
- `fill_head` hunts the default profile at a turn-in already in hand (held when the cycle started, or an herb task foraged), so the head is full for it.
- After a turn-in the reducer is owed, not spent: the rest at home absorbs at a full head, and the reducer is used when the next hunt starts or a turn-in is over the cap.
- `basic` skips the next task, the healing and the selling: turn in, then bank.
- `once_and_done` ends the cycle after banking; with `new_bounty_on_exit` the next task is taken first, waiting out the cooldown.
- A task type the engine does not run stops the script with `unsupported_bounty`.

## In the code

- **objective.rb** Behaviors::Bounty tick, check, fill_head, start_hunt, hunt_over, turn_in_wait, turn_in, reduce, next_task, home, bank, finish, town, wait_cooldown
- **objective.rb** Predicates.stage, HUNTED

---

[All flows](README.md) · Previous: [A member dies](06-member-death.md) · Next: [A bandit task](08-bandit-task.md)
