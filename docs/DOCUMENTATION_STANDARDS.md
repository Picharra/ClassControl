# Documentation Standards

Rules for all Markdown documentation in this project. See `MASTER.md` for the index.

## Hard limits

| Metric | Limit | Measured with |
| --- | --- | --- |
| Words | Fewer than 4,000 | `wc -w` |
| Lines | Fewer than 4,000 | `wc -l` |

Both limits are mandatory. The exact `/goal` restriction in OpenCode/OneCode is uncertain, so the stricter interpretation is always used.

## Scope

Applies to every Markdown file, including:

- Master plans and project indexes
- Technical specifications and architecture documents
- UI/UX specifications
- Agent instructions, OpenCode/OneCode `/goal` prompts and Codex prompts
- Testing and development plans

## Writing strategy

1. Keep each document concise, structured and practical.
2. Remove repetition and filler before removing technical detail.
3. Use tables, lists and short sections instead of long prose.
4. One topic per document; put cross-cutting content in `MASTER.md`.
5. Avoid duplicating information between files; link to the source instead.
6. If a document grows too large, split it into smaller specialized files.
7. Maintain one compact master document that references every additional document.

## Splitting a document

When a file approaches either limit:

1. Identify independent sections.
2. Move each section into its own focused file under the appropriate directory.
3. Leave a short summary and a link in the original document.
4. Register every new file in the document map in `MASTER.md`.
5. Re-validate all files.

Suggested naming: `TOPIC.md` in uppercase for top-level docs, lowercase hyphenated names for supporting docs (for example `ui-guidelines.md`).

## Validation before delivery

1. Count words: `wc -w <file>`.
2. Count lines: `wc -l <file>`.
3. Verify both limits are respected.
4. If either limit is exceeded, shorten or split the document.
5. Never deliver an oversized Markdown file as final documentation.

Automated check for all files:

```bash
./scripts/check_md_limits.sh
```

The check must pass before documentation is considered complete.
