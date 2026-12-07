# frozen_string_literal: true

module DoragonReda
  module Rules
    # Turns the content of a rule file, as read from YAML, into a RuleSet.
    #
    # Checking is strict: every field is required and none may be unknown.
    class Parser
      include FieldReader

      ROOT_KEYS = %w[version effective_from simple_stake formats].freeze
      FORMAT_KEYS = %w[ranks guarantees max_triples_by_doubles max_multiple_stake max_play_stake].freeze
      RANK_KEYS = %w[correct share_percent minimum_unit_gain].freeze
      GUARANTEE_KEYS = %w[competitions min_matches days start_amount increment].freeze

      def parse(data)
        root = fields(data, ROOT_KEYS, 'rule file')
        formats = fields(root['formats'], nil, 'formats')
        RuleSet.new(
          version: text(root['version'], 'version'),
          effective_from: date(root['effective_from'], 'effective_from'),
          simple_stake: amount(root['simple_stake'], 'simple_stake'),
          format_rules: formats.map { |name, body| format_rules(name, body) }
        )
      end

      private

      def format_rules(name, body)
        format = Domain::Format::ALL.find { |candidate| candidate.name == name }
        raise RuleError, "unknown format #{name.inspect}" unless format

        data = fields(body, FORMAT_KEYS, name)
        FormatRules.new(
          format:,
          ranks: ranks(data['ranks'], name),
          guarantees: guarantees(data['guarantees'], name),
          combinations: combinations(data, name),
          stake_limits: stake_limits(data, name)
        )
      end

      def ranks(value, name)
        numbered(value, "#{name} ranks", "#{name} rank") { |item, context| rank(item, context) }
      end

      def guarantees(value, name)
        numbered(value, "#{name} guarantees", "#{name} guarantee") { |item, context| guarantee(item, context) }
      end

      # Builds one object per list item, naming each item "<label> <number>".
      def numbered(value, list_context, label)
        list(value, list_context).each_with_index.map { |item, index| yield item, "#{label} #{index + 1}" }
      end

      def rank(value, context)
        data = fields(value, RANK_KEYS, context)
        Rank.new(
          correct: whole_number(data['correct'], "#{context} correct"),
          share_percent: whole_number(data['share_percent'], "#{context} share_percent"),
          minimum_unit_gain: amount(data['minimum_unit_gain'], "#{context} minimum_unit_gain")
        )
      end

      def guarantee(value, context)
        data = fields(value, GUARANTEE_KEYS, context)
        Guarantee.new(
          competitions: words(data['competitions'], "#{context} competitions"),
          min_matches: whole_number(data['min_matches'], "#{context} min_matches"),
          days: words(data['days'], "#{context} days"),
          start_amount: amount(data['start_amount'], "#{context} start_amount"),
          increment: amount(data['increment'], "#{context} increment")
        )
      end

      def combinations(data, name)
        table = whole_numbers(data['max_triples_by_doubles'], "#{name} max_triples_by_doubles")
        Combinations.new(max_triples_by_doubles: table)
      end

      def stake_limits(data, name)
        StakeLimits.new(
          max_multiple_stake: amount(data['max_multiple_stake'], "#{name} max_multiple_stake"),
          max_play_stake: optional_amount(data['max_play_stake'], "#{name} max_play_stake")
        )
      end
    end
  end
end
