# Agent Guide

Workflow for AI agents creating or editing documentation in this project.

## Before editing

1. Read `MASTER.md` for the document map and limits.
2. Read `docs/DOCUMENTATION_STANDARDS.md` for writing and splitting rules.
3. Locate the smallest document that covers the topic; prefer editing it over creating a new file.

## While editing

- Keep every Markdown file under 4,000 words and 4,000 lines.
- Preserve existing technical information; remove repetition first.
- Do not duplicate content across documents; link instead.
- Register new documents in the map in `MASTER.md`.
- Use relative links between documents.

## After editing

1. Run the validator from the project root:

   ```bash
   ./scripts/check_md_limits.sh
   ```

2. Show the validator output as evidence.
3. If a file fails, shorten or split it and run the validator again.
4. Report which files changed and the final counts.

## Prompt templates

When writing an OpenCode/OneCode `/goal` prompt or a Codex prompt, include:

```text
Keep every Markdown file under 4,000 words and 4,000 lines.
Validate with ./scripts/check_md_limits.sh before delivery.
```

## Priority

Complete, precise and compact documentation that stays compatible with AI-agent context and execution limits.
