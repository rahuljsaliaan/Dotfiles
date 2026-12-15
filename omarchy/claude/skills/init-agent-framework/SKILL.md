---
name: init-agent-framework
description: Use when asked to initialize or upgrade a new or existing project with the agent framework (CLAUDE.md hooks, learnings.md, impossible.md, and .claude/ folders).
---

# Init agent framework

Sets up a project so the agent learns from its corrections and records where it hits its limits:

| Path | Role | Written when |
|---|---|---|
| `CLAUDE.md` | Startup hooks: two short sections pointing at the two logs | Missing (created) or missing a section (that section appended) |
| `learnings.md` | Slop meter: one entry per undo, revert or fix the user asks for | Missing |
| `impossible.md` | Ceiling tracker: one entry per failed or blocked task, tagged with one root cause | Missing |
| `.claude/rules/` | Rule files, so `CLAUDE.md` stays under 200 lines. Claude Code loads each at launch, or only for matching files when it has a `paths:` list in its frontmatter | Missing |
| `.claude/agents/` | Project subagents | Missing |
| `.claude/agents/test-author.md` | Optional starter Test Author subagent | Missing, and the user says yes |

**Iron rule:** never overwrite, reorder, reformat or delete existing content in `CLAUDE.md`, `learnings.md` or `impossible.md`.
Check before every write, so the skill is safe to run on any repo, any number of times.

The exact file contents live in this skill's `templates/` folder. `T` below is that folder:
`T=~/.claude/skills/init-agent-framework/templates`. Copy from it. Don't retype the templates.

## 1. Inspect the repo root

```sh
ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd); cd "$ROOT"
ls -la CLAUDE.md .claude/CLAUDE.md learnings.md impossible.md .claude .claude/rules .claude/agents .claude/agents/test-author.md 2>&1
[ -f CLAUDE.md ] && { wc -l CLAUDE.md; grep -nE '^## (Session Startup & Feedback Loop|Failure & Ceiling Tracking)$' CLAUDE.md; }
```

- **Not a git repo:** say so and ask before setting up the current folder.
- **The project keeps its instructions in `.claude/CLAUDE.md` and has no root `CLAUDE.md`:** use `.claude/CLAUDE.md` in step 4, so the project doesn't end up with two instruction files.

## 2. Create the two logs, only if missing

```sh
[ -e learnings.md ]  || cp "$T/learnings.md"  learnings.md
[ -e impossible.md ] || cp "$T/impossible.md" impossible.md
```

Line 1 of each is the standing instruction, and its entry template sits in an HTML comment beneath. An existing file is skipped as it is,
even when it looks different from the template.

## 3. Create the folders, only if missing

```sh
for d in .claude/rules .claude/agents; do
  [ -d "$d" ] || { mkdir -p "$d" && touch "$d/.gitkeep"; }
done
```

The `.gitkeep` keeps a new, empty folder in git. Only a folder this skill creates gets one.

## 4. Add the startup hooks to CLAUDE.md

`F` is `CLAUDE.md`, or `.claude/CLAUDE.md` per step 1.

- **`F` is missing:** the block below creates it with a `# CLAUDE.md` heading, then both sections.
- **`F` exists:** for each section whose heading line (`## Session Startup & Feedback Loop`, `## Failure & Ceiling Tracking`) is missing
  from `F`, append that template at the end of the file, after one blank line. Touch nothing else in the file. A section already there
  stays as it is, even when its wording differs.

```sh
[ -e "$F" ] || printf '# CLAUDE.md\n' > "$F"
add() { grep -qxF "$1" "$F" || { [ -s "$F" ] && [ -n "$(tail -c1 "$F")" ] && echo >> "$F"; echo >> "$F"; cat "$2" >> "$F"; }; }
add '## Session Startup & Feedback Loop' "$T/claude-feedback-loop.md"
add '## Failure & Ceiling Tracking'      "$T/claude-ceiling-tracking.md"
```

The two sections together are 10 lines. When `F` ends up over 200 lines, say so in the summary and suggest moving rules that apply to
only part of the code into `.claude/rules/`. Don't move anything yourself.

## 5. Offer the Test Author subagent

When `.claude/agents/test-author.md` is missing, ask once whether to add the starter Test Author subagent (it writes tests that pin a
change's behaviour and never edits production code). Only on a yes: `cp "$T/test-author.md" .claude/agents/test-author.md`.
If it already exists, skip it.

## 6. Report

End with this checklist, every path in exactly one line:

```
Created:  <paths>
Updated:  <paths and what was appended>
Skipped (already there):  <paths>
```

Add the over-200-lines note from step 4 if it applies. Commit nothing: say the files are ready to review and commit.

## Common mistakes

| Mistake | Instead |
|---|---|
| Rewriting an existing `learnings.md` or `impossible.md` "to match the template" | Skip it as it is |
| Replacing `CLAUDE.md`, or inserting the sections at the top | Append the missing ones at the end |
| Matching a heading loosely (`grep -i learnings`) and skipping a section that isn't there | Match the exact heading line (`grep -qxF`) |
| Adding a second `CLAUDE.md` beside an existing `.claude/CLAUDE.md` | Use the one the project already has |
| Typing the line-1 instructions from memory | Copy the files from `templates/` |
