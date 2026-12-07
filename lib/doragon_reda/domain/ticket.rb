# frozen_string_literal: true

module DoragonReda
  module Domain
    # Picks for every match of a list.
    #
    # A ticket is simple when each match has one outcome, and multiple when at
    # least one match has two (double) or three (triple). Which multiple tickets
    # may actually be played is decided by the rules, not here.
    class Ticket
      # +picks+ holds one array of outcomes per match, in the order of the list.
      # Outcomes are stored in ticket order: 1, N, 2.
      attr_reader :list, :picks

      def initialize(list:, picks:)
        check_pick_count(list, picks)
        @list = list
        @picks = picks.map.with_index(1) { |pick, position| normalise(pick, position) }.freeze
        freeze
      end

      def simple?
        picks.all?(&:one?)
      end

      def multiple?
        !simple?
      end

      # Number of matches with two outcomes.
      def double_count
        picks.count { |pick| pick.size == 2 }
      end

      # Number of matches with three outcomes.
      def triple_count
        picks.count { |pick| pick.size == 3 }
      end

      # Number of simple tickets covered by this ticket.
      def combination_count
        picks.reduce(1) { |count, pick| count * pick.size }
      end

      private

      def check_pick_count(list, picks)
        expected = list.matches.size
        return if picks.size == expected

        raise ValidationError, "ticket needs picks for #{expected} matches, got #{picks.size}"
      end

      def normalise(pick, position)
        raise ValidationError, "match #{position}: pick is empty" if pick.empty?

        unknown = pick - Outcome::ALL
        raise ValidationError, "match #{position}: unknown outcome #{unknown.first.inspect}" unless unknown.empty?
        raise ValidationError, "match #{position}: outcome picked twice" if pick.uniq.size < pick.size

        Outcome::ALL.select { |outcome| pick.include?(outcome) }.freeze
      end
    end
  end
end
