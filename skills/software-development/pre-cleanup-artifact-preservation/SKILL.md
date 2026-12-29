---
name: pre-cleanup-artifact-preservation
description: "Before deleting refs or files, preserve the only copy."
version: 1.1.0
author: Hermes Agent
license: MIT
platforms: [macos, linux]
metadata:
  hermes:
    tags: [git, cleanup, recovery, artifacts, vault, provenance]
    related_skills: [production-secret-rotation, repo-release-hygiene, integration-verification]
---

# Pre-Cleanup Artifact Preservation

Cleanup deletes content that often has exactly one copy. Recover it first, prove the recovery, then delete — and leave a record of where the copy went.

## When to Use

- About to delete a branch, remote-tracking ref, or clone that holds commits whose files were removed from the mainline.
- About to remove files from a repo, or delete a directory, when the only other copy is a workspace you do not control.
- Any "archived privately" artifact produced by an agent or external collaborator: an ephemeral sandbox is not storage, even when the other side describes it as saved.

## Rules

1. **Order is recover → verify → delete.** Never the reverse. A ref that only appears redundant is the usual case: it holds the removed file's last reachable copy.
2. **The other side's claim of a private copy is a self-report.** Verify the *location*: a path inside someone's sandbox, a git-ignored temp dir, or an unpowered volume is not a copy you can restore from. Treat "archived safely" as unproven until you see a durable path.
3. **Verification is size, not count.** "6 files copied" is not a check. Compare each preserved file's byte size against `git ls-tree -r --long <rev>` and require an exact match for every file.
4. **Preserved material goes to a git-ignored path at 600, with a provenance note.** The note names the source commit, why it was removed from the repo, and that it must not be committed. A vault copy without provenance becomes mystery data nobody dares delete.
5. **Deleting is still the owner's call.** Preparing and proving a recovery is reversible work you can do; `git branch -D`, `push --delete`, or removing tracked content is not, until asked.
6. **Keep an unmerged branch alive as a tag, not as a bundle.** `git tag arsip/<tahun>-<bulan>-<topik> <sha>` holds the commits reachable at zero disk cost and restores with `git branch <nama> <tag>`; a `git bundle` duplicates history into a large file for the same guarantee. Deleting a branch whose commits never reached the mainline is a real loss the moment reflog expires — the tag is what makes "cleanup" reversible. Say in the report whether the tag was pushed: a local-only tag is not in any off-device backup, so the user may want it pushed (or dropped) deliberately.
7. **A file counts as a removable duplicate only after two proofs.** (a) Nothing in the repo refers to it — check dependencies, imports, npm/py scripts, build and lint config, and documentation, not one grep. (b) The surviving copy is **byte-identical** — `shasum -a 256` on both sides, not the same filename and not the same size. A claimed surviving copy must be located before it counts: if a tree-wide filename search cannot produce the copy (by name, then by content grep for differently-named duplicates), the claim is void and the file is a sole copy -- prior lists or notes asserting the copy exists elsewhere are not evidence. Report both proofs per file when the owner asks you to confirm nothing needed is being deleted; a batch-level "already checked" does not satisfy that request.
8. **Before deleting a directory, list symlinks that point into it.** A symlink resolved through a deleted directory becomes a dangling entry that still appears in `git ls-files`, so the repo looks intact while twenty paths are broken. Delete the dangling links in the same pass, and mention them in the report — a link to a shared bank outside the repo is useless to a recipient who does not get that bank.
9. **Treat an external cleanup audit as claims, not authority.** Before accepting "safe to delete", verify live consumers with symlink targets (`readlink -f`), running processes (`pgrep -fl`), active tunnel configs/logs, and nested bundle paths (`.../Contents/Home/bin/...`). `brew services none` does not prove a foreground tunnel is absent; `/usr/local/bin/<tool>` may symlink into `/Applications`; an extracted JDK may hide its binary under `Contents/Home/bin`.
10. **Back up Hermes config with `hermes backup -o <path> -k 0`, then `unzip -t <path>`.** Default retention deletes older archives; `-k 0` keeps them, and the zip test proves the archive is readable before it is trusted as a restore path.
11. **Before moving a symlink itself, resolve its target.** A relative target (`Desktop/...` from `~/`) breaks the moment the link changes directory, and the breakage is silent until something reads through it. `readlink` first; then either move the dereferenced content or recreate the link at the destination with an absolute target. (Deleting a directory and breaking inbound links is rule 8; this is the outbound direction.)
12. **Split a home-directory sweep into execute-now vs investigate-first, and decide each investigate item on three evidences, not on name or age.** A stale-looking dotdir/tool dir is clear-cut only when all three agree it is dead: the binary is gone (`which <tool>` empty, absent from brew/npm globals), nothing is running (`pgrep -fl <name>` empty), and no shell/agent config references it (grep `~/.zshrc`, `~/.zshenv`, `~/.config/zsh/`, agent config). Failing any one check sends it to the investigate pile — a directory whose last log is weeks old but whose binary you cannot account for stays until the owner decides. A file that turns out to be a credential during the sweep moves to the vault at 600: a cleanup pass is neither a license to delete secrets nor a reason to leave them world-readable where they were found.
13. **Whole-clone removal passes a fully-pushed gate, or it moves.** Before deleting a local clone/dir to reclaim space: fetch; require HEAD identical to upstream; require empty `git log --branches HEAD --not --remotes` (catches unpushed commits on any branch and branches with no upstream that an `@{u}` count misses); empty stash; clean porcelain; and an ignored-file scan (`ls-files --others --ignored --exclude-standard`) in which only regenerable patterns pass (node_modules, build/, target/, caches) — a `.env`, local DB, browser profile, or any other ignored remainder fails the gate and the whole directory moves out of the tree instead of being deleted. Gitignored content is invisible to every push check, which is exactly why it must be scanned. Gate commands, submodule/stale-.gitmodules handling, staging preflight (incl. read-only NTFS on macOS), and clone-back proof: see `references/whole-repo-removal-gate.md`.
14. **A repaired duplicate is not a replacement for a corrupt original.** When an archive is truncated and `zip -FF`/salvage produces a repaired copy, keep the broken original unless the owner explicitly approves replacing it. The broken file may be the only evidence of the original failure and the only copy of the old bytes. Record both names/sizes/SHA-256, prove the repaired copy with `unzip -t` plus a canary extraction, and never delete the broken original just because a repaired one exists.

