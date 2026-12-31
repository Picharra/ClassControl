# ClassControl Documentation Master

Single entry point for this project's documentation. Keep this file compact; details live in the specialized documents it references.

## Mandatory limits

Every Markdown (`.md`) file in this project must contain:

- **Fewer than 4,000 words**
- **Fewer than 4,000 lines**

Both limits apply at the same time. A document that reaches 4,000 in either metric is invalid and must be shortened or split.

## Document map

| Document | Purpose |
| --- | --- |
| `MASTER.md` | Entry point, index, limits and maintenance rules |
| `docs/PLANNING.md` | Approved decisions, feature status, risks and planning sign-off checklist |
| `docs/SPEC.md` | Functional requirements, acceptance criteria, feature status and navigation |
| `docs/ARCHITECTURE.md` | Modules, data model, stack evaluation and technical decisions |
| `docs/IMPLEMENTATION_ROADMAP.md` | Milestones, dependencies and tests |
| `docs/DOCUMENTATION_STANDARDS.md` | Writing, splitting and naming rules |
| `docs/AGENT_GUIDE.md` | Workflow for AI agents editing documentation |
| `scripts/check_md_limits.sh` | Automated word/line validator |

## Project structure

```text
ClassControl/
├── MASTER.md
├── docs/
│   ├── PLANNING.md
│   ├── SPEC.md
│   ├── ARCHITECTURE.md
│   ├── IMPLEMENTATION_ROADMAP.md
│   ├── DOCUMENTATION_STANDARDS.md
│   └── AGENT_GUIDE.md
└── scripts/
    └── check_md_limits.sh
```

## Validation

Run from the project root:

```bash
./scripts/check_md_limits.sh
```

The script prints word and line counts for every Markdown file and exits non-zero if any file reaches 4,000 words or 4,000 lines. Always run it before delivering documentation.

## Maintenance rules

1. Update the document map whenever a document is added, renamed or removed.
2. One topic per file; do not duplicate content between files.
3. Split a document before it approaches either limit.
4. Keep all documents coordinated and consistent with this master.
5. Never sacrifice important technical information just to shorten a document.
