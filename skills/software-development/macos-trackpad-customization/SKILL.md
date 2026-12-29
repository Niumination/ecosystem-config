---
name: macos-trackpad-customization
description: "Configure macOS trackpad gestures and actions per-app."
version: 1.0.0
metadata:
  hermes:
    tags: [macos, trackpad, gestures, btt, hammerspoon, accessibility]
    category: software-development
---

# macOS trackpad customization

## Scope

In scope: built-in Trackpad/Pointer Control, BetterTouchTool (BTT), Hammerspoon, per-app gesture-to-action pilots, backup/rollback, and optional Brewfile/dotfiles integration.

Out of scope: kext/driver injection, editing macOS binaries, bypassing security or permissions, replacing every system gesture, and arbitrary multi-touch the hardware does not support.

## Standing rules

1. **Per-app pilot first.** Do not enable global gestures until three candidate gestures pass repeated testing with no material false positives.
2. **BTT is the default** for broad gesture-to-action mapping. Hammerspoon is the alternative when the user wants free/scriptable automation. Do not run both on the same gesture; avoid duplicate actions.
3. **Pilot actions must be non-destructive and reversible.** No deletes, security changes, system binary edits, credential actions, or actions that alter user data.
4. **Back up BTT configuration before changing it.** Do not edit the BTT SQLite store while BTT is running. Use the GUI, export/import, or supported CLI; restore from backup only after confirming the backup is complete.
5. **Keep personal BTT config private.** Do not commit personal app paths, shortcuts, or secrets to a public repository.
6. **GUI automation needs macOS TCC permissions.** Check Accessibility and Screen Recording for the automation tool before capture; the user must toggle them. Do not loop permission commands; see `computer-use` for the gate.
7. **Stop and ask before** installing a paid app, enabling global scope, or changing dotfiles/Brewfile. Explicit approval covers only the stated scope.

## Workflow

1. **Confirm hardware and target.** Identify built-in vs external trackpad, Force Touch support, and whether the user wants global or per-app behavior. Record macOS version and current Trackpad settings.
2. **Capture baseline.** Record current speed/scroll/tap/drag/gesture settings so rollback is possible. Use read-only checks; do not change settings yet.
3. **Choose the tool.** BTT for broad gesture/action mapping; Hammerspoon for free/scriptable automation; built-in settings only for small changes. Karabiner-Elements is keyboard-oriented, not a trackpad gesture replacement.
4. **Install and back up.** Check the cask before installing. Install BTT, quit/launch it, and copy its configuration folder to a private backup before editing. For Hammerspoon, back up `~/.hammerspoon/init.lua` before editing.
5. **Configure one small pilot.** Add the target app (or a small app set) as per-app scope. Add one gesture and one non-destructive action first; enable only that scope. Keep a clear way to disable the pilot.
6. **Test before expanding.** Test each gesture repeatedly: detection, action correctness, false positives during scrolling/dragging, per-app scope, and no duplicate actions. Test reboot/sleep/wake and disable/re-enable. For screenshot actions, verify Screen Recording permission; for window actions, verify the target app responds.
7. **Expand only after the pilot passes.** Add gestures in small batches; keep the pilot app set small; document gesture, action, scope, and known conflicts. Update the backup/export after the profile is stable.
8. **Maintain and roll back.** Re-check after macOS/app updates; test false positives and permissions. To roll back, disable the triggers/quit BTT, restore the backed-up configuration only if needed, and confirm the original behavior returns.

## Candidate pilot gestures

Use these only after confirming hardware and app behavior; they are examples, not a mandate:

- Three-finger tap → screenshot area; may require Screen Recording.
- Four-finger pinch → zoom in the target app; verify app-specific zoom behavior.
- Three-finger drag → move window; higher false-positive risk, so make it optional or later.

Avoid overriding gestures that are already active and important, such as three/four-finger swipes used for system/app navigation, until the pilot is proven and the old gesture is safely disabled.

## Verification

- Record the exact tool/version and permissions state.
- Verify each gesture 10 times, including a negative test during normal scrolling/dragging.
- Verify action output and scope; a gesture that fires globally when it should be per-app is a failure.
- Verify rollback: disable/re-enable, quit/restart, and restore if needed.
- State what was verified, not what was attempted. If the GUI automation permission gate is unresolved, say so and stop rather than claiming the pilot works.

## Reference

Read `references/btt-operations.md` for BTT install/backup/GUI/CLI/preset specifics and the SQLite-editing pitfall.