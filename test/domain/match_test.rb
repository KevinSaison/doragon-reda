# frozen_string_literal: true

require 'test_helper'

class MatchTest < Minitest::Test
  Match = DoragonReda::Domain::Match
  ValidationError = DoragonReda::Domain::ValidationError

  def test_keeps_position_and_trimmed_team_names
    match = Match.new(position: 3, home_team: ' Lens ', away_team: "Nice\n")

    assert_equal [3, 'Lens', 'Nice'], [match.position, match.home_team, match.away_team]
  end

  def test_cannot_be_changed
    name = +'Lens'
    match = Match.new(position: 1, home_team: name, away_team: 'Nice')
    name << ' B'

    assert_equal 'Lens', match.home_team
    assert_predicate match, :frozen?
    assert_predicate match.home_team, :frozen?
  end

  def test_rejects_a_position_below_one
    [0, -1].each do |position|
      assert_raises(ValidationError) { Match.new(position:, home_team: 'Lens', away_team: 'Nice') }
    end
  end

  def test_rejects_a_blank_home_team
    error = assert_raises(ValidationError) { Match.new(position: 2, home_team: '  ', away_team: 'Nice') }

    assert_equal 'match 2: home team name is blank', error.message
  end

  def test_rejects_a_blank_away_team
    error = assert_raises(ValidationError) { Match.new(position: 2, home_team: 'Lens', away_team: '') }

    assert_equal 'match 2: away team name is blank', error.message
  end
end
