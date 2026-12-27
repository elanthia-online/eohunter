# frozen_string_literal: true

# ============================================================================
# loot (bigshot's need_to_loot?, loot, looting_watch, the final loot)
# ============================================================================

#
# bigshot loots after every command set (attack_break -> need_to_loot?
# 6578), before a rest for some reasons (should_rest? 7294) and before
# leaving a room when final_loot is on (bs_wander 7618). The loot itself
# (6620) is the loot script when the profile names one, else LOOT #id and
# LOOT ROOM per corpse, with the fried bookkeeping (boost, overkill) per
# corpse before it. The engine's Loot is a behavior at priority 30, above
# Maintain and Engage: a corpse in a room that is ours is looted before
# the next swing unless delay_loot says to keep fighting. Rules and
# bigshot line references in hunting-engine-plan.md, "Loot".
#
module EO::Engine
  # When to loot, and the looting: bigshot's need_to_loot?, loot and
  # looting_watch.
  module Loot
    # loot_script / delay_loot / loot_stance / final_loot
    # from the profile.
    Policy = Struct.new(:script, :delay, :stance, :final, :delay_seconds, keyword_init: true) do
      def initialize(script: nil, delay: false, stance: false, final: false, delay_seconds: 15) = super
    end

    # Rooms bigshot never loots in (need_to_loot? 6581).
    NO_LOOT_ROOMS = ['Duskruin Arena, Dueling Sands', 'The Belly of the Beast', 'Ooze, Innards', 'Temporal Rift'].freeze

    # The loot decision, pure: the world and the policies in, a reason out.
    module Predicates
      module_function

      # Dead creatures here that are not escorts.
      #
      # @bigshot need_to_loot?
      # @param room [World::Room]
      # @return [Array<#id>] the corpses
      def deaders(room)
        Array(room.creatures).select { |c| c.status.to_s == 'dead' && c.type.to_s !~ /escort/i }
      end

      # The room title names one of NO_LOOT_ROOMS.
      #
      # @param room [World::Room]
      # @return [Boolean]
      def no_loot_room?(room)
        title = room.title.to_s
        NO_LOOT_ROOMS.any? { |t| title.include?(t) }
      end

      # Whether Lich's item typing (gameobj-data) knows the object as
      # something: a gem, a box, a wand, junk. The "You also see" list
      # also holds scenery (a flickering torch, a dangling chain), which
      # has no type; LOOT ROOM answers "There is no loot." for those.
      # Coins are not in the data and are always loot.
      #
      # @param object [GameObj]
      # @return [Boolean]
      def lootable?(object)
        return true if object.noun.to_s == 'coins'

        !object.type.to_s.empty?
      end

      # The floor objects worth a LOOT ROOM, by lootable?.
      #
      # @param room [World::Room]
      # @return [Array<GameObj>]
      def floor_loot(room)
        Array(room.loot).select { |o| lootable?(o) }
      end

      # need_to_loot? minus the parts other behaviors own (a flee
      # or an ambusher outranks Loot; followers are M3):
      # - the claim, without the disk check
      # - not in an arena or an escape room
      # - a corpse here, or nothing left to fight and loot on the floor
      # - with delay_loot and something still to fight, only every
      #   delay_seconds unless this is the final loot
      #
      # @bigshot need_to_loot?
      # @param world [World]
      # @param targets_policy [Targets::Policy] for the fight check
      # @param policy [Loot::Policy]
      # @param final [Boolean] the floor counts
      # @param hurry [Boolean] no delay; the final loot before leaving, or
      #   a group order. final_loot alone is not one: it is final for the
      #   floor, and as the hurry too it looted every kill under delay_loot
      # @param last_at [Time, nil] when the delayed loot last ran
      # @param now [Time] the clock, for the delay
      # @param looted [Array<String>] corpse ids already looted here
      # @return [Symbol, nil] :corpses, :floor, or nil
      def reason(world, targets_policy, policy, final: false, hurry: final, last_at: nil, now: Time.now, looted: [])
        return nil unless world.claim_mine?
        return nil if no_loot_room?(world.room)

        corpses = deaders(world.room).reject { |c| looted.include?(c.id.to_s) }
        fighting = Targets.candidates(world.room.targets, targets_policy).any?
        if corpses.any?
          return nil if policy.delay && fighting && !hurry && last_at && now - last_at < policy.delay_seconds

          :corpses
        elsif !fighting && floor_loot(world.room).any? && final
          :floor
        end
      end
    end

    # eloot's looting run in our own thread: libeo's EO::Loot::Pass, built
    # from eloot's settings, in place of starting ;eloot. For a loot_script
    # of plain "eloot" (arguments mean the player wants the script, another
    # name is that script, and none is a plain LOOT, as bigshot does), a
    # libeo with EO::Loot.build, and eloot settings to read; otherwise nil,
    # and the script runs, or plain LOOT with no script named.
    module Library
      module_function

      # @param policy [Loot::Policy]
      # @return [EO::Loot::Pass, nil]
      def build(policy)
        return nil unless policy.script.to_s.strip == 'eloot'
        return nil unless defined?(::EO::Loot) && ::EO::Loot.respond_to?(:build) && defined?(::EO::Settings)

        settings = ::EO::Settings.load_profile('eloot')
        return nil if settings.nil?

        # libeo's debug lines are the trace's (loot_note), not the game window's
        say = lambda do |type:, text:|
          type.to_s == 'debug' ? Events.emit(:loot_note, text: text.to_s.strip) : ::Lich::Messaging.msg(type.to_s, text)
        end
        ::EO::Loot.build(settings, say: say,
                                   save: ->(*) { ::EO::Settings.save_profile('eloot', settings) })
      end
    end
  end

  module Actions
    # LOOT #id or LOOT ROOM, confirmed on the game's answer (bigshot sends
    # both bare, 6648).
    #
    # @bigshot loot
    class Loot < Base
      # Every line that answers a LOOT: found something, found nothing, a
      # bad referent, a roundtime, or already searched.
      ANSWERS = Regexp.union(
        /^You search|^You find|^You gather|^You rummage|^You discover/,
        /^There (?:is|was) nothing|^There is no loot\.|^Nothing to loot|nothing (?:of value|else) /i,
        /^What were you referring to\?|^I could not find what you were referring to\./,
        /^Roundtime/, /already been searched/i, /has nothing/i
      )

      # @param world [World]
      # @param target [#id, nil] the corpse; nil loots the room
      # @param timeout [Numeric] seconds to wait for the game's answer
      # @param opts [Hash] passed through to Base
      def initialize(world, target: nil, timeout: 3, **opts)
        super(world, **opts)
        @target = target
        @timeout = timeout
      end

      # Dead or muckled refuses the loot.
      #
      # @return [Symbol] :ok, or the gate that refused
      def preconditions
        return :dead if me.dead?
        return :muckled if me.muckled?

        :ok
      end

      # The text sent: "loot #id" for a corpse, else "loot room".
      #
      # @return [String]
      def command = @target ? "loot ##{@target.id}" : 'loot room'

      # Send the command and read for any ANSWERS line.
      #
      # @return [Actions::Result] the send_and_match result
      def perform = send_and_match(command, ANSWERS, timeout: @timeout)
    end
  end

  module Behaviors
    # One corpse, one script start, or one wait per tick.
    #
    # @bigshot need_to_loot?
    class Loot < Behavior
      # Attempts at one corpse that sent nothing before it is given up
      LOOT_ATTEMPTS = 3

      # When a corpse was last looted, for delay_loot.
      #
      # @return [Time, nil]
      attr_reader :last_at

      # @param policy [Loot::Policy]
      # @param targets_policy [Targets::Policy]
      # @param rest_policy [Rest::Policy] for the fried bookkeeping
      # @param counters [Rest::Counters]
      # @param scripts [#start, #running?, #kill, #paused?] default Lich's Script
      # @param stance [#call] (name) -> Boolean
      # @param wander_stance [String, nil] the stance to loot in once nothing is alive
      # @param group [Group::Leader, nil] the leader's: the looter choice and the wait for it
      # @param follower [Boolean] loots only when assigned by a loot order
      # @param clock [#now] the time source, injectable for specs
      # @param library [#call] (policy) -> a looting pass (EO::Loot::Pass)
      #   to run in place of the loot script, or nil for the script
      def initialize(policy:, targets_policy:, rest_policy: EO::Engine::Rest::Policy.new, counters: EO::Engine::Rest::Counters.new,
                     scripts: nil, stance: nil, wander_stance: nil, group: nil, follower: false, clock: Time,
                     library: EO::Engine::Loot::Library.method(:build))
        super()
        @policy = policy
        @targets_policy = targets_policy
        @rest_policy = rest_policy
        @counters = counters
        @scripts = scripts || EO::Engine::Behaviors::Rest::LichScripts
        @stance = stance || ->(name) { ::Lich::Gemstone::Stance.change(name) }
        @wander_stance = wander_stance
        @group = group
        @follower = follower
        @assigned = false
        @clock = clock
        @looted = []
        @attempts = Hash.new(0)
        @counted = []
        @floor_looted_signature = nil
        @entered_room = nil
        @last_at = nil
        @final = false
        @script_running = false
        @script_corpses = []
        @library = library
        @pass = nil
        @pass_running = false
        Events.on(:entered_room) { @looted.clear; @attempts.clear; @counted.clear }
      end

      # Above Maintain and Engage, below Survival and Flee.
      #
      # @return [Integer] 30
      def priority = 30

      # A loot script is a child sending on our behalf. Nothing stopped it
      # when another behavior took the tick, so Rest could walk to the
      # resting room and the engine could stop with the script still
      # LOOTing: Rest defers only 'encumbered.' while looting? (rest.rb 189)
      # and stop_hunting kills only hunting scripts (rest.rb 610). Reached
      # by the item-limit line the looting itself raises, and by bounty
      # mode's rest within two seconds of the last kill.
      #
      # The corpses stay unlooted: what took the tick was urgent (Survival,
      # Cleanse, Flee), and once it is done the script runs again for them.
      # Taking them as done lost the room's loot to every interruption.
      #
      # @param _world [World]
      # @return [void]
      def preempted!(_world) = stop_script!(done: false)

      # The engine stopping: same thing, no world to hand over.
      #
      # @return [void]
      def cancel! = stop_script!

      # Rest (before leaving for a rest reason that is not wounds) and
      # Wander (final_loot before leaving a room) ask for the final loot:
      # no delay, and the floor is looted too.
      #
      # @return [void]
      def final! = @final = true

      # The leader's loot order named us (tail 10165): loot this room.
      #
      # @bigshot tail
      # @return [void]
      def assign! = @assigned = true

      # What the follower reports (looting_inactive? 9261).
      #
      # @bigshot looting_inactive?
      # @return [Boolean] assigned, or the loot script still running
      def looting? = @assigned || @script_running

      # A loot script in flight, or the predicate's reason, minus a floor
      # already looted as it stands now; the group rules first.
      #
      # @param world [World]
      # @return [Boolean]
      def wants_control?(world)
        note_room(world)
        @floor_looted_signature = nil if EO::Engine::Loot::Predicates.floor_loot(world.room).empty?
        return true if @script_running
        # need_to_loot? 7821-7825: the leader only, and not while a
        # follower is still looting; a follower only when told to.
        return false if @follower && !@assigned
        return false if @group && !@group.solo? && !@group.looting_done?

        @reason = EO::Engine::Loot::Predicates.reason(world, @targets_policy, @policy, final: @final || @policy.final || @assigned, hurry: @final || @assigned,
                                                                                       last_at: @last_at, now: @clock.now, looted: @looted)
        @reason = nil if @reason == :floor && floor_signature(world) == @floor_looted_signature
        @assigned = false if @follower && @reason.nil?
        !@reason.nil?
      end

      # Watch a running script, else the stance drop, then one corpse:
      # handed to the group's looter, started as the loot script, or
      # LOOT #id then LOOT ROOM; with no corpse left, the floor.
      #
      # @param world [World]
      # @return [Actions::Result, nil] nil while the script runs or when there
      #   is nothing to do; else the loot's result, or success with
      #   :loot_assigned, :script_started or :script_finished
      def tick(world)
        return watch_script(world) if @script_running

        # loot_stance: drop to defensive with creatures still up
        # loot 7878: bigshot re-drops on every pass, with no latch. Ours
        # dropped once per room visit, and Engage re-sets the hunting stance
        # before every routine line (engage.rb 1027), so every corpse after
        # the first fight in a room was looted in the hunting stance with
        # creatures still up. Lich's Stance.change returns early when we are
        # already there, before any roundtime wait (stance.rb 121), so
        # asking each time costs nothing.
        if @policy.stance && Targets.fightable_count(world.room.targets, @targets_policy).positive?
          @stance.call('defensive')
        # The fight is over: the wander stance before the first corpse, not
        # the attack stance until the next room.
        elsif @wander_stance && Array(world.room.targets).none? { |t| t.status.to_s !~ /dead|gone/ }
          @stance.call(@wander_stance)
        end

        corpse = EO::Engine::Loot::Predicates.deaders(world.room).find { |c| !@looted.include?(c.id.to_s) }
        return loot_floor(world) if corpse.nil?

        # need_to_loot? 7845-7856: the looter; a follower gets the order
        # and this room's corpses are theirs.
        if @group && !@group.solo?
          looter = @group.looter(me_left: @rest_policy.encumbered_pct - world.me.encumbrance_pct.to_i)
          if looter != @group.name
            corpses = EO::Engine::Loot::Predicates.deaders(world.room)
            corpses.each { |c| @looted << c.id.to_s }
            @group.order(:prep_rest, room: world.room.id)
            @group.order(:loot, looter, room: world.room.id)
            account(world, corpses)
            Events.emit(:loot_assigned, looter: looter, room: world.room.id)
            return Actions::Result.new(status: :success, reason: :loot_assigned)
          end
        end

        account(world, scripted? ? EO::Engine::Loot::Predicates.deaders(world.room) : [corpse])
        @last_at = @clock.now
        if scripted?
          start_script(world)
        else
          result = Actions::Loot.new(world, target: corpse).call
          # The corpse is done once the game answered (found, nothing, a
          # bad referent), or after LOOT_ATTEMPTS attempts that reached
          # the game and were refused.
          #
          # A gate that sent nothing (:skipped - muckled, an interrupt)
          # costs no attempt. It is one engine tick, a quarter second, so
          # three of them under a single stun used to mark the corpse
          # looted and skip it for the rest of the visit, box and all;
          # bigshot's bs_put waits the stun out and loots afterwards.
          #
          # acted? is not an answer: a LOOT that timed out or was refused
          # by the ladder also went on the wire, and marking on it skipped
          # the retry the attempt counter is there for.
          id = corpse.id.to_s
          @attempts[id] += 1 unless result.skipped?
          @looted << id if terminal?(result) || @attempts[id] >= LOOT_ATTEMPTS
          loot_room(world) if result.success?
          result
        end
      end

      private

      # The game answered the LOOT (any ANSWERS line), or refused it for
      # good (an injury refusal); a timeout or a resend refusal is neither.
      def terminal?(result)
        result.success? || (result.failed? && result.reason == :injured)
      end

      # The kill accounting, once per corpse whatever becomes of the loot:
      # a corpse handed to a follower, looted by a script, or retried
      # after a refusal is still one kill. A follower's count is the
      # leader's follower_overkill order (add_event 2887), so its own loot
      # counts nothing; bigshot's follower counted both.
      def account(world, corpses)
        fresh = corpses.map { |c| c.id.to_s } - @counted
        return if fresh.empty?

        @counted.concat(fresh)
        return if @follower

        fresh.size.times { bookkeep(world) }
      end

      # use_lte_boost then add_overkill per corpse: the boost when
      # fried with boosts left, else one overkill when fried and spent.
      # The leader's kill counts for the followers too (add_overkill 9060).
      def bookkeep(world)
        @group.order(:follower_overkill, room: world.room.id) if @group && !@group.solo?
        boost = Actions::LteBoost.new(world, counters: @counters, policy: @rest_policy).call
        return if boost.success?

        if EO::Engine::Rest::Predicates.fried?(world.me, @rest_policy) && EO::Engine::Rest::Predicates.lte_boosts_spent?(@counters, @rest_policy)
          @counters.overkill += 1
          Events.emit(:overkill, count: @counters.overkill, max: @rest_policy.overkill_max)
        end
      end

      def loot_floor(world)
        @final = false
        @assigned = false
        return nil unless @reason == :floor

        @reason = nil
        return hand_off_floor(world) if handed_off_floor?(world)

        if scripted?
          start_script(world)
        else
          loot_room(world)
        end
      end

      # The leader's final loot goes to the group's final looter
      # (Leader#final_looter); a follower assigned the room loots it.
      def handed_off_floor?(world)
        return false if @follower || @group.nil? || @group.solo?

        @floor_looter = @group.final_looter(me_left: @rest_policy.encumbered_pct - world.me.encumbrance_pct.to_i)
        @floor_looter != @group.name
      end

      # The order out, the floor as it stands marked done here; the group
      # holds the room until the looter reports done (looting_done?).
      def hand_off_floor(world)
        @floor_looted_signature = floor_signature(world)
        @group.order(:prep_rest, room: world.room.id)
        @group.order(:loot, @floor_looter, room: world.room.id)
        Events.emit(:loot_assigned, looter: @floor_looter, room: world.room.id, final: true)
        Actions::Result.new(status: :success, reason: :loot_assigned)
      end

      def loot_room(world)
        result = Actions::Loot.new(world, target: nil).call
        @floor_looted_signature = floor_signature(world) if result.success?
        result
      end

      def floor_signature(world)
        items = EO::Engine::Loot::Predicates.floor_loot(world.room)
        return nil if items.empty?

        items.map do |item|
          %i[id name noun type].map { |field| item.respond_to?(field) ? item.public_send(field).to_s : '' }.join("\0")
        end.sort.freeze
      end

      # run_script: a running or paused copy is killed first; the
      # script loots the whole room, so every corpse here is its.
      def start_script(world)
        return start_pass(world) if pass

        name = @policy.script.to_s.split(/\s+/).first
        args = @policy.script.to_s.split(/\s+/, 2)[1]
        if @scripts.running?(name)
          @scripts.kill(name)
          20.times { break unless @scripts.running?(name); sleep 0.1 }
        end
        @script_corpses = EO::Engine::Loot::Predicates.deaders(world.room).map { |c| c.id.to_s }
        @scripts.start(name, args)
        @script_running = true
        Events.emit(:loot_script_started, script: name)
        Actions::Result.new(status: :success, reason: :script_started)
      end

      # looting_watch: wait for the script; a pause with a box in
      # hand means it could not store the box, which is a forced rest.
      # Kill a running loot script. With +done+ its corpses are taken as
      # looted, the way watch_script does when the script ends on its own;
      # without, they are left for the next run.
      #
      # @param done [Boolean]
      # @return [void]
      def stop_script!(done: true)
        return unless @script_running
        return stop_pass!(done: done) if @pass_running

        name = @policy.script.to_s.split(/\s+/).first
        @scripts.kill(name) if name && !name.empty?
        @script_running = false
        @looted.concat(@script_corpses) if done
        @script_corpses = []
      end

      def watch_script(world)
        return step_pass(world) if @pass_running

        name = @policy.script.to_s.split(/\s+/).first
        if @scripts.running?(name) && !@scripts.paused?(name)
          return nil
        end

        @script_running = false
        @looted.concat(@script_corpses)
        @script_corpses = []
        # What the script left on the floor is left on purpose; without the
        # signature a final loot started the script again every tick.
        @floor_looted_signature = floor_signature(world)
        if @scripts.paused?(name)
          @scripts.kill(name)
          box = [world.hands.right, world.hands.left].find { |h| h.type.to_s =~ /box/ }
          if box
            Events.emit(:loot_stuck, reason: 'Box in hand, couldn\'t store')
            return Actions::Result.new(status: :failed, reason: :box_in_hand)
          end
        end
        Actions::Result.new(status: :success, reason: :script_finished)
      end

      # A script or the looting pass loots the whole room; neither, and
      # each corpse gets a plain LOOT.
      def scripted? = @policy.script || !pass.nil?

      # The looting pass, built once (it reads what the character carries
      # from the game); false once there is none, or after one failed, and
      # the script runs from then on.
      def pass
        @pass = (@library&.call(@policy) || false) if @pass.nil?
        @pass || nil
      end

      # The pass loots the whole room, like the script: every corpse here
      # is its.
      def start_pass(world)
        @script_corpses = EO::Engine::Loot::Predicates.deaders(world.room).map { |c| c.id.to_s }
        guard_pass { @pass.start }
        return Actions::Result.new(status: :failed, reason: :loot_pass_error) unless @pass

        @script_running = true
        @pass_running = true
        Events.emit(:loot_script_started, script: 'eloot (libeo)')
        Actions::Result.new(status: :success, reason: :script_started)
      end

      # One step of the pass a tick, so Survival, Cleanse and Flee have
      # their turn between them. Something it could not put away is the
      # script's box in hand: a forced rest.
      def step_pass(world)
        result = guard_pass { @pass.step }
        return Actions::Result.new(status: :failed, reason: :loot_pass_error) unless @pass

        case result
        when :done
          end_pass(world)
          Actions::Result.new(status: :success, reason: :script_finished)
        when :no_room
          item = @pass.last
          end_pass(world)
          Events.emit(:loot_stuck, reason: "No room for #{item&.name || 'an item'}, couldn't store")
          Actions::Result.new(status: :failed, reason: :box_in_hand)
        else
          Actions::Result.new(status: :success, reason: result)
        end
      end

      def end_pass(world)
        guard_pass { @pass.finish }
        @script_running = false
        @pass_running = false
        @looted.concat(@script_corpses)
        @script_corpses = []
        @floor_looted_signature = floor_signature(world)
      end

      # Stopped part way: the hands given back, so what took the tick has
      # them free. Without +done+ the corpses are left for the next pass.
      def stop_pass!(done: true)
        guard_pass do
          @pass.finish
          @pass.restore_hands
        end
        @script_running = false
        @pass_running = false
        @looted.concat(@script_corpses) if done
        @script_corpses = []
      end

      # A pass that raised is given up for the hunt, the hands put back,
      # and the script loots from then on.
      def guard_pass
        yield
      rescue StandardError => e
        Events.emit(:loot_pass_error, error: "#{e.class}: #{e.message}", at: e.backtrace&.first)
        failed = @pass
        @pass = false
        @script_running = false
        @pass_running = false
        begin
          failed.restore_hands if failed
        rescue StandardError
          nil
        end
        nil
      end

      def note_room(world)
        id = world.room.id
        return if id == @entered_room

        @entered_room = id
        @looted.clear
        @attempts.clear
        @counted.clear
        @floor_looted_signature = nil
        @final = false
      end
    end
  end
end
