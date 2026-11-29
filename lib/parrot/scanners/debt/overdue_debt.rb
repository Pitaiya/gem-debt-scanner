# frozen_string_literal: true

require "date"

module Parrot
  module Scanners
    module Debt
      # Reports full-line `TODO(debt: YYYY-MM-DD)` and `FIXME(debt: YYYY-MM-DD)`
      # comments whose due date is earlier than today (UTC).
      module OverdueDebt
        ID = "overdue-debt"
        MARKER = %r{\A\s*(?://|\#|--)\s*(?:TODO|FIXME)\(debt:\s*(\d{4}-\d{2}-\d{2})\)(?:\s|:|\z)}
        SOURCE_EXTENSIONS = %w[.go .java .js .jsx .kt .py .rb .rs .sh .sql .ts .tsx .yaml .yml].freeze

        def self.scan(files, today:)
          files.flat_map do |file|
            next [] unless SOURCE_EXTENSIONS.include?(File.extname(file.path))

            scan_file(file.path, file.real_path, today)
          end
        end

        def self.scan_file(path, full_path, today)
          File.foreach(full_path, encoding: "BINARY").with_index(1).filter_map do |line, line_number|
            match = MARKER.match(line)
            due_on = match && parse_date(match[1])
            next unless due_on && due_on < today

            finding(path, line_number, due_on, annotation(line))
          end
        end

        def self.parse_date(text)
          Date.iso8601(text)
        rescue Date::Error
          nil
        end

        def self.annotation(line)
          line.dup.force_encoding(Encoding::UTF_8).scrub.strip
        end

        def self.finding(path, line_number, due_on, annotation)
          {
            check: ID,
            category: "code",
            severity: "medium",
            title: "Technical debt past its due date",
            message: "Technical debt was due on #{due_on.iso8601}.",
            location: { path: path, line: line_number },
            key: annotation,
            evidence: { due_on: due_on.iso8601, annotation: annotation }
          }
        end

        private_class_method :scan_file, :parse_date, :annotation, :finding
      end
    end
  end
end
