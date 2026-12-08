# Whole-Repo Removal Gate

Reclaiming disk by deleting local clones/directories while the remote keeps
the canonical copy. The gate below decides DELETE vs MOVE per directory,
before anything is touched. Rule summary lives in SKILL.md rule 13.

## The gate (DELETE requires every check to pass)

Run per candidate directory; any failure or error → MOVE the whole
directory out of the tree (staging), never delete it.

```bash
git -C "$dir" fetch --quiet origin            # fail → MOVE
git -C "$dir" rev-parse --abbrev-ref --symbolic-full-name '@{u}'   # empty (no upstream) → MOVE
[ "$(git -C "$dir" rev-parse HEAD)" = "$(git -C "$dir" rev-parse '@{u}')" ]  # else MOVE
[ -z "$(git -C "$dir" log --branches HEAD --not --remotes --oneline)" ]      # any unpushed commit on ANY branch/detached → MOVE
[ -z "$(git -C "$dir" stash list)" ]                                       # stash = unpushed work → MOVE
[ -z "$(git -C "$dir" status --porcelain)" ]                               # dirty or untracked → MOVE
git -C "$dir" ls-files --others --ignored --exclude-standard \
  | grep -vE "$REGEN_RE" | head -3             # any remainder → MOVE
```

Why the ignored scan matters: gitignored files are invisible to every push
check and die silently with `rm -rf`. The recurring fatal finds are `.env` /
`.env.local` (real credentials), local databases (`*.db`, WAL/SHM), browser
profiles, downloaded model files, generated preview/output dirs, and local
backups. `@{u}`-only ahead checks additionally miss branches with no
upstream — the `--not --remotes` log check is what catches those.

Regenerable-only allowlist for the ignored scan (top-level segment match):

```
node_modules dist build out .next .nuxt target __pycache__ .venv venv
.cache coverage .turbo .vercel .pytest_cache .mypy_cache .ruff_cache
.gradle Pods DerivedData .dart_tool .pub-cache .svelte-kit .astro
*.egg-info  .DS_Store
```

Everything else (including `.build/` Swift artifacts — regenerable but not
in the allowlist above by default) fails closed to MOVE. Failing closed on
doubt is the point; the owner can purge staging later with full information.

## No-git folders

A folder with no `.git` has no remote proof at all → MOVE, never delete
(it is by definition a sole copy). Exception: if the parent repo tracks
files inside it (`git -C <parent> ls-files -- <path>` non-empty), skip for
manual inspection instead of moving — moving breaks the parent's index view.

## Staging preflight (before the sweep, not during)

1. Create the staging dir and test-write it; abort the whole sweep if that
   fails (deletions must never start without a working move destination).
2. On macOS, external NTFS volumes mount read-only natively (`mount` shows
   `ntfs, ..., read-only`) — a big empty external disk is NOT a staging
   target until a writable driver exists. Fallback: a `~/Backups/` staging
   dir on the internal disk (out of the tree being cleaned; transfer to
   external later). Moves onto the same disk free no space — the win comes
   from the DELETEs; say so in the report instead of implying otherwise.

## Submodules and stale registrations

- Submodule candidate: run the same gate inside it. DELETE via
  `git rm <path>` in the parent (clears index entry, `.gitmodules` block,
  worktree). MOVE via `mv` out, then `git rm --cached <path>` in the parent
  plus removing its `.gitmodules` block.
- Stale `.gitmodules` blocks whose path is absent from both disk and index
  (`git ls-files -s -- <path>` empty): delete the blocks from `.gitmodules`
  only; there is no gitlink to remove.
- After moving/deleting a nested repo, the parent repo may show deletions
  for legacy files it tracked inside that dir. Verify each against the
  surviving copy (`git show HEAD:<path> | cmp - <copy>`) before committing
  the parent-side deletions; parent history retains the old copies either way.

## Post-sweep proof

- Re-check free space (`df -h`) and staging size (`du -sh`).
- Clone ONE deleted repo back shallow from the remote; require clean status
  and HEAD matching the pre-delete record; remove the scratch clone.
- Log every decision (DELETE / MOVE + reason) to a file; the log is the
  audit trail, not the terminal scrollback.
