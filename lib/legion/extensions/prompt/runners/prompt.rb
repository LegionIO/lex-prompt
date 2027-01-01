# frozen_string_literal: true

module Legion
  module Extensions
    module Prompt
      module Runners
        module Prompt
          extend self

          include Legion::Logging::Helper

          def create_prompt(name:, template:, description: nil, model_params: {}, **)
            result = Legion::Extensions::Prompt::Data::Model::Prompt.create_prompt(
              name: name, template: template, description: description, model_params: model_params
            )
            log.info "[prompt] action=create prompt_id=#{result[:prompt_id]} version=#{result[:version]}"
            result
          end

          def update_prompt(name:, template:, model_params: {}, **)
            result = Legion::Extensions::Prompt::Data::Model::Prompt.update_prompt(
              name: name, template: template, model_params: model_params
            )
            log.info "[prompt] action=update version=#{result[:version]}" if result[:updated]
            log.debug '[prompt] action=update result=no_change' if result[:reason] == 'no_change'
            result
          end

          def get_prompt(name:, version: nil, tag: nil, **)
            Legion::Extensions::Prompt::Data::Model::Prompt.get_prompt(name: name, version: version, tag: tag)
          end

          def list_prompts(**)
            Legion::Extensions::Prompt::Data::Model::Prompt.list_prompts
          end

          def tag_prompt(name:, tag:, version: nil, **)
            result = Legion::Extensions::Prompt::Data::Model::Prompt.tag_prompt(name: name, tag: tag, version: version)
            log.info "[prompt] action=tag version=#{result[:version]}" if result[:tagged]
            result
          end

          def render_prompt(name:, variables: {}, version: nil, tag: nil, **)
            prompt = get_prompt(name: name, version: version, tag: tag)
            if prompt[:error]
              prompt
            else
              log.debug "[prompt] action=render version=#{prompt[:version]} variables=#{variables.size}"
              { rendered:       Legion::Extensions::Prompt::Helpers::TemplateRenderer.render(prompt[:template], variables: variables),
                prompt_version: prompt[:version] }
            end
          end
        end
      end
    end
  end
end
