# frozen_string_literal: true

require 'test_helper'

class OutcomeTest < Minitest::Test
  Outcome = DoragonReda::Domain::Outcome

  def test_lists_outcomes_in_ticket_order
    assert_equal %w[1 N 2], Outcome::ALL
  end

  def test_names_each_outcome
    assert_equal Outcome::ALL, [Outcome::HOME, Outcome::DRAW, Outcome::AWAY]
  end
end
