# AndroidQF collection (guided acquisition)

`--collect-android DIR` acquires from a USB-connected phone: it downloads the pinned official
AndroidQF collector, verifies its digest, asks the owner for explicit consent, then runs the
collector's interactive prompts.

## It needs a real TTY

The toolkit refuses acquisition without an interactive terminal and the device owner's consent
("Acquisition requires an interactive terminal and the device owner's consent."). A plain non-TTY
invocation prints that and exits — it is a gate, not a failure.

Drive it from an agent session with a tracked PTY process:

```
terminal(command="... --collect-android <DIR> --no-version-check", background=true, pty=true)
process_manage(action="log", session_id=...)     # read the current prompt
process_manage(action="write", data="\x1b[B")    # arrow down (move selection)
process_manage(action="submit", data="\n")       # Enter (accept selection)
```

Arrow keys are escape sequences, not text: `\x1b[B` = down, `\x1b[A` = up. `submit` sends the line.
Log first, then answer — a prompt that has not been printed yet has no answer to give.

## Prompt answers (owner-approved standard scope)

| Prompt | Choose |
|---|---|
| Backup | Only SMS |
| Download | Only non-system packages |
| Remove copies signed with a trusted certificate | No |
| Intrusion Logs | No — skipped automatically when the device is not AAPM-compatible |
| Hash files | No |
| Browser history / Magisk modules | No |

The default selection is not always the one to keep: "Download" opens on **All** and "Remove"
opens on **Yes**, so both need a deliberate move.

## Device-side steps the host cannot do

When the phone shows **Back up my data**, the owner must tap it (leave the password empty) and
keep the phone unlocked until the collection finishes. Tell the owner and wait — this cannot be
driven from the host.

## Reading progress

The download step runs for many minutes and emits no new prompt lines. Progress is visible only in
the output folder's size (hundreds of MB for a phone with a few hundred packages), so check
`du -sh <DIR>` rather than waiting on fresh log lines.

## Host prerequisites

- `adb devices` shows `device`, not `unauthorized`.
- USB debugging enabled and this computer approved on the phone.
- Ample free disk: the collection folder grows well past the size of the SMS backup.

## Guided acquisition can fail after a good collection

`--collect-android` can exit 1 with `Acquisition stopped: archive does not contain one unambiguous
AndroidQF collection` even though the collector ran to completion and the output folder holds a
valid collection (`acquisition.json`, `packages.json`, `apks/`, `bugreport.zip`, `dumpsys.txt`,
`files.json`, ...). Treat the folder as usable evidence, not as waste — do not delete it on the
strength of that message.

Fallback: scan the folder directly.

```
python3 -X utf8 scan/zero-breach-toolkit.py --phone <FOLDER> --preview --no-version-check
python3 -X utf8 scan/zero-breach-toolkit.py --phone <FOLDER> --no-menu \
  --json REPORT.json --share-json SUMMARY.json --no-version-check
```

`--preview` first: it prints `collection_type: androidqf` and the artifact checklist without
scanning, which is the cheapest proof the folder is readable.

## Two measurement rules

- **Read `exit_code` from the JSON report, not from the shell.** When the command is piped
  (`| tail`), `$?` is the exit status of the last stage of the pipe, so a piped scan reports 0
  even when the tool itself exited 2 or 3. The report's `exit_code` and `verdict.status` are
  authoritative.
- **Delete the collection once the scan is done.** It runs to multiple GB and holds private
  device records (SMS backup, app copies, bugreport, file inventory). Keep it only when the
  owner explicitly wants it retained.
