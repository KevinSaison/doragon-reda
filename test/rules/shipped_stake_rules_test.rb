# frozen_string_literal: true

require 'test_helper'

# Checks the stakes and combinations of the rule file shipped in config/rules
# against the regulation.
class ShippedStakeRulesTest < Minitest::Test
  include RulesFactory

  MAX_MULTIPLE_STAKES = { 'LF7' => '27', 'LF8' => '36', 'LF12' => '324', 'LF15' => '768' }.freeze

  # Most triples allowed for 0, 1, 2... doubles.
  MAX_TRIPLES_BY_DOUBLES = {
    'LF7' => [3, 2, 1, 1, 0],
    'LF8' => [3, 2, 2, 1, 0, 0],
    'LF12' => [5, 4, 4, 3, 2, 2, 1, 0, 0],
    'LF15' => [6, 5, 4, 4, 3, 2, 2, 1, 1, 0]
  }.freeze

  def test_has_the_simple_stake_of_one_euro
    assert_equal BigDecimal('1'), rules_in_force.simple_stake
  end

  def test_has_the_maximum_multiple_stakes
    MAX_MULTIPLE_STAKES.each do |name, expected|
      assert_equal BigDecimal(expected), rules_for(name).stake_limits.max_multiple_stake, name
    end
  end

  def test_limits_a_play_to_4000_euros_for_lf15_only
    limits = Domain::Format::ALL.to_h { |format| [format.name, rules_for(format.name).stake_limits.max_play_stake] }

    assert_equal({ 'LF7' => nil, 'LF8' => nil, 'LF12' => nil, 'LF15' => BigDecimal('4000') }, limits)
  end

  def test_has_the_authorised_combinations
    MAX_TRIPLES_BY_DOUBLES.each do |name, expected|
      assert_equal expected, rules_for(name).combinations.max_triples_by_doubles, name
    end
  end

  # Every combination within the maximum stake is authorised, and no other.
  def test_authorises_exactly_the_combinations_within_the_maximum_stake
    Domain::Format::ALL.each do |format|
      rules = rules_for(format.name)
      max = rules.stake_limits.max_multiple_stake
      each_combination(format) do |doubles, triples|
        within = (2**doubles) * (3**triples) <= max

        assert_equal within, rules.combinations.authorised?(doubles:, triples:), "#{format} #{doubles}d #{triples}t"
      end
    end
  end

  private

  def each_combination(format)
    (0..format.match_count).each do |doubles|
      (0..(format.match_count - doubles)).each { |triples| yield doubles, triples }
    end
  end

  def rules_in_force
    Rules::Loader.new.in_force(on: Date.new(2026, 8, 1))
  end

  def rules_for(name)
    rules_in_force.for_format(Domain::Format::ALL.find { |format| format.name == name })
  end
end
