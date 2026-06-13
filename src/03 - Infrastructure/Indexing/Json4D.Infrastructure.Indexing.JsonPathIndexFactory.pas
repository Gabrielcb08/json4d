unit Json4D.Infrastructure.Indexing.JsonPathIndexFactory;

interface

uses
  Json4D.Contracts.IJsonPathIndex,
  Json4D.Contracts.IJsonPathIndexFactory;

type
  TJsonPathIndexFactory = class(TInterfacedObject, IJsonPathIndexFactory)
  public
    function CreateIndex : IJsonPathIndex;
  end;

implementation

uses
  Json4D.Infrastructure.Indexing.JsonPathIndex;

function TJsonPathIndexFactory.CreateIndex : IJsonPathIndex;
begin
  Result := TJsonPathIndex.Create;
end;

end.
