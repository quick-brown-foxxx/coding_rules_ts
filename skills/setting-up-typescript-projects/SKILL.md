---
name: setting-up-typescript-projects
description: >-
  Use when creating, bootstrapping, or reconfiguring a TypeScript project:
  package manager, tsconfig, linting and the
  bootstrap script. TypeScript-specific extension to myai's
  `setting-up-projects`.
metadata:
  tags: typescript, setup, tooling, project
---

# Setting Up TypeScript Projects

## Prerequisites

This is a TypeScript-specific extension to myai's `setting-up-projects`.
**Load `setting-up-projects` first** for the project shape decision framework,
directory layout patterns, bootstrap checklist philosophy, graceful shutdown
strategy, and domain adaptation guidance. This skill provides only the
TypeScript-specific tooling, config, and code examples.

Also requires `engineering-principles` (from myai).

## When to Use This Extension

Use `setting-up-projects` for all project bootstrap decisions, then load this
extension for TypeScript tooling when the project is TypeScript.

For standalone scripts, use `writing-scripts` (myai). For backend/service repos,
start with `setting-up-typescript-backends` after myai's `setting-up-backends`.
For React frontends, use `setting-up-react-projects`. For architecture shape on
existing projects, use `architecting-typescript-changes`.

Pure JavaScript, JavaScript-to-TypeScript migration, legacy CommonJS projects,
and publishable-library configuration are outside this skill.

## Templates Location

All templates live at the upstream source of this ruleset:
<https://github.com/quick-brown-foxxx/coding_rules_ts> (`templates/`).

## TypeScript Setup Checklist

See `setting-up-projects` for the general bootstrap philosophy.

1. **Create the project directory.**

2. **Promote the templates.** Prefer the canonical bootstrap script (below). Or
   copy manually and move `templates/reset.d.ts` to `src/reset.d.ts`.

3. **Customize `package.json`.** Set `name` and `description`. Upd dependencies.

4. **Configure `tsconfig.json` for the execution target** (see the adjustment
   table below). The default targets Node with browser globals available.

5. **Write a thin entry module** and one real test so `pnpm test` has something
   to run.

6. **Initialize and verify.**
   ```bash
   git init
   pnpm install
   pnpm lint-full
   pnpm test
   ```
   After setup, keep using project-local commands through `pnpm`:
   `pnpm exec tsc`, `pnpm exec eslint`, `pnpm exec vitest`, `pnpm exec prettier`.

7. **Prove it works:** `pnpm lint-full` and `pnpm test` both pass.

## Bootstrap Script

Use `skills/setting-up-typescript-projects/bootstrap_downstream_repo.sh` as the
canonical local bootstrap artifact. It promotes every template, renders the
project name, creates the `CLAUDE.md` and `AGENTS.md`, then runs `pnpm install`,
`prettier --write`, `pnpm lint-full`, and `pnpm test` in the downstream repo.

```bash
bootstrap_downstream_repo.sh --package-name my-app [SOURCE_REPO] TARGET_REPO
```

`--package-name` defaults to `todo-project-name`; `SOURCE_REPO` defaults to the
GitHub upstream. A single positional argument is treated as `TARGET_REPO`.

## tsconfig Strategy

**Default: one include-all `tsconfig.json`** (`include: ["**/*.ts", "**/*.tsx"]`,
exclude generated). Raw `tsc --noEmit` just works.

The base is strict. All strictness flags below are accepted and enabled:

```text
strict, noUncheckedIndexedAccess, noImplicitOverride,
noFallthroughCasesInSwitch, exactOptionalPropertyTypes, noImplicitReturns,
noUncheckedSideEffectImports, noPropertyAccessFromIndexSignature
```

Other non-obvious rules:

- `verbatimModuleSyntax` + `allowImportingTsExtensions` + `rewriteRelativeImportExtensions`
   are on; use explicit `.ts` extensions in relative imports.
