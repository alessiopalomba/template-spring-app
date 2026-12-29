# template-spring-app

[![CI](https://github.com/alessiopalomba/template-spring-app/actions/workflows/ci.yml/badge.svg)](https://github.com/alessiopalomba/template-spring-app/actions/workflows/ci.yml) [![Mutation testing](https://github.com/alessiopalomba/template-spring-app/actions/workflows/mutation.yml/badge.svg)](https://github.com/alessiopalomba/template-spring-app/actions/workflows/mutation.yml) ![Java 25](https://img.shields.io/badge/Java%2025-orange) ![Spring Boot 4](https://img.shields.io/badge/Spring%20Boot%204-6db33f)

Modello per le nuove app Spring Boot di Alessio: struttura dei package, CI, qualità del codice, sicurezza e documenti di lavoro per Claude Code, già pronti.

Nato da `app-ghisa` (allora `app-hevy-insights`) il 2026-11-06 (ADR 0007, 0011, 0012 di quel progetto).

## Cosa contiene
- Java 25, Spring Boot 4.1.2, Maven; web, actuator, JPA, Flyway, Postgres; Testcontainers per i test.
- Package: `controller` → `service` → `repository`, più `exception`, `config`, `model` (`dto`), `security`, `utils` (`Constants`). `LayerDependencyTests` controlla il verso delle dipendenze.
- Qualità: JaCoCo in ogni `mvn verify`; PIT nel profilo `mutation` e nel workflow `Mutation testing` (a ogni PR, ogni lunedì e a mano; il check `pit` è obbligatorio nel ruleset); SonarQube Cloud nella CI (si attiva con i secrets).
- GitHub: CI, Dependabot, dependency review, template di PR e issue, `CODEOWNERS`, `SECURITY.md`.
- Documenti per Claude Code: `CLAUDE.md` (regole), `docs/STATO.md` (stato), `docs/linee-guida.md` (linee guida), `docs/adr/` (decisioni).
- `.env` letto in locale se esiste (`spring.config.import`), mai nei test.

## Nuovo progetto, passo per passo
1. Su GitHub: **Use this template** → crea il repository (per esempio `app-nome`).
2. Clona e rinomina: `bash scripts/rename-project.sh app-nome nome` (artifactId `app-nome`, package `io.github.alessiopalomba.nome`).
3. Compila i segnaposto `<...>` in `CLAUDE.md` e `docs/STATO.md`, scrivi il primo ADR (`docs/adr/0001-...md`) con lo scopo.
4. Applica le impostazioni di GitHub (un template copia i file, non le impostazioni): `bash ../../platform/platform-infra/scripts/configure-github-repo.sh alessiopalomba/app-nome`.
5. Database locale: aggiungi lo script del progetto in `platform-infra/postgres/init/` (vedi il README di `platform-infra`) e la password in `.env`.
6. SonarQube Cloud (facoltativo): importa il repository, spegni l'analisi automatica, crea un token; su GitHub secret `SONAR_TOKEN` e variabili `SONAR_ORGANIZATION`, `SONAR_PROJECT_KEY`.

## Comandi
- Build e test: `mvn verify` (serve Docker per Testcontainers).
- Mutation testing: `mvn -Pmutation test-compile org.pitest:pitest-maven:mutationCoverage`.
- Avvio locale: `mvn spring-boot:run` dalla cartella del progetto.
