# frozen_string_literal: true

module DoragonReda
  module Rules
    # The ranks and guarantees of one format.
    #
    # Ranks run from the full list downwards, one correct result less each time,
    # and their shares add up to 100 %.
    class FormatRules
      attr_reader :format, :ranks, :guarantees

      def initialize(format:, ranks:, guarantees:)
        @format = format
        @ranks = ranks.dup.freeze
        @guarantees = guarantees.dup.freeze
        check_ranks
        check_shares
        freeze
      end

      private

      def check_ranks
        expected = Array.new(ranks.size) { |index| format.match_count - index }
        actual = ranks.map(&:correct)
        return if !ranks.empty? && actual == expected

        raise RuleError, "#{format}: ranks must run from #{format.match_count} down by one, got #{actual}"
      end

      def check_shares
        total = ranks.sum(&:share_percent)
        return if total == 100

        raise RuleError, "#{format}: rank shares must total 100 %, got #{total} %"
      end
    end
  end
end
