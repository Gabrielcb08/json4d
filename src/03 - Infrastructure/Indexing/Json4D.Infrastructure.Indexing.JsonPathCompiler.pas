unit Json4D.Infrastructure.Indexing.JsonPathCompiler;

interface

uses
  Json4D.Contracts.IJsonCompiledPath,
  Json4D.Contracts.IJsonPathCompiler;

type
  TJsonPathCompiler = class(TInterfacedObject, IJsonPathCompiler)
  public
    function Compile(const APath : string) : IJsonCompiledPath;
  end;

implementation

uses
  System.Generics.Collections,
  Json4D.Infrastructure.Indexing.JsonCompiledPath;

var
  GCache : TDictionary<string, IJsonCompiledPath>;

{$IFOPT Q+}{$DEFINE WAS_Q_ON}{$Q-}{$ENDIF}
{$IFOPT R+}{$DEFINE WAS_R_ON}{$R-}{$ENDIF}
function ComputeHash(const S : string) : Integer;
var
  I : Integer;
begin
  Result := 5381;
  for I := 1 to Length(S) do
    Result := ((Result shl 5) + Result) xor Ord(S[I]);
end;
{$IFDEF WAS_Q_ON}{$Q+}{$UNDEF WAS_Q_ON}{$ENDIF}
{$IFDEF WAS_R_ON}{$R+}{$UNDEF WAS_R_ON}{$ENDIF}

function TJsonPathCompiler.Compile(const APath : string) : IJsonCompiledPath;
begin
  if GCache.TryGetValue(APath, Result) then
    Exit;

  Result := TJsonCompiledPath.Create(APath, ComputeHash(APath));
  GCache.AddOrSetValue(APath, Result);
end;

initialization
  GCache := TDictionary<string, IJsonCompiledPath>.Create;

finalization
  GCache.Free;

end.
