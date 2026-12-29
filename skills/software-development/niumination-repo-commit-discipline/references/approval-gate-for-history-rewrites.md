# Destructive operations need an explicit trigger — and force-push is never one

The gate is not limited to big obvious commands. History-rewriting operations
are destructive, they qualify, and the fact that they arrive as a side effect of
an unrelated fix does not exempt them.

## Force-push is banned outright

The owner's standing rule: **never force-push** — not `--force`, not
`--force-with-lease`, not `-f`. No trigger word ("gas", "kerjakan", "fix")
overrides it. The rule exists to stop a rewrite before it happens, which is only
possible if the request comes first, so there is no "just this once" path.

A rejected push is information that the remote moved, not a problem to overwrite.
Reconcile instead:

```bash
git fetch origin main
git status -sb          # ahead N, behind M
git pull origin main    # rebases local commits onto the moved remote
git push origin main    # clean fast-forward
```

## When a fix would rewrite published history

Typical case: a commit was already pushed, then the commit message turns out to
contain a problem — a mangled character, a wrong claim, a secret. The tempting
repair is `commit --amend` followed by a push, and that is exactly the path that
is closed.

Repair it with a **new commit** that supersedes the wrong one. If the defect is
only in the message of an already-pushed commit, say so plainly and let the owner
choose between leaving it and adding a corrective commit. Never rewrite published
history to make it look clean.

## What is actually irreversible here

Be precise rather than apologetic, and let the user decide:

- Deleting a branch, tag, or submodule pointer: shared state, needs approval.
- `git reset --hard`, `clean -fd`, bulk `chmod`, unloading a launchd job: always
  destructive, never assumed.

## A subtle ordering trap

A *new* commit that fixes a problem is always safe. Amending a *pushed* commit
rewrites its SHA and needs a force-push, so it is not an option here. Prefer a
new commit and the question never arises.

## Related recurring friction: mangled characters in generated text

This comes up enough in Indonesian/English technical prose to be worth naming.
Long generated files occasionally pick up stray CJK glyphs, usually at a
word boundary where a transliteration was interrupted. Two consequences:

- Commit messages and documentation pick up the same defect.
- The repair tempts an amend-and-force-push, compounding the cost.

Defensive measure: after writing a long file or a commit message, scan for
characters outside the expected set and print them with their codepoint names.
Catching it before the commit exists removes the need for an amend entirely.
