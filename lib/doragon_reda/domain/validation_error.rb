# frozen_string_literal: true

module DoragonReda
  module Domain
    # Raised when a model is built from invalid data.
    class ValidationError < StandardError; end
  end
end