## Archive Without Deleting (staging/runtime source)

When the goal is a durable copy of a source tree while the source stays active (staging/runtime directory, handoff bundle), this is not a cleanup and not a hibernation. Do not delete, rename, or change the project status. Create the archive as a new artifact, prove it, and record that the source remains the live copy.

1. Record the source state before archiving: file count, size, and `git status` if it is a repo. Do not edit the source while the archive is being built.
2. Decide exclusions explicitly and write them down. Keep secrets out of the archive (`.env`, `.env.*`, keys, credentials, browser/session/cache data). If a secret must be preserved, handle it separately at 600 with owner approval; never let it ride into a shared tarball.
3. Build a per-file manifest with SHA-256 and a file count from the extracted tree. A tarball alone is not a manifest; a manifest with a count only is not content proof.
4. Create the tarball from that tree, then record the tarball's SHA-256 and size.
5. Restore-test: extract to a fresh temp dir and compare with the source using the same exclusion patterns. `diff -qr` is valid only when both sides have the same excludes; otherwise `.env`/cache differences create false failures. Require zero differences and manifest count == extracted file count.
6. Store the archive outside any repo or cleanup-prone path, with a provenance note: source path, why archived, exclusions, restore command, and that the source remains active/unchanged. Update only references that point at the old staging path; do not rename the project, remove it from catalogs, or call it hibernated.

**Completion criteria:** tarball SHA-256 recorded; restore diff 0 with the same excludes; manifest count == extracted count; source still present and not deleted; no secrets in the archive.

## Project Work-Debris Cleanup (owner says "delete all work debris")

Use when removing intermediates, logs, QC frames, old builds, or caches from a project folder — not a repo ref and not the only copy of a deliverable.

1. **Classify before deleting.** `du -sh <dir>/* | sort -h`; separate final deliverables/source/docs from intermediates, logs, QC frames, old builds, and caches. "Sampah" never includes the only copy of a final deliverable or source; keep those unless the owner explicitly names them for deletion.
2. **Check live consumers and inbound links.** Before `rm -rf` on a directory: `find <parent> -maxdepth 3 -lname '*<dirname>*'` for symlinks pointing into it; `lsof +D <dir>` for open handles (some entries need sudo); `pgrep -fl <name>` for long-running writers. If any link/handle exists, repoint/update it or preserve the directory; deleting it leaves a dangling link or kills a running job.
3. **Delete only the classified intermediates**, then verify: `du -sh <dir>` before/after and `df -h <mount>`; run `find <parent> -xtype l` for dangling links. Report exact paths/sizes reclaimed, paths kept, and anything blocked.
4. **Do not turn a cleanup into deletion of the deliverable.** If the only copy is a final/source, stop and ask; "all work debris" is not a blanket license to remove it.

## Procedure

### 1. Inventory what is at risk before touching refs

