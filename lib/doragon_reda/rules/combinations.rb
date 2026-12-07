# frozen_string_literal: true

module DoragonReda
  module Rules
    # The authorised combinations of doubles and triples of a format, given as the
    # most triples allowed for each number of doubles: entry 0 is for no double,
    # entry 1 for one double, and so on. More doubles than entries are not
    # authorised.
    class Combinations
      attr_reader :max_triples_by_doubles

      def initialize(max_triples_by_doubles:)
        @max_triples_by_doubles = check(max_triples_by_doubles).dup.freeze
        freeze
      end

      def authorised?(doubles:, triples:)
        max_triples = max_triples_by_doubles[doubles]
        !max_triples.nil? && triples <= max_triples
      end

      private

      def check(table)
        raise RuleError, 'combinations: the table must not be empty' if table.empty?
        raise RuleError, "combinations: counts must not be negative, got #{table}" if table.any?(&:negative?)

        table
      end
    end
  end
end
