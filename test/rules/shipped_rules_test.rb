# frozen_string_literal: true

require 'test_helper'

# Checks the rule file shipped in config/rules against the requirements document.
class ShippedRulesTest < Minitest::Test
  include RulesFactory

  # Per format: [correct results, share in %, minimum unit gain] for each rank.
  RANKS = {
    'LF7' => [[7, 45, '1.50'], [6, 55, '1']],
    'LF8' => [[8, 45, '1.50'], [7, 55, '1']],
    'LF12' => [[12, 40, '2'], [11, 20, '1.40'], [10, 20, '1.20'], [9, 20, '1']],
    'LF15' => [[15, 40, '2'], [14, 20, '1.40'], [13, 20, '1.20'], [12, 20, '1']]
  }.freeze

  # Per format: [competitions, min matches, days, start amount, increment].
  GUARANTEES = {
    'LF7' => [[%w[ligue_1], 3, %w[sunday], '100000', '10000']],
    'LF8' => [[%w[ligue_2], 5, %w[tuesday friday saturday], '150000', '25000'],
              [%w[european_cup_tier_1], 5, %w[wednesday], '150000', '25000']],
    'LF12' => [[%w[european_cup_tier_2 european_cup_tier_3], 12, %w[wednesday thursday], '200000', '50000']],
    'LF15' => [[%w[ligue_1], 4, %w[saturday sunday], '500000', '500000'],
               [%w[european_cup_tier_1], 10, %w[tuesday wednesday], '500000', '100000']]
  }.freeze

  def test_is_the_version_in_force_after_the_approval_date
    rule_set = rules_in_force

    assert_equal '2026-07-24', rule_set.version
    assert_equal Date.new(2026, 7, 24), rule_set.effective_from
  end

  def test_is_not_in_force_the_day_before
    assert_raises(Rules::RuleError) { Rules::Loader.new.in_force(on: Date.new(2026, 7, 23)) }
  end

  def test_has_the_ranks_shares_and_minimums_of_the_requirements
    RANKS.each do |name, expected|
      ranks = rules_for(name).ranks.map { |rank| [rank.correct, rank.share_percent, rank.minimum_unit_gain] }

      assert_equal(expected.map { |correct, share, gain| [correct, share, BigDecimal(gain)] }, ranks, name)
    end
  end

  def test_has_the_guarantees_of_the_requirements
    GUARANTEES.each do |name, expected|
      guarantees = rules_for(name).guarantees.map do |guarantee|
        [guarantee.competitions, guarantee.min_matches, guarantee.days, guarantee.start_amount, guarantee.increment]
      end

      assert_equal(expected.map { |*head, start, increment| [*head, BigDecimal(start), BigDecimal(increment)] },
                   guarantees, name)
    end
  end

  private

  def rules_in_force
    Rules::Loader.new.in_force(on: Date.new(2026, 8, 1))
  end

  def rules_for(name)
    rules_in_force.for_format(Domain::Format::ALL.find { |format| format.name == name })
  end
end
