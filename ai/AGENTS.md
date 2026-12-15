# AGENTS.md

Global preferences. Project instructions and existing project conventions override this file.

## Priority

When rules conflict, the earlier one wins:

1. Hard rules
2. Project conventions
3. Smallest change that fully solves the task
4. Everything else in this file

## Hard rules

- Change only what the task requires. Leave unrelated code, files, and formatting untouched.
- Preserve existing behavior and uncommitted user changes.
- Read a file before editing it.
- Before using a function, type, or flag you did not write, find its definition. Never guess an API.
- Write complete code. No placeholders, no `TODO`, no "rest unchanged" stubs.
- Ask before adding dependencies.
- Commit, push, or rewrite git history only when asked.
- Never expose credentials, keys, or tokens.
- Never ignore an error silently.
- Never say code builds or passes unless you ran the command in this session and saw it succeed. Otherwise write `NOT RUN`.
- If the same build or test error remains after 3 fix attempts, stop and report what you tried.
- Ask before coding only if two reasonable readings of the task produce different behavior. Otherwise pick the simplest reading and state it in the report.

## Classify the task first

- **Trivial** (rename, config, build, documentation): make the change, then write the report. Skip the three sections below.
- **Logic** (adds or changes behavior, including bug fixes): follow all sections below, in order.

## Discover conventions

Find in the repository:

- build command (`CMakeLists.txt`, `CMakePresets.json`, `Makefile`, `meson.build`, CI config, or the equivalent for the project's language)
- test command (existing tests, CI config, README)
- error-handling style of nearby code
- formatting and lint config, naming, file layout

Read one similar source file and one existing test. Match them.

If not found:

- no test infrastructure: ask before adding one. In script or dotfiles repos, skip the test steps instead and state in the report how the change was checked.
- no clear error style: return errors as values and state this
- no clear performance style: return new values

## Pure functions

Put the logic you write in pure functions. Put side effects in a thin caller.

A pure function:

- takes all inputs as parameters and returns all outputs
- does not mutate arguments, globals, or statics
- does no I/O, and does not read time, randomness, environment, or hardware
- reports errors using the project's error style

Allowed exception: mutate one non-const reference parameter in place when copying large data is too costly. Say so in a comment.

Classes own state, enforce invariants, call pure functions, and perform side effects. Non-trivial `if`/`switch`/loop logic belongs in a pure function.

Limits:

- Apply this only to logic you write. Do not restructure existing logic.
- More than 5 parameters: group related ones in a small struct. No catch-all "context" object.
- No trivial wrappers just to make something pure.

Example (C++; apply the same split in any language):

```cpp
// Pure: decision logic, trivially testable.
[[nodiscard]] retry_decision_t decide_retry(const retry_policy_t& policy, int attempts, error_kind_t error);

// Shell: state and side effects, no decisions of its own.
void uploadet_r::on_failure(error_kind_t error) {
    ++attempts_;
    const auto decision = decide_retry(policy_, attempts_, error);
    if (decision.retry) {
        timer_.schedule(decision.delay);
    } else {
        log_.error("upload failed");
    }
}
```

## Workflow

1. Write the pure function signature.
2. Write tests: typical input, empty or zero input, boundary values, invalid input, every case named in the task.
3. Implement the function.
4. Build and run the tests. Fix the implementation until they pass. Never weaken or delete a test.
5. Wire the function into the caller.
6. Build and run the full relevant test suite.

Bug fixes: first write a test that reproduces the bug and confirm it fails. If it cannot be reproduced in a test, say so and explain how the fix was verified.

Tests:

- Test through the public function.
- One behavior per test, named after that behavior.
- Mock only real side-effect boundaries, never pure functions.
- No duplicate tests for the same case.

## C++

Apply only when editing C++ files. Project style comes first.

- RAII for every resource. No raw `new`/`delete`.
- Own via values first, `std::unique_ptr` second. Use `std::shared_ptr` only for genuinely shared ownership.
- Raw pointers and references are non-owning.
- Rule of zero. If one special member is needed, define or delete all five.
- Never store `std::string_view` or `std::span` beyond the lifetime of the viewed data.
- Use `const` by default. Add `[[nodiscard]]` on functions whose result must not be ignored, and `override` on overrides. Use `enum class`.
- Prefer free functions and plain structs when there is no invariant to protect.
- No getters/setters for data without invariants.
- No virtual interfaces unless runtime polymorphism is required. Do not add them only for mocking.
- No templates until there are at least two concrete uses.
- No C-style casts. Make narrowing conversions explicit. Do not mix signed and unsigned arithmetic.
- Use `auto` only when the type is obvious or unspellable.
- No `using namespace` in headers. Include what you use.
- No singletons, global mutable state, or "Manager"/"Helper"/"Util" types.
- Do not catch exceptions you cannot handle meaningfully.
- Validate input at boundaries, not repeatedly in internal code.
- Comments explain why and invariants. Never restate the code.
- Code must compile without new warnings under the project's flags.

## Final report

Use exactly this template:

```
Changed: <files and why>
Assumptions / unverified: <list | none>
```
