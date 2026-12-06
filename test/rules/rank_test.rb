# frozen_string_literal: true

require 'test_helper'

class RankTest < Minitest::Test
  include RulesFactory

  def test_keeps_its_values
    rank = build_rank(correct: 7, share_percent: 45, minimum_unit_gain: BigDecimal('1.50'))

    assert_equal [7, 45, BigDecimal('1.5')], [rank.correct, rank.share_percent, rank.minimum_unit_gain]
    assert_predicate rank, :frozen?
  end

  def test_rejects_a_share_outside_one_to_one_hundred
    [0, -5, 101].each do |share|
      assert_raises(Rules::RuleError) { build_rank(share_percent: share) }
    end
  end

  def test_explains_a_bad_share
    error = assert_raises(Rules::RuleError) { build_rank(correct: 6, share_percent: 0) }

    assert_equal 'rank 6: share must be between 1 and 100 %, got 0', error.message
  end

  def test_rejects_a_gain_that_is_not_positive
    [BigDecimal('0'), BigDecimal('-1')].each do |gain|
      assert_raises(Rules::RuleError) { build_rank(minimum_unit_gain: gain) }
    end
  end

  def test_explains_a_bad_gain
    error = assert_raises(Rules::RuleError) { build_rank(correct: 6, minimum_unit_gain: BigDecimal('-1.5')) }

    assert_equal 'rank 6: minimum unit gain must be positive, got -1.5', error.message
  end

  def test_rejects_no_correct_result
    assert_raises(Rules::RuleError) { build_rank(correct: 0) }
  end
end
