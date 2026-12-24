# Handoff template

The worker starts with no memory of the conversation, so the handoff must stand alone. Fill in each part and delete what does not apply.

```md
# T<n>: <result in one line>

## Goal
<What must be true after this task, and why the user wants it.>

## Start here
- `<path>`: <what is there and why it matters>

## Do not touch
- <Files, behavior, or work that belongs to another task.>

## Decisions already made
- <Choice and its reason, so the worker does not reopen it.>

## Proof
`<command>` must <exact expected result>.

## Rules
- Work only in this worktree. Do not commit, stage, or push.
- If the handoff is wrong or a decision is missing, stop and say so in the report.
- When it works, make one pass over your diff to simplify it. Remove checks for
  things that are already guaranteed, helpers used once, and tests that prove
  nothing new. There may be nothing to remove.
```

`handoff start` tells the worker where to write its report, so leave that out.

If `one-build.sh` exists in the worktree folder, add this rule: run heavy builds through it, because other agents share the machine.
