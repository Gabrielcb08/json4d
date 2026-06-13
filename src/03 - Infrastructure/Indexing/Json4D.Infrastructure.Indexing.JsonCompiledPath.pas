unit Json4D.Infrastructure.Indexing.JsonCompiledPath;

interface

uses
  Json4D.Contracts.IJsonCompiledPath;

type
  TJsonCompiledPath = class(TInterfacedObject, IJsonCompiledPath)
  private
    FText : string;
    FHash : Integer;
  public
    constructor Create(const AText : string; const AHash : Integer);

    function Text : string;
    function Hash : Integer;
  end;

implementation

constructor TJsonCompiledPath.Create(const AText : string; const AHash : Integer);
begin
  inherited Create;
  FText := AText;
  FHash := AHash;
end;

function TJsonCompiledPath.Text : string;
begin
  Result := FText;
end;

function TJsonCompiledPath.Hash : Integer;
begin
  Result := FHash;
end;

end.
