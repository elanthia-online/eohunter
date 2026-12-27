# A bandit task

A bandit task runs the profile named in ebounty's `bandits_profile`, then replaces the parts that depend on the task.

```mermaid
flowchart LR
  T([Bandit task]) --> P[Load the bandits profile]
  P --> A[Resolve the task's area,<br/>skipping bad rooms]
  A --> R1[Hunting room, rally point<br/>and boundaries from the area]
  P --> R2[Targets: bandit, brigand, robber,<br/>thug, thief, rogue, outlaw, mugger,<br/>marauder, highwayman]
  R2 --> R3[All on the quick routine:<br/>Quick commands, else routine a]
  P --> R4[Flee: only flee message,<br/>hazards, always-flee list]
  P --> R5[No target priority switching]
  R1 --> H[Hunt]
  R3 --> H
  R4 --> H
  R5 --> H
  H --> C{Task done and<br/>no bandit in the room?}
  C -- yes --> E([Rest, back to the cycle])
  C -- no --> H
```

With no bandits profile set, the default profile is hunted when `keep_hunting` is on; otherwise the script stops with `no_profile`. `kill_bandits` hunts nothing but the bandits.

Everything else comes from the profile as written: stances, signs, rest thresholds, the resting room and return method, loot, and recovery.

## In the code

- **objective.rb** Policy#profile_for, hunt_profile
- **eohunter.lic** build (bandit mode)
- **tracking.rb** BANDIT_NOUNS, bandit_targets

---

[All flows](README.md) · Previous: [The bounty cycle](07-bounty-cycle.md) · Next: [Looting a room](09-looting.md)
