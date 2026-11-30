# frozen_string_literal: true

# Builds valid domain objects with made-up team names.
module DomainFactory
  Domain = DoragonReda::Domain

  def build_matches(count)
    (1..count).map do |position|
      Domain::Match.new(position:, home_team: "Home #{position}", away_team: "Away #{position}")
    end
  end

  def build_list(format = Domain::Format::LF7)
    Domain::MatchList.new(format:, matches: build_matches(format.match_count))
  end
end
