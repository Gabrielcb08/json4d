unit Json4D.Infrastructure.SystemJson.JsonValueFactory;

interface

uses
  System.JSON,
  Json4D.Contracts.IJsonValue,
  Json4D.Contracts.IJsonObjectValue,
  Json4D.Contracts.IJsonArrayValue,
  Json4D.Contracts.IJsonPathIndex,
  Json4D.Contracts.IJsonValueFactory;

type
  TJsonValueFactory = class(TInterfacedObject, IJsonValueFactory)
  private
    function BuildLeaf  (const AValue : TJSONValue; const ACurrentPath : string) : IJsonValue;
    function BuildObject(const AObj   : TJSONObject; const ACurrentPath : string; const AIndex : IJsonPathIndex) : IJsonValue;
    function BuildArray (const AArr   : TJSONArray;  const ACurrentPath : string; const AIndex : IJsonPathIndex) : IJsonValue;
  public
    function FromSystemJson(const AValue : TJSONValue; const ACurrentPath : string; const AIndex : IJsonPathIndex) : IJsonValue;
  end;

implementation

uses
  System.SysUtils,
  Json4D.Core.Exceptions,
  Json4D.Core.Paths,
  Json4D.Infrastructure.SystemJson.JsonNullValue,
  Json4D.Infrastructure.SystemJson.JsonBooleanValue,
  Json4D.Infrastructure.SystemJson.JsonStringValue,
  Json4D.Infrastructure.SystemJson.JsonNumberValue,
  Json4D.Infrastructure.SystemJson.JsonObjectValue,
  Json4D.Infrastructure.SystemJson.JsonArrayValue;

function TJsonValueFactory.BuildLeaf(const AValue : TJSONValue; const ACurrentPath : string) : IJsonValue;
var
  Num : TJSONNumber;
begin
  if (AValue = nil) or (AValue is TJSONNull) then
    Exit(NullJsonValue);

  if AValue is TJSONTrue then
    Exit(TJsonBooleanValue.Create(True, ACurrentPath));

  if AValue is TJSONFalse then
    Exit(TJsonBooleanValue.Create(False, ACurrentPath));

  if AValue is TJSONNumber then
  begin
    Num := TJSONNumber(AValue);
    Exit(TJsonNumberValue.Create(Num.AsDouble, Num.ToString, ACurrentPath));
  end;

  if AValue is TJSONString then
    Exit(TJsonStringValue.Create(TJSONString(AValue).Value, ACurrentPath));

  Result := nil;
end;

function TJsonValueFactory.BuildObject(const AObj : TJSONObject; const ACurrentPath : string; const AIndex : IJsonPathIndex) : IJsonValue;
var
  ObjInterface : IJsonObjectValue;
  Pair         : TJSONPair;
  ChildPath    : string;
  ChildValue   : IJsonValue;
begin
  ObjInterface := TJsonObjectValue.Create(ACurrentPath);

  for Pair in AObj do
  begin
    ChildPath  := TJsonPath.Compose(ACurrentPath, Pair.JsonString.Value);
    ChildValue := FromSystemJson(Pair.JsonValue, ChildPath, AIndex);
    ObjInterface.SetValue(Pair.JsonString.Value, ChildValue);
  end;

  Result := ObjInterface;
end;

function TJsonValueFactory.BuildArray(const AArr : TJSONArray; const ACurrentPath : string; const AIndex : IJsonPathIndex) : IJsonValue;
var
  ArrInterface : IJsonArrayValue;
  I            : Integer;
  ChildPath    : string;
  ChildValue   : IJsonValue;
begin
  ArrInterface := TJsonArrayValue.Create(ACurrentPath);

  for I := 0 to AArr.Count - 1 do
  begin
    ChildPath  := TJsonPath.ComposeIndex(ACurrentPath, I);
    ChildValue := FromSystemJson(AArr.Items[I], ChildPath, AIndex);
    ArrInterface.Add(ChildValue);
  end;

  Result := ArrInterface;
end;

function TJsonValueFactory.FromSystemJson(const AValue : TJSONValue; const ACurrentPath : string; const AIndex : IJsonPathIndex) : IJsonValue;
begin
  Result := BuildLeaf(AValue, ACurrentPath);

  if Result = nil then
  begin
    if AValue is TJSONObject then
      Result := BuildObject(TJSONObject(AValue), ACurrentPath, AIndex)
    else if AValue is TJSONArray then
      Result := BuildArray(TJSONArray(AValue), ACurrentPath, AIndex)
    else
      raise EJson4DParseException.CreateFmt('Unknown JSON value type at path "%s"', [ACurrentPath]);
  end;

  AIndex.Add(ACurrentPath, Result);
end;

end.
