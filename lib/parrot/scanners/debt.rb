# frozen_string_literal: true

require_relative "debt/version"
require_relative "debt/overdue_debt"
require_relative "debt/missing_ci_workflow"

module Parrot
  module Scanners
    # Technical debt scanner. Parrot discovers this file by convention
    # (`parrot/scanners/*.rb`) and calls `Debt.call(context)`.
    #
    # The context carries the tracked files that parrot already listed and the
    # `scanners.debt` section of the client's configuration (nil when absent).
    module Debt
      ID = "debt"
      # The version of parrot's plugin interface this scanner was written for.
      API_VERSION = 1
      CHECKS = [OverdueDebt, MissingCiWorkflow].to_h { |check| [check::ID, check] }.freeze

      class Error < StandardError; end

      def self.call(context)
        select_checks(context.config).flat_map { |check| check.scan(context.files, today: context.today) }
      end

      # With no configuration, every check runs. With a `checks` list, only
      # the listed types run.
      def self.select_checks(config)
        return CHECKS.values if config.nil? || !config.key?("checks")

        types = check_types(config["checks"])
        types.map { |type| CHECKS.fetch(type) { raise Error, unknown_check(type) } }.uniq
      end

      def self.check_types(entries)
        valid = entries.is_a?(Array) && entries.all? { |entry| entry.is_a?(Hash) && entry["type"].is_a?(String) }
        raise Error, "scanners.debt.checks must be a list of mappings with a string type" unless valid

        entries.map { |entry| entry["type"] }
      end

      def self.unknown_check(type)
        "unknown check '#{type}' (available: #{CHECKS.keys.sort.join(", ")})"
      end

      private_class_method :select_checks, :check_types, :unknown_check
    end
  end
end
