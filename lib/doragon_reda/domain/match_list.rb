# frozen_string_literal: true

module DoragonReda
  module Domain
    # The matches offered for one format, in bulletin order.
    #
    # Only full lists are accepted for now.
    class MatchList
      attr_reader :format, :matches

      def initialize(format:, matches:)
        @format = format
        @matches = matches.dup.freeze
        check_match_count
        check_positions
        freeze
      end

      private

      def check_match_count
        return if matches.size == format.match_count

        raise ValidationError, "#{format} needs #{format.match_count} matches, got #{matches.size}"
      end

      def check_positions
        positions = matches.map(&:position)
        return if positions == (1..matches.size).to_a

        raise ValidationError, "match positions must run from 1 to #{matches.size} in order, got #{positions}"
      end
    end
  end
end
