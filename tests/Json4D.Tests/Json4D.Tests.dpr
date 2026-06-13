program Json4D.Tests;

uses
  Vcl.Forms,
  System.SysUtils,
  System.Classes,
  Winapi.Windows,
  DUnitX.TestFramework,
  DUnitX.TestRunner,
  DUnitX.Extensibility,
  DUnitX.Loggers.Console,
  Json4D.Tests.Application.TJsonValueTest in 'Application\Json4D.Tests.Application.TJsonValueTest.pas',
  Json4D.Tests.Application.BuilderTest in 'Application\Json4D.Tests.Application.BuilderTest.pas',
  Json4D.Tests.Application.InterfaceProxyTest in 'Application\Json4D.Tests.Application.InterfaceProxyTest.pas',
  Json4D.Tests.Application.VariantApiTest in 'Application\Json4D.Tests.Application.VariantApiTest.pas',
  Json4D.Tests.Infrastructure.JsonParserTest in 'Infrastructure\Json4D.Tests.Infrastructure.JsonParserTest.pas',
  Json4D.Tests.Infrastructure.JsonPathIndexTest in 'Infrastructure\Json4D.Tests.Infrastructure.JsonPathIndexTest.pas',
  Json4D.Tests.Infrastructure.ArchitectureRegressionTest in 'Infrastructure\Json4D.Tests.Infrastructure.ArchitectureRegressionTest.pas',
  Json4D.Tests.Performance.BenchmarkTest in 'Performance\Json4D.Tests.Performance.BenchmarkTest.pas',
  Json4D.Tests.UI.VisualLogger in 'UI\Json4D.Tests.UI.VisualLogger.pas',
  Json4D.Tests.UI.MainForm in 'UI\Json4D.Tests.UI.MainForm.pas' {frmTestRunner};

{$R *.res}

function HasSwitch(const ASwitch: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 1 to ParamCount do
    if SameText(ParamStr(I), ASwitch) then
      Exit(True);
end;

procedure EnsureConsoleInitialized;
begin
  if not AttachConsole(ATTACH_PARENT_PROCESS) then
    AllocConsole;

  {$I-}
  AssignFile(Input, '');
  Reset(Input);
  AssignFile(Output, '');
  Rewrite(Output);
  AssignFile(ErrOutput, '');
  Rewrite(ErrOutput);
  {$I+}
end;

procedure RunConsoleTests;
var
  Runner: ITestRunner;
  Results: IRunResults;
  Logger: ITestLogger;
begin
  EnsureConsoleInitialized;

  Writeln('Json4D - Test Suite (Console Mode)');
  Writeln('');

  Runner := TDUnitX.CreateRunner;
  Runner.UseRTTI := True;
  Logger := TDUnitXConsoleLogger.Create(False);
  Runner.AddLogger(Logger);

  try
    Results := Runner.Execute;

    if Results.AllPassed then
    begin
      Writeln(Format('Success: %d tests passed', [Results.TestCount]));
      ExitCode := 0;
    end
    else
    begin
      Writeln(Format('FAILED: %d passed, %d failed, %d errors', [Results.PassCount, Results.FailureCount, Results.ErrorCount]));
      ExitCode := 1;
    end;
  except
    on E: Exception do
    begin
      Writeln('ERROR: ' + E.Message);
      ExitCode := 1;
    end;
  end;

  if HasSwitch('--pause') then
  begin
    Writeln('');
    Writeln('Done... Press <Enter> to close.');
    Readln;
  end;
end;

begin
  // GUI test host + DUnitX internals can keep framework allocations alive until finalization.
  // Keep leak popup as opt-in for console diagnostics only.
  ReportMemoryLeaksOnShutdown := HasSwitch('--console') and HasSwitch('--leaks');

  if (ParamCount > 0) and (LowerCase(ParamStr(1)) = '--console') then
  begin
    RunConsoleTests;
    Exit;
  end;

  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'Json4D - Test Runner';
  Application.CreateForm(TfrmTestRunner, frmTestRunner);
  Application.Run;
end.
