# lex-prompt

Framework guidance: [AGENTS.md](../../AGENTS.md) and
[LegionIO coding standards](../../docs/legionio-standards.md).

## What Is This Gem?

Versioned prompt management for LegionIO. Stores LLM prompt templates with immutable versioning, tagged releases, and `{{variable}}` substitution. Content-hash deduplication prevents spurious version creation.

**Gem**: `lex-prompt`
**Version**: 0.2.5
**Namespace**: `Legion::Extensions::Prompt`

## File Structure

```
lib/legion/extensions/prompt/
  version.rb
  data/migrations/
    001_create_prompts.rb
    002_create_prompt_versions.rb
    003_create_prompt_tags.rb
  helpers/
    template_renderer.rb  # ERB rendering + content_hash(template, model_params)
  runners/
    prompt.rb             # create_prompt, update_prompt, get_prompt, list_prompts,
                          # tag_prompt, render_prompt
  client.rb
spec/
  (5 spec files)
```

## Key Design Decisions

- Content hashing (SHA256 of template + model_params) prevents duplicate versions — `update_prompt` returns `{ updated: false, reason: 'no_change' }` on identical content
- Tags are upserted (`insert_conflict`) — re-tagging an existing tag updates the target version
- `render_prompt` calls `get_prompt` first; returns the error hash unmodified if prompt/version not found
- `model_params` is serialized to JSON for storage, deserialized with symbol keys on retrieval
- Named `Data::Model::Prompt`, `PromptVersion`, and `PromptTag` own persistence; the runner passes no database handles.
- Clients use explicitly required named models bound through the native Data lifecycle; construction never sets up or migrates Data.
- The legacy `db:` argument checks the active native store only at construction; calls use the currently loaded named models.
- The extension declares `data_required?` and specs apply the same three migrations as framework startup.

## Development

```bash
bundle install
bundle exec rspec
bundle exec rubocop
```
