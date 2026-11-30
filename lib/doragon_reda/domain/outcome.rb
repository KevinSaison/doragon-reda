# frozen_string_literal: true

module DoragonReda
  module Domain
    # Possible results of a match, written as on a Loto Foot ticket.
    module Outcome
      HOME = '1'
      DRAW = 'N'
      AWAY = '2'

      # In ticket order.
      ALL = [HOME, DRAW, AWAY].freeze
    end
  end
end
