# Delphi IDE inspection and recertification plan

Use this plan when discovering a new Delphi version, keyboard mapping, desktop layout, or accessibility regression. Preserve exact evidence as the skill is updated.

## 1. Baseline and safety

- Inventory all `bds.exe` processes, `TAppBuilder` windows, modal owners, active project titles, NVDA, and Speech Viewer.
- Probe Delphi Companion bridge capabilities and mutation mode without taking foreground.
- Check that real input reaches only the exact Delphi HWND, that the foreground target is re-confirmed after each modal transition, and that no menu or popup stays open after the run.

## 2. Main menus and editor popup

- Traverse every top-level menu from the keyboard and record access keys, popup classes, WinEvents, MSAA/UIA names/roles, and NVDA speech.
- Open the code-editor context menu with both `Shift+F10` and an exact guarded right-click on `TEditControl`; record which surface each route actually targets, plus first-level commands and important submenus.
- Repeat with pointer hover only to distinguish focus-event defects from name/provider defects.
- Test disabled items, separators, checked items, submenu parents, rapid key repeat, menu close, and package shutdown.

## 3. Projects and files

- Verify `Ctrl+Alt+F11`, project-group hierarchy, active-project indication, configurations, target platforms, Contains/Requires, dependencies, and node context menus.
- Exercise read-only routes for opening project source, units, forms, and paths. Test one authorized reversible mutation in a disposable project.

## 4. Project Options

- Inventory every page for Delphi application, package, and test projects.
- Record the target selector semantics and controls for compiler, linker, directories, packages, forms, application, version, manifest, and debugger options.
- In a disposable project, change one option, save, inspect the `.dproj` delta, reopen the dialog, build, and revert through an authorized recoverable workflow.

## 5. Designer and Object Inspector

- Verify designer/component selection, Structure synchronization, object selector, Properties/Events tabs, incremental property search, booleans, enums, sets, nested properties, strings, component references, ellipsis editors, and event-handler creation.
- Build a disposable accessible form and verify names, captions, label associations, tab order, default/cancel buttons, anchors/alignment, and keyboard traversal with NVDA.
- Confirm saved DFM text order, event bindings, DFM validation, and compile result.

## 6. Build and Messages

- Run compile and full build on a disposable known project for each supported platform/configuration.
- Capture Messages window form/control structure, success summary, hints/warnings/errors, keyboard navigation, copy behavior, source navigation, and clean/rebuild differences.
- Introduce one disposable compiler error, prove diagnostic reading and source navigation, then restore and rebuild green.

## 7. Debugger

- Start a disposable debug target, set/toggle a source breakpoint, pause, and inventory Call Stack, Local Variables, Watches, Threads, Modules, Breakpoints, and Event Log.
- Verify thread/frame selection before reading values. Test step over/into, evaluate/modify only with explicit authorization, and clean termination.
- Record which windows are unavailable outside a paused debug session.

## 8. Accessibility matrix

- For each area, record visual, bridge, external UIA, MSAA, WinEvent, keyboard-focus, and NVDA Speech Viewer results separately.
- Cover main menu, editor popup, dock tabs, trees, grids, property editors, dialogs, message lists, debugger lists, hints, and modal errors.
- File a framework or Companion regression only after the failing boundary and owning component are identified.

## 9. Skill update and evaluation

- Update only routes reproduced on the current Delphi version; label source-derived but untested shortcuts.
- Run one agent task with this skill and the same task without it. Compare target safety, route accuracy, evidence quality, modal handling, and cleanup.
- Run the structural skill validator and confirm all referenced files and links resolve.
