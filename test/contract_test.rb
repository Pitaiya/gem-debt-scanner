# frozen_string_literal: true

require "test_helper"
require "parrot"

# Runs this scanner through parrot, the way the parrot image does. This is
# the only place where parrot is used; the scanner has no code dependency on it.
class ContractTest < Minitest::Test
  include RepoHelper

  def setup
    Parrot::Scanners.reset!
  end

  def test_parrot_discovers_the_scanner_by_file_convention
    assert_includes Parrot::Scanners.all.keys, "debt"
  end

  def test_parrot_completes_the_findings
    files = {
      "service.yaml" => "id: billing\ncriticality: high\ndependencies: [auth]\n",
      "source.py" => "# TODO(debt: 2000-01-01): remove\n"
    }
    with_checkout(files) do |dir|
      report = Parrot::Runner.new(root: dir, today: Date.new(2026, 2, 1)).run("debt")
      finding = report[:findings].find { |f| f[:check] == "overdue-debt" }

      assert_equal "billing", finding[:service_id]
      assert_equal "high", finding[:criticality]
      assert_equal ["auth"], finding[:dependencies]
      assert_equal 64, finding[:fingerprint].size
      assert_equal({ scanner: "debt" }, finding[:source])
    end
  end

  def test_fingerprint_is_stable_when_the_annotation_moves
    first = "# TODO(debt: 2000-01-01): remove\n"
    moved = "x = 1\ny = 2\n# TODO(debt: 2000-01-01): remove\n"

    assert_equal fingerprint_for(first), fingerprint_for(moved)
  end

  def fingerprint_for(source)
    files = { "service.yaml" => "id: billing\n", "source.py" => source }
    with_checkout(files) do |dir|
      report = Parrot::Runner.new(root: dir, today: Date.new(2026, 2, 1)).run("debt")
      report[:findings].find { |f| f[:check] == "overdue-debt" }[:fingerprint]
    end
  end
end
