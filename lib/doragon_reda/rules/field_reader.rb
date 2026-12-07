# frozen_string_literal: true

module DoragonReda
  module Rules
    # Strict readers for the values of a rule file, as YAML gives them. A wrongly
    # typed or missing value is an error, because a silent mistake in a rule would
    # corrupt every payout. Mixed into Parser.
    module FieldReader
      DATE_PATTERN = /\A\d{4}-\d{2}-\d{2}\z/

      private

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

      def whole_numbers(value, context)
        list(value, context).map { |item| whole_number(item, context) }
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

      def optional_amount(value, context)
        value.nil? ? nil : amount(value, context)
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
