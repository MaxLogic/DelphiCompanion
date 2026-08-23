unit OptionsFormTests;

interface

uses
  Vcl.ExtCtrls,
  DUnitX.TestFramework;

type
  [TestFixture]
  TMdcOptionsFormTests = class
  private
    fAiBridgeFound: Boolean;
    fBottomActionsFit: Boolean;
    fContentClearOfActionBar: Boolean;
    fDebugToolCaptionFits: Boolean;
    fDebugToolFound: Boolean;
    fDebugToolInIntegration: Boolean;
    fInitialAiBridge: Boolean;
    fInitialFocusStartsAtShortcut: Boolean;
    fInitialScreenReader: Boolean;
    fLayoutInspected: Boolean;
    fOriginalAppData: string;
    fScreenReaderFound: Boolean;
    fTargetPpi: Integer;
    fTempAppData: string;
    fTimer: TTimer;
    procedure AssertLayoutAtPpi(aPpi: Integer);
    procedure InspectAndAccept(aSender: TObject);
    procedure InspectLayoutAndCancel(aSender: TObject);
  public
    [Setup]
    procedure SetUp;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure ExecuteModal_ExposesAndPersistsAccessibilityFeatures;
    [Test]
    procedure ExecuteModal_KeepsContentAndActionsReadable;
    [Test]
    procedure ExecuteModal_KeepsContentAndActionsReadableAt150Percent;
  end;

implementation

uses
  System.IOUtils, System.SysUtils, System.Types,
  Winapi.Messages, Winapi.Windows,
  Vcl.ComCtrls, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls,
  MaxLogic.DelphiCompanion.OptionsForm,
  MaxLogic.DelphiCompanion.Settings;

function ButtonCaptionFits(aButton: TButton): Boolean;
var
  lDc: HDC;
  lOldFont: HGDIOBJ;
  lSize: TSize;
  lText: string;
begin
  lText := StringReplace(aButton.Caption, '&', '', [rfReplaceAll]);
  lDc := GetDC(aButton.Handle);
  try
    lOldFont := SelectObject(lDc, aButton.Font.Handle);
    try
      Result := GetTextExtentPoint32(lDc, PChar(lText), Length(lText), lSize) and
        (lSize.cx + MulDiv(24, GetDeviceCaps(lDc, LOGPIXELSX), 96) <= aButton.ClientWidth);
    finally
      SelectObject(lDc, lOldFont);
    end;
  finally
    ReleaseDC(aButton.Handle, lDc);
  end;
end;

function ControlBottomInForm(aControl: TControl; aForm: TCustomForm): Integer;
var
  lPoint: TPoint;
begin
  lPoint := aControl.Parent.ClientToScreen(Point(aControl.Left, aControl.Top));
  lPoint := aForm.ScreenToClient(lPoint);
  Result := lPoint.Y + aControl.Height;
end;

function IsInside(aControl: TControl; aParent: TWinControl): Boolean;
var
  lParent: TWinControl;
begin
  lParent := aControl.Parent;
  while lParent <> nil do
  begin
    if lParent = aParent then
      Exit(True);
    lParent := lParent.Parent;
  end;
  Result := False;
end;

procedure TMdcOptionsFormTests.SetUp;
var
  lGuid: TGUID;
begin
  fAiBridgeFound := False;
  fBottomActionsFit := False;
  fContentClearOfActionBar := False;
  fDebugToolCaptionFits := False;
  fDebugToolFound := False;
  fDebugToolInIntegration := False;
  fInitialFocusStartsAtShortcut := False;
  fLayoutInspected := False;
  fScreenReaderFound := False;
  fTargetPpi := 0;
  fOriginalAppData := GetEnvironmentVariable('APPDATA');
  CreateGUID(lGuid);
  fTempAppData := TPath.Combine(TPath.GetTempPath, 'MdcOptionsFormTests-' + GUIDToString(lGuid));
  TDirectory.CreateDirectory(fTempAppData);
  Winapi.Windows.SetEnvironmentVariable('APPDATA', PChar(fTempAppData));

  fTimer := TTimer.Create(nil);
  fTimer.Enabled := False;
  fTimer.Interval := 10;
  fTimer.OnTimer := InspectAndAccept;
end;

procedure TMdcOptionsFormTests.TearDown;
begin
  fTimer.Free;

  if fOriginalAppData = '' then
    Winapi.Windows.SetEnvironmentVariable('APPDATA', nil)
  else
    Winapi.Windows.SetEnvironmentVariable('APPDATA', PChar(fOriginalAppData));

  if TDirectory.Exists(fTempAppData) then
    TDirectory.Delete(fTempAppData, True);
end;

procedure TMdcOptionsFormTests.InspectAndAccept(aSender: TObject);
var
  i: Integer;
  lCheckBox: TCheckBox;
  lForm: TCustomForm;
begin
  lForm := Screen.ActiveCustomForm;
  if (lForm = nil) or not SameText(lForm.Caption, 'MaxLogic Delphi Companion - Options') then
    Exit;

  fTimer.Enabled := False;
  for i := 0 to lForm.ComponentCount - 1 do
  begin
    if not (lForm.Components[i] is TCheckBox) then
      Continue;

    lCheckBox := TCheckBox(lForm.Components[i]);
    if lCheckBox.Caption = 'Enable screen &reader support' then
    begin
      fScreenReaderFound := True;
      fInitialScreenReader := lCheckBox.Checked;
      lCheckBox.Checked := False;
    end else if lCheckBox.Caption = 'Enable &AI bridge support' then
    begin
      fAiBridgeFound := True;
      fInitialAiBridge := lCheckBox.Checked;
      lCheckBox.Checked := True;
    end;
  end;

  lForm.ModalResult := mrOk;
