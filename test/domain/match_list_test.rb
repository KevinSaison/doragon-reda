# frozen_string_literal: true

require 'test_helper'

class MatchListTest < Minitest::Test
  include DomainFactory

  def test_accepts_a_full_list_for_every_format
    Domain::Format::ALL.each do |format|
      list = build_list(format)

      assert_equal format, list.format
      assert_equal format.match_count, list.matches.size
    end
  end

  def test_rejects_too_few_or_too_many_matches
    Domain::Format::ALL.each do |format|
      [0, format.match_count - 1, format.match_count + 1].each do |count|
        assert_raises(Domain::ValidationError) do
          Domain::MatchList.new(format:, matches: build_matches(count))
        end
      end
    end
  end

  def test_explains_a_wrong_match_count
    error = assert_raises(Domain::ValidationError) do
      Domain::MatchList.new(format: Domain::Format::LF8, matches: build_matches(7))
    end

    assert_equal 'LF8 needs 8 matches, got 7', error.message
  end

  def test_rejects_matches_out_of_order
    assert_rejected_positions build_matches(7).reverse
  end

  def test_rejects_a_repeated_position
    matches = build_matches(7)
    matches[6] = matches[5]

    assert_rejected_positions matches
  end

  def test_cannot_be_changed
    matches = build_matches(7)
    list = Domain::MatchList.new(format: Domain::Format::LF7, matches:)
    matches.pop

    assert_equal 7, list.matches.size
    assert_predicate list, :frozen?
    assert_predicate list.matches, :frozen?
  end

  private

  def assert_rejected_positions(matches)
    assert_raises(Domain::ValidationError) do
      Domain::MatchList.new(format: Domain::Format::LF7, matches:)
    end
  end
end
