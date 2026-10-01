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
| `placeholder-skill` | (none) | Placeholder that proves the validator works; deleted once real skills exist |

## Layout

```text
skills/      Canonical skills: one flat directory per skill, each with SKILL.md
scripts/     Skill validator (validate-skills.js + lib/skill-lint.js)
notes/       Scratch and reference material (not canonical)
```

## Validation

```bash
npm install
npm run validate
```

## Status

Phase 0 (see the roadmap): repository scaffold, validator convention, and one minimal skill
to prove discovery. Real TypeScript skills are added in later phases.
