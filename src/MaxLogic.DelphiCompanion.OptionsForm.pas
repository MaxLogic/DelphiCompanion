unit MaxLogic.DelphiCompanion.OptionsForm;

interface

uses
  System.Classes,
  Vcl.ComCtrls, Vcl.Controls, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.Forms, Vcl.Menus, Vcl.StdCtrls;

type
  TMdcOptionsForm = class
  private
    class procedure CreateBtnRegisterDebugControlInspector(
      const aParent: TWinControl; const aLeft, aTop, aWidth,
      aHeight: Integer);
  public
    class function ExecuteModal(aOwner: TComponent): Boolean; static;
  end;

implementation

uses
  System.SysUtils,
  AutoFree,
  MaxLogic.Debug.ControlInspector,
  maxLogic.DelphiCompanion.Logger,
  MaxLogic.DelphiCompanion.Settings;

var
  GDebugControlInspectorInjected: Boolean = False;

type
  TMdcBrowseHandler = class
  private
    fEdit: TEdit;
    fDialog: TOpenDialog;
    fTitle: string;
  public
    constructor Create(aEdit: TEdit; aDialog: TOpenDialog; const aTitle: string);
    procedure BrowseClick(aSender: TObject);
  end;

  TMdcDefaultsClickHandler = class
  private
    fHotProjects, fHotUnits, fHotFocus: THotKey;
    fCbSounds, fCbLogging, fCbScreenReader, fCbAiBridge: TCheckBox;
    fEdOk, fEdFail: TEdit;
  public
    constructor Create(aHP, aHU, aHF: THotKey; aCB: TCheckBox; aEO, aEF: TEdit;
      aCBLogging, aCBScreenReader, aCBAiBridge: TCheckBox);
    procedure DefaultsClick(aSender: TObject);
  end;
  TControlInspectorClickHandler = class(TComponent)
  public
    procedure BtnRegisterDebugControlInspectorClick(aSender: TObject);
  end;

constructor TMdcBrowseHandler.Create(aEdit: TEdit; aDialog: TOpenDialog; const aTitle: string);
begin
  inherited Create;
  fEdit := aEdit;
  fDialog := aDialog;
  fTitle := aTitle;
end;

procedure TMdcBrowseHandler.BrowseClick(aSender: TObject);
begin
  if (fDialog <> nil) and (fEdit <> nil) then
  begin
    fDialog.Title := fTitle;
    fDialog.FileName := fEdit.Text;
    if fDialog.Execute then
      fEdit.Text := fDialog.FileName;
  end;
end;

constructor TMdcDefaultsClickHandler.Create(aHP, aHU, aHF: THotKey; aCB: TCheckBox; aEO, aEF: TEdit;
  aCBLogging, aCBScreenReader, aCBAiBridge: TCheckBox);
begin
  inherited Create;
  fHotProjects := aHP; fHotUnits := aHU; fHotFocus := aHF;
  fCbSounds := aCB; fEdOk := aEO; fEdFail := aEF; fCbLogging := aCBLogging;
  fCbScreenReader := aCBScreenReader; fCbAiBridge := aCBAiBridge;
end;

procedure TMdcDefaultsClickHandler.DefaultsClick(aSender: TObject);
begin
  if fHotProjects <> nil then fHotProjects.HotKey := TMdcSettings.DefaultProjects;
  if fHotUnits <> nil then fHotUnits.HotKey := TMdcSettings.DefaultUnits;
  if fHotFocus <> nil then fHotFocus.HotKey := TMdcSettings.DefaultFocusErrorInsight;
  if fCbSounds <> nil then fCbSounds.Checked := False;
  if fEdOk <> nil then fEdOk.Text := '';
  if fEdFail <> nil then fEdFail.Text := '';
  if fCbLogging <> nil then fCbLogging.Checked := TMdcSettings.DefaultLoggingEnabled;
  if fCbScreenReader <> nil then fCbScreenReader.Checked := TMdcSettings.DefaultScreenReaderEnabled;
  if fCbAiBridge <> nil then fCbAiBridge.Checked := TMdcSettings.DefaultAiBridgeEnabled;
end;

