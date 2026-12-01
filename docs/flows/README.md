# How eohunter works, in flowcharts

One chart per scenario, drawn from the code. Each page names the files and methods it comes from, so it can be checked when the code moves. The [architecture guide](../guides/architecture.md) describes the same pieces in prose.

| Flow | What it shows |
|---|---|
| [The engine tick](01-engine-tick.md) | Everything eohunter does happens in one loop. Each tick it asks the behaviors, highest priority first, whether they want control. The first one that says yes gets the tick and does one thing. Lower numbers win. |
| [A solo hunt](02-solo-hunt.md) | Rest owns the whole cycle around the fighting: getting out to the hunting room, noticing it is time to stop, getting home, resting, and going back. While it is in the hunting phase it steps aside and Loot, Engage and Wander do the work. |
| [Stunned or knocked down](03-stunned.md) | What happens when a creature stuns you mid-attack. Hard roundtime still blocks everything; this is about who gets the next move once one is possible. |
| [Deciding to flee](04-flee.md) | Flee checks the room in a fixed order. It never fires while a trip is underway, and bandit mode turns off everything after the always-flee list. |
| [A group rest](05-group-rest.md) | The leader runs the same Rest as a solo hunter. Followers report their own rest reasons, and the leader rests when any of them has one. On the way home the followers either follow the leader or make their own way. |
| [A member dies](06-member-death.md) | The leader learns of a death from the follower's report. The profile's *When a member dies* and *Bring the body by* settings decide what happens. |
| [The bounty cycle](07-bounty-cycle.md) | In `;eohunter bounties` mode a Bounty behavior sits above Rest and drives the guild errands. It hands control to a hunt when the task needs one, and takes it back when the hunt ends. |
| [A bandit task](08-bandit-task.md) | A bandit task runs the profile named in ebounty's `bandits_profile`, then replaces the parts that depend on the task. |
| [Looting a room](09-looting.md) | With eloot as the loot script, or none set, eohunter runs libeo's looting pass on your eloot settings in its own process, one step per tick, so a fight can still interrupt it. |
