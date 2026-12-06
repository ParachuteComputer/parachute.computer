---
title: "It changed somewhere else"
summary: "`conflict`, `precondition_required` or `transition_conflict`: the record changed after your AI read it, so nothing was overwritten. Read it again and redo the change."
door: fix
order: 5
errors:
  conflict: "conflict"
  precondition_required: "precondition_required"
  transition_conflict: "transition_conflict"
checked: "parachute-core next: packages/vault/core/src/mcp-refusal.ts (conflict: current_updated_at, hint; precondition_required), core/src/notes.ts (TransitionConflictError), core/src/mcp.ts (which updates need if_updated_at, and what stands in for it: if_body_rev, state_transition, append), at next 9016a6b; claude.ai run of 2026-11-25 (a live page's conflict line)"
---

You, another AI or a live page changed the record between your AI reading it and writing it. Parachute refused the
write rather than lose the other change. Nothing was changed.

## conflict

The AI passed `if_updated_at` and the record has moved on. The refusal carries the record's `current_updated_at`.
Read the record again, apply the change to what's there now, and write with the new `updatedAt`. A live page should
show the new version and say so; in our claude.ai run Claude's own page said "This task changed somewhere else —
showing the latest. Try again."

A refusal of a write with `if_body_rev` carries `current_body_rev` instead: read the body (or its lines) again and pass
the new `body_rev` as `if_body_rev`.

## precondition_required

The update didn't say which version it read. Pass the one that fits the change:

- `if_updated_at`, the `updatedAt` you read: any change (its body, fields, tags, links or path).
- `if_body_rev`, the `body_rev` a read gives with the body or its lines: a change to the body alone. An edit by line
  number needs it, and nothing else stands in for it.
- `state_transition: { "field": "status", "from": "open", "to": "done" }`: a field moved from the value you read to a
  new one. On its own it needs nothing else; the `from` is the check.
- Adding to the start or end of the body (`append`, `prepend`) needs none.

Read the record, then write with one of these. `force: true` skips the check and overwrites whatever is there: only
when the person asked for that, never to get past this refusal.

## transition_conflict

A `state_transition` (`status` from `open` to `done`, say) found a different value there: someone moved it first. The refusal says what the field holds now. Tell the person, or redo the change from the current value.
