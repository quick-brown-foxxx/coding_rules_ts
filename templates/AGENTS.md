# AI Guide - TODO_PROJECT_NAME

**Authoritative reference for AI agents. Adherence to these standards is mandatory.**

---

## Foundational Principles

**YOU MUST load and follow myai's canonical `engineering-principles` skill before writing any code.** The rules below apply those principles to TypeScript-specific tooling and patterns.

---

## Critical Reading Path

1. **New context?** Review this document fully and load myai's `engineering-principles` skill.
2. **Implementation phase?** Load `writing-typescript-code` for detailed patterns.

**Invariant:** Treat `pnpm lint-full` + `pnpm test` as the standard verification flow. Run `pnpm lint-full` continuously during development, not just at finalization.

**Command policy:** Run project tools through `pnpm exec` / `pnpm run`, not ambient global installations. The lockfile is the source of truth; install with `pnpm install --frozen-lockfile` in automation.

---

### Skills — ALWAYS CHECK, ALWAYS USE

<EXTREMELY_IMPORTANT>

**BEFORE writing ANY code, ALWAYS check available skills and USE every skill that matches your scope.** Skills are project standards — code that ignores them WILL fail review. When delegating to subagents, tell them which skills to use.

#### TypeScript

- `architecting-typescript-changes` — ALWAYS load when planning a new feature, non-trivial fix, or refactor that may affect structure, layering, wrappers, or library choice. NEVER make architecture decisions blindly.
- `writing-typescript-code` — ALWAYS load when writing/editing TypeScript. NEVER write TypeScript without this.
- `testing-typescript` — ALWAYS load when writing tests or fixtures. NEVER write Vitest tests without this.
- `setting-up-typescript-projects` — ALWAYS load when bootstrapping or reconfiguring a TypeScript project. NEVER set up `tsconfig` or ESLint manually.
- `setting-up-typescript-backends` — ALWAYS load when bootstrapping a backend, API service, or worker repo.
- `setting-up-react-projects` — ALWAYS load when bootstrapping a React frontend.
- `writing-scripts` (myai) — ALWAYS load when creating standalone scripts. NEVER write single-file CLI tools without this.
- `building-backends` (myai) — DO load when shaping backend/service/API/worker architecture. DON'T mix transport, domain, and infrastructure blindly.

</EXTREMELY_IMPORTANT>

---

## Project Overview

<!-- TODO: Fill in project-specific information -->

**Description:** TODO_DESCRIPTION

**Status:** TODO_STATUS

**Key decisions:**

- TODO: List major architectural decisions specific to this project

---

## Toolchain

| Tool                   | Purpose                                                        |
| ---------------------- | -------------------------------------------------------------- |
| Node.js 24 LTS+        | Runtime                                                        |
| `pnpm`                 | Package management, pinned + enforced (`.npmrc`, `only-allow`) |
| TypeScript 6.x         | Compiler; authoritative type checking (`tsc --noEmit`)         |
| ESLint 9 (flat config) | Bug/smell rules; `typescript-eslint` typed linting             |
| Prettier               | Formatting + import organization                               |
| Vitest                 | Test runner                                                    |
| Husky + lint-staged    | Pre-commit autofix + typed lint gate                           |

All commands in this project are assumed to run inside the `pnpm`-managed workspace.

---

## Coding Standards

### Type Safety

- Strict compiler: no `any`, no `@ts-ignore`, no non-null assertions without a narrow reason.
- Validate external input at the boundary (network, storage, env, user input). Types are erased at runtime; a cast proves nothing.
- Wrap poorly typed third-party libraries with a typed interface instead of scattering casts.

### Error Handling

- Expected failures are return values or typed errors; programming errors fail fast.
- Catch third-party exceptions at the boundary and translate them into your own types.

---

## Architecture

<!-- TODO: Update with project-specific architecture -->

```
Presentation / Adapters (UI / CLI / API / workers)
        |
        v
Domain / Application (Business Logic, Models, Use Cases)
        |
        v
Infrastructure / Utilities (DB, clients, wrappers, helpers)
```

Dependencies flow downward only. Presentation is never imported by lower layers.

---

## Key Workflows

<!-- TODO: Document project-specific workflows -->

| Goal                           | Command                       |
| ------------------------------ | ----------------------------- |
| Type check + ESLint + Prettier | `pnpm lint-full`              |
| Apply formatting/lint fixes    | `pnpm lint-full:fix`          |
| Type check only                | `pnpm typecheck`              |
| Run tests                      | `pnpm test`                   |
| Run primary app or service     | TODO_PROJECT_RUN_COMMAND      |
| Pre-commit verification        | `pnpm lint-full && pnpm test` |

---

## Ambiguity Resolution

If requirements are unclear, halt and request clarification from the developer.
