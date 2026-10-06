# TypeScript Auxiliary Skills for myai

Also see @README.md

This repository is an **auxiliary skill pack** for the
[myai](https://github.com/quick-brown-foxxx/myai) agent skill system. It provides
TypeScript/JavaScript-specific skills that extend myai's language-agnostic workflows.

## Relationship to myai

**myai is a prerequisite.** Install myai first, then add these skills. myai provides the
generic workflows; this repo adds the TypeScript layer. Each skill here references one or
more canonical myai parent skills instead of restating their theory.

## Repository Layout

```text
skills/      Canonical skills. Flat: skills/<name>/SKILL.md
             Bootstrap helper: skills/setting-up-typescript-projects/bootstrap_downstream_repo.sh
templates/   Copy-paste baseline files promoted into downstream TS projects
scripts/     Skill validator (validate-skills.js, lib/skill-lint.js, known-external-skills.txt)
notes/       Scratch and borrowed reference material. Not canonical, not validated.
```

## Skill Maintenance Rules

When adding, removing, renaming, or substantially changing a skill:

- Keep the canonical path `skills/<name>/SKILL.md` with a lowercase kebab-case directory.
- Keep `name` in frontmatter equal to the directory name.
- Write a trigger-oriented `description` ("Use when ...").
- Store tags as `metadata.tags`, a comma-separated string, 1 to 4 lowercase kebab-case tags.
- Update the skills table and any count in `README.md` in the same change.
- If the skill references a myai parent skill, add that parent name to
  `scripts/known-external-skills.txt` if it is not already listed.
- Run `npm run validate` and confirm no new errors.

Use myai's `how-to-write-skills` skill before writing or editing a `SKILL.md`.

## Validation Conventions

```bash
npm install
npm run validate
```

The validator is copied from myai and checks canonical layout, YAML frontmatter, names,
description routing cues, tag shape, body length, and cross-skill references. Unknown
cross-skill references are warnings; structural problems are errors and fail the command.

## Templates

`templates/` is the strict TypeScript baseline derived from myai's ruleset research. It is
consumed by `skills/setting-up-typescript-projects/bootstrap_downstream_repo.sh`, which
promotes the files, renders the project name, and runs the checks. When changing a template:

- Keep `eslint.shared.ts` free of type-aware rules; type-aware rules belong in
  `eslint.config.typed.ts`.
- Keep `templates/package.json` mirroring the scripts and `lint-staged` that the skill
  documents, and keep the toolchain pinned (`typescript@~6.0`, `eslint@^9`).
- Keep templates Prettier-clean; the downstream `pnpm lint-full` runs `prettier --check`.
- Update the SKILL.md and README if the template set changes.
