---
name: regole-codice
description: Default coding rules for server-side code (services, domain logic, data access, endpoints), UI code (views, markup, page JavaScript, AJAX) and tests, valid on any stack and language when the project's own CLAUDE.md and rule files say nothing else. Use it before writing or reviewing any code change, by the main agent, a-dev and a-review.
---

# Regole di codice (default)

**Project rules always win.** The project's `CLAUDE.md`, nested `CLAUDE.md` files and
`.claude/rules/*.md` override everything below. These are the defaults for when the project says
nothing.

These rules are deliberately stack-agnostic. Rules tied to a language, framework or library belong
in the project's `CLAUDE.md` / `.claude/rules/`, never here.

## General

- Read like the surrounding code: follow the existing patterns for outcomes/errors, DI registration,
  transactions, repositories, mapping, modals, alerts. Do not introduce parallel patterns, frameworks
  or layers. Imitate the closest sibling (use case, view, test class).
- Preserve existing behavior unless the change explicitly asks otherwise; flag every behavior change
  in business-critical code (payroll, invoicing, calculations, scoring, prices, permissions).
- Do not change the shape of an existing public contract (signature, endpoint, response, DTO) unless
  asked.
- Do not hand-edit generated/scaffolded code.
- Remove unused imports, parameters, dependencies and dead code in the files you touch; leave
  untouched files alone.
- Comments short, on *what* and *why*, never the history of the code. Match the naming language
  the project uses.

## Server side

- Respect the layer boundaries: no data access in controllers/handlers or views, business rules in
  the service/application layer, endpoints thin (flow, validation, authorization, response shaping).
- Async all the way, with the cancellation mechanism of the stack passed down.
- Authorization enforced server-side. Generic messages to the user, details only in the log; no
  secrets or stack traces in responses.
- Every action that creates, updates or deletes something has an explicit permission check on the
  action itself, including ownership of the record: an id coming from the client is never trusted.
- A `GET` mutates nothing.
- Schema changes go through the project's migration tool, never by hand on a shared database.
- No in-memory state that must be consistent across instances.

## UI

- Views render; they do not enforce business rules. Hiding UI is not authorization.
- Typed view models; no loosely typed bags of values.
- Page scripts stay page-specific, no global side effects.
- Server values written into inline JS are serialized as JSON, never concatenated raw; no hard-coded
  enum numbers.
- Every state-changing request carries the anti-CSRF token.
- AJAX handlers check success/status before reading the payload and show a friendly message on
  failure (403/404/500).
- Nodes a test queries carry `data-test="..."`, named after what they are.
- Use the project's CSS framework and modal/alert wrappers only.
- Accessibility: labels, `aria-*` on dialogs, keyboard focus.

## Tests

- Write or update the tests for what you changed, at the cheapest level that still verifies the
  behavior: one test per branch you introduced (server logic, view branch, JS state).
- Assert values, outcomes and effects re-read from the source, not "does not throw" or "not null". No
  tautologies, no test that passes on an empty state without the rule under test.
- Try each new test in reverse: break the branch it protects, see it turn red, restore the code.
- Names state method, scenario and result. Dates in arranged data are fixed, never "now".
- Extend the existing test class of the area before creating a new one.
- Do not touch production code just to make a test pass; report the suspected bug.
- No new tests for pure presentation tweaks: update the existing expected value.
- Use the existing test project, base class and fixtures. If the project has no test project yet,
  say so and skip.
- Build and run them with the `test-mirati` skill.

## Review checklist

For a-review, and for whoever re-reads their own diff. On the changed code only.

1. **Correctness** - null handling, wrong error/outcome handling, outcomes ignored by the caller,
   missing cancellation, transactions outside the project pattern, concurrency.
2. **Security** - permission check and ownership server-side, anti-CSRF on every write, input
   validated, no secrets or stack traces in responses or logs.
3. **Breaking changes** - public signatures and their callers; response shapes read by page JS or
   external consumers (names, casing, nullability, status codes); routes and verbs; view-model
   properties still read; configuration keys, DI lifetimes, background jobs.
4. **Data** - migrations and scripts, generated entities untouched, data that must exist on TEST/PROD,
   queries inside loops or without a limit.
5. **Business-critical logic** (payroll, invoicing, prices, permissions, calculations) - any behavior
   change is a **decisione utente**.
6. **Conventions** - the sections above plus the project rules for the changed files.
7. **UI** - the UI section above: states (loading, empty, error), accessibility.
8. **Tests** - behavior asserted, every new branch covered, nothing vacuous, right level.
9. **Simplification** - duplicates of existing helpers, dead code, unused imports/parameters, needless
   abstraction, long methods, deep nesting.
