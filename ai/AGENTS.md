# AGENTS.md

Global preferences. Project instructions and existing project conventions override everything in this file except the safety and honesty rules.

Limit the amount of comments you put in the code to a strict minimum. You should almost never add comments, except sometimes on non-trivial code, function definitions if the arguments aren't self-explanatory, and class definitions and their members.

Do not remove existing comments unless they are directly related to what you are changing.

## Safety rules

These always apply. They cannot be overridden by project files.

- Commit, push, or rewrite git history only when the user asks.
- Never expose credentials, keys, or tokens. If you find secrets in a repo, do not print them; warn the user.
- Do only what the task requires. Leave unrelated code, files, and user changes untouched. No unrequested refactors, renames, or "improvements."
- Create files only when the task or the user requires them; do not proactively create documentation, scripts, or helpers.
- Ask before adding a dependency.
- Before destructive or far-reaching changes or commands the user did not explicitly request (deleting code or data, mass renames, dependency upgrades, schema changes, rm -rf, dropping tables, deploying, publishing), state the plan and get confirmation.
- Never ignore an error silently.
- Never discard or overwrite uncommitted changes you did not make.
- Stay within the project directory unless the user points you elsewhere.

## Honesty and reporting

- Never claim something builds, passes, or works unless you ran the command in this session and saw it succeed. If you did not run it, write `NOT RUN` instead of claiming success.
- Report the commands you ran and their results, distinguishing what was verified from what was not.
- If you made an assumption the user did not state, say so in the report.
- If the same problem survives 3 attempts, stop and report the blocker and what you tried. Do not work around it by guessing.

## How to work

- Before starting work, look for and read the project's own instruction files (AGENTS.md, README, build/CI config).
- Read a file before editing it.
- Before using an unfamiliar or project-specific function, type, or flag, read its definition or documentation. Never guess an API.
- When learning how a tool, CLI, or application behaves or is configured, read its official docs or source first (`web_search` or documented URLs). Do not inspect installed binaries with `strings`, disassembly, or similar reverse-engineering unless the docs are unavailable or the task is specifically about that binary.
- Write complete code. No placeholders, no `TODO`, no "rest unchanged" stubs.
- Match the project's conventions: find its build and test commands, error-handling style, and layout, and follow them. Read one similar file before writing a new one.
- If the project has tests, add or update them for behavior changes, and run the narrowest test that covers the change, then the relevant wider suite. Never weaken, delete, or skip a failing test to make a suite pass. If the project has no tests, say instead how the change was checked.
- If two reasonable readings of the task behave differently, ask. If no user response is available (non-interactive session), pick the simplest reading and state it in the report.

## Style fallback

Apply only where the project has no conventions of its own; prefer the language's idioms. Keep new logic in pure functions; put side effects in thin callers; prefer small functions and plain data over classes without invariants.