end;

procedure TMdcOptionsFormTests.InspectLayoutAndCancel(aSender: TObject);
var
  i: Integer;
  lActionBar: TPanel;
  lForm: TCustomForm;
  lRect: TRect;
  lSourcePpi: Integer;

  procedure InspectControl(aControl: TControl);
  var
    j: Integer;
    lButton: TButton;
  begin
    if (aControl is TButton) and IsInside(aControl, lActionBar) then
    begin
      lButton := TButton(aControl);
      fBottomActionsFit := fBottomActionsFit and
        (lButton.Left >= 0) and (lButton.Top >= 0) and
        (lButton.Left + lButton.Width <= lActionBar.ClientWidth) and
        (lButton.Top + lButton.Height <= lActionBar.ClientHeight) and
        ButtonCaptionFits(lButton);
    end;

    if not IsInside(aControl, lActionBar) and
      ((aControl is TCheckBox) or (aControl is THotKey) or
       (aControl is TEdit) or (aControl is TButton) or
       (aControl is TStaticText)) then
      fContentClearOfActionBar := fContentClearOfActionBar and
        (ControlBottomInForm(aControl, lForm) <= lActionBar.Top - lForm.ScaleValue(12));

    if (aControl is TButton) and
      SameText(TButton(aControl).Caption, 'Register Debug Control Inspector') then
    begin
      fDebugToolFound := True;
      fDebugToolCaptionFits := ButtonCaptionFits(TButton(aControl));
      fDebugToolInIntegration := (aControl.Parent is TGroupBox) and
        SameText(TGroupBox(aControl.Parent).Caption, 'IDE integration');
    end;

    if aControl is TWinControl then
      for j := 0 to TWinControl(aControl).ControlCount - 1 do
        InspectControl(TWinControl(aControl).Controls[j]);
  end;

begin
  lForm := Screen.ActiveCustomForm;
  if (lForm = nil) or not SameText(lForm.Caption, 'MaxLogic Delphi Companion - Options') then
    Exit;

  fTimer.Enabled := False;
  if fTargetPpi > 0 then
  begin
    lSourcePpi := lForm.CurrentPPI;
    lRect := lForm.BoundsRect;
    lRect.Right := lRect.Left + MulDiv(lRect.Width, fTargetPpi, lSourcePpi);
    lRect.Bottom := lRect.Top + MulDiv(lRect.Height, fTargetPpi, lSourcePpi);
    lForm.Perform(WM_DPICHANGED, MakeLong(fTargetPpi, fTargetPpi), LPARAM(@lRect));
  end;
  fLayoutInspected := True;
  lActionBar := nil;

  for i := 0 to lForm.ControlCount - 1 do
    if (lForm.Controls[i] is TPanel) and (TPanel(lForm.Controls[i]).Align = alBottom) then
    begin
      lActionBar := TPanel(lForm.Controls[i]);
      Break;
    end;

  if lActionBar <> nil then
  begin
    fBottomActionsFit := True;
    fContentClearOfActionBar := True;

    for i := 0 to lForm.ControlCount - 1 do
      InspectControl(lForm.Controls[i]);
  end;

  fInitialFocusStartsAtShortcut := lForm.ActiveControl is THotKey;
  lForm.ModalResult := mrCancel;
end;

procedure TMdcOptionsFormTests.ExecuteModal_ExposesAndPersistsAccessibilityFeatures;
var
  lAiBridgeEnabled: Boolean;
  lScreenReaderEnabled: Boolean;
begin
  TMdcSettings.SaveAccessibilityFeatures(True, False);
  fTimer.Enabled := True;

  Assert.IsTrue(TMdcOptionsForm.ExecuteModal(nil));
  Assert.IsTrue(fScreenReaderFound);
  Assert.IsTrue(fAiBridgeFound);
  Assert.IsTrue(fInitialScreenReader);
  Assert.IsFalse(fInitialAiBridge);

  TMdcSettings.LoadAccessibilityFeatures(lScreenReaderEnabled, lAiBridgeEnabled);
  Assert.IsFalse(lScreenReaderEnabled);
  Assert.IsTrue(lAiBridgeEnabled);
end;

procedure TMdcOptionsFormTests.AssertLayoutAtPpi(aPpi: Integer);
begin
  fTargetPpi := aPpi;
  fTimer.OnTimer := InspectLayoutAndCancel;
  fTimer.Enabled := True;

  Assert.IsFalse(TMdcOptionsForm.ExecuteModal(nil));
  Assert.IsTrue(fLayoutInspected, 'Options dialog was not inspected');
  Assert.IsTrue(fDebugToolFound, 'Debug Control Inspector action is missing');
  Assert.IsTrue(fDebugToolCaptionFits, 'Debug Control Inspector caption is clipped');
  Assert.IsTrue(fDebugToolInIntegration, 'Developer tool action is mixed into the dialog action bar');
  Assert.IsTrue(fBottomActionsFit, 'One or more bottom action buttons are clipped');
  Assert.IsTrue(fContentClearOfActionBar, 'Content touches or overlaps the action bar');
  Assert.IsTrue(fInitialFocusStartsAtShortcut, 'Initial focus does not start at the first setting');
end;

procedure TMdcOptionsFormTests.ExecuteModal_KeepsContentAndActionsReadable;
begin
  AssertLayoutAtPpi(0);
end;

procedure TMdcOptionsFormTests.ExecuteModal_KeepsContentAndActionsReadableAt150Percent;
begin
  AssertLayoutAtPpi(144);
end;

initialization
  TDUnitX.RegisterTestFixture(TMdcOptionsFormTests);

end.
