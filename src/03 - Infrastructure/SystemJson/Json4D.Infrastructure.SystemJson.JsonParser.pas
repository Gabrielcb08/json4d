unit Json4D.Infrastructure.SystemJson.JsonParser;

interface

uses
  Json4D.Contracts.IJsonDocument,
  Json4D.Contracts.IJsonParser,
  Json4D.Contracts.IJsonValueFactory,
  Json4D.Contracts.IJsonPathIndex,
  Json4D.Contracts.IJsonPathIndexFactory;

type
  TJsonParser = class(TInterfacedObject, IJsonParser)
  private
    FFactory      : IJsonValueFactory;
    FIndexFactory : IJsonPathIndexFactory;

    function CreateIndex : IJsonPathIndex;
  public
    constructor Create(const AFactory : IJsonValueFactory); overload;
    constructor Create(const AFactory : IJsonValueFactory; const AIndexFactory : IJsonPathIndexFactory); overload;

    function Parse(const AJson : string) : IJsonDocument;
  end;

implementation

uses
  System.JSON,
  System.SysUtils,
  Json4D.Core.Exceptions,
  Json4D.Contracts.IJsonValue,
  Json4D.Infrastructure.Indexing.JsonPathIndexFactory,
  Json4D.Infrastructure.Indexing.JsonDocument;

constructor TJsonParser.Create(const AFactory : IJsonValueFactory);
begin
  Create(AFactory, TJsonPathIndexFactory.Create);
end;

constructor TJsonParser.Create(const AFactory : IJsonValueFactory; const AIndexFactory : IJsonPathIndexFactory);
begin
  inherited Create;
  FFactory      := AFactory;
  FIndexFactory := AIndexFactory;
end;

function TJsonParser.CreateIndex : IJsonPathIndex;
begin
  if FIndexFactory = nil then
    raise EJson4DException.Create('JsonPathIndexFactory not configured');
  Result := FIndexFactory.CreateIndex;
end;

function TJsonParser.Parse(const AJson : string) : IJsonDocument;
var
  SysValue : TJSONValue;
  Index    : IJsonPathIndex;
  Root     : IJsonValue;
begin
  if AJson.Trim = '' then
    raise EJson4DParseException.Create('JSON string is empty');

  try
    SysValue := TJSONObject.ParseJSONValue(AJson, False, True);
  except
    on E : Exception do
      raise EJson4DParseException.CreateFmt('Invalid JSON: %s', [E.Message]);
  end;

  try
    if SysValue = nil then
      raise EJson4DParseException.Create('Invalid JSON: parse returned nil');

    Index := CreateIndex;
    Root  := FFactory.FromSystemJson(SysValue, '', Index);

    Result := TJsonDocument.Create(Root, Index);
  finally
    SysValue.Free;
  end;
end;

end.
