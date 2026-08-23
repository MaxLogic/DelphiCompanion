# Verified Delphi 12 navigation

These routes target RAD Studio 12 Athens with the default keyboard mapping. Docking layouts are user-configurable, so discover the live form and focus state after each route.

## Main and popup menus

- Press `F10` to enter the main menu, or use an exact top-level accelerator such as `Alt+F` for File and `Alt+C` for Component.
- Navigate with Left, Right, Up, Down, Enter, and Esc. Verify the caption before Enter.
- The main popup observed in Delphi 12 is `TIDEStylePopupMenu`. Its external UIA tree can be empty even while items are visible.
- In the code editor, do not assume `Shift+F10` targets the editor: in the inspected layout it opened a toolbar-customization menu even though the bridge reported the editor as focused. The verified route is a guarded right-click on a freshly mapped `Editor` control of class `TEditControl`; use the keyboard context key only after its resulting popup has been verified. The editor popup class is `TCustomActionPopupMenuEx`.
- Menu popup HWNDs are ephemeral. Re-run top-level window discovery after opening each popup.
- With Delphi Companion screen-reader support enabled, the selected action is exposed as an MSAA `ROLE_SYSTEM_MENUITEM`. A 75 ms coalescing timer separates the corrected self-focus event from Delphi's native unnamed event. Deliberate item-by-item traversal must append each caption to NVDA Speech Viewer; rapid key repeat may coalesce intermediate items and must announce the final selection.

## Projects window

- `Ctrl+Alt+F11` is Delphi's listed Projects shortcut and can show the docked pane, but it did not reliably move focus in the inspected toolbar-focus state. The verified focus route is `View > Tool Windows > Projects`.
- The observed Delphi form is `ProjectManagerForm`; the dock title includes `<project>.dproj - Projects`.
- Successful focus lands on the `TVirtualStringTree` inside `TProjectManagerForm`; verify that focus ancestry instead of relying only on pane visibility.
- Use the tree to identify the project group, active project, build configuration, target platform, Contains, Requires, and project files.
- Before project-scoped operations, verify the active project from the main title and Projects tree. Do not infer it from the currently open editor tab.
- Context-menu commands on project nodes can change the active project, dependencies, build configuration, target platform, or files. Open and inspect before invoking.

## Units and source files

- `View > Units...` opens `TViewFormUnitDialog` with caption `Search for units`. In the inspected focus state, the menu access key `Alt+V`, then `U`, was reliable while `Ctrl+F12` was ignored.
- `FilterEdit` narrows the unit list, `DrawTree` contains matches, and `OKBtn` opens the selected unit. Verify the exact unit before invoking OK; opening a unit is read-only, but typing after the editor receives focus is not.
- The source editor control is named `Editor` and has class `TEditControl`. Its containing form is `EditWindow_0` (`TEditWindow`).

## Project Options

- Open `Project > Options` for the active project; Delphi 12 lists `Ctrl+Shift+F11` for the command. IDE Insight (`F6` or `Ctrl+.`) can also search for a Project Options page or individual option.
- Verify the dialog title names the expected project.
- The verified dialog is `TDelphiProjectOptionsDialog`; its caption includes the project output plus configuration and platform, for example `Project Options for MaxLogicDelphiCompanion290.bpl (Win32 - Release)`.
- Compiler and build pages have a Target selector combining configuration and platform. Verify it before changing a value; `All configurations` and `All platforms` broaden the mutation.
- Project Options are persisted in the `.dproj`. After an authorized change, press OK, inspect the project diff, and rebuild when compiler or linker options changed.
- `Component > Install Packages` opens the design-package page in a `TDelphiProjectOptionsDialog`. Treat package enable/disable as a high-risk mutation and prefer an IDE restart when a package installs host-wide callbacks.

## Object Inspector and form setup

