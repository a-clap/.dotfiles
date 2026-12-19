---
name: api-contract-doc
description: Use when the user asks to write, generate, or update an LLM-facing API contract document (AGENTS.md, LLM.md, API.md) for a library or generated package, so another LLM can consume the API without reading the full source. Use ONLY when the goal is a standalone contract/summary doc for LLM consumers, not ordinary human documentation or docstrings.
---

# API contract document for LLM consumers

You are writing a single self-contained document whose only reader is another
LLM that has access to the library's source but should not need to grep it.
Optimize for: one file, deterministic layout, signatures over prose, no
references that break when the file is chunked.

## Process

1. Determine the public API surface: read the package's entry points,
   public headers/modules, and re-exports. Ignore private/internal code.
   If the library has an existing README or docs, mine them for contracts,
   but verify every signature against the actual source — never trust
   prose over code.
2. For every public function/type, extract: name, parameters with types,
   return type, error behavior (thrown exceptions vs returned error values),
   ownership/nullability of parameters, and side effects.
3. Write the document following the layout below, in exactly this order.
4. Verify: every claim in the doc must be checkable against the source you
   read. If you did not read a definition, do not document it — mark it
   "unverified" or omit it. Never invent a signature.

## After writing: pair the doc with agent instructions

An unread or stale contract doc is worthless. Unless the user declines:

- If the repo uses AGENTS.md (or similar), add/update the module's file to
  (a) require reading the contract doc before grepping the module source,
  (b) require any public-surface change — added/removed/renamed symbols,
  signature/default/contract changes, error behavior, lifetime/threading
  rules — to update the doc in the same change set, and (c) require the
  doc's fixed section order to be preserved across edits (consumers diff
  and chunk it).
- State in the doc's Version section whether it is generated (regenerated
  with codegen; hand edits lost) or hand-maintained (edited alongside code).

## Required layout

```
# <Library> API contract
## Purpose            — 2-3 sentences: what the library does, what it is NOT.
## Quick start        — primary flow as a complete runnable example (init -> call -> result).
## Types & enums      — compact tables: value | meaning | constraints.
## Public API         — one block per function/type, format below.
## Lifecycle & state  — what holds state, ordering constraints, thread-safety.
## Errors             — error type(s), when they occur, how to recover.
## Do not             — files/regions/symbols the consumer must not touch or edit.
## Version            — package version and what this doc covers.
```

Keep the section order and headings identical on every regeneration —
consumers may diff or chunk this file.

## Per-function format

```
### <name>(<param: type>, ...) -> <return type>
<one line: what it does>
Preconditions: <what must hold before the call> | none
Errors: <what it throws/returns and when> | none
Notes: <ownership, nullability, side effects> | none
```

Rules:

- One block per public function/type, no grouping by file.
- No prose paragraphs longer than 3 lines. No "as mentioned above".
- Tables for enums/flags, never lists.
- Quick start shows the primary flow. Add 1-3 more end-to-end examples
  only for genuinely distinct flows (e.g. async/event subscription vs
  request/response), within the line budget; each must be complete
  and copy-pasteable, no `...` elisions.
- Total document under ~400 lines. If it exceeds that, drop rare/internal
  APIs into a final "Extended API" terse-signature list instead of expanding.

## Style constraints for LLM readability

- Flat structure: headings + code blocks + tables only. No nested bullet
  lists deeper than one level.
- No forward/backward references ("see section X") — each block is
  self-contained because the file may be split across context windows.
- Literal signatures, matching the source exactly, including default values
  and generic parameters.
- Mark generated code and user-editable regions explicitly under "Do not".
- If the library is regenerated (codegen), note that the doc is generated
  and must be regenerated too — hand edits will be lost.
