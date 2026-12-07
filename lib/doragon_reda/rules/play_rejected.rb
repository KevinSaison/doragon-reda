# frozen_string_literal: true

module DoragonReda
  module Rules
    # Raised when a ticket or a set of tickets breaks a playing rule: a combination
    # of doubles and triples that is not authorised, or a stake above a maximum.
    class PlayRejected < StandardError; end
  end
end
