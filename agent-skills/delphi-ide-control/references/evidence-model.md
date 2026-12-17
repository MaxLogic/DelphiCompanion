# Evidence model

Use the narrowest proof that reaches the claimed boundary.

| Claim | Required evidence |
|---|---|
| Delphi process/window is the intended target | Fresh PID, executable path, `TAppBuilder` HWND, title, enabled/modal state |
| A VCL control exists or changed state | Bridge map/readback for the exact form/control, with a fresh snapshot after mutation |
| A keyboard route works | Foreground window confirmed as the Delphi PID/HWND before the input, the keys sent, fresh resulting HWND/focus/state |
| A menu item is externally accessible | External MSAA/UIA query while the popup is open; for Companion action menus expect MSAA self name and `ROLE_SYSTEM_MENUITEM` |
| NVDA announced an item | Speech Viewer baseline and exact appended text after keyboard movement |
| Project option changed | Expected dialog/target, post-save `.dproj` diff, and applicable build |
| Object Inspector changed a form | Exact object/property readback, saved `.dfm`/`.pas` diff, DFM validation, affected build |
| Compile/build succeeded | Messages/build log with zero errors and required warning policy, plus expected output artifact when applicable |
| Debug value is valid | Debuggee PID, paused state, selected thread/frame, window name, and read value |

## Boundaries that must remain separate

- Bridge success proves process-local VCL behavior only.
- External UIA/MSAA proves the OS accessibility boundary, not speech.
- Speech Viewer proves NVDA output, not that the underlying project mutation was saved.
- A visible menu or screenshot proves rendering, not keyboard focus or accessible naming.
- A build command accepted by the IDE proves neither completion nor the exact active project.

## Failure handling

- On a foreground mismatch, treat the action as not sent; re-discover before sending more input.
- On an unexpected modal, stop input, capture/map the modal, and decide from its exact text.
- On an empty UIA menu tree, do not conclude the menu has no items. Inspect WinEvents/MSAA and NVDA Speech Viewer.
- On a stale bridge ref, remap; never fall back to coordinate input silently.
- If a loaded design package must be replaced and it installs IDE-wide callbacks, restart Delphi after confirming no unsaved files. Do not automate dynamic unload as a deployment shortcut.
