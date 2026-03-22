# React/TypeScript Development Philosophy

This document defines the foundational beliefs that drive all coding decisions.
Every other document in this collection inherits from and applies these principles to specific domains.

---

## 1. The Pit of Success

Build systems where doing things correctly is the path of least resistance.
Instead of relying on conventions that developers must remember, construct boundaries that make violations impossible.

- Strict TypeScript with zero `any` policy that rejects ambiguity at compile time
- ESLint with type-aware rules that enforce standards automatically, not through code review
- Architecture that separates concerns structurally, not by agreement
- Result pattern that forces callers to address failures, not ignore them

**The investment is front-loaded.** We spend time setting up types, linters, schemas, and architecture to minimize time spent on bug fixes, manual testing, and debugging later. JavaScript by default is dynamic and implicit — we actively work against that default.

## 2. Explicitness Through Types

Everything should be known before runtime. We always know what types and values we have. We always know whether we are on the error path or the success path.

- **Strict type checking is non-negotiable.** TypeScript strict mode, ESLint with `@typescript-eslint/strict-type-checked`. No `any`, no non-null assertions (`!`), no unvalidated `@ts-ignore`.
- **Errors are values, not exceptions.** Use `Result<T, E>` for expected failures. Exceptions are reserved for programming errors (impossible states, invariant violations) — they mean "this is a bug."
- **Data has shape.** Use Zod schemas for external data (JSON, APIs, form inputs) — defines shape and validates at runtime. Use TypeScript interfaces/types for domain objects. Never pass raw `unknown` through business logic.
- **Dynamic boundaries get validated.** Third-party libraries with weak typing get typed wrappers or `declare module` augmentations. Untyped data from outside (user input, network, environment) gets validated and narrowed immediately at the boundary.

The goal: if TypeScript compiles it, it runs correctly. If something can fail, the type signature says so.

## 3. Fail Fast, Fail Early

Detect problems at the earliest possible moment. Compile time is better than runtime. Build time is better than production. Explicit error is better than silent corruption.

- **Validate environment** at build time with t3-env (Zod schemas for `process.env`)
- **Validate preconditions** at entry points: API responses, form inputs, route params
- **No escape hatches.** Don't allow `any`, `as` casts to bypass safety, blanket `@ts-ignore`, or empty `catch {}` blocks to silently bypass the safety net
- **Type narrowing over assumptions.** When a value could be multiple types, narrow it with type guards, Zod parsing, or discriminated unions — never assume

## 4. Error Handling as Control Flow

Errors are a normal part of program execution, not exceptional events. The type system should track them.

- **Expected failures** (API calls, form validation, network): return `Result<T, E>` — the caller must handle both paths
- **Programming errors** (violated invariants, impossible states): throw exceptions — these are bugs, the program should crash
- **API boundaries**: wrap fetch calls immediately, convert to `ApiResult<T>` — don't let raw `Response` objects or untyped errors leak through layers
- **Error boundaries**: React error boundaries catch rendering crashes. Stores catch API errors. Components display user-friendly messages. Business logic never swallows errors silently
- **Early returns**: handle the error case first, keep the success path unindented and linear

## 5. Testing Philosophy

Tests exist to prove that features work, not to produce green checkmarks.

- **Trustworthiness over coverage.** A test that mocks away the thing it's testing proves nothing. Coverage numbers are a guideline, not a goal.
- **E2e tests are the primary safety net.** They test real behavior through real code paths. 5 good Playwright tests give more confidence than 100 component tests with heavy mocking.
- **Component tests for interaction logic.** Components that handle user events, conditional rendering, form validation — these are worth testing with React Testing Library.
- **Real over mocked.** Prefer MSW (intercepting real fetch) over mocked API modules. Prefer rendered components over shallow rendering. When mocking is necessary, mock at the network boundary, not the module boundary.
- **20/80 rule.** Invest test effort where it gives the most confidence. Don't chase 100% coverage in utilities while core user flows go untested.

## 6. Architecture: Separation by Responsibility

Separate what changes for different reasons. Separate what should be testable independently.

- **Data flow:** Component -> Store -> API Client -> Backend. Never skip layers.
- **UI is a consumer.** Components read from stores and call store actions. They don't contain business logic, direct API calls, or complex data transformations.
- **State by purpose.** Zustand for domain/business state. React Context for framework integration (theme, providers). URL state (nuqs) for shareable/bookmarkable state. React Hook Form for form state.
- **Scale-appropriate separation.** In large features: separate files for store, API, components, types. In small features: colocate what belongs together. The principle is the same; the implementation scales.
- **Validate at boundaries.** Zod schemas validate API responses. Form schemas validate user input. Environment schemas validate configuration. Internal code trusts validated data.

## 7. Tooling: Fast, Strict, Modern

Use tools that enforce the philosophy automatically. Prefer tools that are fast, opinionated, and integrated.

- **`pnpm`** for package management — fast, disk-efficient, strict by default
- **`TypeScript`** strict mode — with ESLint type-aware rules for what tsc doesn't catch
- **`ESLint`** with `typescript-eslint` strict + type-checked — catches unsafe patterns, enforces style
- **`Prettier`** for formatting — with Tailwind CSS plugin for class sorting
- **`Vitest`** for component/integration testing — fast, Vite-native, jsdom environment
- **`Playwright`** for e2e testing — real browsers, authentication flows
- **`Husky + lint-staged`** for git hooks — automates linting and formatting on every commit
- **`Zod`** for runtime validation — API responses, form inputs, environment variables
- **`Orval`** for API codegen — Swagger/OpenAPI to Zod schemas, single source of truth
- **Node version: LTS.** Use modern features. Target current browsers via Tailwind/Next.js.

## 8. Standard Stack

Standard tools for standard tasks:

- **UI primitives**: shadcn/ui (Radix + Tailwind + CVA). Copy-paste, own the code, customize freely.
- **State**: Zustand for stores, React Hook Form + Zod for forms, nuqs for URL state.
- **Styling**: Tailwind CSS with design tokens. No CSS modules, no styled-components.
- **API**: Native fetch wrapped in typed client. Zod validation on all responses. Orval for codegen.
- **Routing**: Next.js App Router. Thin route files — logic lives in components and stores.
- **Notifications**: Sonner for toasts. Error boundaries for crashes.

## 9. Project Setup: Invest Early

Every project starts with the safety net configured:

- **TypeScript strict**, ESLint with type-checked rules, Prettier with Tailwind plugin
- **Environment validation** via t3-env — build fails if env vars are missing or malformed
- **Husky + lint-staged** — every commit is linted and formatted
- **Testing infrastructure** — Vitest config, Playwright config, test-utils with providers
- **The overhead is worth it.** Spending 30 minutes on setup saves hours of debugging implicit failures later. This is the pit of success in action.
