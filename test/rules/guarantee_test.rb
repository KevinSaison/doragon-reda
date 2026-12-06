# frozen_string_literal: true

require 'test_helper'

class GuaranteeTest < Minitest::Test
  include RulesFactory

  def test_keeps_its_values
    guarantee = build_guarantee

    assert_equal %w[ligue_1], guarantee.competitions
    assert_equal 3, guarantee.min_matches
    assert_equal %w[sunday], guarantee.days
    assert_equal [BigDecimal('100000'), BigDecimal('10000')], [guarantee.start_amount, guarantee.increment]
  end

  def test_cannot_be_changed
    days = %w[sunday]
    guarantee = build_guarantee(days:)
    days << 'monday'

    assert_equal %w[sunday], guarantee.days
    assert_predicate guarantee, :frozen?
    assert_predicate guarantee.days, :frozen?
    assert_predicate guarantee.competitions, :frozen?
  end

  def test_rejects_missing_competitions_or_days
    assert_rejected(competitions: [])
    assert_rejected(days: [])
  end

  def test_rejects_an_unknown_day
    error = assert_rejected(days: %w[sunday funday])

    assert_equal 'guarantee: unknown day "funday"', error.message
  end

  def test_rejects_numbers_that_are_not_positive
    error = assert_rejected(min_matches: 0)

    assert_equal 'guarantee: min_matches must be positive, got 0', error.message
    assert_rejected(start_amount: BigDecimal('0'))
    assert_rejected(increment: BigDecimal('-1'))
  end

  private

  def assert_rejected(**changes)
    assert_raises(Rules::RuleError) { build_guarantee(**changes) }
  end
end
