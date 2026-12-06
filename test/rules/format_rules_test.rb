# frozen_string_literal: true

require 'test_helper'

class FormatRulesTest < Minitest::Test
  include RulesFactory

  def test_accepts_ranks_from_the_full_list_for_every_format
    Domain::Format::ALL.each do |format|
      rules = build_format_rules(format)

      assert_equal format, rules.format
      assert_equal [format.match_count, format.match_count - 1], rules.ranks.map(&:correct)
    end
  end

  def test_rejects_ranks_that_do_not_start_at_the_full_list
    ranks = [build_rank(correct: 6), build_rank(correct: 5)]
    error = assert_rejected_ranks(ranks)

    assert_equal 'LF7: ranks must run from 7 down by one, got [6, 5]', error.message
  end

  def test_rejects_ranks_with_a_gap_or_out_of_order
    assert_rejected_ranks [build_rank(correct: 7), build_rank(correct: 5)]
    assert_rejected_ranks [build_rank(correct: 6), build_rank(correct: 7)]
  end

  def test_rejects_no_ranks
    assert_rejected_ranks []
  end

  def test_rejects_shares_that_do_not_total_one_hundred
    ranks = [build_rank(correct: 7, share_percent: 45), build_rank(correct: 6, share_percent: 45)]
    error = assert_rejected_ranks(ranks)

    assert_equal 'LF7: rank shares must total 100 %, got 90 %', error.message
  end

  def test_cannot_be_changed
    ranks = [build_rank(correct: 7), build_rank(correct: 6)]
    rules = build_format_rules(Domain::Format::LF7, ranks:)
    ranks.pop

    assert_equal 2, rules.ranks.size
    assert_predicate rules, :frozen?
    assert_predicate rules.ranks, :frozen?
    assert_predicate rules.guarantees, :frozen?
  end

  private

  def assert_rejected_ranks(ranks)
    assert_raises(Rules::RuleError) { build_format_rules(Domain::Format::LF7, ranks:) }
  end
end
