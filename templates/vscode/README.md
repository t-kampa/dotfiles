# VS Code Settings

Template, not symlinked: VS Code and its extensions rewrite `settings.json` constantly, which would turn every UI toggle into a repo diff. Copy once, then let VS Code own the file.

## Global settings

- [settings.json](settings.json) → copy to `~/Library/Application Support/Code/User/settings.json`

## Project settings

coming soon... Project-specific settings will live here too, named `<project>.settings.json` (e.g. `nextjs.settings.json`). Copy the relevant one into the project's `.vscode/settings.json` as needed.
