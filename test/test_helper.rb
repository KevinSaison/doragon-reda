# frozen_string_literal: true

# Report calls to deprecated Ruby features during tests.
Warning[:deprecated] = true

$LOAD_PATH.unshift File.expand_path('../lib', __dir__)

require 'minitest/autorun'
require 'doragon_reda'
require 'support/domain_factory'
require 'support/rules_factory'
