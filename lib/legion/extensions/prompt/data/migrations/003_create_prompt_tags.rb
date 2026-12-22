# frozen_string_literal: true

Sequel.migration do
  change do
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
