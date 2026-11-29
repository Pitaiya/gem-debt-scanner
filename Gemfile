# frozen_string_literal: true

source "https://rubygems.org"

gemspec

group :development, :test do
  gem "minitest", "~> 5.25"
  # Used only by the contract test, to run this scanner through parrot.
  # The scanner itself has no code dependency on parrot.
  gem "parrot", git: "https://github.com/Pitaiya/parrot.git"
  gem "rake", "~> 13.0"
  gem "rubocop", "~> 1.70", require: false
end
