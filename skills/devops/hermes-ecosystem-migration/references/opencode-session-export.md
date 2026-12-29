# OpenCode/Hermes session export vs live store

Use when the source history is an exported transcript but the real question is what actually happened, or when continuing a session across agents/hosts. An export is a serialized view, not proof of the full transcript.

## Principle

- Prefer the live session store read-only when it exists. Exports can be stale, truncated, or filtered; assistant messages can have empty text while the reasoning/tool parts remain, or vice versa.
- Reconstruct only records that exist. If the live store is unavailable, report what the export proves and mark the rest UNCHECKED; do not invent missing assistant turns or tool results.
- Use export counts and live counts as a cross-check, not as a reason to overwrite one with the other.

## OpenCode

- Live DB: `~/.local/share/opencode/opencode.db`. Open read-only: `sqlite3 file:...?mode=ro` or Python `sqlite3.connect('file:...?mode=ro', uri=True)`.
- `session_v2` is the current session table: id, project_id, title, time_created/time_updated, parent/fork fields.
- `session_message` is one row per message: id, session_id, type (`user`, `assistant`, `system`, `synthetic`, `idle`), seq, timestamps, and a JSON `data` blob.
- `session_part` is one row per part: message_id, session_id, ordinal, type (`text`, `reasoning`, `tool`), call_id, timestamps, and JSON `data`.
- Assistant `data.content` can be empty; text/reasoning/tool payloads often live in `session_part`. Tool calls carry input commands and outputs in the part/state; a text-only export can omit them.
- Useful counts: messages by type, parts by type, tool-call count, last message/part time. Reconcile against the export's counts and explain the difference.
- Open the DB read-only while the agent is running; WAL/SHM may exist. Do not write, vacuum, or repair it from a forensic session.
- Do not print credentials or full config from tool outputs. For a suspected writer, inspect command/tool names and truncated output, not secrets.

## Hermes

- Use the documented Hermes session/state store for the profile/host; inspect the actual schema before querying. State timestamps may be float epochs rather than ISO strings, so convert before range queries.
- A session export may omit the gateway/tool layer; verify what the source actually ran from tool parts or logs, not just assistant text.
- If two stores disagree, treat the live store as the current truth and the export as historical evidence; state the discrepancy.

## Reporting template

- Session id/title, created/updated, message count by type, tool-call count, last outcome/time.
- Export vs live: counts, missing assistant/tool content, reason if known.
- What can be continued from the evidence, what is UNCHECKED, and the next checkpoint.

## Pitfalls

- Do not treat a nonempty export as complete just because it has a success outcome; the outcome field can belong to the last turn, not the whole session.
- Do not use `head -c` on JSON before parsing; truncate only after parsing structured fields.
- Do not write to the live store, migrate a profile from an incomplete export, or claim a full transcript when only a summary was captured.