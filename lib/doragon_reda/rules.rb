# frozen_string_literal: true

require 'bigdecimal'
require 'date'
require 'yaml'

require_relative 'domain'
require_relative 'rules/rule_error'
require_relative 'rules/play_rejected'
require_relative 'rules/rank'
require_relative 'rules/guarantee'
require_relative 'rules/combinations'
require_relative 'rules/stake_limits'
require_relative 'rules/format_rules'
require_relative 'rules/rule_set'
require_relative 'rules/pricing'
require_relative 'rules/field_reader'
require_relative 'rules/parser'
require_relative 'rules/loader'

module DoragonReda
  # Versioned game rules: ranks, shares, minimum gains, guarantees, authorised
  # combinations and maximum stakes.
  module Rules
  end
end
