# frozen_string_literal: true

require_relative "lib/parrot/scanners/debt/version"

Gem::Specification.new do |spec|
  spec.name = "gem-debt-scanner"
  spec.version = Parrot::Scanners::Debt::VERSION
  spec.summary = "Technical debt scanner for parrot"
  spec.description = "A parrot scanner plugin that reports technical debt found in a Git checkout."
  spec.license = "MIT"
  spec.authors = ["Pitaiya"]
  spec.required_ruby_version = ">= 3.4"

  spec.files = Dir["lib/**/*.rb", "LICENSE", "README.md"]

  spec.metadata["rubygems_mfa_required"] = "true"
end
