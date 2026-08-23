unit SettingsTests;

interface

uses
  System.SysUtils,
  DUnitX.TestFramework;

type
  [TestFixture]
  TMdcSettingsTests = class
  private
    fOriginalAppData: string;
    fTempAppData: string;
  public
    [Setup]
    procedure SetUp;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure AccessibilityFeatures_DefaultToDisabled;
    [Test]
    procedure AccessibilityFeatures_RoundTripIndependently;
  end;

implementation

uses
  System.IOUtils,
  Winapi.Windows,
  MaxLogic.DelphiCompanion.Settings;

procedure TMdcSettingsTests.SetUp;
var
  lGuid: TGUID;
begin
  fOriginalAppData := GetEnvironmentVariable('APPDATA');
  CreateGUID(lGuid);
  fTempAppData := TPath.Combine(TPath.GetTempPath, 'MdcSettingsTests-' + GUIDToString(lGuid));
  TDirectory.CreateDirectory(fTempAppData);
  Winapi.Windows.SetEnvironmentVariable('APPDATA', PChar(fTempAppData));
end;

procedure TMdcSettingsTests.TearDown;
begin
  if fOriginalAppData = '' then
    Winapi.Windows.SetEnvironmentVariable('APPDATA', nil)
  else
    Winapi.Windows.SetEnvironmentVariable('APPDATA', PChar(fOriginalAppData));

  if TDirectory.Exists(fTempAppData) then
    TDirectory.Delete(fTempAppData, True);
end;

procedure TMdcSettingsTests.AccessibilityFeatures_DefaultToDisabled;
var
  lAiBridgeEnabled: Boolean;
  lScreenReaderEnabled: Boolean;
begin
  TMdcSettings.LoadAccessibilityFeatures(lScreenReaderEnabled, lAiBridgeEnabled);

  Assert.IsFalse(lScreenReaderEnabled);
  Assert.IsFalse(lAiBridgeEnabled);
end;

procedure TMdcSettingsTests.AccessibilityFeatures_RoundTripIndependently;
var
  lAiBridgeEnabled: Boolean;
  lScreenReaderEnabled: Boolean;
begin
  TMdcSettings.SaveAccessibilityFeatures(True, False);
  TMdcSettings.LoadAccessibilityFeatures(lScreenReaderEnabled, lAiBridgeEnabled);

  Assert.IsTrue(lScreenReaderEnabled);
  Assert.IsFalse(lAiBridgeEnabled);

  TMdcSettings.SaveAccessibilityFeatures(False, True);
  TMdcSettings.LoadAccessibilityFeatures(lScreenReaderEnabled, lAiBridgeEnabled);

  Assert.IsFalse(lScreenReaderEnabled);
  Assert.IsTrue(lAiBridgeEnabled);
end;

initialization
  TDUnitX.RegisterTestFixture(TMdcSettingsTests);

end.
