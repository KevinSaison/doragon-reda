# frozen_string_literal: true

require 'test_helper'

class CombinationsTest < Minitest::Test
  include RulesFactory

  def test_authorises_up_to_the_most_triples_allowed_for_each_number_of_doubles
    combinations = build_combinations(max_triples_by_doubles: [3, 2, 1])

    assert combinations.authorised?(doubles: 0, triples: 3)
    assert combinations.authorised?(doubles: 1, triples: 2)
    assert combinations.authorised?(doubles: 2, triples: 0)
  end

  def test_refuses_more_triples_than_allowed
    combinations = build_combinations(max_triples_by_doubles: [3, 2, 1])

    refute combinations.authorised?(doubles: 0, triples: 4)
    refute combinations.authorised?(doubles: 2, triples: 2)
  end

  def test_refuses_more_doubles_than_the_table_covers
    refute build_combinations(max_triples_by_doubles: [3, 2, 1]).authorised?(doubles: 3, triples: 0)
  end

  def test_authorises_a_simple_ticket
    assert build_combinations.authorised?(doubles: 0, triples: 0)
  end

  def test_rejects_an_empty_table
    assert_raises(Rules::RuleError) { build_combinations(max_triples_by_doubles: []) }
  end

  def test_rejects_a_negative_count
    error = assert_raises(Rules::RuleError) { build_combinations(max_triples_by_doubles: [3, -1]) }

    assert_equal 'combinations: counts must not be negative, got [3, -1]', error.message
  end

  def test_cannot_be_changed
    table = [3, 2]
    combinations = build_combinations(max_triples_by_doubles: table)
    table << 1

    assert_equal [3, 2], combinations.max_triples_by_doubles
    assert_predicate combinations, :frozen?
    assert_predicate combinations.max_triples_by_doubles, :frozen?
  end
end
