# frozen_string_literal: true

require 'test_helper'

class FormatTest < Minitest::Test
  Format = DoragonReda::Domain::Format

  def test_every_format_has_its_match_count
    expected = { 'LF7' => 7, 'LF8' => 8, 'LF12' => 12, 'LF15' => 15 }

    assert_equal(expected, Format::ALL.to_h { |format| [format.name, format.match_count] })
  end

  def test_is_shown_by_its_name
    assert_equal 'LF12', Format::LF12.to_s
  end

  def test_cannot_be_created_or_changed
    assert_raises(NoMethodError) { Format.new('LF9', 9) }
    assert_predicate Format::LF7, :frozen?
  end
end
