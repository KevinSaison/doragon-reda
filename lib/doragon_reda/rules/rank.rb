# frozen_string_literal: true

module DoragonReda
  module Rules
    # A paid rank: how many results must be right, its share of the prize pool
    # and the minimum gain per winning simple ticket.
    class Rank
      attr_reader :correct, :share_percent, :minimum_unit_gain

      def initialize(correct:, share_percent:, minimum_unit_gain:)
        @correct = correct
        check_correct
        @share_percent = check_share(share_percent)
        @minimum_unit_gain = check_gain(minimum_unit_gain)
        freeze
      end

      private

      def check_correct
        return if correct.positive?

        raise RuleError, "rank needs at least 1 correct result, got #{correct}"
      end

      def check_share(share_percent)
        return share_percent if (1..100).cover?(share_percent)

        raise RuleError, "rank #{correct}: share must be between 1 and 100 %, got #{share_percent}"
      end

      def check_gain(gain)
        return gain if gain.positive?

        raise RuleError, "rank #{correct}: minimum unit gain must be positive, got #{gain.to_s('F')}"
      end
    end
  end
end
