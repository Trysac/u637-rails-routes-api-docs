# frozen_string_literal: true

# Factory-owned file: agents must not edit it. The gem's runtime dependencies are added by
# `ruby scripts/add_dependency.rb`; its version lives in the file read below (the release manager).
#
# The version is read from the file, not required: Bundler evaluates this gemspec before SimpleCov starts, and a
# required version.rb would count as uncovered. The optional carriage return keeps the match on a CRLF checkout.
Gem::Specification.new do |spec|
  spec.name = "u637-rails-routes-api-docs"
  version_file = File.join(__dir__, "lib/trysac/rails_routes_api_docs/version.rb")
  spec.version = File.read(version_file)[/^\s*VERSION = "([^"]+)"\r?$/, 1]
  spec.authors = ["Miguel Gomez"]
  spec.summary = <<~SUMMARY.split.join(" ")
    Builds OpenAPI 3.1 and Markdown reference pages from the routes of a Rails application and comments
    above controller actions
  SUMMARY
  # `gem build --strict` (the lint gate) warns when the description repeats the summary.
  spec.description = "#{spec.summary} A Ruby library built by the Trysac software factory."
  spec.homepage = "https://github.com/Trysac/u637-rails-routes-api-docs"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 4.0"

  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir["lib/**/*.rb", "CHANGELOG.md", "LICENSE", "README.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "rails", ">=8.1", "<9"
end
