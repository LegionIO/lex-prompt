# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Legion::Extensions::Prompt::Client do
  it 'uses the native models by default without exposing implementation helpers' do
    client = described_class.new(trace_id: 'context')
    expect(client.create_prompt(name: 'native', template: 'Hello', trace_id: 'context')).to include(created: true)
    expect(client.get_prompt(name: 'native')).to include(template: 'Hello')
    expect(Legion::Extensions::Prompt::Runners::Prompt.instance_methods(false))
      .to contain_exactly(:create_prompt, :update_prompt, :get_prompt, :list_prompts, :tag_prompt, :render_prompt)
  end

  it 'accepts only the already selected store at the legacy constructor boundary' do
    client = described_class.new(db: Legion::Data.connection)
    expect(client.list_prompts).to eq([])
    expect { described_class.new(db: Object.new) }.to raise_error(ArgumentError, /active Legion::Data store/)
  end

  it 'uses the named models rebound through the native shared lifecycle' do
    client = described_class.new(db: Legion::Data.connection)
    client.create_prompt(name: 'original', template: 'Retained')
    Legion::Data.shutdown
    PromptSpec.setup(database: 'replacement.sqlite3')

    expect(client.list_prompts).to eq([])
    client.create_prompt(name: 'replacement', template: 'Separate')
    Legion::Data.shutdown
    PromptSpec.setup
    expect(client.get_prompt(name: 'original')).to include(template: 'Retained')
    expect(client.get_prompt(name: 'replacement')).to eq(error: 'not_found')
  ensure
    Legion::Data.shutdown
    PromptSpec.setup
  end
end
