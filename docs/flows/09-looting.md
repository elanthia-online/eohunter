# Looting a room

With eloot as the loot script (`loot_script eloot`), eohunter runs libeo's looting pass on your eloot settings in its own process, one step per tick, so a fight can still interrupt it.

```mermaid
flowchart TD
  K([Something died]) --> SK[Skin, if skinning is on:<br/>draw the knife, skin, sheathe]
  SK --> SE[Search each corpse]
  SE --> FL[Loot the floor]
  FL --> BX{A box?}
  BX -- no --> ST[Store by the STOW list]
  BX -- yes --> RT[Box route: disks first,<br/>then the bags in order]
  RT --> FIT{Won't fit anywhere?}
  FIT -- yes --> MV[Move a box aside once<br/>to make room, try again]
  FIT -- no --> OK
  MV --> NR{Still no room?}
  NR -- yes --> STUCK[loot_stuck: no room,<br/>box left in hand]
  NR -- no --> OK
  ST --> OK[Stored: out of hand, or the<br/>game said You put]
  OK --> DN([Pass done, back to the fight])
```

- An error inside the pass turns it off for the rest of the hunt and restores your hands.
- Any loot script other than eloot runs as an ordinary script and is watched until it ends, and so does eloot given arguments.
- With no loot script set, each corpse gets a plain LOOT, whether or not eloot settings are saved, as in bigshot. With `eloot` set but no eloot settings saved, the script is run.

## In the code

- **loot.rb** Library.build, start_pass, step_pass, guard_pass
- **libeo** eo/loot/pass.rb, eo/loot/pickup.rb, eo/inventory/hands.rb store

---

[All flows](README.md) · Previous: [A bandit task](08-bandit-task.md)
