# Deciding to flee

Flee checks the room in a fixed order. It never fires while a trip is underway, and bandit mode turns off everything after the always-flee list.

```mermaid
flowchart TD
  E([Room changes or a creature arrives]) --> TR{Travelling?}
  TR -- yes --> NO([No flee])
  TR -- no --> MS{Profile flee message seen?}
  MS -- yes --> GO
  MS -- no --> HZ{Hazard in a flee kind?}
  HZ -- yes --> GO
  HZ -- no --> AL{Creature or player on<br/>the always-flee list?}
  AL -- yes --> GO
  AL -- no --> BM{Bandit mode?}
  BM -- yes --> NO
  BM -- no --> BO{Boon on the flee list?}
  BO -- yes --> GO
  BO -- no --> CR{More fightable creatures<br/>than the crowd limit?}
  CR -- yes --> GO
  CR -- no --> NO
  GO([Move to the next room])
```

- With lone targets only on, the crowd limit is 1 in a room just entered, until a fight starts there.
- An ambusher is not a flee reason: it becomes the target in the same room.

## In the code

- **flee.rb** Predicates.reason, wants_control?, tick

---

[All flows](README.md) · Previous: [Stunned or knocked down](03-stunned.md) · Next: [A group rest](05-group-rest.md)
