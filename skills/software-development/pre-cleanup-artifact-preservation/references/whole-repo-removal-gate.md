# Whole-Repo Removal Gate

Reclaiming disk by deleting local clones/directories while the remote keeps
the canonical copy. The gate below decides DELETE vs MOVE per directory,
before anything is touched. Rule summary lives in SKILL.md rule 13.

## Inventory & classification (before the gate)

The gate decides per directory; the audit decides what is a candidate.

- Discover repo roots at depth ≥4 (`find -maxdepth 4 -name .git`, excluding
  `node_modules`/`vault`): a depth-3 scan silently misses repos nested in
  archive-style folders (e.g. `archive/projects/<repo>`), which then never
  get classified and quietly keep bloating the disk.
- Per root, collect in one loop: `du -sk`, `log -1 --format=%cs`,
  `status --porcelain | wc -l`, `rev-list --count @{u}..HEAD`, origin name.
  Join against GitHub in bulk:
  `gh repo list <org> --limit 300 --json name,archivedAt,pushedAt`
  (field is `archivedAt`, null = not archived; `archived` fails the whole
  query and yields an empty file that looks like an auth error).
- Normalize remote names case-insensitively before joining: origins arrive
  as `git@github.com:<org-lowercase>/<Repo>`; a case-sensitive strip
  (`s|.*Org/||`) misses them and falsely reports "no GitHub counterpart",
  which wrongly blocks (or wrongly moves) a clean repo. Take the basename
  and lowercase both sides.
- Classify dormant vs active by last-commit age + path (inactive/sandbox/
  archive) + backlog status; a repo can be clean and fully pushed yet still
  be the wrong deletion because it is merely quiet, not finished.

## The gate (DELETE requires every check to pass)

Run per candidate directory; any failure or error → MOVE the whole
directory out of the tree (staging), never delete it. Evidence expires:
a classification from an earlier audit is a claim about the past (trees
gain uncommitted work, remotes gain commits) -- run the full gate
immediately before each deletion, in the same sweep, whatever an earlier
list said.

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

## Cache-directory deletion proofs (non-repo dirs)

Deletion candidates outside repos (build caches, package caches) are only
safe with per-tool evidence -- "it is a cache" is not proof:

- **Pub cache**: enumerate `~/.pub-cache/hosted/` -- only `pub.dev` present
  means pure re-downloadable cache. Any other host = private packages that
  may be unrecoverable; keep or move instead.
- **npm/uv caches**: content-addressed download caches (`_cacache`, `_npx`,
  uv `archive-v0`/`sdists-v9`) regenerate by construction. Confirm the path
  is the tool's canonical cache dir (`uv cache dir`) before deleting.
- **Playwright browsers**: the cache dir must contain only versioned browser
  dirs + `.links`. Any profile-like directory = user data, stop.
- **Neovim lazy/mason**: read the dirty *content*, not the count. Clone dirt
  of `?? doc/tags` (generated help tags) is safe; a modified source file is
  a local edit that re-clone destroys. Mason packages are safe to delete
  when the config drives them (`ensure_installed` list + lockfile exist) --
  they reinstall on next start.
- **`node_modules`**: regenerable only when a lockfile exists
  (`package-lock.json`/`pnpm-lock.yaml`/`yarn.lock`) AND no `patches/` dir
  (patch-package edits live there and apply at install). Missing either
  means the installed tree may be the only copy of that exact state.

A claimed surviving copy must be *located*, not trusted: lists and earlier
notes saying "already copied to X" are claims. `find` the copy by name
across the tree (a differently-named copy needs a content grep); an empty
result overrides the claim -- treat the file as a sole copy. Then prove
identity per the duplicate rule (byte-compare), including zip-vs-folder
pairs: compare `unzip -l` names+sizes against the extracted folder;
identical per-file sizes make the zip the redundant side, but the folder
may be a superset (extra subdirs) -- preserve the folder, and delete the
zip only after the folder is verified at its destination.

Dirty source tree, deletable artifacts: a dirty tree fails the whole-dir
gate, but already-built artifacts (APKs, binaries, bundles) inside it can
still be deleted when mtime ordering proves they predate the dirt --
artifact mtime older than every dirty file's mtime means the artifact was
built from committed code and rebuilds from the pushed HEAD. If any dirty
file is older than the artifact, the artifact may embed uncommitted code:
move, don't delete.

## Moving trees to permission-less volumes (exFAT)

- exFAT (and mounted-Windows volumes in general) has no symlinks or
  permission bits. Trees with symlinks (venvs, `node_modules/.bin`) cannot
  be moved folder-wise without silently breaking links: archive with `tar`
  instead (symlinks and modes survive inside the archive).
- Before any plain copy, scan filenames for credential-shaped names
  (`*.env*`, `*token*`, `*secret*`, `*password*`) -- expect stdlib false
  positives (`token.py` in vendored python). A real hit (e.g. a
  `*_KEYS.env` file) means tar+GPG, never a plain copy to a world-readable
  filesystem.
- Record parity baselines before archiving (`find <tree> -type f | wc -l`,
  `-type l` count, `du -sh`); verify the same counts in the extracted
  archive before touching the original.
- **Rehearse the pipeline on a small sacrificial set first** (tar → copy →
  encrypt → decrypt → byte-compare) before archiving a tree that holds
  credentials; a pipeline proven on 36 MB of test files catches path,
  passphrase, and filesystem surprises while they are still free.
- **Empty GPG keyring ⇒ symmetric, not asymmetric.** If `gpg --list-keys`
  is empty there is no key to encrypt to; use
  `gpg --batch --pinentry-mode loopback --passphrase-file <vault-passphrase-file> -c --cipher-algo AES256`
  instead of importing a backup private key onto the machine -- a backup
  key made live is a standing exposure. Prove the chosen path with a
  roundtrip on the rehearsal set before trusting it with the real archive.

## Backup-series pruning

- Daily backup zips are a series: keep the newest *verified* copies
  (`unzip -t` clean; for SQLite state, extract and run `PRAGMA
  integrity_check`) and prune older dailies -- each newer archive supersedes.
- A one-off named snapshot (rollback point containing config/.env/DB state)
  is NOT part of the series: it is a distinct recovery point and usually
  its only copy -- move it (tar+GPG), don't delete it as merely old.
- Check the newest archive's age: a multi-day gap usually means the backup
  job itself is paused/dead -- report the gap as its own finding and take a
  fresh verified backup before pruning anything.

## Bare mirrors: parity proof before deleting the local copy

A bare mirror tree duplicates a remote that still exists (archived remotes
count -- archived is not deleted, and unarchive restores push access).
Deletable only with a fresh parity proof taken inside the deletion loop,
not from audit notes: local `git --git-dir=<mirror> rev-parse HEAD` must
equal `gh api repos/<org>/<repo>/commits?per_page=1 --jq '.[0].sha'`.
Re-check at delete time -- another session may have pushed since. A mirror
whose HEAD differs is the sole copy of those commits: keep it.

## Delete cache subdirs, never tool homes

Tool homes (`~/.gradle`, `~/.npm`, `~/.hermes`) mix disposable caches with
sole-copy config (init scripts, daemon state, credentials, profiles).
Enumerate the root first, then delete only the verified cache
subdirectories (`caches/`, `wrapper/`, `_cacache/`, `_npx/`) -- everything
else in the root stays, knowingly. Deleting an application's cache
subtree while it runs is safe on Unix (unlink semantics; the app
recreates files on TTL/expiry by design) -- verify the app still responds
afterwards instead of assuming either way.
