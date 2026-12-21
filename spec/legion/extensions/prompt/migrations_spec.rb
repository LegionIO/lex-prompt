# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Legion::Extensions::Prompt, 'migrations' do
  let(:database) { Sequel.sqlite }
  let(:migration_path) { File.expand_path('../../../../lib/legion/extensions/prompt/data/migrations', __dir__) }
  let(:client) { Legion::Extensions::Prompt::Client.new(db: database) }

  before { Sequel::Migrator.run(database, migration_path) }
  after { database.disconnect }

  it 'preserves stored versions and updated tags when startup checks migrations again' do
    client.create_prompt(name: 'greeting', template: 'Hello {{name}}')
    client.tag_prompt(name: 'greeting', tag: 'stable', version: 1)
    client.update_prompt(name: 'greeting', template: 'Welcome {{name}}', model_params: { temperature: 0.2 })
    client.tag_prompt(name: 'greeting', tag: 'stable', version: 2)

    Sequel::Migrator.run(database, migration_path)

    expect(client.get_prompt(name: 'greeting', version: 1)).to include(template: 'Hello {{name}}')
    expect(client.get_prompt(name: 'greeting', tag: 'stable')).to include(version: 2, model_params: { temperature: 0.2 })
    expect(client.render_prompt(name: 'greeting', tag: 'stable', variables: { name: 'Alice' }))
      .to eq(rendered: 'Welcome Alice', prompt_version: 2)
  end

  it 'rejects duplicate immutable version numbers without changing the original version' do
    client.create_prompt(name: 'greeting', template: 'Original')
    version = database[:prompt_versions].first.except(:id)

    expect { database[:prompt_versions].insert(version.merge(template: 'Conflicting')) }
      .to raise_error(Sequel::UniqueConstraintViolation)
    expect(client.get_prompt(name: 'greeting', version: 1)).to include(template: 'Original')
  end

  it 'prevents a tag from referencing a missing version' do
    prompt = client.create_prompt(name: 'greeting', template: 'Original')

    expect { database[:prompt_tags].insert(prompt_id: prompt[:prompt_id], tag: 'stable', version_id: -1) }
      .to raise_error(Sequel::ForeignKeyConstraintViolation)
    expect(client.get_prompt(name: 'greeting', tag: 'stable')).to eq(error: 'version_not_found')
  end

  it 'rolls back dependent tables in order without removing unrelated data' do
    database.create_table(:unrelated_records) { String :value }
    database[:unrelated_records].insert(value: 'preserved')
    client.create_prompt(name: 'greeting', template: 'Original')
    client.tag_prompt(name: 'greeting', tag: 'stable')

    Sequel::Migrator.run(database, migration_path, target: 2)
    expect(database.tables.grep(/^prompt/)).to contain_exactly(:prompts, :prompt_versions)

    Sequel::Migrator.run(database, migration_path, target: 1)
    expect(database.tables.grep(/^prompt/)).to eq([:prompts])

    Sequel::Migrator.run(database, migration_path, target: 0)
    expect(database.tables.grep(/^prompt/)).to be_empty

    Sequel::Migrator.run(database, migration_path)

    expect(database[:unrelated_records].all).to eq([{ value: 'preserved' }])
    expect(client.list_prompts).to eq([])
    expect(client.create_prompt(name: 'greeting', template: 'Fresh')).to include(created: true, version: 1)
  end
end
