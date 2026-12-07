# frozen_string_literal: true

require 'test_helper'

# Prices tickets with the rules shipped in config/rules.
class PricingTest < Minitest::Test
  include RulesFactory

  def test_prices_a_simple_ticket_at_the_simple_stake
    assert_equal BigDecimal('1'), pricing.ticket_stake(build_ticket)
  end

  def test_prices_a_multiple_ticket_by_the_simple_tickets_it_covers
    assert_equal BigDecimal('12'), pricing.ticket_stake(build_ticket(doubles: 2, triples: 1))
  end

  def test_accepts_the_largest_ticket_of_each_format
    [[Domain::Format::LF7, 0, 3, 27], [Domain::Format::LF8, 2, 2, 36],
     [Domain::Format::LF12, 2, 4, 324], [Domain::Format::LF15, 8, 1, 768]].each do |format, doubles, triples, stake|
      ticket = build_ticket(format, doubles:, triples:)

      assert_equal BigDecimal(stake), pricing.ticket_stake(ticket), format.name
    end
  end

  def test_refuses_a_combination_that_is_not_authorised
    error = assert_raises(Rules::PlayRejected) { pricing.ticket_stake(build_ticket(triples: 4)) }

    assert_equal 'LF7: not an authorised combination (doubles: 0, triples: 4)', error.message
  end

  def test_refuses_more_doubles_than_the_regulation_covers
    assert_raises(Rules::PlayRejected) { pricing.ticket_stake(build_ticket(doubles: 5)) }
  end

  def test_refuses_a_stake_above_the_maximum_even_if_the_combination_is_listed
    generous = build_format_rules(combinations: build_combinations(max_triples_by_doubles: [4]))
    others = Domain::Format::ALL.drop(1).map { |format| build_format_rules(format) }
    pricing = Rules::Pricing.new(build_rule_set(format_rules: [generous, *others]))
    error = assert_raises(Rules::PlayRejected) { pricing.ticket_stake(build_ticket(triples: 4)) }

    assert_equal 'LF7: stake of 81 € exceeds the 27 € maximum for a ticket', error.message
  end

  def test_totals_the_stakes_of_a_play
    tickets = [build_ticket(triples: 3), build_ticket, build_ticket(doubles: 2, triples: 1)]

    assert_equal BigDecimal('40'), pricing.play_stake(tickets)
  end

  def test_has_no_play_limit_for_a_format_without_one
    tickets = Array.new(200) { build_ticket(triples: 3) }

    assert_equal BigDecimal('5400'), pricing.play_stake(tickets)
  end

  def test_accepts_a_play_of_exactly_4000_euros_for_lf15
    assert_equal BigDecimal('4000'), pricing.play_stake(lf15_play_at_the_limit)
  end

  def test_refuses_a_play_above_4000_euros_for_lf15
    error = assert_raises(Rules::PlayRejected) do
      pricing.play_stake([*lf15_play_at_the_limit, build_ticket(Domain::Format::LF15)])
    end

    assert_equal 'LF15: play stake of 4001 € exceeds the 4000 € maximum', error.message
  end

  def test_refuses_an_empty_play
    error = assert_raises(Rules::PlayRejected) { pricing.play_stake([]) }

    assert_equal 'a play needs at least one ticket', error.message
  end

  def test_refuses_a_play_that_mixes_formats
    tickets = [build_ticket(Domain::Format::LF7), build_ticket(Domain::Format::LF8)]
    error = assert_raises(Rules::PlayRejected) { pricing.play_stake(tickets) }

    assert_equal 'a play holds tickets of one format, got LF7, LF8', error.message
  end

  private

  def pricing
    Rules::Pricing.new(Rules::Loader.new.in_force(on: Date.new(2026, 8, 1)))
  end

  # Five largest tickets (768 each), then 128 and 32.
  def lf15_play_at_the_limit
    largest = Array.new(5) { build_ticket(Domain::Format::LF15, doubles: 8, triples: 1) }
    [*largest, build_ticket(Domain::Format::LF15, doubles: 7), build_ticket(Domain::Format::LF15, doubles: 5)]
  end
end
