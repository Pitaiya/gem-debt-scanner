# frozen_string_literal: true

require "test_helper"

class DebtScannerTest < Minitest::Test
  include RepoHelper

  Debt = Parrot::Scanners::Debt
  TODAY = Date.new(2026, 2, 1)
  WORKFLOW = { ".github/workflows/ci.yml" => "name: ci\n" }.freeze

  def call(dir, config = nil)
    Debt.call(Context.new(root: dir, config: config, today: TODAY))
  end

  def test_id
    assert_equal "debt", Debt::ID
  end

  def test_scans_tracked_files_only
    files = WORKFLOW.merge("source.py" => "# TODO(debt: 2000-01-01)\n")
    with_checkout(files, untracked: { "untracked.py" => "# TODO(debt: 2000-01-01)\n" }) do |dir|
      paths = call(dir).map { |finding| finding[:location][:path] }

      assert_equal ["source.py"], paths
    end
  end

  def test_runs_every_check_without_configuration
    with_checkout({ "source.py" => "# TODO(debt: 2000-01-01)\n" }) do |dir|
      checks = call(dir).map { |finding| finding[:check] }

      assert_equal %w[missing-ci-workflow overdue-debt], checks.sort
    end
  end

  def test_runs_only_the_configured_checks
    config = { "checks" => [{ "type" => "overdue-debt" }] }
    with_checkout({ "source.py" => "# TODO(debt: 2000-01-01)\n" }) do |dir|
      checks = call(dir, config).map { |finding| finding[:check] }

      assert_equal ["overdue-debt"], checks
    end
  end

  def test_empty_checks_list_runs_nothing
    with_checkout({ "source.py" => "# TODO(debt: 2000-01-01)\n" }) do |dir|
      assert_empty call(dir, { "checks" => [] })
    end
  end

  def test_unknown_check_type_raises
    with_checkout(WORKFLOW) do |dir|
      error = assert_raises(Debt::Error) { call(dir, { "checks" => [{ "type" => "nope" }] }) }

      assert_match(/unknown check 'nope'/, error.message)
    end
  end

  def test_invalid_checks_shape_raises
    with_checkout(WORKFLOW) do |dir|
      assert_raises(Debt::Error) { call(dir, { "checks" => ["overdue-debt"] }) }
    end
  end

  def test_raises_outside_a_git_checkout
    Dir.mktmpdir do |dir|
      assert_raises(Debt::Error) { call(dir) }
    end
  end

  def test_raises_when_root_is_a_subdirectory_of_the_checkout
    with_checkout(WORKFLOW.merge("sub/a.py" => "x = 1\n")) do |dir|
      assert_raises(Debt::Error) { call(File.join(dir, "sub")) }
    end
  end
end
