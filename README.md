# lex-prompt

Versioned prompt management for LegionIO. Provides immutable versioned prompt storage with tagged releases, variable substitution with `{{name}}` placeholders, and content-hash deduplication.

## Overview

`lex-prompt` manages LLM prompt templates as first-class versioned artifacts. Prompts have named versions and optional tags (e.g., `stable`, `production`). Updating a prompt with unchanged content is a no-op. Variable substitution replaces `{{variable}}` placeholders; it does not evaluate Ruby code.

## Installation

```ruby
gem 'lex-prompt'
```

### Database initialization

`lex-prompt` requires a connected `legion-data` database. During extension startup,
LegionIO applies the migrations shipped in
`lib/legion/extensions/prompt/data/migrations/` and records the version in the
extension's `extensions.schema_version`. Migration 001 creates `prompts`, 002
creates `prompt_versions`, and 003 creates `prompt_tags`. This order ensures
that each foreign key references an existing table. Unique keys enforce prompt
names, version numbers per prompt, and tag names per prompt.

Start LegionIO with its database configured and connected before using
`GET /api/prompts`. This release requires `legion-data` 1.11.24 or later. The host
requires and binds the three named model classes after the existing migrations.
Both runner and client use those models; neither owns a connection.

For a CLI or embedded application using `legion-data` 1.11.26 or later that already
configured native Data and applied these migrations, explicitly require and bind
the installed model classes before constructing a client:

```ruby
require 'legion/extensions/prompt'

require 'legion/extensions/prompt/data/models/prompt'
require 'legion/extensions/prompt/data/models/prompt_version'
require 'legion/extensions/prompt/data/models/prompt_tag'

Legion::Data::Models.bind_model(model: Legion::Extensions::Prompt::Data::Model::Prompt)
Legion::Data::Models.bind_model(model: Legion::Extensions::Prompt::Data::Model::PromptVersion)
Legion::Data::Models.bind_model(model: Legion::Extensions::Prompt::Data::Model::PromptTag)
client = Legion::Extensions::Prompt::Client.new
```

Model loading performs no migration. Missing tables raise the native Data schema
error, and constructing a client before model loading raises
`Legion::Extensions::Prompt::StorageUnavailable`. Construction never configures,
connects, migrates or rebinds a database. Existing manually created tables are not
silently adopted or replaced: reconcile those schemas and the original extension
migration journal before upgrading, with a backup of existing prompt data.

The legacy `db:` keyword remains an identity assertion for the currently selected
native Data/model store only. Detached databases are rejected with migration guidance.
The assertion applies only at construction; clients use the currently loaded native
named models, including after normal lifecycle rebinding. No database handle or
client-lifetime store identity is retained. New callers omit `db:`.

The six existing runner operations remain eligible for normal fleet subscriptions.
No helper or model operation is added to the runner surface. Existing return shapes
are preserved, including the Array from `list_prompts` and string-valued `:error`
results for missing prompts or versions.

## Usage

```ruby
require 'legion/extensions/prompt'

client = Legion::Extensions::Prompt::Client.new

# Create a prompt
client.create_prompt(
  name: 'code-review',
  template: 'Review this {{language}} code for bugs:\n\n{{code}}',
  description: 'Code review prompt',
  model_params: { temperature: 0.2, max_tokens: 1000 }
)
# => { created: true, name: 'code-review', version: 1, prompt_id: 1 }

# Update (creates version 2 only if content changed)
client.update_prompt(
  name: 'code-review',
  template: 'Carefully review this {{language}} code for bugs and style:\n\n{{code}}'
)
# => { updated: true, name: 'code-review', version: 2 }

# Tag a specific version
client.tag_prompt(name: 'code-review', tag: 'stable', version: 1)

# Render with variable substitution
client.render_prompt(
  name: 'code-review',
  variables: { language: 'Ruby', code: 'def foo; end' },
  tag: 'stable'
)
# => { rendered: "Review this Ruby code for bugs:\n\ndef foo; end", prompt_version: 1 }

# Retrieve without rendering
client.get_prompt(name: 'code-review', version: 1)

# List all prompts
client.list_prompts
```

## Related Repos

- `lex-eval` — runs evaluation suites; prompts are rendered and passed to evaluators
- `lex-dataset` — versioned input/output pairs used together with prompt templates
- `lex-transformer` — named transform definitions can reference prompt templates by name
- `legion-llm` — LLM execution layer; rendered prompts are passed here for inference

## Development

The native lifecycle fixtures require `legion-data` 1.11.26 or later.

```bash
bundle install
bundle exec rspec --format json --out tmp/rspec_results.json --format progress --out tmp/rspec_progress.txt
bundle exec rubocop -A
```

## License

MIT
