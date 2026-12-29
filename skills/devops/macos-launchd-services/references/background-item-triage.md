# Background-item notification triage

Use when macOS reports a background item from a vendor the owner does not recognize, or when a helper appeared without an acknowledged install.

## Procedure

1. **Identify the label, read-only.**
   ```bash
   launchctl list | grep -iE '<vendor>|<app>'
   find /Library/LaunchDaemons /Library/LaunchAgents ~/Library/LaunchAgents -maxdepth 1 \
        \( -iname '*<app>*' -o -iname '*<vendor>*' \) 2>/dev/null
   launchctl print system/<label> 2>&1 | head -25
   ```
   Capture `state`, `runs`, `Program`, and `Label`. A service can be loaded and still `state = not running`, `runs = 0`.

2. **Prove the publisher, do not infer it from the name.**
   ```bash
   plutil -p /Library/LaunchDaemons/<label>.plist
   codesign -dv --verbose=4 <Program> 2>&1 | grep -iE 'Identifier|TeamIdentifier|Authority|Signature'
   shasum -a 256 <Program>
   stat -f 'birth=%SB modify=%Sm %N' -t '%Y-%m-%d %H:%M:%S' <plist> <Program>
   ```
   A valid `Developer ID Application` chain means the binary is publisher-signed. It does **not** mean the owner approved the background item. State those as two separate findings.

3. **Find the originating app and install source.**
   ```bash
   find ~/Library ~/Downloads ~/.config ~/Library/Caches -maxdepth 4 \
        \( -iname '*<app>*' -o -iname '*<vendor>*' \) 2>/dev/null
   brew list --cask | grep -i <app>
   brew info --cask <app>
   ls -la "$(brew --prefix)/Caskroom" | grep -i <app>
   ```
   Check `~/Library/Application Support/<App>`, `~/Library/Preferences/<label>.plist`, `~/Library/HTTPStorages/<label>*`, `~/Library/Caches/<label>`, `~/Library/Caches/SentryCrash/<App>`, `~/Library/Application Support/CrashReporter/<App>_*.plist`, and Homebrew `Cask/<app>--*.dmg` plus the matching `downloads/<hash>--<App>_*.dmg`.
   If the app bundle and Caskroom entry are gone but the helper remains, call it an **orphaned helper**, not an active installation.

4. **Clean up in this order.** System files need administrator rights the agent does not have.
   ```bash
   # user runs in their own Terminal; never request the password in chat
   sudo launchctl bootout system/<label> 2>/dev/null
   sudo rm -f /Library/LaunchDaemons/<label>.plist /Library/PrivilegedHelperTools/<label>
   ```
   Then remove user-owned artifacts with **explicit paths**, not a broad `rm -rf *<app>*`. Delete the crash-report file with `find "$HOME/Library/Application Support/CrashReporter" -maxdepth 1 -name '<App>_*.plist' -delete`. Clear cached preferences with `defaults delete <label> 2>/dev/null || true`.

5. **Verify and preserve the lookalike.**
   ```bash
   find ~/Library ~/.config ~/Downloads -maxdepth 4 \( -iname '*<app>*' -o -iname '*<vendor>*' \) 2>/dev/null \
     | grep -viE '<wanted-lookalike>|<known-benign-substring>' || echo BERSIH
   launchctl print system/<label> 2>&1 | head -3
   ls -l /Library/LaunchDaemons/<label>.plist /Library/PrivilegedHelperTools/<label> 2>&1
   ```
   Expected after cleanup: `Could not find service` / `No such file or directory`. Confirm the wanted, similarly named tool and its config directory still exist before reporting done.

## Pitfalls

- Anchor searches to exact labels or path components. A loose `grep -i herd` also matches unrelated system daemons whose names end in the same letters.
- `sudo -n true` fails when no credential is cached. Do not treat that as a blocker to investigation; complete all user-owned cleanup, then hand over paste-ready `sudo` commands and offer to re-verify after the owner runs them.
- `find` and `ls` are read-only. If the owner mistakes discovery for a download, kill the running background command at once, name the exact read-only command, and wait for clarification before continuing.
- Do not run a wide `log show` as the first move. It can consume the full command timeout and dump assertiond noise without identifying the installer; birth times and codesign metadata are faster and more reliable.
- An installer cache can be older than the helper by weeks. Report the helper/plist birth time as the install moment and the cache mtime only as cache provenance.
