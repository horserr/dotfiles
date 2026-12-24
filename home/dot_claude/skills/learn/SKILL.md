---
description: Turn our recent work into a concise study note: problem, root cause, mechanism, mental model, and pitfalls.
argument-hint: [optional focus area]
disable-model-invocation: true
---

Turn the work we just did into a study note I can learn from.

Focus area (optional): $ARGUMENTS — if provided, scope the note to it.

**Ground the note in evidence first.** Reconstruct what actually changed from the repository, not from memory of the conversation: check `git diff` and `git log -p -1`, re-read the key files, and confirm the commands and error messages involved. If no recent solved problem exists in the conversation or working tree, say so and ask what to cover instead of inventing one.

Write the note with these four sections, in order:

1. **Problem & Root Cause** — the symptom, then the underlying technical reason it happened. State the root cause as a mechanism, not a restatement of the symptom.
2. **Solution Mechanism** — how the fix works step by step under the hood, referencing the exact files, functions, and commands changed.
3. **Mental Model / Pattern** — the general engineering concept, design pattern, or tool behavior this illustrates, and where else it applies.
4. **Pitfall to Watch For** — one concrete mistake or edge case to remember next time, and how to recognize it early.

Keep the note tight (around 250 words; longer only if the change is genuinely architectural). Prefer specific facts — names, commands, error text — over generalities, and mark anything you could not verify as uncertain.
