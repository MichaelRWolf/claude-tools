# Glossary: claude-tools

Personal tooling repo for Claude Code -- custom skills and slash commands installed via symlinks from `~/.claude/`.

## Glossary

### Intentional pin

A `rev:` entry in `.pre-commit-config.yaml` annotated with `# pinned: <reason>` to signal that the version is deliberately held back and should not be treated as stale.

```yaml
- repo: https://github.com/astral-sh/ruff-pre-commit
  rev: v0.4.0  # pinned: needs Python 3.8 compat until ApprovalTests migrates
```

The `setup-pre-commit-hooks` skill's verify mode skips the stale-rev warning for intentional pins and displays the reason instead.

### Snippet

A self-contained YAML file under `skills/setup-pre-commit-hooks/snippets/` representing one logical group of pre-commit hooks. Each snippet is a valid `repos:` list that can be read, linted, and tested in isolation. The skill assembles a final `.pre-commit-config.yaml` by merging selected snippets' `repos:` lists.

### Skill

A directory under `skills/` containing a `SKILL.md` (with frontmatter) plus optional bundled assets (seed templates, snippets, scripts). Symlinked to `~/.claude/skills/` via `make install-skills`. Invoked as `/skill-name` in Claude Code.

Use a skill (not a command) when supporting files must travel with the instructions.

### Command

A single `.md` file under `commands/`. Symlinked to `~/.claude/commands/` via `make install-skills`. Invoked as `/command-name` in Claude Code.

Use a command (not a skill) when the instructions are fully self-contained with no supporting files.

### MCP

Model Context Protocol: an open standard for an AI app to call a server's tools. Daylite's server is `DayliteMCPBridge` (stdio, local only).

### MCPB

MCP Bundle: a `.mcpb` zip containing a `manifest.json`. Claude.app installs it as an extension. Daylite ships `Daylite.mcpb`.

### MCP registration

The entry that tells a client how to launch a server. For claude(1) it lives in `~/.claude.json` and is written by `claude mcp add`. For Claude.app it is the installed MCPB extension.

## Skill vocabulary

Preferred terms for every skill in this repo and in the daylite repo's `.claude/skills/`. Use the preferred term in SKILL.md text, prompts, and reports. The "Avoid" column lists terms that are wrong or ambiguous.

| Preferred        | Avoid               | Meaning                                                                                                                                                                                                       |
|------------------|---------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| record           | object              | A Daylite entity: person, note, project, task, opportunity. The Daylite MCP tools use "record".                                                                                                               |
| person record    | contact             | A Daylite person. "Contact" collides with Contacts.app, which the CLAUDE.md data source rule forbids.                                                                                                         |
| note record      | message, LI message | A Daylite note. "Message" means the text the user sent, not the record.                                                                                                                                       |
| message text     | message             | The text the user sent, stored verbatim as a note's `details`.                                                                                                                                                |
| KIT project      | KIT, Keep in touch  | Project record 10028, named exactly "KIT". Substring matches on "KIT" also hit "KIT 4X via LinkedIn - 2024-07" (77024), so never match on a substring. "Keep in touch" is project 449007, a different record. |
| link             | attach, add to, tag | Associate two records, for example a note record with a person record. Link tools only add links.                                                                                                             |
| unlink           | remove link         | Not available through the MCP. Only Michael can remove a link, in the Daylite GUI.                                                                                                                            |
| Daylite document | database, DB        | The open Daylite container of records that the MCP tools read and write.                                                                                                                                      |
