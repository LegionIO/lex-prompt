# frozen_string_literal: true

require_relative 'prompt/version'
require_relative 'prompt/helpers/template_renderer'
require_relative 'prompt/runners/prompt'
require_relative 'prompt/client'

module Legion
  module Extensions
    module Prompt
      extend Legion::Extensions::Core if defined?(Legion::Extensions::Core)

      def self.data_required? # rubocop:disable Legion/Extension/DataRequiredWithoutMigrations
        true
      end
    end
  end
end
