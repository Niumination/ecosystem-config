# Adopting a full upstream repo drop (ZIP with repo + releases)

Sometimes the author ships a ZIP containing the whole upstream repo (git history plus
all bundle files) instead of individual bundles. Do NOT rebase the local applied line
onto it commit-by-commit.

## Procedure

1. Unzip to a temp dir; locate the embedded repo and the releases dir.
2. `git remote add upstream <tempdir>/hermes-agent-os && git fetch upstream master`.
3. **Diff the safety-critical artifacts first**: compare the upstream HEAD unit/config
   files against the LIVE installed ones (`diff <(git show upstream/master:<file>)
   <installed-file>`). If upstream already absorbed prior local deviations (e.g. the
   container-systemd directive removals), those deviations are obsolete — do NOT
   re-apply them; the diff proving equality is the evidence.
4. Rebase attempt is usually wrong: local applied-commits duplicate upstream content
   (same changes, different commit texts) and conflict on every file. Abort early if
   the first conflict is a wholesale-content duplication.
5. Preferred: `git checkout -B applied-upstream upstream/master`, rename to master,
   then re-apply ONLY the local fixes that upstream still lacks (check with grep, e.g.
   the plugin fail-closed gate fix), each as its own local-deviation commit.
6. Full test suites, then a smoke test of each newly added subsystem in disposable
   temp dirs (per its own runbook), then verify live services unchanged.

## Telegram routing live-verification (Bot API facts)

- A Telegram bot NEVER receives its own messages via getUpdates — probe messages sent
  by the bot cannot test routing; only messages from the human owner do.
- A bot cannot promote itself (`can't promote self`); `can_manage_topics` and other
  admin rights must be granted by a human admin in the Telegram UI. Precheck with
  `getChatMember` before attempting `createForumTopic`.
- `createForumTopic` returns `message_thread_id` — these are the route thread IDs.
- Errors worth distinguishing: `the chat is not a forum` (owner must enable Topics in
  group settings) vs `not enough rights to create a topic` (owner must grant
  can_manage_topics).
- Reading the bot token directly from `.env` into memory for API calls is fine as long
  as it is never printed or logged; use `getChat`/`getMe`/`getChatMember` outputs only.
- Verify routing outcome via the session DBs: each profile has its own
  `~/.hermes/profiles/<name>/state.db`; routed sessions appear there, and the DM
  session key must remain on the default profile (the key safety gate).
