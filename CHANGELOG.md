# Changelog

All notable user-visible changes to this project will be documented in this file.

## [Unreleased]

### Added
- Options now include persisted switches for screen-reader support and the AI bridge, backed by the Accessibility Framework submodule. (T-010)
- A Delphi IDE control skill now documents verified, guarded routes for Projects, Project Options, Object Inspector, compilation, Messages, debugger windows, and NVDA acceptance evidence. (T-013)
- Problems dialog now copies selected entries with Ctrl+C in an AI-friendly text format. (T-007)
- Problems dialog now supports selectable copy path formats (full/repo-relative/project-relative, Windows/WSL). (T-008)

### Changed
- The bundled Accessibility Framework moves from revision `10625a1` to `98d10ed`, which also brings its MaxLogicFoundation submodule to `2943730`. The package now contains the framework's split units, with the agent bridge units under `src\bridge`, and the README names the renamed bridge helper `delphi_agent_bridge.py`.
- The Delphi IDE control skill now pairs with the renamed `delphi-agent-bridge` skill and sends real keyboard or pointer input through the harness's computer use. The announced foreground lease is gone, because the bridge helper no longer provides it.
- Options dialog now groups shortcuts, compile feedback, and IDE integration clearly, with unclipped actions at standard and high DPI. (T-011)
- Project/group opening now avoids merging into the current project group when the target is not part of it. (T-002)

### Fixed
- Keyboard navigation in Delphi's main and code-editor action menus now announces selected command captions through NVDA. (T-013)
- Units picker opens `.pas` in the source editor view instead of the form designer. (T-001)
- Units picker now normalizes unit file paths before deduplication, so search-path entries with doubled `\` do not appear twice. (T-009)
- Picker shortcuts now work outside the editor; units picker only opens when a project is available. (T-003)
- Problems dialog jump-to-code now consistently focuses the editor and positions the cursor. (T-004)
- Problems dialog shortcut now works from any IDE pane and editor focus is enforced after jumps. (T-005)
- Problems dialog column positions now respect tabs, placing the caret on the exact reported character. (T-006)
