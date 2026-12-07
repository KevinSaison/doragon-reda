# frozen_string_literal: true

require 'test_helper'

class RuleSetTest < Minitest::Test
  include RulesFactory

  def test_keeps_its_version_and_effective_date
    rule_set = build_rule_set(version: '2026-07-24', effective_from: Date.new(2026, 7, 24))

    assert_equal '2026-07-24', rule_set.version
    assert_equal Date.new(2026, 7, 24), rule_set.effective_from
    assert_predicate rule_set, :frozen?
  end

  def test_keeps_the_simple_stake
    assert_equal BigDecimal('1.5'), build_rule_set(simple_stake: BigDecimal('1.50')).simple_stake
  end

  def test_rejects_a_simple_stake_that_is_not_positive
    error = assert_raises(Rules::RuleError) { build_rule_set(simple_stake: BigDecimal('0')) }

    assert_equal 'simple stake must be positive, got 0.0', error.message
  end

  def test_finds_the_rules_of_each_format
    rule_set = build_rule_set

    Domain::Format::ALL.each do |format|
      assert_equal format, rule_set.for_format(format).format
    end
  end

  def test_requires_the_rules_of_every_format
    rules = Domain::Format::ALL.take(3).map { |format| build_format_rules(format) }
    error = assert_raises(Rules::RuleError) { build_rule_set(format_rules: rules) }

    assert_equal 'rules missing for LF15', error.message
  end

  def test_rejects_the_rules_of_a_format_given_twice
    rules = [*Domain::Format::ALL.map { |format| build_format_rules(format) }, build_format_rules(Domain::Format::LF8)]
    error = assert_raises(Rules::RuleError) { build_rule_set(format_rules: rules) }

    assert_equal 'rules given twice for LF8', error.message
  end

  def test_is_in_force_from_its_effective_date
    rule_set = build_rule_set(effective_from: Date.new(2026, 7, 24))

    refute rule_set.in_force_on?(Date.new(2026, 7, 23))
    assert rule_set.in_force_on?(Date.new(2026, 7, 24))
    assert rule_set.in_force_on?(Date.new(2030, 1, 1))
  end
end
