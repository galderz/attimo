# Agent instructions

attimo (`ato`) is a CLI and TUI that gives OpenJDK engineers a cloud machine with the CPU features
they need (AWS spot instances, Blue Hat VMs) and tears everything down afterwards. `SPEC.md` is the
specification and the design record; `CONTRIBUTING.md` covers setup, tests and code style;
`README.md` is the user's guide.

## How work arrives

Work is tracked in GitHub issues on `galderz/attimo`. Most of it is done by agents that a
coordinator dispatches, each in its own box with a brief for its role (implement, review, triage,
...): when you have such a brief, it says what to do and in what order, and this file gives the
project's rules. In your own interactive session, start from an issue too, not from `PROGRESS.md` or
`PLAN.md`, which are history. The previous manual way of working (its instructions, skills and
review script) is kept in `manual/` (see `manual/README.md`).

## Build and test

```shell
mvn package                     # build
mvn test                        # unit tests: no cloud, no containers (well under a minute)
systemctl --user start podman.socket
DOCKER_HOST=unix:///run/user/$(id -u)/podman/podman.sock TESTCONTAINERS_RYUK_DISABLED=true \
  mvn verify -DskipITs=false    # integration tests: LocalStack and the Blue Hat dummy server
```

Run long builds as one foreground command into a log and read its summary
(`grep -E 'Tests run:|FAIL|ERROR|BUILD'`), not the whole output.

## Code style

- Format with jfmt before committing: `./jfmtw <files>`; `./jfmtw --check <files>` verifies. The
  pre-commit hook (installed by Maven) rejects unformatted Java.
- K&R braces, explicit types: **no `var`**. Records where they fit. More in `CONTRIBUTING.md`, "Code
  style", and `SPEC.md`, "Code Style".
- Reuse the seams the code already has: `Environment.configDir(<cloud>)` for every config and state
  path, `BaseCommand` for commands, the shared SSH code (`ssh/`) for every remote host.

## Tests

- **Zero cloud cost**: no test touches real AWS or Blue Hat (`SPEC.md`, "Testing Strategy"). Unit
  tests mock; integration tests (`*IT.java`) use LocalStack and the dummy server.
- Every code change considers both unit tests (`*Test.java`) and integration tests (`*IT.java`). A
  bug fix gets a deterministic regression test that fails without the fix, when one is worth having.
- **Never commit keys or secrets**: generate them at run time (`TestKeys.java`).

## Cloud invariants and boundaries

- Every resource attimo creates is tagged `attimo:managed` with its session, and a destroy, a failed
  request or an interruption leaves none behind.
- `SPEC.md`, "Boundaries", is binding: "Never do" is never done, and nothing offers a way to switch
  a protection off; "Ask first" (a new dependency, the ISA mapping schema, a new AWS service, the
  config file format) is the maintainer's decision before any code.
- No AWS account ID, IP address, instance FQDN or Blue Hat host name in code, tests, logs, commits,
  issues or PR text.
- An agent box cannot reach a real cloud. A change that needs one (AWS or Blue Hat behaviour beyond
  what LocalStack and the dummy server show) is verified by the maintainer by hand: say exactly what
  to run, and never call a real cloud from a box.

## Keeping things in sync

- A change to a command, an option, a config or state field, a cloud, a template or tool field, an
  ISA mapping or a test rule updates `README.md`, `CONTRIBUTING.md` and `SPEC.md` in the same commit.
- What a future reader needs (a decision, a trade-off, an idea set aside) goes into the repository,
  in `SPEC.md` (an idea parked goes under a "Considered and deferred" section at its end, created
  when first needed), not only into a PR thread or a session's memory.
- Commit each logical unit of work with a message that says why.
