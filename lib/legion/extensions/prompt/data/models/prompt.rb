# frozen_string_literal: true

module Legion
  module Extensions
    module Prompt
      module Data
        module Model
          class Prompt < ::Sequel::Model
            include Legion::Logging::Helper
            extend Legion::Logging::Helper

            def self.create_prompt(name:, template:, description: nil, model_params: {}, **)
              now = Time.now.utc
              prompt_id = insert(name: name, description: description, created_at: now, updated_at: now)
              Legion::Extensions::Prompt::Data::Model::PromptVersion.write_version(
                prompt_id: prompt_id, version: 1, template: template, model_params: model_params, created_at: now
              )
              { created: true, name: name, version: 1, prompt_id: prompt_id }
            end

            def self.update_prompt(name:, template:, model_params: {}, **)
              prompt = first(name: name)
              return { error: 'not_found' } unless prompt

              latest = Legion::Extensions::Prompt::Data::Model::PromptVersion.resolve_version(prompt_id: prompt.id)
              hash = Legion::Extensions::Prompt::Helpers::TemplateRenderer.content_hash(template, model_params)
              return { updated: false, reason: 'no_change' } if latest && latest[:content_hash] == hash

              version = latest ? latest[:version] + 1 : 1
              now = Time.now.utc
              Legion::Extensions::Prompt::Data::Model::PromptVersion.write_version(
                prompt_id: prompt.id, version: version, template: template, model_params: model_params, created_at: now
              )
              prompt.update(updated_at: now)
              { updated: true, name: name, version: version }
            end

            def self.get_prompt(name:, version: nil, tag: nil, **)
              prompt = first(name: name)
              return { error: 'not_found' } unless prompt

              row = Legion::Extensions::Prompt::Data::Model::PromptVersion.resolve_version(prompt_id: prompt.id, version: version, tag: tag)
              return { error: 'version_not_found' } unless row

              log.debug "[prompt] action=read prompt_id=#{prompt.id} version=#{row[:version]}"
              { name: name, version: row[:version], template: row[:template],
                model_params: Legion::Extensions::Prompt::Data::Model::PromptVersion.deserialize_params(raw: row[:model_params]),
                content_hash: row[:content_hash], created_at: row[:created_at] }
            end

            def self.list_prompts(**)
              prompts = all.map do |prompt|
                latest = Legion::Extensions::Prompt::Data::Model::PromptVersion.resolve_version(prompt_id: prompt.id)
                { name: prompt[:name], description: prompt[:description],
                  latest_version: latest ? latest[:version] : nil, updated_at: prompt[:updated_at] }
              end
              log.debug "[prompt] action=list count=#{prompts.size}"
              prompts
            end

            def self.tag_prompt(name:, tag:, version: nil, **)
              prompt = first(name: name)
              return { error: 'not_found' } unless prompt

              row = Legion::Extensions::Prompt::Data::Model::PromptVersion.resolve_version(prompt_id: prompt.id, version: version)
              return { error: 'version_not_found' } unless row

              Legion::Extensions::Prompt::Data::Model::PromptTag.write_tag(prompt_id: prompt.id, tag: tag, version_id: row[:id])
              { tagged: true, name: name, tag: tag, version: row[:version] }
            end
          end
        end
      end
    end
  end
end
