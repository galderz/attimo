# Manual way of working

attimo's work is now driven by GitHub issues and an agent workflow (see the root `AGENTS.md`). This
directory keeps what the earlier, manual way of working used, for the times you work on attimo by
hand in your own agent session, for instance while the workflow is not yet working as expected:

| Path | What it is |
|---|---|
| `AGENTS.md` | the instructions manual sessions followed: read `PROGRESS.md` first, pick up its next tasks, use a skill whenever one applies, update `PROGRESS.md` at the end |
| `agent-skills/` | the skills from [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) (spec-driven development, planning, TDD, code review, simplification, debugging and more) |
| `scripts/update-agent-skills.sh` | refreshes `agent-skills/` from that repository and commits the result |
| `scripts/ai-review.sh` | reviews a PR with an AI model and posts inline comments (`bob`, Vertex or OpenAI; usage in its header) |

A manual session in pi, from the repository root:

```shell
pi --skill manual/agent-skills --append-system-prompt manual/AGENTS.md
```

`--skill` loads every skill in the directory (invoke one with `/skill:<name>`), and
`--append-system-prompt` adds the manual instructions after the root `AGENTS.md`, which pi loads
anyway; where the two disagree, the manual ones are what this way of working meant. `PROGRESS.md`
and `PLAN.md` are history once the workflow freezes them: track new work as GitHub issues.
