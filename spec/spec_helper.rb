# frozen_string_literal: true

require 'rspec'
require 'tmpdir'
require 'fileutils'

module PromptSpec
  ORIGINAL_HOME = Dir.home.freeze
  ORIGINAL_DNS_BOOTSTRAP = ENV.fetch('LEGION_DNS_BOOTSTRAP', nil)&.freeze
  DIRECTORY = Dir.mktmpdir('lex-prompt-spec-').freeze

  class << self
    def load_models(**)
      require 'legion/extensions/prompt/data/models/prompt'
      require 'legion/extensions/prompt/data/models/prompt_version'
      require 'legion/extensions/prompt/data/models/prompt_tag'

      Legion::Data::Models.bind_model(model: Legion::Extensions::Prompt::Data::Model::Prompt)
      Legion::Data::Models.bind_model(model: Legion::Extensions::Prompt::Data::Model::PromptVersion)
      Legion::Data::Models.bind_model(model: Legion::Extensions::Prompt::Data::Model::PromptTag)
    end

    def migrate(target: nil, **)
      Legion::Data::Migration.migrate_extension(
        path: File.expand_path('../lib/legion/extensions/prompt/data/migrations', __dir__),
        namespace: 'Legion::Extensions::Prompt', name: 'prompt', target: target
      )
    end

    def setup(database: 'prompts.sqlite3', **)
      Legion::Settings[:data][:adapter] = 'sqlite'
      Legion::Settings[:data][:creds] = { database: File.join(PromptSpec::DIRECTORY, database) }
      Legion::Settings[:data][:local][:enabled] = false
      Legion::Data.setup_global
      migrate
      load_models
    end
  end
end

ENV['LEGION_DNS_BOOTSTRAP'] = 'false'
ENV['HOME'] = PromptSpec::DIRECTORY

require 'legion/logging'
Legion::Logging.setup(log_file: File.join(PromptSpec::DIRECTORY, 'prompt.log'), level: 'fatal')
require 'legion/settings'
Dir.chdir(PromptSpec::DIRECTORY) { Legion::Settings.load(config_dir: PromptSpec::DIRECTORY) }
require 'legion/extensions/prompt'
PromptSpec.setup

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.before do
    Legion::Extensions::Prompt::Data::Model::PromptTag.dataset.delete
    Legion::Extensions::Prompt::Data::Model::PromptVersion.dataset.delete
    Legion::Extensions::Prompt::Data::Model::Prompt.dataset.delete
  end

  config.after(:suite) do
    Legion::Data.shutdown
    ENV['HOME'] = PromptSpec::ORIGINAL_HOME
    ENV['LEGION_DNS_BOOTSTRAP'] = PromptSpec::ORIGINAL_DNS_BOOTSTRAP
    FileUtils.remove_entry(PromptSpec::DIRECTORY)
  end

  config.shared_context_metadata_behavior = :apply_to_host_groups
  config.order = :random
  Kernel.srand config.seed
end
