# frozen_string_literal: true

require 'bundler/gem_tasks'
require 'rspec/core/rake_task'
require 'rubocop/rake_task'

RSpec::Core::RakeTask.new(:spec) do |t|
  t.rspec_opts = ['--format', 'documentation']
end

RuboCop::RakeTask.new(:rubocop) do |t|
  t.options = ['--parallel']
end

desc 'Run specs with coverage'
task :coverage do
  ENV['COVERAGE'] = 'true'
  Rake::Task[:spec].invoke
end

desc 'Run all checks (specs + rubocop)'
task check: %i[spec rubocop]

task default: :spec
