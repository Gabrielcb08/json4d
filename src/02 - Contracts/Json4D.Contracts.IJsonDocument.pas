unit Json4D.Contracts.IJsonDocument;

interface

uses
  Json4D.Contracts.IJsonValue;

type
  IJsonDocument = interface
    ['{6D7E8F90-1234-5678-DEF0-123456789013}']

    function Root : IJsonValue;

    function FindPath    (const APath : string) : IJsonValue;
    function TryFindPath (const APath : string; out AValue : IJsonValue) : Boolean;
    function ContainsPath(const APath : string) : Boolean;

    { Mutation: register/replace a value at the given path in the index. Used by
      the fluent builder and the bracket-syntax setter to keep the document in sync. }
    procedure SetPath(const APath : string; const AValue : IJsonValue);
  end;

implementation

end.
