# Skill templates

Copy a template into `<repo>/.claude/skills/<name>/`, replace every `<placeholder>`, and run `check-skills`. It says what is wrong: frontmatter, size, links, files nobody points to.

| Path | Use it for |
|---|---|
| `skill/` | Rules or a procedure |
| `principle/` | One short rule that other skills load |
| `verify/` | Driving the real app, with a helper in `bin/` |

## Code before prose

Write a script, a lint or a refusal when an instruction is:

- a command to type exactly,
- a check with a yes or no answer,
- a list the code already knows,
- setup or teardown with more than two steps.

See it fail on a real mistake, then delete the sentence. Keep prose for what no script can say: a design decision, a trap and its cause, what a person must check. Never copy a value that changes (a port, a color, a coordinate) into a skill; say where to read it.
