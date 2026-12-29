# Archive candidate selection from a GitHub inventory

Goal: choose candidates for reversible hibernation from the owner's repos, without touching any repo during the selection pass.

## Inventory

```bash
gh api user --jq '.login'
gh repo list <owner> --limit 500 --json name,isPrivate,isFork,isArchived,isEmpty,isUserConfigurationRepository,createdAt,updatedAt,pushedAt,diskUsage,description,url,primaryLanguage,stargazerCount,forkCount > scratch/repos-owner.json
```

Probe valid fields with `gh repo list <owner> --limit 1 --json` when a field is rejected; do not assume `visibility`, `size`, or `isDisabled` exist. Script against explicit fields and filter `isFork` locally so forks can be reported as excluded rather than silently dropped.

## Filters before ranking

1. Exclude forks, already-archived repos, the profile repo, and empty repos; handle empty repos as a separate owner decision.
2. Compute idle days from `pushedAt` against a freshly captured timestamp.
3. Cross-check every idle candidate against active surfaces: `BACKLOG.md`, `docs/registry/project-catalog.md`, `docs/registry/deployment-status.md`, `docs/registry/halted-repos.txt`, `ecosystem.json`, `README.md`, local directories, `vercel project ls`, and `gh api repos/<owner>/<repo> --jq '.open_issues_count'`.
4. Generated outputs that enumerate every repository are inventory, not active references. Exclude them from the reference check or every candidate will look referenced.
5. A repo marked halted by owner decision may still show recent pushes from dependency-bot PRs. Close those PRs before archiving; do not treat bot pushes as evidence of active development.

## Tiering

1. **Clear** — idle past the chosen threshold, no local folder, no deployment, no active reference, zero open issues/PRs.
2. **Hold** — referenced in active docs, has a local folder, is deployed, or is below the threshold.
3. **Special** — empty repos, halted-by-decision repos, and private repos with env/PII content; each needs a separate owner decision and vault backup before archiving.
4. **Excluded** — already archived, forks, and the profile repo.

## Reporting

Give the owner a short table (`repo | visibility | idle days | size | reason`), scope counts (total, forks, owned, public, private, archived, empty), and the ordered execution steps from SKILL.md. State explicitly that nothing was changed.

Do not present GitHub `diskUsage` as reclaimed Mac disk. Archiving a GitHub repo preserves history but frees local space only when the local folder is later removed with a verified vault backup.