class function TMdcOptionsForm.ExecuteModal(aOwner: TComponent): Boolean;
var
  lForm: TForm;
  g: IGarbo;
  lContent: TPanel;
  lGrpShortcuts, lGrpSounds, lGrpIntegration: TGroupBox;
  lHotProjects, lHotUnits, lHotFocus: THotKey;
  lLblProjects, lLblUnits, lLblFocus: TStaticText;
  lCbEnableSounds: TCheckBox;
  lEdOk, lEdFail: TEdit;
  lLblOk, lLblFail: TStaticText;
  lBtnBrowseOk, lBtnBrowseFail: TButton;
  lDlg: TOpenDialog;
  lCbEnableLogging, lCbScreenReader, lCbAiBridge: TCheckBox;
  lButtons: TPanel;
  lSeparator: TBevel;
  lOk, lCancel, lDefaults: TButton;
  lDefaultsHandler: TMdcDefaultsClickHandler;
  lDefaultsGarbo: IGarbo;
  lBrowseOk, lBrowseFail: TMdcBrowseHandler;
  lBrowseGarbos: TGarbos;
  lUnitsSc, lProjectsSc: TShortCut;
  lFocusSC: TShortCut;
  lSndEnable, lLogEnabled, lScreenReaderEnabled, lAiBridgeEnabled: Boolean;
  lOkSnd, lFailSnd: string;

  function SV(aValue: Integer): Integer;
  begin
    Result := lForm.ScaleValue(aValue);
  end;

