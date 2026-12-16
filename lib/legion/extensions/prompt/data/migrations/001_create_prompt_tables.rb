# frozen_string_literal: true

Sequel.migration do
  change do
    create_table(:prompts) do
      primary_key :id
      String :name, null: false, unique: true, size: 255
      String :description, text: true
      DateTime :created_at
      DateTime :updated_at
    end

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

    create_table(:prompt_tags) do
      primary_key :id
      foreign_key :prompt_id, :prompts, null: false
      String :tag, null: false, size: 100
      foreign_key :version_id, :prompt_versions, null: false
      DateTime :created_at
      unique %i[prompt_id tag]
    end
  end
end
