# frozen_string_literal: true

require_relative "lib/siftly/behavior/version"

Gem::Specification.new do |spec|
  spec.name = "siftly-behavior"
  spec.version = Siftly::Behavior::VERSION
  spec.authors = ["Tomos Rees"]

  spec.summary = "Request-behavior filters for the Siftly spam filtering core."
  spec.description = "Siftly::Behavior provides honeypot, speed, duplicate-fingerprint, and IP burst filters for form submissions."
  spec.homepage = "https://github.com/tomosjohnrees/siftly-behavior"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2"

  spec.metadata["source_code_uri"] = spec.homepage

  spec.files = Dir.glob("{lib,test}/**/*") + %w[Gemfile LICENSE README.md Rakefile siftly-behavior.gemspec]
  spec.require_paths = ["lib"]

  spec.add_dependency "siftly", "~> 0.1.0"

  spec.add_development_dependency "minitest", "= 6.0.2"
  spec.add_development_dependency "rake", "~> 13.0"
end
