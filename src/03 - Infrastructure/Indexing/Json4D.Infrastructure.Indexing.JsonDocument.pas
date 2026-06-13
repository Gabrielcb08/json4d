unit Json4D.Infrastructure.Indexing.JsonDocument;

interface

uses
  Json4D.Contracts.IJsonValue,
  Json4D.Contracts.IJsonPathIndex,
  Json4D.Contracts.IJsonDocument;

type
  TJsonDocument = class(TInterfacedObject, IJsonDocument)
  private
    FRoot  : IJsonValue;
    FIndex : IJsonPathIndex;
  public
    constructor Create(const ARoot : IJsonValue; const AIndex : IJsonPathIndex);

    function Root : IJsonValue;

    function FindPath    (const APath : string) : IJsonValue;
    function TryFindPath (const APath : string; out AValue : IJsonValue) : Boolean;
    function ContainsPath(const APath : string) : Boolean;

    procedure SetPath(const APath : string; const AValue : IJsonValue);
  end;

implementation

uses
  Json4D.Infrastructure.SystemJson.JsonNullValue;

constructor TJsonDocument.Create(const ARoot : IJsonValue; const AIndex : IJsonPathIndex);
begin
  inherited Create;
  FRoot  := ARoot;
  FIndex := AIndex;
end;

function TJsonDocument.Root : IJsonValue;
begin
  Result := FRoot;
end;

function TJsonDocument.FindPath(const APath : string) : IJsonValue;
begin
  if not FIndex.TryGet(APath, Result) then
    Result := NullJsonValue;
end;

function TJsonDocument.TryFindPath(const APath : string; out AValue : IJsonValue) : Boolean;
begin
  Result := FIndex.TryGet(APath, AValue);
  if not Result then
    AValue := NullJsonValue;
end;

function TJsonDocument.ContainsPath(const APath : string) : Boolean;
begin
  Result := FIndex.Contains(APath);
end;

procedure TJsonDocument.SetPath(const APath : string; const AValue : IJsonValue);
begin
  FIndex.Add(APath, AValue);
end;

end.
