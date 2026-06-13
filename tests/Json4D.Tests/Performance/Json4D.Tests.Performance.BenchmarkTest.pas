unit Json4D.Tests.Performance.BenchmarkTest;

{
  Performance benchmarks â€” not functional assertions.
  These tests measure wall-clock time and report via DUnitX log.
  They verify that compiled-path access is not slower than dynamic path.
}

interface

uses
  System.SysUtils,
  DUnitX.TestFramework;

type
  [TestFixture]
  TBenchmarkTest = class
  private
    FLargeJson: string;

    procedure BuildLargeJson(const ACount: Integer);
    function MeasureMs(const AProc: TProc): Int64;
    procedure LogBenchmark(const AMessage: string);
  public
    [Setup]
    procedure Setup;

    [Test]
    procedure Benchmark_Parse_10000Objects;

    [Test]
    procedure Benchmark_PathLookup_10000Iterations;

    [Test]
    procedure Benchmark_CompiledPath_NotSlowerThanDynamic;
  end;

implementation

uses
  System.Diagnostics,
  DUnitX.TestRunner,
  Json4D,
  Json4D.Contracts.IJsonCompiledPath;

procedure TBenchmarkTest.BuildLargeJson(const ACount: Integer);
var
  SB: TStringBuilder;
  I: Integer;
begin
  SB := TStringBuilder.Create;
  try
    SB.Append('{"items":[');
    for I := 0 to ACount - 1 do
    begin
      if I > 0 then SB.Append(',');
      SB.AppendFormat(
        '{"id":%d,"nome":"Item%d","valor":%s,"ativo":true}',
        [I, I, FormatFloat('0.##', I * 1.5, TFormatSettings.Invariant)]
      );
    end;
    SB.Append(']}');
    FLargeJson := SB.ToString;
  finally
    SB.Free;
  end;
end;

function TBenchmarkTest.MeasureMs(const AProc: TProc): Int64;
var
  SW: TStopwatch;
begin
  SW := TStopwatch.StartNew;
  AProc;
  SW.Stop;
  Result := SW.ElapsedMilliseconds;
end;

procedure TBenchmarkTest.LogBenchmark(const AMessage: string);
var
  Runner: ITestRunner;
begin
  Runner := TDUnitXTestRunner.GetActiveRunner;
  if Runner <> nil then
    Runner.Log(TLogLevel.Information, AMessage);
end;

procedure TBenchmarkTest.Setup;
begin
  BuildLargeJson(10000);
end;

procedure TBenchmarkTest.Benchmark_Parse_10000Objects;
var
  ElapsedMs: Int64;
begin
  ElapsedMs := MeasureMs(
    procedure
    begin
      TJson.Parse(FLargeJson);
    end
  );

  LogBenchmark(Format('Parse 10 000 objects: %d ms', [ElapsedMs]));

  { Not a hard limit â€” just document the baseline }
  Assert.IsTrue(ElapsedMs < 30000, 'Parse should complete in under 30 s');
end;

procedure TBenchmarkTest.Benchmark_PathLookup_10000Iterations;
var
  J: TJsonValue;
  ElapsedMs: Int64;
begin
  J := TJson.Parse(FLargeJson);

  ElapsedMs := MeasureMs(
    procedure
    var
      LI, LV: Integer;
    begin
      for LI := 0 to 9999 do
        LV := J.Path('items[0].id').AsInteger;
    end
  );

  LogBenchmark(Format('Path lookup 10 000 iterations: %d ms', [ElapsedMs]));

  Assert.IsTrue(ElapsedMs < 5000, 'Path lookups should complete in under 5 s');
end;

procedure TBenchmarkTest.Benchmark_CompiledPath_NotSlowerThanDynamic;
var
  J: TJsonValue;
  CP: IJsonCompiledPath;
  DynamicMs, CompiledMs: Int64;
begin
  J := TJson.Parse(FLargeJson);
  CP := J.CompilePath('items[0].id');

  DynamicMs := MeasureMs(
    procedure
    var
      LI, LV: Integer;
    begin
      for LI := 0 to 9999 do
        LV := J.Path('items[0].id').AsInteger;
    end
  );

  CompiledMs := MeasureMs(
    procedure
    var
      LI, LV: Integer;
    begin
      for LI := 0 to 9999 do
        LV := J.Get(CP).AsInteger(0);
    end
  );

  LogBenchmark(Format('Dynamic path: %d ms | Compiled path: %d ms', [DynamicMs, CompiledMs]));

  Assert.IsTrue(
    CompiledMs <= DynamicMs + 50,
    'Compiled path must not be significantly slower than dynamic path'
  );
end;

initialization
  TDUnitX.RegisterTestFixture(TBenchmarkTest);

end.
