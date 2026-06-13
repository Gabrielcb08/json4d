unit Json4D.Contracts.IJsonValueFactory;

interface

uses
  System.JSON,
  Json4D.Contracts.IJsonValue,
  Json4D.Contracts.IJsonPathIndex;

type
  IJsonValueFactory = interface
    ['{12345678-9ABC-DEF0-2345-678901234568}']

    function FromSystemJson(const AValue : TJSONValue; const ACurrentPath : string; const AIndex : IJsonPathIndex) : IJsonValue;
  end;

implementation

end.
