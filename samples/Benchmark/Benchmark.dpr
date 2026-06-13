program Benchmark;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Diagnostics,
  Json4D,
  Json4D.Contracts.IJsonCompiledPath;

function BuildJson(const ACount: Integer): string;
var
  SB: TStringBuilder;
  I: Integer;
begin
  SB := TStringBuilder.Create;
  try
    SB.Append('{"items":[');
    for I := 0 to ACount - 1 do
    begin
      if I > 0 then
        SB.Append(',');
      SB.AppendFormat('{"id":%d,"nome":"Item%d"}', [I, I]);
    end;
    SB.Append(']}');
    Result := SB.ToString;
  finally
    SB.Free;
  end;
end;

var
  JsonText: string;
  Json: TJsonValue;
  CP: IJsonCompiledPath;
  SW: TStopwatch;
  I, V: Integer;
begin
  JsonText := BuildJson(10000);

  SW := TStopwatch.StartNew;
  Json := TJson.Parse(JsonText);
  SW.Stop;
  Writeln('Parse: ' + SW.ElapsedMilliseconds.ToString + ' ms');

  SW := TStopwatch.StartNew;
  for I := 1 to 10000 do
    V := Json.Path('items[0].id').AsInteger;
  SW.Stop;
  Writeln('Path: ' + SW.ElapsedMilliseconds.ToString + ' ms');

  CP := Json.CompilePath('items[0].id');
  SW := TStopwatch.StartNew;
  for I := 1 to 10000 do
    V := Json.Get(CP).AsInteger;
  SW.Stop;
  Writeln('Compiled: ' + SW.ElapsedMilliseconds.ToString + ' ms');

  Writeln('Last value: ' + IntToStr(V));

  Writeln;
  Write('Pressione ENTER para sair...');
  Readln;
end.
