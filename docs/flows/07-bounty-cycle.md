# The bounty cycle

In `;eohunter bounties` mode a Bounty behavior sits above Rest and drives the guild errands. It hands control to a hunt when the task needs one, and takes it back when the hunt ends.

```mermaid
flowchart TD
  CK{Check the task} -->|"a type set to hand back"| RM[Remove it] --> CK
  CK -->|"none, cooldown running"| WC{Keep hunting on?}
  WC -- yes --> KH[Hunt the default profile<br/>until the cooldown ends] --> CK
  WC -- no --> WH[Wait at home] --> CK
  CK -->|"none"| GET[Get a task] --> CK
  CK -->|"hunt: cull, dangerous,<br/>skin, gem, bandit"| SH[Choose a profile:<br/>letter whose names match,<br/>bandits profile, or default]
  SH --> HUNT[Hunt with the profile,<br/>narrowed to the creature]
  HUNT --> DONE{Task done?}
  DONE -- no --> HUNT
  DONE -- yes --> CLR[Clear the room and<br/>finish looting first] --> RH[Rest home, hunt ends]
  RH --> TW
  CK -->|"turn in"| TW[Heal first if dying] --> TI[Turn in, reduce if over the cap]
  TI --> NX{Next bounty cooldown?}
  NX -- yes --> HM[Home: heal, sell, bank] --> CK
  NX -- no --> GET
  CK -->|"guard, forage, rescue,<br/>furrier, jeweler, herbalist"| ERR[That errand's own steps] --> CK
  CK -->|"failed"| FAIL[Report the failure] --> NX
```

- Skin and gem tasks go to the shop after the hunt rather than straight to the turn-in.
- Once and done ends the cycle after banking.

## In the code

- **objective.rb** Behaviors::Bounty tick, check, start_hunt, hunt_over, turn_in_wait, town, wait_cooldown

---

[All flows](README.md) · Previous: [A member dies](06-member-death.md) · Next: [A bandit task](08-bandit-task.md)
