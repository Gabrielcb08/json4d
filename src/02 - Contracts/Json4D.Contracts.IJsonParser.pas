unit Json4D.Contracts.IJsonParser;

interface

uses
  Json4D.Contracts.IJsonDocument;

type
  IJsonParser = interface
    ['{8F901234-5678-9ABC-F012-345678901235}']

    function Parse(const AJson : string) : IJsonDocument;
  end;

implementation

end.