- Press `F11` to toggle between Object Inspector and the last active designer/editor.
- In the inspected IDE, `F11` moved focus to a `TButtonedEdit` descended from `TPropertyInspector`; verify that ancestry because the edit can be visually blank when no design object is selected.
- `Ctrl+Tab` switches Properties and Events.
- Up/Down selects a property or event; Tab switches Name and Value columns.
- `Alt+Down` opens a property value list. `Ctrl+Down` opens the object selector. `Ctrl+Enter` invokes an available ellipsis editor. `Alt+F10` opens the Object Inspector context menu.
- Select the exact form/component in the Form Designer, Structure view, or object selector before changing a property.
- For form work, set semantic properties before cosmetic ones: `Name`, `Caption`/`Text`, `TabOrder`, `TabStop`, `Enabled`, `Visible`, anchors/alignment, label association, and event bindings.
- After an authorized mutation, verify the selected object and property value, save, inspect the `.pas`/`.dfm` diff, and run the repository's DFM validation/build gates.

## Compile, build, and run

- `Project > Compile` compiles changed units and their dependents. The default Delphi shortcut is `Ctrl+F9`.
- `Project > Build` (`Shift+F9` in the inspected Delphi 12 menu) recompiles the complete active project and should be used after compiler/project-option changes or when an exact full build is required.
- `Run > Run` (`F9`) compiles changed source and starts the debugger/application. Do not use it as a substitute for compile-only proof.
- Before any command, verify active project, configuration, platform, and whether the project is expected to launch or install a package.
- During and after compilation, inspect the Messages window. Success requires the requested build result, not merely that the command was accepted.

## Messages and debugger windows

- Compiler diagnostics appear in the Messages window; selecting a compiler message and pressing `F1` opens its explanation.
- `View > Tool Windows > Messages` lists `Alt+Shift+M`. The observed `TMessageViewForm` is docked at the bottom; focus lands on `MessageTreeView0`, a `TBetterHintWindowVirtualDrawTree`.
- Debug windows are under `View > Debug Windows`. Delphi 12 exposes Breakpoints, Call Stack, Watches, Local Variables, Threads, Event Log, Modules, and CPU windows.
- The inspected shortcuts are `Ctrl+Alt+B` Breakpoints, `Ctrl+Alt+S` Call Stack, `Ctrl+Alt+W` Watches, `Ctrl+Alt+L` Local Variables, `Ctrl+Alt+T` Threads, `Ctrl+Alt+V` Events, and `Ctrl+Alt+M` Modules. CPU windows are a submenu; FPU and SIMD are disabled outside an applicable paused debug session.
- The Events route is `View > Debug Windows > Events`; `TDebugLogView` is the observed form. It contains process, breakpoint, thread, module, and debugger-output events.
- Read debugger data only while the debuggee is paused and the window reflects the expected process/thread/frame. Record that context with any value.
- Prefer bridge or external semantic inspection for docked forms. Use guarded focus plus copy only when the exact window/control has been verified and the task permits clipboard mutation.

## Sources used for this route map

- Embarcadero: https://docwiki.embarcadero.com/RADStudio/Athens/en/Object_Inspector_Keyboard_Shortcuts
- Embarcadero: https://docwiki.embarcadero.com/RADStudio/Athens/en/Creating_Projects
- Embarcadero: https://docwiki.embarcadero.com/RADStudio/Athens/en/Compiling%2C_Building%2C_and_Running_Applications
- Embarcadero: https://docwiki.embarcadero.com/RADStudio/Athens/en/Debug_Windows_Index
- Embarcadero: https://docwiki.embarcadero.com/RADStudio/Athens/en/Event_Log_Window
- Embarcadero: https://docwiki.embarcadero.com/RADStudio/Athens/en/IDE_Insight
- Local book: `F:\projects\docs\delphi-vault\md\DELPHI_PROGRAMMING_PROJECTS\DELPHI_PROGRAMMING_PROJECTS.md` (Projects window shortcut and project workflows)
- Local book: `F:\projects\docs\delphi-vault\md\Delphi_-_Marco_Cantu's_-_Essential_Delphi\Delphi_-_Marco_Cantu's_-_Essential_Delphi.md` (Object Inspector, Project Manager/options, and compile/build workflows)
