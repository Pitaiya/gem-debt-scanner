# frozen_string_literal: true

require "open3"
require_relative "debt/version"
require_relative "debt/overdue_debt"
require_relative "debt/missing_ci_workflow"

module Parrot
  module Scanners
    # Technical debt scanner. Parrot discovers this file by convention
    # (`parrot/scanners/*.rb`) and calls `Debt.call(context)`.
    module Debt
      ID = "debt"
      CHECKS = [OverdueDebt, MissingCiWorkflow].to_h { |check| [check::ID, check] }.freeze

      class Error < StandardError; end

      def self.call(context)
        files = tracked_files(context.root)
        select_checks(context.config).flat_map { |check| check.scan(files, today: context.today) }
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
        raise Error, "debt_analyzer.checks must be a list of mappings with a string type" unless valid

        entries.map { |entry| entry["type"] }
      end

      def self.unknown_check(type)
        "unknown check '#{type}' (available: #{CHECKS.keys.sort.join(", ")})"
      end

      # Tracked files of a Git checkout, as [relative path, real path] pairs.
      # Symlinks and paths that resolve outside the checkout are skipped.
      def self.tracked_files(root)
        directory = File.realpath(root)
        ensure_checkout_root!(directory)

        paths, error, status = Open3.capture3("git", "ls-files", "--cached", "--deduplicate", "-z", chdir: directory)
        raise Error, error.strip unless status.success?

        paths.split("\0").filter_map { |path| resolve(directory, path) }
      end

      def self.ensure_checkout_root!(directory)
        prefix, error, status = Open3.capture3("git", "rev-parse", "--show-prefix", chdir: directory)
        raise Error, "#{directory} is not a Git checkout (#{error.strip})" unless status.success?
        raise Error, "#{directory} must be the root of the Git checkout" unless prefix.chomp.empty?
      end

      def self.resolve(directory, path)
        full_path = File.join(directory, path)
        return nil if File.symlink?(full_path) || !File.file?(full_path)

        real = File.realpath(full_path)
        return nil unless real.start_with?("#{directory.chomp("/")}/")

        [path, real]
      end

      private_class_method :select_checks, :check_types, :unknown_check, :tracked_files,
                           :ensure_checkout_root!, :resolve
    end
  end
end
