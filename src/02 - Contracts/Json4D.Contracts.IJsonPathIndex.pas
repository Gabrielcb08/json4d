unit Json4D.Contracts.IJsonPathIndex;

interface

uses
  Json4D.Contracts.IJsonValue;

type
  IJsonPathIndex = interface
    ['{7E8F9012-3456-789A-EF01-234567890124}']

    procedure Add(const APath : string; const AValue : IJsonValue);

    function TryGet  (const APath : string; out AValue : IJsonValue) : Boolean;
    function Contains(const APath : string) : Boolean;
    function Count : Integer;
  end;

implementation

end.