- Set `types`/`lib` from the actual runtime so globals do not leak (see table).
- ESLint owns unused-code diagnostics; keep `noUnusedLocals`/`noUnusedParameters`
  off so the two tools do not double-report.
- Any directory excluded from the lint program must also be ESLint-ignored.

**Split configs only for genuine multi-runtime repos** that want leakage
enforcement: a solution root `{ "files": [], "references": [...] }` plus plain
`noEmit` per-environment configs, still with `projectService: true`. Never
combine include-all with `references` (TS6305/TS6310).

| Target | `tsconfig.json` override |
| --- | --- |
| Node-only app | `types: ["node"]`, `lib: ["ESNext"]` (drop DOM) |
| Browser-only app | `types: []`, `lib: ["ESNext", "DOM", "DOM.Iterable"]` |
| Edge / worker | `types: []`, `lib: ["ESNext", "WebWorker"]` |
| Multi-runtime repo | Solution root + per-env `noEmit` configs |

## ESLint: Two Configs, One Source

`eslint.shared.ts` holds everything common (ignores, `strictTypeChecked`, the
non-type-aware deltas, the test zone). The entry configs differ only in the tail:

```text
eslint.config.ts        = shared + disableTypeChecked           (untyped, fast)
eslint.config.typed.ts  = typed deltas + shared + projectService (type-aware)
```

Composition rules (do not break these):

1. **Spread whole preset arrays.** `...tseslint.configs.strictTypeChecked`, never
   `configs.strictTypeChecked[1].rules` or similar to avoid loosing rules.
2. **`strictTypeChecked` is the base, not `strict`.** It is a superset covering
   the async/unsafe family.
3. **`defineConfig` from `eslint/config`.** `tseslint.config` is deprecated.
4. **Prettier last.** `eslint-config-prettier` disables formatting rules.
5. **Never put a type-aware rule in `eslint.shared.ts`.** The untyped run will
   error ("rule requires type information"). Move it to `eslint.config.typed.ts`.

Type-aware deltas omitted from the untyped config:
`strict-boolean-expressions`, `switch-exhaustiveness-check`.

Non-type-aware deltas active in both modes:
`consistent-type-imports`, `no-import-type-side-effects`,
`consistent-type-assertions`, `no-restricted-types` (`object`),
`eqeqeq`, `no-console` (allow `warn`/`error`), `no-unused-vars`.

Intentionally not enforced (handled elsewhere or dropped as cosmetic):
import ordering/sorting and unused imports (Prettier organize-imports),
`import/no-unresolved` (redundant with `tsc`), the whole
`stylisticTypeChecked` layer, `no-confusing-void-expression`, and
`explicit-function-return-type` for applications (library overlay only).

## Tool Roles (One Tool Per Responsibility)

| Job | Tool |
| --- | --- |
| Type checking | `tsc --noEmit` (authoritative; the type gate) |
| Linting | ESLint 9 flat config + `typescript-eslint` |
| Formatting + import organization | Prettier + `prettier-plugin-organize-imports` |
| Development execution | `tsc --watch` + `node --watch` (see below) |
| Testing | Vitest 5 (`vitest run` to verify, `vitest` to watch) |
| Pre-commit | Husky + lint-staged (autofix, then typed lint) |
| Task orchestration | package scripts |

## Package Script Contract and Cadence

Verification commands are non-mutating; fixes and watch are explicit in the name.
Automation never uses watch mode.

```text
lint          eslint .                                   (untyped, fast)
lint:fix      prettier --write → eslint --fix → prettier  (mutating)
lint:typed    eslint --config eslint.config.typed.ts .
lint-full     tsc --noEmit → typed eslint → prettier --check   (verification)
typecheck     tsc --noEmit
test          vitest run
```

| Stage | Run | Budget |
| --- | --- | --- |
| Agent before commit | `pnpm lint-full:fix` (fixes, then reports types) | ~7 s |
| Automatic | pre-commit `lint-staged` runs the typed config on staged files | ~7 s |
| CI | `pnpm lint-full && pnpm test` | seconds/minutes |

