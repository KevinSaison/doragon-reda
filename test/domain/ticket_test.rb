# frozen_string_literal: true

require 'test_helper'

class TicketTest < Minitest::Test
  include DomainFactory

  SIMPLE_PICKS = [%w[1], %w[N], %w[2], %w[1], %w[1], %w[N], %w[2]].freeze

  def test_simple_ticket_covers_one_combination
    ticket = build_ticket(SIMPLE_PICKS)

    assert_predicate ticket, :simple?
    refute_predicate ticket, :multiple?
    assert_equal 1, ticket.combination_count
  end

  def test_multiple_ticket_multiplies_doubles_and_triples
    ticket = build_ticket([%w[1 N], %w[1 N 2], %w[2], %w[1 2], %w[1], %w[N], %w[2]])

    assert_predicate ticket, :multiple?
    refute_predicate ticket, :simple?
    assert_equal 12, ticket.combination_count
  end

  def test_counts_doubles_and_triples
    ticket = build_ticket([%w[1 N], %w[1 N 2], %w[2], %w[1 2], %w[1 N 2], %w[N], %w[2]])

    assert_equal 2, ticket.double_count
    assert_equal 2, ticket.triple_count
    assert_equal 0, build_ticket(SIMPLE_PICKS).double_count
    assert_equal 0, build_ticket(SIMPLE_PICKS).triple_count
  end

  def test_stores_outcomes_in_ticket_order
    ticket = build_ticket([%w[2 N 1], %w[2 1], *SIMPLE_PICKS.drop(2)])

    assert_equal [%w[1 N 2], %w[1 2]], ticket.picks.take(2)
  end

  def test_fits_every_format
    Domain::Format::ALL.each do |format|
      picks = Array.new(format.match_count) { %w[1] }

      assert_equal format.match_count, Domain::Ticket.new(list: build_list(format), picks:).picks.size
    end
  end

  def test_rejects_a_wrong_number_of_picks
    [[], SIMPLE_PICKS.drop(1), [*SIMPLE_PICKS, %w[1]]].each do |picks|
      assert_raises(Domain::ValidationError) { build_ticket(picks) }
    end
  end

  def test_rejects_an_empty_pick
    assert_rejected_pick [], 'match 7: pick is empty'
  end

  def test_rejects_an_unknown_outcome
    assert_rejected_pick %w[1 X], 'match 7: unknown outcome "X"'
  end

  def test_rejects_an_outcome_picked_twice
    assert_rejected_pick %w[N N], 'match 7: outcome picked twice'
  end

  def test_cannot_be_changed
    picks = SIMPLE_PICKS.map(&:dup)
    ticket = build_ticket(picks)
    picks.first << 'N'

    assert_equal %w[1], ticket.picks.first
    assert_predicate ticket, :frozen?
    assert_predicate ticket.picks, :frozen?
    assert ticket.picks.all?(&:frozen?)
  end

  private

  def build_ticket(picks)
    Domain::Ticket.new(list: build_list, picks:)
  end

  def assert_rejected_pick(pick, message)
    error = assert_raises(Domain::ValidationError) { build_ticket([*SIMPLE_PICKS.take(6), pick]) }

    assert_equal message, error.message
  end
end
