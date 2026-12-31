# frozen_string_literal: true

module Legion
  module Extensions
    module Prompt
      class Client
        include Legion::Extensions::Prompt::Runners::Prompt

        def initialize(db: nil, **)
          unless %i[Prompt PromptVersion PromptTag].all? { |name| Legion::Extensions::Prompt::Data::Model.const_defined?(name, false) }
            raise Legion::Extensions::Prompt::StorageUnavailable,
                  'Load the prompt named models with Legion::Data::Models.load_extension after native Data setup and migrations'
          end
          return if db.nil?

          unless db.equal?(Legion::Data.connection) && db.equal?(Legion::Extensions::Prompt::Data::Model::Prompt.db)
            raise ArgumentError, 'db: must be the active Legion::Data store; configure native Data, load prompt models, and omit db:'
          end

          log.warn '[prompt] action=client legacy_db=true; omit db: after native model loading'
        end
      end
    end
  end
end
