# frozen_string_literal: true

module DoragonReda
  module Rules
    # Turns the content of a rule file, as read from YAML, into a RuleSet.
    #
    # Checking is strict: a missing, unknown or wrongly typed field is an error,
    # because a silent mistake in a rule would corrupt every payout.
    class Parser
      ROOT_KEYS = %w[version effective_from formats].freeze
      FORMAT_KEYS = %w[ranks guarantees].freeze
      RANK_KEYS = %w[correct share_percent minimum_unit_gain].freeze
      GUARANTEE_KEYS = %w[competitions min_matches days start_amount increment].freeze
      DATE_PATTERN = /\A\d{4}-\d{2}-\d{2}\z/

      def parse(data)
        root = fields(data, ROOT_KEYS, 'rule file')
        formats = fields(root['formats'], nil, 'formats')
        RuleSet.new(
          version: text(root['version'], 'version'),
          effective_from: date(root['effective_from'], 'effective_from'),
          format_rules: formats.map { |name, body| format_rules(name, body) }
        )
      end

      private

      def format_rules(name, body)
        format = Domain::Format::ALL.find { |candidate| candidate.name == name }
        raise RuleError, "unknown format #{name.inspect}" unless format

        data = fields(body, FORMAT_KEYS, name)
        FormatRules.new(format:, ranks: ranks(data['ranks'], name), guarantees: guarantees(data['guarantees'], name))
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

      # Checks that +value+ is a mapping holding exactly +keys+ (any keys if nil).
      def fields(value, keys, context)
        raise RuleError, "#{context}: expected a mapping" unless value.is_a?(Hash)
        return value if keys.nil?

        missing = keys - value.keys
        raise RuleError, "#{context}: missing #{missing.join(', ')}" unless missing.empty?

        unknown = value.keys - keys
        raise RuleError, "#{context}: unknown #{unknown.join(', ')}" unless unknown.empty?

        value
      end

      def list(value, context)
        return value if value.is_a?(Array)

        raise RuleError, "#{context}: expected a list"
      end

      def words(value, context)
        list(value, context).map { |item| text(item, context) }
      end

      def text(value, context)
        return value if value.is_a?(String) && !value.strip.empty?

        raise RuleError, "#{context}: expected text, got #{value.inspect}"
      end

      def whole_number(value, context)
        return value if value.is_a?(Integer)

        raise RuleError, "#{context}: expected a whole number, got #{value.inspect}"
      end

      # Amounts must be quoted in YAML: unquoted, they would be read as Float.
      def amount(value, context)
        decimal = value.is_a?(String) ? BigDecimal(value, exception: false) : nil
        return decimal if decimal&.finite?

        raise RuleError, "#{context}: expected an amount in quotes such as \"1.50\", got #{value.inspect}"
      end

      def date(value, context)
        string = text(value, context)
        raise RuleError, "#{context}: expected YYYY-MM-DD, got #{value.inspect}" unless DATE_PATTERN.match?(string)

        Date.iso8601(string)
      rescue ArgumentError
        raise RuleError, "#{context}: invalid date #{value.inspect}"
      end
    end
  end
end
