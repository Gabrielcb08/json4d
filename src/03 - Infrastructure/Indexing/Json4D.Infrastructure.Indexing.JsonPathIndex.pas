unit Json4D.Infrastructure.Indexing.JsonPathIndex;

interface

uses
  System.Generics.Collections,
  Json4D.Contracts.IJsonValue,
  Json4D.Contracts.IJsonPathIndex;

type
  TJsonPathIndex = class(TInterfacedObject, IJsonPathIndex)
  private
    FDict : TDictionary<string, IJsonValue>;
  public
    constructor Create;
    destructor  Destroy; override;

    procedure Add(const APath : string; const AValue : IJsonValue);

    function TryGet  (const APath : string; out AValue : IJsonValue) : Boolean;
    function Contains(const APath : string) : Boolean;
    function Count : Integer;
  end;

implementation

constructor TJsonPathIndex.Create;
begin
  inherited Create;
  FDict := TDictionary<string, IJsonValue>.Create;
end;

destructor TJsonPathIndex.Destroy;
begin
  FDict.Free;
  inherited Destroy;
end;

procedure TJsonPathIndex.Add(const APath : string; const AValue : IJsonValue);
begin
  FDict.AddOrSetValue(APath, AValue);
end;

function TJsonPathIndex.TryGet(const APath : string; out AValue : IJsonValue) : Boolean;
begin
  Result := FDict.TryGetValue(APath, AValue);
end;

function TJsonPathIndex.Contains(const APath : string) : Boolean;
begin
  Result := FDict.ContainsKey(APath);
end;

function TJsonPathIndex.Count : Integer;
begin
  Result := FDict.Count;
end;

end.
