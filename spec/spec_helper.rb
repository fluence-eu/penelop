# frozen_string_literal: true

require 'simplecov'
SimpleCov.start do
  add_filter '/spec/'
  add_filter '/vendor/'
  # Temporarily lowered while parser/serializer/validator are stubs
  minimum_coverage 70
  enable_coverage :branch
end

require 'fluence/penelop'

RSpec.configure do |config|
  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = '.rspec_status'

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  # Run specs in random order to surface order dependencies
  config.order = :random
  Kernel.srand config.seed

  # Focus on tagged examples
  config.filter_run_when_matching :focus

  # Allow limiting a spec run to individual examples or groups
  config.filter_run_when_matching :focus

  # Print the slowest examples
  config.profile_examples = 10 if ENV['PROFILE']
end

# Helper to load fixture files
def fixture_path(filename)
  File.join(File.dirname(__FILE__), 'fixtures', filename)
end

def load_fixture(filename)
  File.read(fixture_path(filename))
end
