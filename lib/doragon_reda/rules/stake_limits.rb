# frozen_string_literal: true

module DoragonReda
  module Rules
    # The maximum stakes of a format: for one multiple ticket and, when the
    # regulation sets one, for a whole play (the tickets validated together).
    class StakeLimits
      attr_reader :max_multiple_stake, :max_play_stake

      def initialize(max_multiple_stake:, max_play_stake:)
        @max_multiple_stake = check(max_multiple_stake, 'max_multiple_stake')
        @max_play_stake = max_play_stake && check(max_play_stake, 'max_play_stake')
        freeze
      end

      private

      def check(amount, name)
        return amount if amount.positive?

        raise RuleError, "stake limits: #{name} must be positive, got #{amount.to_s('F')}"
      end
    end
  end
end
