# frozen_string_literal: true

require 'test_helper'

class LoaderTest < Minitest::Test
  include RulesFactory

  def test_picks_the_version_in_force_on_a_date
    files = { 'a.yml' => rule_hash(version: '2026-07-24'), 'b.yml' => rule_hash(version: '2027-06-01') }
    with_rule_files(files) do |directory|
      loader = Rules::Loader.new(directory:)

      assert_equal '2026-07-24', loader.in_force(on: Date.new(2026, 7, 24)).version
      assert_equal '2026-07-24', loader.in_force(on: Date.new(2027, 5, 31)).version
      assert_equal '2027-06-01', loader.in_force(on: Date.new(2027, 6, 1)).version
    end
  end

  def test_stores_the_effective_date
    with_rule_files('2026-07-24.yml' => rule_hash) do |directory|
      rule_set = Rules::Loader.new(directory:).in_force(on: Date.new(2026, 8, 1))

      assert_equal Date.new(2026, 7, 24), rule_set.effective_from
    end
  end

  def test_lists_every_version_from_the_oldest
    files = { 'b.yml' => rule_hash(version: '2027-06-01'), 'a.yml' => rule_hash(version: '2026-07-24') }
    with_rule_files(files) do |directory|
      assert_equal %w[2026-07-24 2027-06-01], Rules::Loader.new(directory:).rule_sets.map(&:version)
    end
  end

  def test_refuses_a_date_before_the_first_version
    with_rule_files('2026-07-24.yml' => rule_hash) do |directory|
      error = assert_raises(Rules::RuleError) { Rules::Loader.new(directory:).in_force(on: Date.new(2026, 7, 23)) }

      assert_equal "no rule version in force on 2026-07-23 in #{directory}", error.message
    end
  end

  def test_refuses_an_empty_folder
    with_rule_files({}) do |directory|
      assert_raises(Rules::RuleError) { Rules::Loader.new(directory:).in_force(on: Date.new(2026, 8, 1)) }
    end
  end

  def test_ignores_files_that_are_not_yaml
    with_rule_files('2026-07-24.yml' => rule_hash, 'notes.txt' => 'not a rule file') do |directory|
      assert_equal 1, Rules::Loader.new(directory:).rule_sets.size
    end
  end
end
