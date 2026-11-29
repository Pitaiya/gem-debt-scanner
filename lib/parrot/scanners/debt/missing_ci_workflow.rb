# frozen_string_literal: true

module Parrot
  module Scanners
    module Debt
      # Reports a repository that tracks no GitHub Actions workflow.
      module MissingCiWorkflow
        ID = "missing-ci-workflow"
        WORKFLOW = %r{\A\.github/workflows/[^/]+\.ya?ml\z}
        DIRECTORY = ".github/workflows"

        def self.scan(files, today:) # rubocop:disable Lint/UnusedMethodArgument
          return [] if files.any? { |path, _full_path| WORKFLOW.match?(path) }

          [finding]
        end

        def self.finding
          {
            check: ID,
            category: "build",
            severity: "medium",
            title: "No CI workflow",
            message: "No GitHub Actions workflow is tracked in #{DIRECTORY}.",
            location: { path: DIRECTORY },
            key: "no-workflow",
            evidence: {}
          }
        end

        private_class_method :finding
      end
    end
  end
end
