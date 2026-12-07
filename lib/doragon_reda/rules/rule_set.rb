# frozen_string_literal: true

module DoragonReda
  module Rules
    # One version of the rules: the stake of a simple ticket, the rules of every
    # format and the date from which the version is in force.
    class RuleSet
      attr_reader :version, :effective_from, :simple_stake

      def initialize(version:, effective_from:, simple_stake:, format_rules:)
        check_formats(format_rules)
        @version = version
        @effective_from = effective_from
        @simple_stake = check_stake(simple_stake)
        @format_rules = format_rules.to_h { |rules| [rules.format, rules] }.freeze
        freeze
      end

      def for_format(format)
        @format_rules.fetch(format)
      end

      def in_force_on?(date)
        effective_from <= date
      end

      private

      def check_formats(format_rules)
        formats = format_rules.map(&:format)
        twice = formats.tally.find { |_format, count| count > 1 }
        raise RuleError, "rules given twice for #{twice.first}" if twice

        missing = Domain::Format::ALL - formats
        raise RuleError, "rules missing for #{missing.join(', ')}" unless missing.empty?
      end

      def check_stake(stake)
        return stake if stake.positive?

        raise RuleError, "simple stake must be positive, got #{stake.to_s('F')}"
      end
    end
  end
end