begin
  // 1. Load data first
  lFocusSC := 0;
  TMdcSettings.LoadFocusErrorInsightShortcut(lFocusSC);
  TMdcSettings.LoadCompileSounds(lSndEnable, lOkSnd, lFailSnd);
  TMdcSettings.LoadShortCuts(lProjectsSC, lUnitsSC);
  TMdcSettings.LoadLoggingEnabled(lLogEnabled);
  TMdcSettings.LoadAccessibilityFeatures(lScreenReaderEnabled, lAiBridgeEnabled);

  GC(lForm, TForm.CreateNew(aOwner), g);
  lForm.Caption := 'MaxLogic Delphi Companion - Options';
  lForm.BorderStyle := bsDialog;
  lForm.Position := poScreenCenter;
  lForm.ClientWidth := SV(680);
  lForm.ClientHeight := SV(524);

  lContent := TPanel.Create(lForm);
  lContent.Parent := lForm;
  lContent.Align := alClient;
  lContent.BevelOuter := bvNone;
  lContent.TabOrder := 0;

  // --- SHORTCUTS ---
  lGrpShortcuts := TGroupBox.Create(lForm);
  lGrpShortcuts.Parent := lContent;
  lGrpShortcuts.SetBounds(SV(16), SV(16), lContent.ClientWidth - SV(32), SV(128));
  lGrpShortcuts.Anchors := [akLeft, akTop, akRight];
  lGrpShortcuts.Caption := 'Keyboard shortcuts';

  lHotProjects := THotKey.Create(lForm);
  lHotProjects.Parent := lGrpShortcuts;
  lHotProjects.SetBounds(SV(240), SV(24), lGrpShortcuts.Width - SV(252), SV(25));
  lHotProjects.HotKey := lProjectsSC;
  lHotProjects.TabOrder := 0;

  lLblProjects := TStaticText.Create(lForm);
  lLblProjects.Parent := lGrpShortcuts;
  lLblProjects.SetBounds(SV(12), SV(28), SV(216), SV(22));
  lLblProjects.Caption := '&Projects picker shortcut:';
  lLblProjects.FocusControl := lHotProjects;

  lHotUnits := THotKey.Create(lForm);
  lHotUnits.Parent := lGrpShortcuts;
  lHotUnits.SetBounds(SV(240), SV(56), lGrpShortcuts.Width - SV(252), SV(25));
  lHotUnits.HotKey := lUnitsSC;
  lHotUnits.TabOrder := 1;

  lLblUnits := TStaticText.Create(lForm);
  lLblUnits.Parent := lGrpShortcuts;
  lLblUnits.SetBounds(SV(12), SV(60), SV(216), SV(22));
  lLblUnits.Caption := '&Units picker shortcut:';
  lLblUnits.FocusControl := lHotUnits;

  lHotFocus := THotKey.Create(lForm);
  lHotFocus.Parent := lGrpShortcuts;
  lHotFocus.SetBounds(SV(240), SV(88), lGrpShortcuts.Width - SV(252), SV(25));
  lHotFocus.HotKey := lFocusSC;
  lHotFocus.TabOrder := 2;

  lLblFocus := TStaticText.Create(lForm);
  lLblFocus.Parent := lGrpShortcuts;
  lLblFocus.SetBounds(SV(12), SV(92), SV(216), SV(22));
  lLblFocus.Caption := 'Focus Error &Insight shortcut:';
  lLblFocus.FocusControl := lHotFocus;

  // --- SOUNDS ---
  lGrpSounds := TGroupBox.Create(lForm);
  lGrpSounds.Parent := lContent;
  lGrpSounds.SetBounds(SV(16), SV(156), lContent.ClientWidth - SV(32), SV(150));
  lGrpSounds.Anchors := [akLeft, akTop, akRight];
  lGrpSounds.Caption := 'Compile feedback';

  lCbEnableSounds := TCheckBox.Create(lForm);
  lCbEnableSounds.Parent := lGrpSounds;
  lCbEnableSounds.SetBounds(SV(12), SV(24), SV(400), SV(22));
  lCbEnableSounds.Caption := 'Play a &sound when compilation finishes';
  lCbEnableSounds.Checked := lSndEnable;
  lCbEnableSounds.TabOrder := 0;

  lEdOk := TEdit.Create(lForm);
  lEdOk.Parent := lGrpSounds;
  lEdOk.SetBounds(SV(116), SV(58), lGrpSounds.Width - SV(220), SV(23));
  lEdOk.Text := lOkSnd;
  lEdOk.TabOrder := 1;

  lLblOk := TStaticText.Create(lForm);
  lLblOk.Parent := lGrpSounds;
  lLblOk.SetBounds(SV(12), SV(62), SV(96), SV(22));
  lLblOk.Caption := 'Success &WAV:';
  lLblOk.FocusControl := lEdOk;

  lBtnBrowseOk := TButton.Create(lForm);
  lBtnBrowseOk.Parent := lGrpSounds;
  lBtnBrowseOk.SetBounds(lEdOk.Left + lEdOk.Width + SV(8), SV(56), SV(84), SV(29));
  lBtnBrowseOk.Caption := '&Browse...';
  lBtnBrowseOk.TabOrder := 2;

  lEdFail := TEdit.Create(lForm);
  lEdFail.Parent := lGrpSounds;
  lEdFail.SetBounds(SV(116), SV(100), lGrpSounds.Width - SV(220), SV(23));
  lEdFail.Text := lFailSnd;
  lEdFail.TabOrder := 3;

  lLblFail := TStaticText.Create(lForm);
  lLblFail.Parent := lGrpSounds;
  lLblFail.SetBounds(SV(12), SV(104), SV(96), SV(22));
  lLblFail.Caption := 'Failure WA&V:';
  lLblFail.FocusControl := lEdFail;

  lBtnBrowseFail := TButton.Create(lForm);
  lBtnBrowseFail.Parent := lGrpSounds;
  lBtnBrowseFail.SetBounds(lEdFail.Left + lEdFail.Width + SV(8), SV(98), SV(84), SV(29));
  lBtnBrowseFail.Caption := 'Brows&e...';
  lBtnBrowseFail.TabOrder := 4;

  lDlg := TOpenDialog.Create(lForm);
  lDlg.Filter := 'WAV files (*.wav)|*.wav|All files (*.*)|*.*';

  GC(lBrowseOk, TMdcBrowseHandler.Create(lEdOk, lDlg, 'Select Success Sound'), lBrowseGarbos);
  GC(lBrowseFail, TMdcBrowseHandler.Create(lEdFail, lDlg, 'Select Failure Sound'), lBrowseGarbos);
  lBtnBrowseOk.OnClick := lBrowseOk.BrowseClick;
  lBtnBrowseFail.OnClick := lBrowseFail.BrowseClick;

  // --- INTEGRATION ---
  lGrpIntegration := TGroupBox.Create(lForm);
  lGrpIntegration.Parent := lContent;
  lGrpIntegration.SetBounds(SV(16), SV(318), lContent.ClientWidth - SV(32), SV(134));
  lGrpIntegration.Anchors := [akLeft, akTop, akRight];
  lGrpIntegration.Caption := 'IDE integration';

  lCbEnableLogging := TCheckBox.Create(lForm);
  lCbEnableLogging.Parent := lGrpIntegration;
  lCbEnableLogging.SetBounds(SV(12), SV(22), lGrpIntegration.Width - SV(24), SV(22));
  lCbEnableLogging.Caption := 'Enable &logging to file';
  lCbEnableLogging.Checked := lLogEnabled;
  lCbEnableLogging.TabOrder := 0;

  lCbScreenReader := TCheckBox.Create(lForm);
  lCbScreenReader.Parent := lGrpIntegration;
  lCbScreenReader.SetBounds(SV(12), SV(48), lGrpIntegration.Width - SV(24), SV(22));
  lCbScreenReader.Caption := 'Enable screen &reader support';
  lCbScreenReader.Checked := lScreenReaderEnabled;
  lCbScreenReader.TabOrder := 1;

  lCbAiBridge := TCheckBox.Create(lForm);
  lCbAiBridge.Parent := lGrpIntegration;
  lCbAiBridge.SetBounds(SV(12), SV(74), lGrpIntegration.Width - SV(24), SV(22));
  lCbAiBridge.Caption := 'Enable &AI bridge support';
  lCbAiBridge.Checked := lAiBridgeEnabled;
  lCbAiBridge.TabOrder := 2;

  CreateBtnRegisterDebugControlInspector(lGrpIntegration, SV(12), SV(99), SV(232), SV(29));

  // --- BUTTONS ---
  lButtons := TPanel.Create(lForm);
  lButtons.Parent := lForm;
  lButtons.Align := alBottom;
  lButtons.Height := SV(56);
  lButtons.BevelOuter := bvNone;
  lButtons.TabOrder := 1;

  lSeparator := TBevel.Create(lForm);
  lSeparator.Parent := lButtons;
  lSeparator.Align := alTop;
  lSeparator.Shape := bsTopLine;
  lSeparator.Height := SV(1);

  lDefaults := TButton.Create(lForm);
  lDefaults.Parent := lButtons;
  lDefaults.SetBounds(SV(16), SV(13), SV(120), SV(30));
  lDefaults.Caption := 'Restore &defaults';
  lDefaults.TabOrder := 0;
  GC(lDefaultsHandler, TMdcDefaultsClickHandler.Create(lHotProjects, lHotUnits, lHotFocus, lCbEnableSounds,
    lEdOk, lEdFail, lCbEnableLogging, lCbScreenReader, lCbAiBridge), lDefaultsGarbo);
  lDefaults.OnClick := lDefaultsHandler.DefaultsClick;

  lOk := TButton.Create(lForm);
  lOk.Parent := lButtons;
  lOk.SetBounds(lButtons.ClientWidth - SV(200), SV(13), SV(88), SV(30));
  lOk.Caption := 'OK';
  lOk.ModalResult := mrOk;
  lOk.Default := True;
  lOk.TabOrder := 1;

  lCancel := TButton.Create(lForm);
  lCancel.Parent := lButtons;
  lCancel.SetBounds(lButtons.ClientWidth - SV(104), SV(13), SV(88), SV(30));
  lCancel.Caption := 'Cancel';
  lCancel.ModalResult := mrCancel;
  lCancel.Cancel := True;
  lCancel.TabOrder := 2;

  lForm.ActiveControl := lHotProjects;
  Result := (lForm.ShowModal = mrOk);
  if Result then
  begin
    lProjectsSc := lHotProjects.HotKey;
    lUnitsSc := lHotUnits.HotKey;
    TMdcSettings.SaveShortCuts(lProjectsSc, lUnitsSc);
    TMdcSettings.SaveFocusErrorInsightShortcut(lHotFocus.HotKey);
    TMdcSettings.SaveCompileSounds(lCbEnableSounds.Checked, lEdOk.Text, lEdFail.Text);
    TMdcSettings.SaveLoggingEnabled(lCbEnableLogging.Checked);
    TMdcSettings.SaveAccessibilityFeatures(lCbScreenReader.Checked, lCbAiBridge.Checked);
    GMdcLoggingEnabled := lCbEnableLogging.Checked;
  end;
