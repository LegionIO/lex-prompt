# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Legion::Extensions::Prompt, 'migrations' do
  let(:client) { Legion::Extensions::Prompt::Client.new }

  it 'preserves versions, IDs and updated tags through repeated native model loading and migrations' do
    created = client.create_prompt(name: 'greeting', template: 'Hello {{name}}')
    client.tag_prompt(name: 'greeting', tag: 'stable', version: 1)
    client.update_prompt(name: 'greeting', template: 'Welcome {{name}}', model_params: { temperature: 0.2 })
    client.tag_prompt(name: 'greeting', tag: 'stable', version: 2)

    expect(PromptSpec.migrate).to eq(3)
    PromptSpec.load_models

    expect(Legion::Extensions::Prompt::Data::Model::Prompt.first(name: 'greeting').id).to eq(created[:prompt_id])
    expect(client.get_prompt(name: 'greeting', version: 1)).to include(template: 'Hello {{name}}')
    expect(client.get_prompt(name: 'greeting', tag: 'stable')).to include(version: 2, model_params: { temperature: 0.2 })
    expect(client.render_prompt(name: 'greeting', tag: 'stable', variables: { name: 'Alice' }))
      .to eq(rendered: 'Welcome Alice', prompt_version: 2)
  end

  it 'retains native immutable-version and tag foreign-key constraints' do
    created = client.create_prompt(name: 'greeting', template: 'Original')
    version = Legion::Extensions::Prompt::Data::Model::PromptVersion.first.values.except(:id)

    expect { Legion::Extensions::Prompt::Data::Model::PromptVersion.insert(version.merge(template: 'Conflicting')) }
      .to raise_error(Sequel::UniqueConstraintViolation)
    expect { Legion::Extensions::Prompt::Data::Model::PromptTag.insert(prompt_id: created[:prompt_id], tag: 'stable', version_id: -1) }
      .to raise_error(Sequel::ForeignKeyConstraintViolation)
    expect(client.get_prompt(name: 'greeting', version: 1)).to include(template: 'Original')
    expect(client.get_prompt(name: 'greeting', tag: 'stable')).to eq(error: 'version_not_found')
  end

  it 'does not resolve a malformed cross-prompt tag to another prompt version' do
    first = client.create_prompt(name: 'first', template: 'First')
    second = client.create_prompt(name: 'second', template: 'Second')
    other_version = Legion::Extensions::Prompt::Data::Model::PromptVersion.first(prompt_id: second[:prompt_id])
    Legion::Extensions::Prompt::Data::Model::PromptTag.insert(prompt_id: first[:prompt_id], tag: 'crossed', version_id: other_version.id)

    expect(client.get_prompt(name: 'first', tag: 'crossed')).to eq(error: 'version_not_found')
  end

  it 'rolls back the owned schema through its original extension journal while preserving core rows' do
    client.create_prompt(name: 'greeting', template: 'Original')
    client.tag_prompt(name: 'greeting', tag: 'stable')
    journal = Legion::Data::Model::Extension.first(namespace: 'Legion::Extensions::Prompt')
    journal_id = journal.id

    expect(PromptSpec.migrate(target: 2)).to eq(2)
    expect(PromptSpec.migrate(target: 1)).to eq(1)
    expect(PromptSpec.migrate(target: 0)).to eq(0)
    expect(Legion::Data::Model::Extension[journal_id].values[:schema_version]).to eq(0)

    PromptSpec.migrate
    PromptSpec.load_models

    expect(Legion::Data::Model::Extension[journal_id]).not_to be_nil
    expect(client.list_prompts).to eq([])
    expect(client.create_prompt(name: 'greeting', template: 'Fresh')).to include(created: true, version: 1)
  ensure
    PromptSpec.migrate
    PromptSpec.load_models
  end
end
