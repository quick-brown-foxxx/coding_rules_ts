# TypeScript/JavaScript Auxiliary Skills for myai

**Prerequisite: [myai](https://github.com/quick-brown-foxxx/myai) must be installed first.**

This repo is an **auxiliary skill pack** for the myai agent skill system. myai provides the
language-agnostic workflows (engineering principles, planning, implementation, testing,
debugging, review, CI/CD, security, performance, agent orchestration). This repo adds the
TypeScript/JavaScript-specific layer: tooling choices, patterns, and conventions.

Think of it as: **myai = the engine and chassis; this repo = the TypeScript body kit.** The
generic philosophy lives in myai's `engineering-principles` skill. Skills here keep only
ecosystem-specific content and reference myai for everything else.

Not intended for third-party use, but may be inspirational.

## The Auxiliary Model

Each skill here extends one or more myai parent skills. Load order:

1. `using-my-skills` (myai bootstrap, auto-injected)
2. `engineering-principles` (myai — language-agnostic philosophy)
3. Relevant myai workflow skill (e.g. `architecting-changes`, `setting-up-projects`)
4. TypeScript extension from this repo

## Skills

| Skill | myai Parent(s) | Description |
|---|---|---|
| `setting-up-typescript-projects` | `engineering-principles`, `setting-up-projects` | Bootstrap and reconfigure TypeScript projects: pnpm, strict `tsconfig`, typed ESLint, Prettier, Vitest, Husky, and the downstream bootstrap script. |

## Templates

`templates/` holds the copy-paste strict baseline promoted from myai's ruleset research
(ESLint shared + untyped + typed configs, strict `tsconfig` base + project config, Prettier,
`.npmrc` package-manager enforcement, `.gitattributes`, Husky pre-commit, `package.json`, CI,
and a starter `src/` module). The canonical way to apply them is the bootstrap script:

```bash
skills/setting-up-typescript-projects/bootstrap_downstream_repo.sh --package-name my-app TARGET_REPO
```

It promotes the templates, renders the project name, and runs `pnpm install`,
`pnpm lint-full`, and `pnpm test` in the new repo.

## Layout

```text
skills/      Canonical skills: one flat directory per skill, each with SKILL.md
templates/   Copy-paste baseline files for downstream TypeScript projects
scripts/     Skill validator (validate-skills.js + lib/skill-lint.js)
notes/       Scratch and reference material (not canonical)
```

## Validation

```bash
npm install
npm run validate
```

## Status

Roadmap Phase 1: the strict ruleset templates are promoted and the
`setting-up-typescript-projects` foundation skill is drafted. Later phases add React,
backend, architecture, and testing skills.
