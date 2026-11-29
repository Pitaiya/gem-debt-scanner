# frozen_string_literal: true

require "test_helper"

class DebtScannerTest < Minitest::Test
  include RepoHelper

  Debt = Parrot::Scanners::Debt
  TODAY = Date.new(2026, 2, 1)
  WORKFLOW = { ".github/workflows/ci.yml" => "name: ci\n" }.freeze
  OVERDUE = { "source.py" => "# TODO(debt: 2000-01-01)\n" }.freeze

  def call(files, config = nil)
    with_files(files) do |dir, entries|
      Debt.call(Context.new(root: dir, files: entries, config: config, today: TODAY))
    end
  end

  def checks(findings)
    findings.map { |finding| finding[:check] }
  end

  def test_id
    assert_equal "debt", Debt::ID
  end

  def test_declares_the_plugin_api_version_it_was_written_for
    assert_equal 1, Debt::API_VERSION
  end

  def test_scans_the_files_parrot_lists
    paths = call(WORKFLOW.merge(OVERDUE)).map { |finding| finding[:location][:path] }

    assert_equal ["source.py"], paths
  end

  def test_runs_every_check_without_configuration
    assert_equal %w[missing-ci-workflow overdue-debt], checks(call(OVERDUE)).sort
  end

  def test_runs_only_the_configured_checks
    config = { "checks" => [{ "type" => "overdue-debt" }] }

    assert_equal ["overdue-debt"], checks(call(OVERDUE, config))
  end

  def test_empty_checks_list_runs_nothing
    assert_empty call(OVERDUE, { "checks" => [] })
  end

  def test_settings_without_a_checks_list_run_every_check
    assert_equal %w[missing-ci-workflow overdue-debt], checks(call(OVERDUE, {})).sort
  end

  def test_unknown_check_type_raises
    error = assert_raises(Debt::Error) { call(WORKFLOW, { "checks" => [{ "type" => "nope" }] }) }

    assert_match(/unknown check 'nope'/, error.message)
  end

  def test_invalid_checks_shape_raises
    assert_raises(Debt::Error) { call(WORKFLOW, { "checks" => ["overdue-debt"] }) }
  end
end
