# frozen_string_literal: true

Sequel.migration do
  change do
    create_table(:prompt_versions) do
      primary_key :id
      foreign_key :prompt_id, :prompts, null: false
      Integer :version, null: false
      String :template, text: true, null: false
      String :variables_schema, text: true
      String :model_params, text: true
      String :content_hash, size: 64, null: false
      DateTime :created_at
      unique %i[prompt_id version]
    end
  end
end
