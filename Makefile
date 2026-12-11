CLAUDE_COMMANDS := $(HOME)/.claude/commands
COMMANDS := $(wildcard commands/*.md)
LINKS := $(patsubst commands/%.md,$(CLAUDE_COMMANDS)/%.md,$(COMMANDS))

CLAUDE_SKILLS := $(HOME)/.claude/skills
SKILLS_SRC    := $(wildcard skills/*)
SKILL_LINKS   := $(patsubst skills/%,$(CLAUDE_SKILLS)/%,$(SKILLS_SRC))

# Daylite local MCP (Daylite.app 2026.44 Direct+). See docs/adr/0003-mcp-registration-is-a-recipe.md
DAYLITE_BRIDGE  := /Applications/Daylite.app/Contents/MacOS/DayliteMCPBridge
DAYLITE_MCPB    := /Applications/Daylite.app/Contents/Resources/Daylite.mcpb
CLAUDE_APP_EXT  := $(HOME)/Library/Application Support/Claude/Claude Extensions/local.mcpb.marketcircle.daylite

# Usage: make protect-main REPO=MichaelRWolf/repo-name
REPO ?= $(error REPO is required: make protect-main REPO=owner/repo-name)

# Bare `make` fails: every run names its target
.DEFAULT_GOAL := no-target

.PHONY: no-target help install uninstall install-skills uninstall-skills install-mcp uninstall-mcp install-pre-commit-hooks uninstall-pre-commit-hooks status protect-main

no-target:
	@echo "No target given. Run 'make help' to list targets." >&2
	@exit 1

install: install-skills install-mcp install-pre-commit-hooks

uninstall: uninstall-skills uninstall-mcp uninstall-pre-commit-hooks

install-skills: $(CLAUDE_COMMANDS) $(CLAUDE_SKILLS)
	@for f in $(COMMANDS); do \
		n=$$(basename $$f); \
		if [ "$$(readlink $(CLAUDE_COMMANDS)/$$n)" = "$(CURDIR)/$$f" ]; then \
			echo "  ok:      command $$n"; \
		else \
			ln -sf "$(CURDIR)/$$f" "$(CLAUDE_COMMANDS)/$$n" && echo "  linked:  command $$n"; \
		fi; \
	done
	@for d in $(SKILLS_SRC); do \
		n=$$(basename $$d); \
		if [ "$$(readlink $(CLAUDE_SKILLS)/$$n)" = "$(CURDIR)/$$d" ]; then \
			echo "  ok:      skill   $$n"; \
		else \
			ln -sf "$(CURDIR)/$$d" "$(CLAUDE_SKILLS)/$$n" && echo "  linked:  skill   $$n"; \
		fi; \
	done
	@echo "Installed $(words $(COMMANDS)) command(s) and $(words $(SKILLS_SRC)) skill(s)"

$(CLAUDE_COMMANDS) $(CLAUDE_SKILLS):
	mkdir -p $@

uninstall-skills:
	@for f in $(COMMANDS); do \
		n=$$(basename $$f); \
		if [ -L "$(CLAUDE_COMMANDS)/$$n" ]; then \
			rm "$(CLAUDE_COMMANDS)/$$n" && echo "  removed: command $$n"; \
		else \
			echo "  skip:    command $$n (not linked)"; \
		fi; \
	done
	@for d in $(SKILLS_SRC); do \
		n=$$(basename $$d); \
		if [ -L "$(CLAUDE_SKILLS)/$$n" ]; then \
			rm "$(CLAUDE_SKILLS)/$$n" && echo "  removed: skill   $$n"; \
		else \
			echo "  skip:    skill   $$n (not linked)"; \
		fi; \
	done

install-mcp:
	@if ! command -v claude >/dev/null 2>&1; then \
		echo "skip: claude CLI not installed"; \
	elif [ ! -x "$(DAYLITE_BRIDGE)" ]; then \
		echo "skip: Daylite bridge missing ($(DAYLITE_BRIDGE))"; \
	elif claude mcp get daylite >/dev/null 2>&1; then \
		echo "ok:   claude(1) daylite already registered"; \
	else \
		claude mcp add --scope user daylite -- "$(DAYLITE_BRIDGE)" && echo "added: claude(1) daylite (user scope)"; \
	fi
	@if [ -d "$(CLAUDE_APP_EXT)" ]; then \
		echo "ok:   Claude.app daylite extension installed"; \
	elif [ -f "$(DAYLITE_MCPB)" ]; then \
		echo "open: click Install in Claude.app, then quit and reopen it once"; \
		open "$(DAYLITE_MCPB)"; \
	else \
		echo "skip: Daylite.mcpb missing (turn on AI Integration in Daylite first)"; \
	fi

uninstall-mcp:
	@if command -v claude >/dev/null 2>&1 && claude mcp get daylite >/dev/null 2>&1; then \
		claude mcp remove daylite -s user; \
	else \
		echo "skip: claude(1) daylite not registered"; \
	fi
	@echo "note: remove the Claude.app extension in Claude.app > Settings > Extensions"

protect-main:
	gh api repos/$(REPO)/branches/main/protection \
	  --method PUT \
	  --field required_status_checks=null \
	  --field enforce_admins=true \
	  --field required_pull_request_reviews=null \
	  --field restrictions=null \
	  --field allow_force_pushes=false \
	  --field allow_deletions=false
	@echo "Protected main branch of $(REPO)"

status:
	@echo "Commands dir: $(CLAUDE_COMMANDS)"
	@for f in $(LINKS); do \
		if [ -L "$$f" ]; then echo "  [linked]  $$(basename $$f)"; \
		else echo "  [missing] $$(basename $$f)"; fi; \
	done
	@echo "Skills dir:   $(CLAUDE_SKILLS)"
	@for f in $(SKILL_LINKS); do \
		if [ -L "$$f" ]; then echo "  [linked]  $$(basename $$f)"; \
		else echo "  [missing] $$(basename $$f)"; fi; \
	done

	@echo "MCP daylite (claude(1)):"; \
	if command -v claude >/dev/null 2>&1 && claude mcp get daylite >/dev/null 2>&1; then echo "  [registered] user scope"; else echo "  [missing]"; fi
	@echo "MCP daylite (Claude.app):"; \
	if [ -d "$(CLAUDE_APP_EXT)" ]; then echo "  [installed]"; else echo "  [missing]"; fi
	@if [ ! -x "$(DAYLITE_BRIDGE)" ]; then echo "MCP daylite: [bridge missing] $(DAYLITE_BRIDGE)"; fi

install-pre-commit-hooks:
	pre-commit install

uninstall-pre-commit-hooks:
	pre-commit uninstall

help:
	@echo "Usage: make <target>"
	@echo ""
	@echo "Umbrellas:"
	@echo "  install                     Run every install-* target"
	@echo "  uninstall                   Run every uninstall-* target"
	@echo ""
	@echo "Install/uninstall pairs:"
	@echo "  install-skills              Link commands and skills into ~/.claude"
	@echo "  uninstall-skills            Remove those command and skill links"
	@echo "  install-mcp                 Register Daylite MCP with claude(1) and Claude.app"
	@echo "  uninstall-mcp               Unregister Daylite MCP from claude(1); Claude.app extension stays"
	@echo "  install-pre-commit-hooks    Install pre-commit git hooks in this repo"
	@echo "  uninstall-pre-commit-hooks  Remove pre-commit git hooks from this repo"
	@echo ""
	@echo "Other:"
	@echo "  status                      Show linked/missing state for skills, commands, and Daylite MCP"
	@echo "  protect-main                Protect main branch of REPO (REPO=owner/repo required)"
	@echo "  help                        Show this message"
	@echo ""
	@echo "Commands install-skills links into $(CLAUDE_COMMANDS):"
	@for f in $(COMMANDS); do echo "  $$(basename $$f)"; done
	@echo "Skills install-skills links into $(CLAUDE_SKILLS):"
	@for d in $(SKILLS_SRC); do echo "  $$(basename $$d)"; done
