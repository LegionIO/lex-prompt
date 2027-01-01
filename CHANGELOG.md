# Changelog

## [0.2.5] - 2026-12-31

### Fixed
- Require the fixed named model files and bind their actual classes through native Data without a separate model loader or selector.
- Limit the Data 1.11.26 binding requirement to development fixtures and explicit embedded setup.
- Resolve published Data in the ordinary development and CI suites; remove the temporary companion source override.

## [0.2.4] - 2026-12-31

### Changed
- Move prompt persistence to native named Data models while retaining prompt result shapes and immutable migrations.
- Support default clients after explicit native model loading; legacy db: checks the active store at construction without retaining a database handle.
- Add content-free operation logging, native JSON parsing, public helper methods, and trailing keyword context.

## [0.2.3] - 2026-12-16

### Fixed
- Ship separate migrations for prompts (001), immutable versions (002), and tags (003) so fresh installations can serve the prompt API.
- Declare the extension's data requirement so framework startup runs its migrations.
- Exercise shipped migrations instead of creating a separate test-only schema.

## [0.2.2] - 2026-03-30

### Changed
- update to rubocop-legion 0.1.7, resolve all offenses

## [0.2.1] - 2026-03-22

### Changed
- Add legion-cache, legion-crypt, legion-data, legion-json, legion-logging, legion-settings, legion-transport as runtime dependencies
- Update spec_helper with real sub-gem helper stubs

## [0.2.0] - 2026-03-20

### Added
- Eval template integration: lex-eval seeds 12 judge prompt templates via Client API on first boot
- Templates tagged `:production` for stable eval pipeline

## [0.1.0] - 2026-03-17

### Added
- `Helpers::TemplateRenderer`: `{{variable}}` interpolation, variable extraction, content hashing
- `Runners::Prompt`: create, update (immutable versioning), get (by version/tag), list, tag, render
- Content hash dedup prevents identical version creation
- Standalone `Client` class
- SQLite-backed storage with prompts, prompt_versions, and prompt_tags tables
