# frozen_string_literal: true

require "test_helper"

class MissingCiWorkflowTest < Minitest::Test
  MissingCiWorkflow = Parrot::Scanners::Debt::MissingCiWorkflow
  TODAY = Date.new(2026, 2, 1)

  def scan(paths)
    MissingCiWorkflow.scan(paths.map { |path| FileEntry.new(path, path) }, today: TODAY)
  end

  def test_reports_when_no_workflow_is_tracked
    finding = scan(["README.md", "lib/a.rb"]).first

    assert_equal "missing-ci-workflow", finding[:check]
    assert_equal({ path: ".github/workflows" }, finding[:location])
    assert_equal "no-workflow", finding[:key]
  end

  def test_accepts_yml_and_yaml_workflows
    assert_empty scan([".github/workflows/ci.yml"])
    assert_empty scan([".github/workflows/release.yaml"])
  end

  def test_ignores_nested_or_misplaced_files
    refute_empty scan([".github/workflows/sub/ci.yml"])
    refute_empty scan(["workflows/ci.yml"])
  end
end
