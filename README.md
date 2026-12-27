# eohunter

A hunting script for Gemstone IV on Lich 5, built as an engine of small
behaviors rather than one long loop. It reads bigshot profiles unchanged,
so an existing profile runs here without edits, and it folds ecleanse in
as one of its behaviors.

## Installing

eohunter needs Lich 5.28.0 or later and libeo 0.65.18, the e-scripts' shared
library. Add both once:

```
;lich5-update --add-gem=elanthia-online/libeo
;lich5-update --add-gem=elanthia-online/eohunter
```

Lich installs the latest release of each, and a newer one when you log in
after it comes out. `;lich5-update --gems` lists what is installed;
`;lich5-update --update-gem=elanthia-online/eohunter` updates now, and
`;lich5-update --remove-gem=elanthia-online/eohunter` stops following it.

Without `;lich5-update`, or to install into a Lich it does not manage,
eohunter installs as a Ruby gem that copies the scripts into Lich. Download
`eohunter-<version>.gem` from the latest
[GitHub release](https://github.com/elanthia-online/eohunter/releases),
then, from the folder it is in:

```
gem install ./eohunter-<version>.gem
eohunter install
```

`eohunter install` finds Lich (from `--lich-dir <path>`, else `LICH_DIR`,
else the usual places) and copies `eohunter.lic`, its `eohunter/` parts and
the coordination library into Lich's `scripts/`. Any Ruby works for this,
not only Lich's own. To upgrade, download the newer `.gem`, `gem install`
it and run `eohunter install` again: files a newer version dropped are removed.
`eohunter doctor` shows the Lich it found, its version, and what is
installed; `eohunter uninstall` removes exactly what install put there.
Profiles and settings under `data/` are never touched.

## Running it

```
;eohunter                              hunt with the Default hunt, ticked on the Hunts page of ;eohunter setup
;eohunter <profile>                    hunt with the hunt ;eohunter setup saved, else bigshot_profiles/<profile>.yaml
;eohunter <profile> dry                load the profile, report the policies, do not run
;eohunter <profile> bandits            hunt bandits (also on in bounty mode when the bounty says so)
;eohunter <profile> track <creature>   Rangers: TRACK toward the creature before each step
;eohunter <profile> head <count>       lead a group: wait for <count> followers, then hunt
;eohunter <profile> head <name> ...    lead a group of these characters
;eohunter <profile> head <count> lan   ...and serve the rally hub to followers on other machines
;eohunter <profile> tail [uri]         follow a leader (the rally whisper names the uri)
;eohunter bounty [<creature>] [head|tail]   ebounty's hunt child, in place of "bigshot bounty"
;eohunter setup                        open the hunt editor
;eohunter reload                       drop what is loaded, so the next run reads the files fresh
;eohunter <profile> debug[=<cat>,..]   hunt with the debug trace on (every category, or these)
;eohunter debug [<words>]              the debug trace while a hunt runs: on, off, all, <category> [on|off],
                                       tick, file, feed, help
```

eohunter needs Lich 5.28.0 or later, which carries the WebUI that the hunt
editor and libeo's setup windows run in. It also consumes nine lich-5 pull
requests (#1578 Stance, #1579 Stash, #1580 Mana.pulse, #1581 Bank, #1583 the
PSM readers, #1584 Fog, #1585 the spell refresh, #1586 Combat::Messages,
#1587 bounded fput), first released in 5.22.0. On a Lich older than 5.22.0
the script refuses to start and says to update; on 5.22.0 to 5.27.x the
hunt runs, but `;eohunter setup` says the editor needs a newer Lich.

`;eohunter setup` opens a hunt editor in Lich's WebUI. Open a saved hunt,
import a Bigshot profile as an unsaved copy, or start a new one; pick the
creatures and where to hunt them; change the rest, recovery, combat and
gear settings page by page; Validate against the installed engine; and
Save it as an eohunter hunt under `data/<game>/<char>/eohunter/profiles/`.
A saved hunt wins over a Bigshot profile of the same name, and it never
writes to a Bigshot profile.
Cleanse takes its settings from the hunt's `recovery` mapping, on the
Recovery page of `;eohunter setup`, where Import from ecleanse copies
ecleanse's settings in once; hunting never reads `ecleanse.yaml`. A
profile's `troubadours_rally`, `signs` entries such as
`650 panther evoke`, and `quick_commands` (used by bandit mode) all work
as they do in bigshot.

Bandit mode narrows the target list to the bandit nouns on the quick
routine (list a when there are no quick commands), never switches
target, and does not flee past `always_flee_from`. It is also switched on
by a bounty that says "suppress bandit activity"; bounty completion is
still ebounty's job, which runs alongside.

Group hunting is bigshot's head and tail. The leader groups everyone in
the game, runs `head` with the follower count or their names, and
whispers a rally address to the group; each follower runs `tail` and
joins. The leader's profile decides the rooms, the looter (`ma_looter`,
`never_loot`, `random_loot`), `quiet_followers`, `independent_travel`,
`independent_return`, `group_deader`, and `group_fried_trigger`; each follower's own profile
decides its routines, prep commands and scripts. A follower that stops
answering is reported and no longer waited for; a follower whose leader
stops answering stops. Before each between-room move, the leader orders
followers to stand down and waits for every live follower to leave
roundtime and acknowledge readiness. A split follower continuously
refreshes the leader's room, travels back, and rejoins automatically.
`group_fried_trigger` defaults to `any`, so any live member reaching
their own configured `fried` threshold brings the group home. Set it to
`all` to wait for every live member, or give one or more names such as
`Skooshii` or `Skooshii, Calvix`. Named matching is case-insensitive.
Non-mind rest reasons still return immediately regardless of this setting.

The `deader` setting pauses the script for dead players during the hunting phase,
as bigshot does; `;unpause eohunter` goes on, and it pauses again while the player
is still dead. Unrelated
corpses do not stop preparation, travel to/from the hunt, or resting; this lets
a hunter depart from a town square where players are being raised. The separate
`group_deader` setting still pauses the leader for a dead group member during
those phases.

## LAB-controlled trial campaigns

EO Hunter has an opt-in native controller for
[Lich Agent Bridge](https://github.com/elanthia-online/lich-agent-bridge). It is
not a second combat engine and it is not enabled by ordinary `;eohunter`
commands. LAB admits an exact, time-bounded launch from a player-reviewed safe
refuge; EO Hunter continues to own travel, target selection, combat, looting,
equipment handling, and return through its existing behaviors.

A campaign selects one existing profile routine per creature—for example,
`a-b-c` tries routine `a` on the first selected creature, `b` on the next, and
`c` on the third. The native runtime records creature/action/resource evidence
at game speed and returns before LAB or its model interprets the results. It
admits at most five creatures, 12 routine actions and 45 seconds per creature.
Target loss or a limit ends the experiment and starts safe return; successful
completion performs the profile's native final loot pass first.

Controlled profiles must have an exact resting room, a hunting room and
boundaries, and must use native commands/looting. Profile child scripts,
logout-on-death, and depart-on-death are refused. Terminal success requires the
same session, survival, a stable monster-free refuge, original hand identities,
and exact owner/child cleanup. Loss of action authority fails closed and sends
no more commands, including return travel.

LAB's public controller registry remains empty. Real character profiles and the
allowed trial sequences are private player configuration; see LAB's synthetic
controller example for registration and operation commands. Direct callers
should not construct the private supervisor flags.

Creature evidence comes from Lich's existing CreatureInstance records; unknown
records remain unknown. Reported resource changes are observed deltas, which may
include regeneration or outside effects, rather than guaranteed spell costs.
Refuge verification checks visible and hidden creatures, stable room identity,
survival, equipment, and owned-child release. A watchdog stop attempts the
existing Rest return under the remaining lease; loss of authority cannot do so.

The controller requires Lich's execution guards and exact child lifecycle in
addition to the normal Hunter dependencies. The rebased implementation is
verified offline; renewed live acceptance against this combination is pending.

## The coordination library

The coordination library is part of libeo (`EO::Coordination`, in
`scripts/eo/coordination/`), installed with libeo. It lets independent Lich sessions on
one machine share read-only snapshots of each character's state and send
each other acknowledged requests, without moving them into one Ruby
process. Loading it starts nothing; the script using it owns every session
and decides what to do with what it hears. eohunter uses it only for
[strict group movement](docs/guides/strict-group-movement.md) and the
safe-room hold.

It lives in libeo so another multi-character script can use it without
eohunter, under libeo's one version gate (`EO.require`). An eohunter
upgrade removes the `libeocoordination.lic` older versions installed. See
libeo's [coordination guide](https://github.com/elanthia-online/libeo/blob/main/docs/coordination-library.md).

## How it works

Each tick, about four times a second, the engine asks every behavior in
priority order whether it wants control, and the most urgent one gets to
run one action. An action is a game command with its preconditions, its
roundtime wait, its send through bigshot's refusal ladder, and its
confirmation on the game's answer, returning a result the caller must
handle. Nothing sends a command and hopes.

Combat routines may use `allycast SPELL NAME` to cast a support spell
on a named player who is both present and in the character's current
game group. A missing ally skips the line without sending a command or
counting as a failed action. Add `(afterattack)` when the spell should
run once initially and then re-arm only after that named ally makes an
observed attack; each allycast line has an independent latch.

| Priority | Behavior | From bigshot / ecleanse |
|---|---|---|
| 0 | Survival | dead, escape rooms, stand, pull, dead players and dead group members |
| 5 | Cleanse | all of ecleanse: afflictions, hazards, disarm recovery, hive traps; Troubadour's Rally for us and the group |
| 10 | Flee | `should_flee?` and the ambusher, one step out per tick |
| 15 | Muster | the leader's holds between fights: a stunned member, a missing follower |
| 20 | Rest / Orders | `ready_to_rest?` with the group's reasons, the final loot, the rest cycle with every follower wait, `ready_to_hunt?`; a follower runs the leader's orders instead |
| 30 | Loot | `need_to_loot?`, the looter, the loot script, the fried bookkeeping |
| 35 | Loadout | restore optional profile-defined hunting hands through Lich::Stash after temporary hand users finish |
| 40 | Maintain | signs including Assume Aspect, bless, wrack |
| 50 | Engage / Assist | the routine language, one line per tick, every command check; a follower takes the leader's target first |
| 60 | Wander / Follow | the hunting area, the claim, hidden creatures, Ranger tracking, one step per tick; a follower goes back to the leader and joins |

Control changes hands between ticks, and a behavior that loses it has
its trip suspended: the go2 script is killed and started again from
wherever we are when the behavior gets control back, so Flee or Cleanse
never issue commands while go2 is still walking.

The parts live in `scripts/eohunter/`, one file each, loaded in order by
`engine.rb`:

- `events.rb`, `world.rb`, `behavior.rb`, `runner.rb`: the control model.
  An event bus, a read-only facade over Lich's game state, the behavior
  contract, the tick loop with its watchdog.
- `loadout.rb`: the optional between-fight right/left-hand policy. It
  compares live state without sending, then delegates one complete
  reconciliation to Lich's Stash API.
- `actions.rb`, `combat.rb`, `maneuvers.rb`, `routines.rb`: the actions.
  fput's bounded ladder and the three confirmation shapes; attack and cast;
  maneuvers on Lich's PSM readers and mstrike; the rest of bigshot's
  routine vocabulary.
- `targets.rb`, `flee.rb`, `rest.rb`, `loot.rb`, `maintain.rb`,
  `survival.rb`, `engage.rb`, `wander.rb`, `cleanse.rb`: the behaviors,
  each with its policy and its predicates.
- `tracking.rb`: bandit mode and Ranger tracking, the policy and the
  three actions Wander uses.
- `group.rb`: the group. A Hub the leader serves over DRb, the leader's
  view of it, the follower's bounded link, and the follower's three
  behaviors (Orders, Assist, Follow) plus the leader's Muster.
- `watch.rb`: the subscription to Lich's parser seam (Combat::Messages,
  the UCS facts, the attack events), each fact renamed onto the bus the
  way the behaviors hear it; a hook only for the profile's own flee text.
- `travel.rb`: the go2 script supervised a tick at a time, with one
  trip owning go2 and suspension on preemption.
- `profile.rb`: a bigshot profile YAML into the behaviors' policies.
- `controller.rb`: exact-session LAB supervision, bounded profile-routine
  trials, structured evidence, and verified refuge/equipment handoff.

Every rule was read from bigshot 5.16 and ecleanse 2.3.6 with the line
references written into `docs/hunting-engine-plan.md`, one section per
step of the build. When the engine and bigshot disagree, that document
says which line of bigshot the engine is following and why.

## Tests

The engine loads outside Lich, so the specs run without a game:

```
bundle install
bundle exec rspec
bundle exec rubocop
```

Each spec fakes the world with plain structs and stubs the send seams, so
a test says what the game answered and checks what the engine sent.

Bounties are ebounty's. It stays the driver for every bounty type and
runs eohunter as the hunt child where it ran bigshot: `;eohunter bounty`
reads the profile ebounty loaded, evaluates ebounty's completion rule,
rests when it says done, and exits at the resting room for ebounty to
carry on. In a group the leader's child ends the hunt when every member
is done, or at once when one stops answering.

## API documentation

The engine's YARD docs are published from `main` to
https://elanthia-online.github.io/eohunter/ by the `docs` workflow. To build them
locally:

```
bundle exec rake doc          # writes doc/, open doc/index.html
bundle exec rake doc:stats    # coverage, listing what is undocumented
```

`.yardopts` names the sources: the script, the engine parts, the
coordination library, the guides below and the three documents under `docs/` as
extra pages. `doc/` and `.yardoc/` are not committed. A `@bigshot` tag
on a method or class names the bigshot rule it came from, with the
line reference.

## Guides

- [Getting started](docs/guides/getting-started.md): install, the dry run, the modes, how it stops
- [Profiles](docs/guides/profiles.md): every bigshot profile key the engine honours, its type, default and reader
- [Combat buff policy](docs/guides/combat-buffs.md): opt-in native restoration, safe recovery, and verified departure requirements
- [The routine language](docs/guides/routines.md): the words, the spell syntax, the maneuvers, every modifier
- [Architecture](docs/guides/architecture.md): the pieces, the tick, actions, World, events, travel, groups, the watchdogs
- [Flowcharts](docs/flows/README.md): one chart per scenario - the tick, a hunt, stuns, fleeing, group rests, deaths, bounties, bandits, looting
- [Extending the engine](docs/guides/extending.md): adding an action, a routine word, a behavior, a World reader
- [Troubleshooting](docs/guides/troubleshooting.md): the lines, the stops, common causes, what to report
- [Contributing](docs/guides/contributing.md): the flow, the conventions, review
- [Core dependencies](docs/guides/core-dependencies.md): what the engine uses from Lich, and the lich-5 PRs it came from
- [Strict group movement](docs/guides/strict-group-movement.md): the opt-in group movement over the coordination library
- [The coordination library](https://github.com/elanthia-online/libeo/blob/main/docs/coordination-library.md): `EO::Coordination` in libeo, its pieces and how a script uses it

## Building the gem

`bundle exec rake gem` builds `dist/eohunter-<version>.gem` from
`eohunter.gemspec`: the installer (`lib/eohunter/install.rb`,
`exe/eohunter`) and the `scripts/` it copies. The version is
`EO::Engine::VERSION`, and the Lich it requires is the `required:` line
of `eohunter.lic`'s header. A release tag attaches the gem to the
GitHub release; it is not published to rubygems.org.

## What is not there yet

ebounty's side of the above: the setting to run eohunter instead of
bigshot, and group bounties with follower town phases. A routine word
outside the table is sent bare, as bigshot sends it.

## In-game runs so far

Solo on a Ranger profile, 2026-09-10: the routine language, hides and
fires, coup de grace with its health and Empowered gates, Assume Aspect
from the signs box, rests to the resting room and back, and the go2
supervision.

Group hunting, head and tail, has since been run live and works. Bandit
mode and Ranger tracking have not had a live run yet.
