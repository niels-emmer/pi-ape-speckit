# PI Agent Context

Auto-generated project guidance. Last updated: 2026-05-15

## Active Technologies

- Node.js / npm for local package management
- Markdown-based spec workflow under `.specify/` and `specs/`
- Planned Azure IaC stack: Bicep + Azure CLI

## Project Structure

```text
.specify/
specs/
package.json
AGENTS.md
```

## Commands

- `npm install`
- `az deployment sub validate --location <region> --template-file <file> --parameters @<params>`

## Code Style

- Keep specs concise, numbered, and testable.
- Keep Azure implementation subscription-scoped when possible.
- Prefer modular Bicep files with parameter files per environment.

## Recent Changes

- Initialized spec workflow scaffold.
- Added platform personas and spec conventions.
- Authored initial hub-and-spoke landing zone specs.

<!-- MANUAL ADDITIONS START -->
<!-- MANUAL ADDITIONS END -->
