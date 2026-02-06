# nextjs-fullstack-toolkit

**Claude Code plugin for Next.js full-stack development** — Commands, Skills, Agents, Hooks, and comprehensive Turkish documentation.

> React & Next.js 15 (App Router) + TypeScript + Tailwind CSS + shadcn/ui + Supabase + Drizzle ORM + Vercel AI SDK

---

## What Is This?

This is a **Claude Code plugin** that supercharges your Next.js development workflow. It includes:

- **10 Slash Commands** — Generate components, pages, API routes, commits, PRs with a single `/command`
- **6 Skills** — Claude automatically applies your coding standards (component patterns, API design, DB queries)
- **3 Agents** — Specialized sub-agents for code review, test generation, and security analysis
- **Hooks** — Automatic safety checks (blocks dangerous commands, warns about `console.log`, detects project type)
- **5-Module Turkish Documentation** — Complete Claude Code mastery guide

---

## Quick Start

### 1. Install the Plugin

```bash
# Clone the repo
git clone https://github.com/enesdmc0/ai-skills.git

# Symlink as a Claude Code plugin
ln -s /path/to/ai-skills ~/.claude/plugins/nextjs-toolkit
```

### 2. Use in Any Project

```bash
cd your-nextjs-project
claude

# Generate a component
/component UserCard

# Create an API route
/api-route users POST

# Commit with conventional format
/cm

# Full quality check before PR
/pr-check
```

---

## Plugin Structure

```
nextjs-fullstack-toolkit/
├── .claude-plugin/
│   └── plugin.json              # Plugin manifest
│
├── commands/                     # Slash commands (/command-name)
│   ├── gen/                      # Code generators
│   │   ├── component.md          # /component [name]
│   │   ├── page.md               # /page [route]
│   │   ├── hook.md               # /hook [name]
│   │   ├── api-route.md          # /api-route [path] [method]
│   │   └── server-action.md      # /server-action [name]
│   ├── git/                      # Git workflow
│   │   ├── cm.md                 # /cm (commit message)
│   │   ├── pr-check.md           # /pr-check (quality gate)
│   │   └── pr.md                 # /pr [title]
│   └── analyze/                  # Analysis tools
│       ├── deps.md               # /deps (dependency audit)
│       └── review-file.md        # /review-file [path]
│
├── skills/                       # Auto-triggered knowledge
│   ├── nextjs-components/        # Component standards
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── patterns.md       # 6 advanced patterns
│   │       └── form-patterns.md  # react-hook-form + zod
│   ├── api-standards/            # API route & server action rules
│   │   └── SKILL.md
│   ├── supabase-patterns/        # Auth, RLS, client setup
│   │   └── SKILL.md
│   ├── drizzle-orm/              # Schema, queries, migrations
│   │   └── SKILL.md
│   ├── git-workflow/             # Branch, commit, PR standards
│   │   └── SKILL.md
│   └── ai-sdk-patterns/          # Vercel AI SDK, RAG, streaming
│       └── SKILL.md
│
├── agents/                       # Specialized sub-agents
│   ├── code-reviewer.md          # Quality & best practices
│   ├── test-generator.md         # Test creation (Vitest/Jest)
│   └── security-analyzer.md      # OWASP Top 10 analysis
│
├── hooks/
│   └── hooks.json                # Event-driven automation
│
├── scripts/
│   └── detect-project.sh         # Auto-detect project type
│
└── docs/                         # Turkish documentation (5 modules)
    ├── modul-1-slash-komutlari.md
    ├── modul-2-rules-sistemi.md
    ├── modul-3-custom-skills.md
    ├── modul-4-hooks-otomasyon.md
    └── modul-5-ileri-seviye.md
```

---

## Commands Reference

### Code Generators (`gen/`)

| Command | Description | Model | Example |
|---------|-------------|-------|---------|
| `/component [name]` | Create React component (shadcn/ui + Tailwind) | Sonnet | `/component UserAvatar` |
| `/page [route]` | Create Next.js App Router page with metadata | Sonnet | `/page dashboard/settings` |
| `/hook [name]` | Create custom React hook with TypeScript | Sonnet | `/hook useDebounce` |
| `/api-route [path] [method]` | Create API route handler with Zod validation | Sonnet | `/api-route users POST` |
| `/server-action [name]` | Create server action with validation | Sonnet | `/server-action createUser` |

### Git Workflow (`git/`)

| Command | Description | Model | Example |
|---------|-------------|-------|---------|
| `/cm` | Generate conventional commit message and commit | **Haiku** | `/cm` |
| `/pr-check` | Run 20+ quality checks before commit | Sonnet | `/pr-check` |
| `/pr [title]` | Commit + push + create GitHub PR | Sonnet | `/pr "feat: add auth"` |

### Analysis (`analyze/`)

| Command | Description | Model | Example |
|---------|-------------|-------|---------|
| `/deps` | Dependency security audit & update analysis | Sonnet | `/deps` |
| `/review-file [path]` | Deep senior-level single file review | **Opus** | `/review-file src/app/page.tsx` |

---

## Skills Reference

Skills are **automatically triggered** by Claude based on context — you don't invoke them manually.

