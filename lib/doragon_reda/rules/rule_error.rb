# frozen_string_literal: true

module DoragonReda
  module Rules
    # Raised when a rule is invalid, a rule file cannot be read, or no rule
    # version is in force.
    class RuleError < StandardError; end
  end
end
