# frozen_string_literal: true

require 'bigdecimal'
require 'date'
require 'yaml'

require_relative 'domain'
require_relative 'rules/rule_error'
require_relative 'rules/rank'
require_relative 'rules/guarantee'
require_relative 'rules/format_rules'
require_relative 'rules/rule_set'
require_relative 'rules/parser'
require_relative 'rules/loader'

module DoragonReda
  # Versioned game rules: ranks, shares, minimum gains and guarantees.
  module Rules
  end
end
