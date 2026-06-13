unit Json4D.Contracts.IJsonObjectValue;

interface

uses
  Json4D.Contracts.IJsonValue;

type
  IJsonObjectValue = interface(IJsonValue)
    ['{4B5C6D7E-8F90-1234-BCDE-F01234567891}']

    procedure SetValue(const AKey : string; const AValue : IJsonValue);
    function  HasKey  (const AKey : string) : Boolean;
    function  Keys : TArray<string>;
  end;

implementation

end.
