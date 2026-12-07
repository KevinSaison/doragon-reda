# frozen_string_literal: true

require 'test_helper'

# Rule files that cannot be loaded: each error names the faulty file.
class RuleFileErrorsTest < Minitest::Test
  include RulesFactory

  def test_rejects_two_files_with_the_same_version
    files = { 'a.yml' => rule_hash(effective_from: '2026-07-24'), 'b.yml' => rule_hash(effective_from: '2027-06-01') }

    assert_load_error(files, 'two rule files share the same version: 2026-07-24')
  end

  def test_rejects_two_files_with_the_same_effective_date
    files = { 'a.yml' => rule_hash(version: 'a', effective_from: '2026-07-24'),
              'b.yml' => rule_hash(version: 'b', effective_from: '2026-07-24') }

    assert_load_error(files, 'two rule files share the same effective date: 2026-07-24')
  end

  def test_names_the_file_when_the_yaml_is_broken
    error = load_error('2026-07-24.yml' => "version: [\n")

    assert_match(/\A2026-07-24\.yml: /, error.message)
  end

  def test_rejects_an_unquoted_date
    yaml = rule_hash.to_yaml.sub("effective_from: '2026-07-24'", 'effective_from: 2026-07-24')

    assert_match(/\A2026-07-24\.yml: /, load_error('2026-07-24.yml' => yaml).message)
  end

  def test_rejects_an_empty_file
    assert_equal '2026-07-24.yml: rule file: expected a mapping', load_error('2026-07-24.yml' => '').message
  end

  def test_rejects_a_missing_field
    data = rule_hash
    data['formats']['LF7']['ranks'][0].delete('minimum_unit_gain')

    assert_rule_error data, 'LF7 rank 1: missing minimum_unit_gain'
  end

  def test_rejects_an_unknown_field
    data = rule_hash
    data['formats']['LF7']['guarantees'][0]['typo'] = 1

    assert_rule_error data, 'LF7 guarantee 1: unknown typo'
  end

  def test_rejects_an_unknown_format
    data = rule_hash
    data['formats']['LF9'] = { 'ranks' => rank_hashes(Domain::Format::LF7), 'guarantees' => [guarantee_hash] }

    assert_rule_error data, 'unknown format "LF9"'
  end

  def test_rejects_a_missing_format
    data = rule_hash
    data['formats'].delete('LF15')

    assert_rule_error data, 'rules missing for LF15'
  end

  def test_rejects_an_amount_that_is_not_quoted
    data = rule_hash
    data['formats']['LF7']['ranks'][0]['minimum_unit_gain'] = 1.5

    assert_rule_error data, 'LF7 rank 1 minimum_unit_gain: expected an amount in quotes such as "1.50", got 1.5'
  end

  def test_rejects_a_combination_count_that_is_not_a_number
    data = rule_hash
    data['formats']['LF7']['max_triples_by_doubles'] = [3, '2']

    assert_rule_error data, 'LF7 max_triples_by_doubles: expected a whole number, got "2"'
  end

  def test_rejects_a_play_limit_that_is_not_quoted
    data = rule_hash
    data['formats']['LF15']['max_play_stake'] = 4000

    assert_rule_error data, 'LF15 max_play_stake: expected an amount in quotes such as "1.50", got 4000'
  end

  def test_rejects_a_text_that_is_not_a_number
    data = rule_hash
    data['formats']['LF7']['ranks'][0]['share_percent'] = '50'

    assert_rule_error data, 'LF7 rank 1 share_percent: expected a whole number, got "50"'
  end

  def test_rejects_an_invalid_date
    assert_rule_error rule_hash(effective_from: '2026-13-45'), 'effective_from: invalid date "2026-13-45"'
    assert_rule_error rule_hash(effective_from: '24/07/2026'), 'effective_from: expected YYYY-MM-DD, got "24/07/2026"'
  end

  def test_reports_an_invalid_rule_with_the_file_name
    data = rule_hash
    data['formats']['LF8']['ranks'][0]['share_percent'] = 60

    assert_rule_error data, 'LF8: rank shares must total 100 %, got 110 %'
  end

  private

  def load_error(files)
    with_rule_files(files) do |directory|
      return assert_raises(Rules::RuleError) { Rules::Loader.new(directory:).rule_sets }
    end
  end

  def assert_load_error(files, message)
    assert_equal message, load_error(files).message
  end

  def assert_rule_error(data, message)
    assert_equal "2026-07-24.yml: #{message}", load_error('2026-07-24.yml' => data).message
  end
end
