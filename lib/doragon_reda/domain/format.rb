# frozen_string_literal: true

module DoragonReda
  module Domain
    # A Loto Foot format and the number of matches on its full list.
    #
    # The formats below are the only instances.
    class Format
      attr_reader :name, :match_count

      def initialize(name, match_count)
        @name = name
        @match_count = match_count
        freeze
      end
      private_class_method :new

      def to_s
        name
      end

      LF7 = new('LF7', 7)
      LF8 = new('LF8', 8)
      LF12 = new('LF12', 12)
      LF15 = new('LF15', 15)

      ALL = [LF7, LF8, LF12, LF15].freeze
    end
  end
end
