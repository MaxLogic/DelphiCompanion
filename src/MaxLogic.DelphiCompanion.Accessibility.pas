unit MaxLogic.DelphiCompanion.Accessibility;

interface

type
  TMdcAccessibility = class
  private
    class procedure Apply(aScreenReaderEnabled: Boolean; aAiBridgeEnabled: Boolean); static;
  public
    class procedure ApplySavedSettings; static;
    class procedure Shutdown; static;
  end;

implementation

uses
  Vcl.Forms,
  MaxLogic.Accessibility.AgentBridge,
  MaxLogic.Accessibility.AgentBridge.PipeServer,
  MaxLogic.Accessibility.Manager,
  MaxLogic.DelphiCompanion.Settings;

class procedure TMdcAccessibility.Apply(aScreenReaderEnabled: Boolean; aAiBridgeEnabled: Boolean);
begin
  if aScreenReaderEnabled then
    TAccessibilityManager.Install(Application)
  else
    TAccessibilityManager.Uninstall;

  if aAiBridgeEnabled then
  begin
    TAccessibilityAgentBridge.SetMutationEnabled(True);
    try
      TAccessibilityAgentBridgePipeServer.Start;
    except
      TAccessibilityAgentBridge.SetMutationEnabled(False);
      raise;
    end;
  end else begin
    TAccessibilityAgentBridge.SetMutationEnabled(False);
    TAccessibilityAgentBridgePipeServer.Stop;
  end;
end;

class procedure TMdcAccessibility.ApplySavedSettings;
var
  lAiBridgeEnabled: Boolean;
  lScreenReaderEnabled: Boolean;
begin
  TMdcSettings.LoadAccessibilityFeatures(lScreenReaderEnabled, lAiBridgeEnabled);
  Apply(lScreenReaderEnabled, lAiBridgeEnabled);
end;

class procedure TMdcAccessibility.Shutdown;
begin
  TAccessibilityAgentBridge.SetMutationEnabled(False);
  TAccessibilityAgentBridgePipeServer.Stop;
  TAccessibilityManager.Uninstall;
end;

end.
