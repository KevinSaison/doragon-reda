# frozen_string_literal: true

require 'test_helper'

class DoragonRedaTest < Minitest::Test
  def test_version_has_three_numbers
    assert_match(/\A\d+\.\d+\.\d+\z/, DoragonReda::VERSION)
  end
end
