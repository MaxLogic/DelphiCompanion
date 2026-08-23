unit AccessibilityTests;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TMdcAccessibilityTests = class
  private
    fOriginalAppData: string;
    fTempAppData: string;
  public
    [Setup]
    procedure SetUp;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure Apply_EnablesAndDisablesScreenReaderSupport;
    [Test]
    procedure Apply_EnablesAndDisablesAiBridgeSupport;
    [Test]
    procedure ApplySavedSettings_AppliesPersistedFeatures;
  end;

implementation

uses
  System.IOUtils, System.SysUtils,
  Winapi.Windows,
  Vcl.Forms,
  MaxLogic.Accessibility.AgentBridge,
  MaxLogic.Accessibility.AgentBridge.PipeServer,
  MaxLogic.Accessibility.Manager,
  MaxLogic.DelphiCompanion.Accessibility,
  MaxLogic.DelphiCompanion.Settings;

procedure TMdcAccessibilityTests.SetUp;
var
  lGuid: TGUID;
begin
  fOriginalAppData := GetEnvironmentVariable('APPDATA');
  CreateGUID(lGuid);
  fTempAppData := TPath.Combine(TPath.GetTempPath, 'MdcAccessibilityTests-' + GUIDToString(lGuid));
  TDirectory.CreateDirectory(fTempAppData);
  Winapi.Windows.SetEnvironmentVariable('APPDATA', PChar(fTempAppData));
end;

procedure TMdcAccessibilityTests.TearDown;
begin
  TMdcAccessibility.Shutdown;

  if fOriginalAppData = '' then
    Winapi.Windows.SetEnvironmentVariable('APPDATA', nil)
  else
    Winapi.Windows.SetEnvironmentVariable('APPDATA', PChar(fOriginalAppData));

  if TDirectory.Exists(fTempAppData) then
    TDirectory.Delete(fTempAppData, True);
end;

procedure TMdcAccessibilityTests.Apply_EnablesAndDisablesScreenReaderSupport;
var
  lForm: TForm;
begin
  lForm := TForm.CreateNew(nil);
  try
    TMdcSettings.SaveAccessibilityFeatures(True, False);
    TMdcAccessibility.ApplySavedSettings;
    Assert.IsTrue(TAccessibilityManagerInternals.InstalledFormCount > 0);

    TMdcSettings.SaveAccessibilityFeatures(False, False);
    TMdcAccessibility.ApplySavedSettings;
    Assert.AreEqual(0, TAccessibilityManagerInternals.InstalledFormCount);
  finally
    lForm.Free;
  end;
end;

procedure TMdcAccessibilityTests.Apply_EnablesAndDisablesAiBridgeSupport;
begin
  TMdcSettings.SaveAccessibilityFeatures(False, True);
  TMdcAccessibility.ApplySavedSettings;

  Assert.IsTrue(TAccessibilityAgentBridgePipeServer.Running);
  Assert.IsTrue(TAccessibilityAgentBridge.MutationEnabled);

  TMdcSettings.SaveAccessibilityFeatures(False, False);
  TMdcAccessibility.ApplySavedSettings;

  Assert.IsFalse(TAccessibilityAgentBridgePipeServer.Running);
  Assert.IsFalse(TAccessibilityAgentBridge.MutationEnabled);
end;

procedure TMdcAccessibilityTests.ApplySavedSettings_AppliesPersistedFeatures;
begin
  TMdcSettings.SaveAccessibilityFeatures(False, True);

  TMdcAccessibility.ApplySavedSettings;

  Assert.IsTrue(TAccessibilityAgentBridgePipeServer.Running);
  Assert.IsTrue(TAccessibilityAgentBridge.MutationEnabled);
end;

initialization
  TDUnitX.RegisterTestFixture(TMdcAccessibilityTests);

end.