```bash
git ls-tree -r --long <rev>^ -- <dir>/          # names + sizes of what the ref holds
git log --oneline -1 <rev>                       # confirm this is the commit you think
git reflog --all | grep -E '<sha>|<branch>'      # is it still reachable some other way?
```

### 2. Recover the content from the git objects

```bash
for f in $(git ls-tree -r --name-only <rev>^ -- <dir>/); do
  git show "<rev>^:$f" > "<vault>/$(basename "$f")"
done
chmod 600 <vault>/*
```

Objects stay readable while any ref, reflog entry, or unreachable object holds them — so recovery is still possible *after* a branch delete, but not after a GC that prunes it (`git gc --prune=now`). If the content matters, recover before the cleanup, not after.

### 3. Prove the recovery

```bash
git ls-tree -r --long <rev>^ -- <dir>/ | awk '{print $4}' | sort > /tmp/expect.txt
for f in <vault>/*; do stat -f '%z' "$f"; done | sort > /tmp/got.txt
diff /tmp/expect.txt /tmp/got.txt && echo "sizes match, 1:1"
```

### 4. Confirm the destination is ignored, then write the provenance note

```bash
git check-ignore -q <vault>/<file> || echo "NOT IGNORED — pick another path"
```

The note states: source commit + path, who produced it, why it left the repo, restore command, and "do not commit". Reports that must stay local belong in the same place as this file, never in a public repo.

### 5. Then delete, and say where the copy lives

Delete only what was asked and only after step 3 passed. In the report name the vault path and the backup/ref names, so the next session does not re-derive them or assume the content is gone.

## Pitfalls

- **An archive is not a backup until a restore test, and a count is not content proof.** For a tarball, count files inside the archive and manifest the extracted tree separately; then restore and diff. A manifest generated before compression can drift from the compressed artifact if the source changes; regenerate after the last write, and compare the extracted tree, not the tarball listing.

- **"Nothing depends on it" must be a sweep, not a grep.** Content can be referenced from outside the repo — agent tooling directories, wrapper scripts, config stores, cron. Enumerate the consumers, and if your first pass was narrow, say so and finish it rather than reporting the narrow result as the conclusion. For a file inside a repo the sweep is concrete: dependency manifest, source imports, package scripts, build/lint/tsconfig config, CI workflow, and the docs. `git status` and `git ls-files` alone prove nothing — symlinks, ignored files, and files referenced only by prose never show up there, which is how leftovers from another project survive a "clean" pass. Find them by grepping the whole tree for the other project's tell-tale names (stack names, the originating repo's name, its distinctive env vars) and inspecting every hit.
- **Deleting a directory silently breaks symlinks elsewhere.** See rule 8: run a dangling-link check before the delete, not after the user notices.
- **A branch that reads like a duplicate still costs a recovery when wrong.** The cheap move is preserve → verify → delete; reconstructing from memory later is not possible.
- **Branch deletion in a clone is not upstream deletion.** `git remote prune` removes stale local copies of refs already deleted remotely — harmless; deleting a local branch that holds the last copy is not. Keep the two apart in both action and wording.
- **Do not "restore" preserved material into a tracked path** to make it visible. That republishes exactly what was deliberately removed.
- **A cleanup target may be a parent, not a file.** Inventory every top-level child before `rm -rf` and classify only-copy vs redundant. Deleting a parent can remove the last archive even when its temp siblings are clearly disposable; the only-copy proof is per surviving artifact, not per folder.
- **Root-owned file ≠ need sudo.** Unlink permission comes from write access to the parent directory, not file ownership — a root-owned artifact inside your home dir usually deletes with plain `rm`. Try that before escalating to a sudo prompt you cannot answer non-interactively.
- **A classification list expires; deletion evidence does not transfer.** Between audit and execution, trees gain uncommitted work and remotes gain commits, so a stored "safe" list proves nothing at delete time. Re-run the full gate immediately before each deletion in the same sweep. When the owner asks for certainty ("check again, I want 100%"), the deliverable is per-item evidence from the verification round -- byte-compare results, lockfile/host enumeration, dirty-content inspection, mtime ordering -- reported item by item, not a re-assertion of the earlier list. Any item that fails re-verification downgrades to MOVE (preserve) without debate.

## Verification

- [ ] Every at-risk file identified from the tree listing (names + sizes)
- [ ] Content extracted to a git-ignored path, 600
- [ ] Size-for-size match against `ls-tree -r --long`, not a file count
- [ ] Provenance note written (source commit, reason, do-not-commit)
- [ ] Live consumers checked (symlinks, processes, tunnel configs) when the source is an audit report
- [ ] Deletion limited to what was asked; the report names where the copy lives (vault path **and** any tag/ref kept, with push status)
