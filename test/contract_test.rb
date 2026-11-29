# frozen_string_literal: true

require "test_helper"
require "parrot"

# Runs this scanner through parrot, the way the parrot image does. This is
# the only place where parrot is used; the scanner has no code dependency on it.
class ContractTest < Minitest::Test
  include RepoHelper

  TODAY = Date.new(2026, 2, 1)
  OVERDUE = "# TODO(debt: 2000-01-01): remove\n"

  def setup
    Parrot::Scanners.reset!
  end

  def run_parrot(dir)
    Parrot::Runner.new(root: dir, today: TODAY).run(only: %w[debt])
  end

  def overdue_findings(files, untracked: {})
    with_checkout({ "service.yaml" => "id: billing\n" }.merge(files), untracked: untracked) do |dir|
      run_parrot(dir)[:findings].select { |finding| finding[:check] == "overdue-debt" }
    end
  end

  def test_parrot_discovers_the_scanner_by_file_convention
    assert_includes Parrot::Scanners.all.keys, "debt"
  end

  def test_parrot_accepts_the_declared_plugin_api_version
    assert_equal Parrot::Scanners::API_VERSION, Parrot::Scanners::Debt::API_VERSION
  end

  def test_parrot_completes_the_findings
    files = { "service.yaml" => "id: billing\ncriticality: high\ndependencies: [auth]\n", "source.py" => OVERDUE }
    with_checkout(files) do |dir|
      finding = run_parrot(dir)[:findings].find { |f| f[:check] == "overdue-debt" }

      assert_equal "billing", finding[:service_id]
      assert_equal "high", finding[:criticality]
      assert_equal ["auth"], finding[:dependencies]
      assert_equal 64, finding[:fingerprint].size
      assert_equal({ scanner: "debt" }, finding[:source])
    end
  end

  def test_fingerprint_is_stable_when_the_annotation_moves
    first = overdue_findings({ "source.py" => OVERDUE }).first[:fingerprint]
    moved = overdue_findings({ "source.py" => "x = 1\ny = 2\n#{OVERDUE}" }).first[:fingerprint]

    assert_equal first, moved
  end

  def test_repeated_annotations_in_a_file_get_distinct_fingerprints
    findings = overdue_findings({ "source.py" => OVERDUE * 3 })

    assert_equal 3, findings.map { |finding| finding[:fingerprint] }.uniq.size
  end

  def test_untracked_files_are_not_scanned
    assert_empty overdue_findings({}, untracked: { "untracked.py" => OVERDUE })
  end

  def test_the_configuration_chooses_the_checks_through_parrot
    config = "scanners:\n  debt:\n    checks:\n      - type: missing-ci-workflow\n"
    files = { ".parrot" => config, "service.yaml" => "id: s\n", "source.py" => OVERDUE }
    with_checkout(files) do |dir|
      checks = run_parrot(dir)[:findings].map { |finding| finding[:check] }

      assert_equal ["missing-ci-workflow"], checks
    end
  end
end
