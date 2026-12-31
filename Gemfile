# frozen_string_literal: true

source 'https://rubygems.org'
gemspec

data_source = File.expand_path('.ci-dependencies/legion-data', __dir__)
gem 'legion-data', path: data_source if File.directory?(data_source) && File.file?(File.join(data_source, 'legion-data.gemspec'))

group :development do
  gem 'rspec', '~> 3.0'
  gem 'rubocop', '~> 1.0'
  gem 'rubocop-legion', '~> 0.1'
  gem 'sequel', '~> 5.0'
  gem 'sqlite3', force_ruby_platform: true
end