end;

class procedure TMdcOptionsForm.CreateBtnRegisterDebugControlInspector(
  const aParent: TWinControl;
  const aLeft, aTop, aWidth, aHeight: Integer);
var
  lBtn: TButton;
  lHandler: TControlInspectorClickHandler;
begin
  lBtn := TButton.Create(aParent);
  lBtn.Parent := aParent;
  lBtn.Left := aLeft;
  lBtn.Top := aTop;
  lBtn.Width := aWidth;
  lBtn.Height := aHeight;

  lBtn.Caption := 'Register Debug Control Inspector';
  lBtn.ShowHint := True;

  // Hint text matches the Usage section from MaxLogic.Debug.ControlInspector.pas
  lBtn.Hint :=
    'Registers the Debug Control Inspector into the IDE.' + sLineBreak +
    'Usage:' + sLineBreak +
    '- Press Ctrl+Shift+Q to get info about focused control.' + sLineBreak +
    '- Press Ctrl+Shift+W to get the component hierarchy and show it in a dialog.' + sLineBreak +
    '- Press Ctrl+Shift+E to copy a dump of all VCL controls to clipboard.' + sLineBreak +
    '- Press Ctrl+Shift+T to inspect a specific control / window handle.' + sLineBreak +
    '- The inspector also reacts when active form changes (it hooks Screen.OnActiveFormChange).';

  lHandler := TControlInspectorClickHandler.Create(lBtn);
  lBtn.OnClick := lHandler.BtnRegisterDebugControlInspectorClick;
end;

procedure TControlInspectorClickHandler.BtnRegisterDebugControlInspectorClick(aSender: TObject);
begin
  // Safe to call multiple times, but we keep a guard anyway.
  if GDebugControlInspectorInjected then
    Exit;

  if (Application <> nil) and (Application.MainForm <> nil) then
  begin
    TDebugControlInspector.Inject(Application.MainForm);
    GDebugControlInspectorInjected := True;
  end;
end;

end.
