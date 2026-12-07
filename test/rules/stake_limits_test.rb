# frozen_string_literal: true

require 'test_helper'

class StakeLimitsTest < Minitest::Test
  include RulesFactory

  def test_keeps_its_limits
    limits = build_stake_limits(max_multiple_stake: BigDecimal('768'), max_play_stake: BigDecimal('4000'))

    assert_equal [BigDecimal('768'), BigDecimal('4000')], [limits.max_multiple_stake, limits.max_play_stake]
    assert_predicate limits, :frozen?
  end

  def test_has_no_play_limit_when_the_regulation_sets_none
    assert_nil build_stake_limits(max_play_stake: nil).max_play_stake
  end

  def test_rejects_limits_that_are_not_positive
    assert_raises(Rules::RuleError) { build_stake_limits(max_multiple_stake: BigDecimal('0')) }
    assert_raises(Rules::RuleError) { build_stake_limits(max_play_stake: BigDecimal('-1')) }
  end

  def test_explains_a_bad_limit
    error = assert_raises(Rules::RuleError) { build_stake_limits(max_multiple_stake: BigDecimal('-3.5')) }

    assert_equal 'stake limits: max_multiple_stake must be positive, got -3.5', error.message
  end
end
