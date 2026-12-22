# Review instructions

The code under `src/` follows a layered architecture in which dependencies point inward. A departure this project made on purpose is recorded in `docs/architecture.md`.

## What Important means here

Important is a finding that would break behavior, lose or leak data, or break a rule under "Layers". A broken layer rule is Important even when the code works, because it lets a later change spread past the layer where it should stop. A broken item under "Code" is a Nit, unless it causes one of the failures above.

## Cap the nits

Report at most five Nits per review, the ones that would cost the next reader most.

## Evidence

- For a broken layer rule, cite the line of the import or call that breaks it, name the rule, and say which later change it lets spread.
- When one cause repeats in the change, report it once and list every place it occurs.

## Layers

- `models/` imports no other layer and no library.
- `services/` imports no entry point, nothing from `auth/` or `views/`, and nothing from `repositories/` or `gateways/`, types included. It declares the types it needs from them and receives the implementation as an argument. It imports no database driver, external SDK or HTTP framework.
- `services/` throws domain errors and never decides an HTTP status. The entry point converts them.
- Entry points (`controllers/`, `mcp/`) do not import each other, `repositories/` or `gateways/`. Only the entry file that starts the application assembles implementations.
- Entry points validate form only: required fields, types, valid dates. A business rule lives once, in `services/`, or in `models/` when it belongs to the entity.
- `repositories/` and `gateways/` import no entry point and nothing from `views/`, and only types from `services/`. A database row type or an SDK type does not leave them.
- `views/` imports nothing from the server side except `models/`. Network calls appear only under `views/api/`.
- `views/parts/` imports nothing from `models/`, `views/components/`, `views/pages/` or `views/api/`, and carries no domain word in its name, props or text.
- `lib/` imports no layer and holds nothing that belongs to one.
- A service file is named after a feature, not an entity.

## Code

- Business logic is readable without wading through null checks, conversions and error-handling boilerplate.
- A precondition is checked once, where the data enters. Inner functions trust it, and a check that can never fail is removed.
- Data from outside, state read after an `await`, and anything whose initialization order is uncertain are checked.
- Types make an invalid state impossible to write, for example with a discriminated union instead of several nullable fields.
- Error cases return early, and every possible case is handled explicitly.
- No new code is unreachable or dead: no line after a `return` or `throw`, no branch whose condition can never hold, no unexported function that nothing calls. A guard that makes an unhandled case fail loudly is not dead code.
- Variables are declared next to their use and are not reassigned without need.
- A number with a meaning has a named constant.
- A function does one thing and takes at most five parameters. String, date and similar sub-problems are separated from business logic.
- Names say what happens (`fetchInvoice`, not `getData`), carry units (`timeoutMs`), and mark booleans (`is`, `has`, `can`, `should`) and functions that return null on failure (`try`).
- Comments say why, not what, and the docs of a public API match its current behavior.
- A failure the user must act on reaches the user, not only the console.

## Do not report

- Anything CI already enforces, such as formatting, lint and type errors
- A departure recorded in `docs/architecture.md`
- A layer the project does not have
