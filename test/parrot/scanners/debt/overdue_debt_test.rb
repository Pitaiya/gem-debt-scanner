# frozen_string_literal: true

require "test_helper"

class OverdueDebtTest < Minitest::Test
  OverdueDebt = Parrot::Scanners::Debt::OverdueDebt
  TODAY = Date.new(2026, 2, 1)

  def scan(path, content)
    Dir.mktmpdir do |dir|
      full = File.join(dir, File.basename(path))
      File.binwrite(full, content)
      OverdueDebt.scan([FileEntry.new(path, full)], today: TODAY)
    end
  end

  def test_reports_only_overdue_annotations
    source = <<~PYTHON
      # TODO: generic marker
      # TODO(debt: 2000-01-01): overdue
      # FIXME(debt: 2026-02-01): due today
      # TODO(debt: 2026-02-02): due tomorrow
      # TODO(debt: 2026-02-30): invalid date
      print("# TODO(debt: 2000-01-01)")
    PYTHON

    lines = scan("source.py", source).map { |finding| finding[:location][:line] }

    assert_equal [2], lines
  end

  def test_finding_has_the_fields_parrot_expects
    finding = scan("a.go", "// FIXME(debt: 2025-12-31): drop the adapter\n").first

    assert_equal "overdue-debt", finding[:check]
    assert_equal "medium", finding[:severity]
    assert_equal({ path: "a.go", line: 1 }, finding[:location])
    assert_equal "// FIXME(debt: 2025-12-31): drop the adapter", finding[:key]
    assert_equal "2025-12-31", finding[:evidence][:due_on]
  end

  def test_recognizes_comment_prefixes
    source = "// TODO(debt: 2000-01-01)\n# TODO(debt: 2000-01-01)\n-- TODO(debt: 2000-01-01)\n"

    lines = scan("x.sql", source).map { |finding| finding[:location][:line] }

    assert_equal [1, 2, 3], lines
  end

  def test_ignores_unlisted_extensions
    assert_empty scan("notes.md", "# TODO(debt: 2000-01-01)\n")
  end

  def test_handles_non_utf8_bytes
    finding = scan("a.py", "# TODO(debt: 2000-01-01): caf\xE9\n".b).first

    assert_predicate finding[:key], :valid_encoding?
  end
end
