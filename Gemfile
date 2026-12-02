# frozen_string_literal: true

source 'https://rubygems.org'

gemspec

gem 'irb'
gem 'rake', '~> 13.0'

# Curated dev/CI tooling — pulls in rubocop, reek, flog, flay, simplecov,
# undercover (and brakeman/bundler-audit/ruby_audit which a pure gem
# doesn't invoke but the install overhead is negligible). All pins live
# in the meta-gem; bumping a tool here is
# `bundle update guardian-ci`.
# https://github.com/fluence-eu/guardian-ci
gem 'guardian-ci', require: false
