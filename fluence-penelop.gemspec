# frozen_string_literal: true

require_relative 'lib/fluence/penelop/version'

Gem::Specification.new do |spec|
  spec.name = 'fluence-penelop'
  spec.version = Fluence::Penelop::VERSION
  spec.authors = ['Jonathan PHILIPPE']
  spec.email = ['jphilippe@fluence.eu']

  spec.summary = 'Import and export Penelop XML files'
  spec.description = 'Ruby gem for importing and exporting XML files compliant with the ' \
                     'penelop.org standard. Penelop is a French financial data exchange format ' \
                     'used by wealth management platforms for life insurance, capitalization, ' \
                     'and securities accounts.'
  spec.homepage = 'https://github.com/fluence-eu/fluence-penelop'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 3.1.0'

  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = 'https://github.com/fluence-eu/fluence-penelop'
  spec.metadata['changelog_uri'] = 'https://github.com/fluence-eu/fluence-penelop/blob/main/CHANGELOG.md'
  spec.metadata['rubygems_mfa_required'] = 'true'

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ test/ spec/ features/ .git .github appveyor Gemfile])
    end
  end
  spec.bindir = 'exe'
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ['lib']

  # Runtime dependencies
  spec.add_dependency 'bigdecimal', '~> 3.1'
  spec.add_dependency 'nokogiri', '~> 1.15'

  # Development dependencies
  spec.add_development_dependency 'rspec', '~> 3.12'
  spec.add_development_dependency 'rubocop', '~> 1.50'
  spec.add_development_dependency 'simplecov', '~> 0.22'
  spec.add_development_dependency 'yard', '~> 0.9'
end
