unit MaxLogic.DelphiCompanion.Register;

interface

procedure Register;

implementation

uses
  ToolsAPI,
  MaxLogic.DelphiCompanion.Accessibility,
  MaxLogic.DelphiCompanion.CompileSounds,
  MaxLogic.DelphiCompanion.FocusErrorInsight,
  MaxLogic.DelphiCompanion.Wizard;

procedure Register;
begin
  RegisterPackageWizard(TMdcWizard.Create);
  TMdcCompileSounds.Install;
  TMdcFocusErrorInsight.Install;
end;

initialization

finalization
  TMdcAccessibility.Shutdown;
  try
    if BorlandIDEServices <> nil then
    begin
      TMdcCompileSounds.Uninstall;
      TMdcFocusErrorInsight.Uninstall;
    end;
  except
    // do nothing
  end;

end.
