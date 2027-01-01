# frozen_string_literal: true

module Legion
  module Extensions
    module Prompt
      module Data
        module Model
          class PromptTag < ::Sequel::Model
            include Legion::Logging::Helper
            extend Legion::Logging::Helper

            def self.write_tag(prompt_id:, tag:, version_id:, **)
              dataset.insert_conflict(target: %i[prompt_id tag], update: { version_id: version_id })
                     .insert(prompt_id: prompt_id, tag: tag, version_id: version_id, created_at: Time.now.utc)
            end

            def self.version_id_for(prompt_id:, tag:, **)
              first(prompt_id: prompt_id, tag: tag)&.values&.fetch(:version_id)
            end
          end
        end
      end
    end
  end
end
