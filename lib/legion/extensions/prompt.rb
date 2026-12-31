# frozen_string_literal: true

require 'legion/data'
require 'legion/json'
require 'legion/json/helper'
require 'legion/logging/helper'
require 'legion/extensions/prompt/version'
require 'legion/extensions/prompt/helpers/template_renderer'

module Legion
  module Extensions
    module Prompt
      extend Legion::Extensions::Core if Legion::Extensions.const_defined?(:Core, false)

      class StorageUnavailable < StandardError; end

      module Data
        module Model
        end
      end

      # The reminder cop flags every literal true; the immutable 001-003 migrations are shipped.
      def self.data_required? # rubocop:disable Legion/Extension/DataRequiredWithoutMigrations
        true
      end
    end
  end
end

require 'legion/extensions/prompt/runners/prompt'
require 'legion/extensions/prompt/client'
