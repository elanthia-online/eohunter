# A group rest

The leader runs the same Rest as a solo hunter. Followers report their own rest reasons, and the leader rests when any of them has one. On the way home the followers either follow the leader or make their own way.

```mermaid
flowchart TD
  RQ{Rest reason:<br/>leader's or a follower's report} --> WF[Wait until followers finish<br/>looting and roundtime]
  WF --> LV[Leave: order hunting_scripts_stop<br/>and prep_rest]
  LV --> IR{Independent return?}
  IR -- yes --> OR[Order leave_group, fog_return,<br/>go2_waypoints, go2_resting_room]
  OR --> DB[Disband, wait for the<br/>group to empty] --> FOG
  IR -- no --> FN[Order unhide, follow_now]
  FN --> FOG[Fog or walk home]
  FOG --> WP[Waypoints: gather everyone at each,<br/>unless someone is wounded]
  WP --> RR[Resting room, rest until<br/>everyone is ready]
```

- *When someone is wounded* set to **Leave at once** skips the wait for followers: the group goes as it is, the leader drags a member who cannot follow on a walk, and aid and pulls wait until the group is out.
- With *Regroup before the fog* on (and no independent return), the leader first walks once to a follower in another room and groups one who fell out of the group, then fogs; after a short wait the fog goes with whoever is grouped.
- At the resting room the followers are left alone while their resting scripts run; the leader calls the group back together once everyone's prep is done. *Leader services first* decides whether the leader's prep runs before theirs or alongside.
- A follower that stops answering is dropped from the wait with a "has stopped answering" notice.
- A follower that dies is not a rest reason; it goes to the member-death path below.

## In the code

- **rest.rb** step_wait_followers, step_leave, step_disband, gathering?, regrouping?, getting_out?, step_rest_gather
- **group.rb** Leader, rest_reasons, newly_dead

---

[All flows](README.md) · Previous: [Deciding to flee](04-flee.md) · Next: [A member dies](06-member-death.md)
