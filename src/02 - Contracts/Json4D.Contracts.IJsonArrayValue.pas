unit Json4D.Contracts.IJsonArrayValue;

interface

uses
  Json4D.Contracts.IJsonValue;

type
  IJsonArrayValue = interface(IJsonValue)
    ['{5C6D7E8F-9012-3456-CDEF-012345678902}']

    procedure Add(const AValue : IJsonValue);
    function  Count : Integer;
  end;

implementation

end.
