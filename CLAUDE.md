# CLAUDE.md - <project name>

Read this file first in every session. Owner: Alessio Palomba (GitHub account NoFortunateSon).
Created from `template-spring-app`: replace every `<...>` placeholder, then delete this line.

## What this project is
<One paragraph: what it does, for whom, what is out of scope. The decision record of the scope is the first ADR in `docs/adr/`.>

## Language
- Code, identifiers, comments, commit messages, branch names, PR titles and PR descriptions: English.
- Everything you say to Alessio in chat: Italian, direct, no filler. Separate facts, opinions and hypotheses. Never invent data: if something is missing, ask.

## Working rules (non-negotiable)
- Never commit to `main`. Work only on branches named `claude/<issue>-<topic>` and open a pull request using the PR template. On a public repository the ruleset from `platform-infra/scripts/configure-github-repo.sh` enforces it.
- A PR is not ready unless the CI is green. Every change comes with tests.
- Never write secrets, tokens, API keys, personal data or `.env` files to the repo, logs, tests, issues or PR text. Only `.env.example` with empty placeholders.
- Non-trivial choices (new library, new dependency, data model change, anything costly to undo) are not yours to decide: write a proposal as a new ADR in `docs/adr/` with status `Proposta` (sections: Contesto, Opzioni, Decisione left empty, Conseguenze) and ask Alessio.
- Versions, APIs and prices change: verify them online before using them. Do not rely on memory.
- Do not delete files you did not create. Do not rewrite history.

## Status file (non-negotiable)
Alessio works with a project assistant on claude.ai that cannot see your chat, only what is on GitHub `main`. `docs/STATO.md` is how it knows the state of the project.
- Every PR that changes documentation (`CLAUDE.md`, `README.md`, `docs/`), adds or changes an ADR, changes dependencies, the data model, the CI, or finishes/starts a feature must also update `docs/STATO.md` in the same PR. A PR that changes only a typo or a comment does not need it.
- Keep it short and factual, in Italian (like the ADRs), with the sections already in the file. Replace stale lines instead of appending history. Date each update (YYYY-MM-DD).
- Facts only: what is merged, what was verified (and how), what was NOT verified, open PRs/issues, decisions waiting for Alessio. Mark hypotheses as such. Never include secrets.
- Do not claim "CI green" or "tested" unless you read the result of the run; write the PR/run you looked at.
- If you could not update it, say so in the PR description.

## Coding guidelines (non-negotiable)
Follow `docs/linee-guida.md` in every change and tick its checklist before calling a PR ready. If a rule clashes with another rule or an ADR, do not pick: write an ADR with status `Proposta`. Extend the guidelines only from books you actually read, and say which.

## Stack baseline
- Java 25 (OpenJDK builds only), Spring Boot 4.1, Maven (no Gradle), Postgres. Pin exact versions only after checking the official pages; the build must pass.
- Maven `groupId`: `io.github.nofortunateson`. Root package: `<root package>` (set by `scripts/rename-project.sh`).
- Local ports: Spring apps use 8080-8099. Local services come from the shared compose in the `platform-infra` repo (one database and one user per project).

## Architecture
Classic Spring layers, as packages under the root package (which holds only the `main` class). `controller` → `service` → `repository`, never backwards and without skipping a layer; `LayerDependencyTests` enforces it.
- `controller`: the HTTP boundary. Exposes the services (handles requests, validates input, returns responses) and calls external APIs through clients named `XxxApiController`. Calls services only.
- `service`: business logic linking controllers and repositories.
- `repository`: database access only. No HTTP, no business logic.
- `exception`: all exceptions. `config`: Spring configuration and properties. `model`: models, with DTOs in `model/dto`. A **model** is our own data (a table row, a domain object with its rules); a **DTO** only carries data across a boundary, has no logic and ends in `Dto`. `security`: everything about security. `utils`: the `Constants` class and classes that fit nowhere else.
- `model`, `exception` and `utils` depend on no other package of the app.
**One class, one task.** A class does one job and its name says which. If you can describe what a class does only with "and", split it. A class over about 150 lines, or with more than one reason to change, needs a reason in the PR. Helper classes of one layer live in a sub-package of that layer; if the entry point sits in the parent package, Java forces them to be public, and `LayerDependencyTests` must restrict their use.
Put new classes in the package of their type; do not create other top-level packages without an ADR.

## Data rules
- Every table has a `user_id` column from day one.
- Secrets come only from environment variables (locally from the git-ignored `.env`, in CI from GitHub secrets). Never log them.

## Testing
- Integration tests with a real Postgres via Testcontainers; the shared compose from `platform-infra` is only for running the app locally, never for tests.
- No test calls a real external API: use recorded responses.
- Schema migrations with Flyway at the version managed by the Spring Boot BOM. Never edit a migration that has already been applied: add a new one.
- Quality: JaCoCo coverage in every `mvn verify`, PIT mutation testing in the `mutation` profile and weekly workflow, SonarQube Cloud in CI.

## Open points (do not decide alone)
- <List the decisions still open.>