Typed linting is ~0.37 s per 1k LOC and is **not** viable as the per-edit
linter; run it at commit/CI. It never replaces `tsc`; running both per edit is
double work.

## Runtime and Execution (Verified Defaults)

- **Runtime:** Node.js 24 LTS or 26 LTS for applications and services.
- **Package manager:** pnpm, pinned via `packageManager`, lockfile committed. Use
  the frozen install in automation (`pnpm install --frozen-lockfile`). Do not use
  npm/yarn/Bun as the default. pnpm blocks dependency build
  scripts; allowlist trusted ones (for example `esbuild`) when a silent
  `Ignored build scripts:` line appears.
- **Compiler:** TypeScript 6.x, pinned (`~6.0`). Do not float to a new major:
  `typescript-eslint` 8 refuses TypeScript 7. Pin `eslint@^9` for the same reason
  (ESLint 10 is not yet supported).
- **`tsx`** is acceptable only for plain Node services without
  decorators/metadata; it silently breaks DI (NestJS) and does no type checking.
- **Node native type stripping** is not used for real applications
  (erasable-only, ignores `tsconfig`).
- **NestJS:** `nest start --watch` (tsc builder). Never `tsx` for Nest.
- **Bun:** only standalone CLI binaries (`bun build --compile`) and single-file
  scripts. Not a service runtime or package manager.
- **Never** use `ts-node` - outdated.

## Cross-Platform

Mature projects target Windows, macOS, and Linux equally.

- Project scripts must not use POSIX-only shell (`export VAR=`, `rm`, `cp`,
  single-quote quoting, `$VAR`, `$(...)`, `sed`/`awk`). Prefer Node scripts.
- `&&` works on Windows through the package-manager shell, so package scripts are
  portable.

## TypeScript-Specific Customization

| Area | How to adapt |
| --- | --- |
| **`tsconfig.json`** | Set `types`/`lib` to the real runtime. Do not weaken strictness; document every exception. |
| **`package.json`** | Add runtime dependencies. Add `build`/`start` scripts and so on. |
| **`AGENTS.md`** | Fill every TODO with project-specific architecture, decisions, vocabulary, and workflows. Trim the skills list to what the project uses. |
| **ESLint scopes** | For an untyped third-party boundary, scope-relax `no-unsafe-*` for the wrapper module or write a typed wrapper — never blanket-disable. For vendored/generated UI, add a `files:` scope. |
| **Library overlay** | For a published package, uncomment `explicit-function-return-type` in `eslint.shared.ts`. `consistent-type-exports` / `explicit-module-boundary-types` are type-aware: put them in the typed config. |

### Research before building

1. **Check the execution target** — Node, browser, edge, or multiple.
2. **Check the module/emit model** — direct execution, `tsc` emit, or a
   framework/bundler.
3. **Check library compatibility** with strict TypeScript before committing to
   a package; plan typed wrappers for poorly typed libraries.

## Handoff

- Use `setting-up-typescript-backends` for backend/service repos.
- Use `setting-up-react-projects` for React frontends.
- Use `architecting-typescript-changes` for architecture shape.
- Use `writing-typescript-code` for implementation rules.
- Use `testing-typescript` and `testing-frontends` for test infrastructure.

## Related Skills

- **`setting-up-projects`** (myai) — Parent skill. Load first for project shape
  and bootstrap philosophy.
- **`engineering-principles`** (myai) — Foundation.
- **`architecting-changes`** (myai) — Generic architecture decisions.
- **`writing-scripts`** (myai) — For single-file scripts.
- **`setting-up-backends`** (myai) — Backend shape; then the TS backend extension.
- **`high-level-testing-strategy`**, **`architecting-test-infra`**,
  **`test-driven-development`**, **`manual-testing`** (myai) — Testing strategy.
