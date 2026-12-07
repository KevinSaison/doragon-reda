# frozen_string_literal: true

require 'tmpdir'

# Builds valid rule objects, tickets and rule files with made-up values.
module RulesFactory
  include DomainFactory

  Domain = DoragonReda::Domain
  Rules = DoragonReda::Rules

  def build_rank(correct: 7, share_percent: 50, minimum_unit_gain: BigDecimal('1'))
    Rules::Rank.new(correct:, share_percent:, minimum_unit_gain:)
  end

  def build_guarantee(competitions: %w[ligue_1], min_matches: 3, days: %w[sunday],
                      start_amount: BigDecimal('100000'), increment: BigDecimal('10000'))
    Rules::Guarantee.new(competitions:, min_matches:, days:, start_amount:, increment:)
  end

  def build_combinations(max_triples_by_doubles: [3, 2, 1, 1, 0])
    Rules::Combinations.new(max_triples_by_doubles:)
  end

  def build_stake_limits(max_multiple_stake: BigDecimal('27'), max_play_stake: nil)
    Rules::StakeLimits.new(max_multiple_stake:, max_play_stake:)
  end

  # Two ranks of 50 % each, from the full list down by one.
  def build_format_rules(format = Domain::Format::LF7, ranks: nil, combinations: build_combinations,
                         stake_limits: build_stake_limits)
    ranks ||= [format.match_count, format.match_count - 1].map { |correct| build_rank(correct:) }
    Rules::FormatRules.new(format:, ranks:, guarantees: [build_guarantee], combinations:, stake_limits:)
  end

  def build_rule_set(version: '2026-07-24', effective_from: Date.new(2026, 7, 24),
                     simple_stake: BigDecimal('1'), format_rules: nil)
    format_rules ||= Domain::Format::ALL.map { |format| build_format_rules(format) }
    Rules::RuleSet.new(version:, effective_from:, simple_stake:, format_rules:)
  end

  # A ticket with the given number of doubles, then triples, then simple picks.
  def build_ticket(format = Domain::Format::LF7, doubles: 0, triples: 0)
    picks = Array.new(format.match_count) { |index| pick_at(index, doubles, triples) }
    Domain::Ticket.new(list: build_list(format), picks:)
  end

  def pick_at(index, doubles, triples)
    return %w[1 N] if index < doubles
    return %w[1 N 2] if index < doubles + triples

    %w[1]
  end

  # The content of a rule file, as YAML would read it.
  def rule_hash(version: '2026-07-24', effective_from: version)
    formats = Domain::Format::ALL.to_h { |format| [format.name, format_hash(format)] }
    { 'version' => version, 'effective_from' => effective_from, 'simple_stake' => '1', 'formats' => formats }
  end

  def format_hash(format)
    { 'ranks' => rank_hashes(format), 'guarantees' => [guarantee_hash], 'max_triples_by_doubles' => [3, 2, 1],
      'max_multiple_stake' => '27', 'max_play_stake' => nil }
  end

  def rank_hashes(format)
    [format.match_count, format.match_count - 1].map do |correct|
      { 'correct' => correct, 'share_percent' => 50, 'minimum_unit_gain' => '1' }
    end
  end

  def guarantee_hash
    { 'competitions' => %w[ligue_1], 'min_matches' => 3, 'days' => %w[sunday],
      'start_amount' => '100000', 'increment' => '10000' }
  end

  # Writes rule files into a temporary folder and yields its path. Each value is
  # a Hash (written as YAML) or a String (written as is).
  def with_rule_files(files)
    Dir.mktmpdir do |directory|
      files.each do |name, content|
        File.write(File.join(directory, name), content.is_a?(String) ? content : content.to_yaml)
      end
      yield directory
    end
  end
end
