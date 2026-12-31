# frozen_string_literal: true

module Legion
  module Extensions
    module Prompt
      module Data
        module Model
          class PromptVersion < ::Sequel::Model
            include Legion::Logging::Helper
            extend Legion::Logging::Helper
            extend Legion::JSON::Helper

            def self.write_version(prompt_id:, version:, template:, model_params:, created_at:, **)
              insert(prompt_id: prompt_id, version: version, template: template,
                     model_params: json_dump(model_params),
                     content_hash: Legion::Extensions::Prompt::Helpers::TemplateRenderer.content_hash(template, model_params),
                     created_at: created_at)
            end

            def self.resolve_version(prompt_id:, version: nil, tag: nil, **)
              if tag
                version_id = Legion::Extensions::Prompt::Data::Model::PromptTag.version_id_for(prompt_id: prompt_id, tag: tag)
                version_id ? where(prompt_id: prompt_id, id: version_id).first&.values : nil
              elsif version
                where(prompt_id: prompt_id, version: version).first&.values
              else
                where(prompt_id: prompt_id).reverse_order(:version).first&.values
              end
            end

            def self.deserialize_params(raw:, **)
              return {} if raw.nil? || raw.empty? || raw == '{}'

              result = json_load(raw)
              result.is_a?(Hash) ? result : {}
            rescue Legion::JSON::ParseError => e
              handle_exception(e, level: :warn, operation: :deserialize_prompt_params)
              {}
            end
          end
        end
      end
    end
  end
end
