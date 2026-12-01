# Stunned or knocked down

What happens when a creature stuns you mid-attack. Hard roundtime still blocks everything; this is about who gets the next move once one is possible.

```mermaid
flowchart TD
  F[Engage sends fire] --> B[Shield bash:<br/>stunned, knocked down, roundtime]
  B --> Y[Engine interrupt:<br/>holder cannot act muckled]
  Y --> X[fire ends :interrupted]
  X --> N[Next tick: only Survival<br/>and Cleanse are asked]
  N --> C{Cleanse: a When stunned<br/>option on and usable?}
  C -- "Barkskin, Berserk, 1040,<br/>1635, a stunman choice" --> CA[Break the stun]
  C -- no --> WT[Wait it out]
  CA --> UP
  WT --> UP{Stun over.<br/>Standing?}
  UP -- no --> SV[Survival: Stand,<br/>3 tries, stand stance]
  UP -- yes --> EG[Back to Engage]
  SV --> EG
```

> Cleanse only acts on a stun when one of the "When stunned" options is ticked under Recovery & emergencies. With none on, the stun is waited out.

## In the code

- **runner.rb** yielding?
- **cleanse.rb** reason (:stun), stun_means?
- **survival.rb** Predicates.reason, Actions::Stand

---

[All flows](README.md) · Previous: [A solo hunt](02-solo-hunt.md) · Next: [Deciding to flee](04-flee.md)
