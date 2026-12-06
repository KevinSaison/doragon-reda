# frozen_string_literal: true

module DoragonReda
  module Rules
    # A minimum first-rank prize for lists that meet some conditions.
    #
    # A list qualifies with at least +min_matches+ matches of any of the
    # +competitions+, on one of the +days+. The conditions are only stored: they
    # are evaluated once lists carry competitions and closing days.
    class Guarantee
      DAYS = %w[monday tuesday wednesday thursday friday saturday sunday].freeze

      attr_reader :competitions, :min_matches, :days, :start_amount, :increment

      def initialize(competitions:, min_matches:, days:, start_amount:, increment:)
        @competitions = check_not_empty(competitions, 'competitions').dup.freeze
        @min_matches = check_min_matches(min_matches)
        @days = check_days(days)
        @start_amount = check_amount(start_amount, 'start_amount')
        @increment = check_amount(increment, 'increment')
        freeze
      end

      private

      def check_not_empty(values, name)
        return values unless values.empty?

        raise RuleError, "guarantee: #{name} must not be empty"
      end

      def check_min_matches(count)
        return count if count.positive?

        raise RuleError, "guarantee: min_matches must be positive, got #{count}"
      end

      def check_amount(amount, name)
        return amount if amount.positive?

        raise RuleError, "guarantee: #{name} must be positive, got #{amount.to_s('F')}"
      end

      def check_days(days)
        unknown = days - DAYS
        raise RuleError, "guarantee: unknown day #{unknown.first.inspect}" unless unknown.empty?

        check_not_empty(days, 'days').dup.freeze
      end
    end
  end
end
