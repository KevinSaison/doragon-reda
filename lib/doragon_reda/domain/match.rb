# frozen_string_literal: true

module DoragonReda
  module Domain
    # A match at a given position (starting at 1) on a list.
    class Match
      attr_reader :position, :home_team, :away_team

      def initialize(position:, home_team:, away_team:)
        raise ValidationError, "position must be 1 or more, got #{position}" unless position.positive?

        @position = position
        @home_team = team_name(home_team, 'home')
        @away_team = team_name(away_team, 'away')
        freeze
      end

      private

      def team_name(name, side)
        stripped = name.strip
        raise ValidationError, "match #{position}: #{side} team name is blank" if stripped.empty?

        stripped.freeze
      end
    end
  end
end