| Skill | Auto-Triggers When You... | What It Enforces |
|-------|--------------------------|------------------|
| **nextjs-components** | Create/edit React components | Component structure, props pattern, Server vs Client decision, Tailwind-only styling, cn() usage |
| **api-standards** | Create API routes or server actions | Zod validation, error handling, status codes, Next.js 15 async params |
| **supabase-patterns** | Work with auth or Supabase | Client setup (server/browser/middleware), OAuth flow, RLS policies |
| **drizzle-orm** | Create schemas or DB queries | Schema pattern, relations, typed queries, migration workflow |
| **git-workflow** | Commit, branch, or PR operations | Conventional Commits, branch naming, PR template |
| **ai-sdk-patterns** | Build AI/chat features | Streaming chat, structured output, RAG with pgvector, tool calling |

### Bundled References

| File | Content |
|------|---------|
| `skills/nextjs-components/references/patterns.md` | Polymorphic, Compound, Render Props, ForwardRef, Skeleton, Container patterns |
| `skills/nextjs-components/references/form-patterns.md` | react-hook-form + zod + shadcn/ui + Server Action forms |

---

## Agents Reference

Agents are **specialized sub-instances** of Claude with their own context window.

| Agent | Purpose | Model | Color | Tools |
|-------|---------|-------|-------|-------|
| **code-reviewer** | Code quality, best practices, bug detection | inherit | Blue | Read-only |
| **test-generator** | Create comprehensive tests (Vitest/Jest + RTL) | Sonnet | Green | Read + Write |
| **security-analyzer** | OWASP Top 10 vulnerability detection | **Opus** | Red | Read-only |

---

## Hooks Reference

Hooks run **automatically** on specific events:

| Event | Trigger | What It Does |
|-------|---------|--------------|
| **PreToolUse** → Bash | Before any shell command | Blocks `rm -rf` on source code, `git push --force`, destructive DB commands |
| **PreToolUse** → Write/Edit | Before file modifications | Blocks editing `.env`, credentials, lock files |
| **PostToolUse** → Write/Edit | After file modifications | Warns about `console.log`, `any` type, hardcoded secrets |
| **SessionStart** | When session begins | Detects project type (Next.js, Vite), ORM, Supabase, package manager |

---

## Documentation (Turkish)

Complete 5-module Claude Code mastery guide in `docs/`:

| Module | Topic | Content |
|--------|-------|---------|
| [Modül 1](docs/modul-1-slash-komutlari.md) | **Slash Commands & Parameters** | All built-in `/` commands, CLI flags, keyboard shortcuts, daily workflow |
| [Modül 2](docs/modul-2-rules-sistemi.md) | **CLAUDE.md & Rules System** | Rule hierarchy, settings files, effective rule writing techniques, templates |
| [Modül 3](docs/modul-3-custom-skills.md) | **Custom Skills & Commands** | Command format, SKILL.md anatomy, frontmatter, arguments, real-world examples |
| [Modül 4](docs/modul-4-hooks-otomasyon.md) | **Hooks & Automation** | Event types, prompt vs command hooks, Hookify, security patterns |
| [Modül 5](docs/modul-5-ileri-seviye.md) | **Advanced Usage** | MCP servers, agent system, workflows, productivity tips, project setup template |

---

## Tech Stack Compatibility

This plugin is optimized for:

| Technology | Version | Notes |
|------------|---------|-------|
| Next.js | 15+ | App Router, async params, Server Components |
| TypeScript | 5.x | Strict mode |
| Tailwind CSS | 3.x / 4.x | Mobile-first, cn() helper |
| shadcn/ui | Latest | Component library |
| Supabase | Latest | Auth (SSR), PostgreSQL, RLS, pgvector |
| Drizzle ORM | Latest | Schema, relations, migrations |
| Vercel AI SDK | Latest | Streaming, tools, structured output |
| React | 19+ | Server Components, useActionState |
| Zod | Latest | Schema validation |
| React Query | v5 | Server state management |
| Zustand | Latest | Client state management |

---

## Daily Workflow Example

```bash
# Start working
cd my-nextjs-project
claude

# 1. Generate code
/component DataTable          # Creates component with your standards
/api-route analytics GET      # Creates API route with Zod + Drizzle
/hook useAnalytics            # Creates typed custom hook

# 2. Claude auto-applies skills
# → nextjs-components skill: enforces Server Component, cn(), Tailwind
# → api-standards skill: enforces Zod validation, error handling
# → drizzle-orm skill: enforces typed queries, proper schema

# 3. Hooks run automatically
# → PostToolUse: "console.log detected, remove before commit"
# → PreToolUse: blocks accidental .env edits

# 4. Quality gate
/pr-check                     # 20+ automated checks

# 5. Ship it
/cm                           # Conventional commit (fast, uses Haiku)
/pr "feat: add analytics"     # Creates GitHub PR

# 6. Deep review (when needed)
/review-file src/lib/auth.ts  # Opus-powered senior review
```

---

## Contributing

1. Fork the repo
2. Create your feature branch (`git checkout -b feature/new-skill`)
3. Add your skill/command/agent
4. Test with Claude Code
5. Submit a PR

---

## License

MIT

---

## Author

**Enes Demirci** — Frontend Developer | React & Next.js Specialist

- GitHub: [@enesdmc0](https://github.com/enesdmc0)
- LinkedIn: [enesdemirci1](https://linkedin.com/in/enesdemirci1)
- Website: [enesdmc.com](https://enesdmc.com)
