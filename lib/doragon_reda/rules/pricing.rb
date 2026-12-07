# frozen_string_literal: true

module DoragonReda
  module Rules
    # Prices tickets and plays under one version of the rules, and refuses what the
    # rules do not allow.
    #
    # A play is a set of tickets validated together. The regulation rejects a play
    # above a maximum stake for some formats.
    class Pricing
      def initialize(rule_set)
        @rule_set = rule_set
      end

      # Stake of one ticket: the simple stake times the simple tickets it covers.
      def ticket_stake(ticket)
        rules = @rule_set.for_format(ticket.list.format)
        check_combination(ticket, rules)
        stake = @rule_set.simple_stake * ticket.combination_count
        check_multiple_stake(rules, stake)
        stake
      end

      # Total stake of tickets of one format validated together.
      def play_stake(tickets)
        format = play_format(tickets)
        total = tickets.sum(BigDecimal('0')) { |ticket| ticket_stake(ticket) }
        check_play_stake(format, total)
        total
      end

      private

      def check_combination(ticket, rules)
        doubles = ticket.double_count
        triples = ticket.triple_count
        return if rules.combinations.authorised?(doubles:, triples:)

        raise PlayRejected, "#{rules.format}: not an authorised combination (doubles: #{doubles}, triples: #{triples})"
      end

      def check_multiple_stake(rules, stake)
        max = rules.stake_limits.max_multiple_stake
        return if stake <= max

        raise PlayRejected, "#{rules.format}: stake of #{euros(stake)} exceeds the #{euros(max)} maximum for a ticket"
      end

      def play_format(tickets)
        raise PlayRejected, 'a play needs at least one ticket' if tickets.empty?

        formats = tickets.map { |ticket| ticket.list.format }.uniq
        return formats.fetch(0) if formats.one?

        raise PlayRejected, "a play holds tickets of one format, got #{formats.join(', ')}"
      end

      def check_play_stake(format, total)
        max = @rule_set.for_format(format).stake_limits.max_play_stake
        return if max.nil? || total <= max

        raise PlayRejected, "#{format}: play stake of #{euros(total)} exceeds the #{euros(max)} maximum"
      end

      def euros(amount)
        "#{amount.to_s('F').delete_suffix('.0')} €"
      end
    end
  end
end
