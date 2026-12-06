# frozen_string_literal: true

module DoragonReda
  module Rules
    # Reads the rule files of a folder, one file per version, and finds the
    # version in force on a given date: the one with the latest effective date
    # that is not after that date.
    class Loader
      DEFAULT_DIRECTORY = File.join(__dir__.to_s, '..', '..', '..', 'config', 'rules')

      attr_reader :directory

      def initialize(directory: DEFAULT_DIRECTORY)
        @directory = directory
      end

      # Every version found, from the oldest to the newest.
      def rule_sets
        sets = Dir.glob(File.join(directory, '*.yml')).map { |path| load_file(path) }
        reject_duplicate('version', sets.map(&:version))
        reject_duplicate('effective date', sets.map { |set| set.effective_from.iso8601 })
        sets.sort_by(&:effective_from)
      end

      def in_force(on: Date.today)
        current = rule_sets.select { |set| set.in_force_on?(on) }.last
        return current if current

        raise RuleError, "no rule version in force on #{on.iso8601} in #{directory}"
      end

      private

      # YAML errors (bad syntax, unquoted dates, aliases) are RuntimeError
      # subclasses; any failure is reported with the name of the faulty file.
      def load_file(path)
        Parser.new.parse(YAML.safe_load_file(path))
      rescue RuntimeError, SystemCallError, RuleError => e
        raise RuleError, "#{File.basename(path)}: #{e.message}"
      end

      def reject_duplicate(label, values)
        duplicate = values.tally.find { |_value, count| count > 1 }
        raise RuleError, "two rule files share the same #{label}: #{duplicate.first}" if duplicate
      end
    end
  end
end
