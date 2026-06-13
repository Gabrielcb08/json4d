unit Json4D.Contracts.IJsonValue;

interface

uses
  Json4D.Core.Types;

type
  IJsonValue = interface
    ['{3A4B5C6D-7E8F-9012-ABCD-EF1234567890}']

    function Kind : TJsonValueKind;
    function Path : string;

    function IsNull    : Boolean;
    function IsObject  : Boolean;
    function IsArray   : Boolean;
    function IsString  : Boolean;
    function IsNumber  : Boolean;
    function IsBoolean : Boolean;

    function AsString  (const ADefault : string   = ''   ) : string;
    function AsInteger (const ADefault : Integer  = 0    ) : Integer;
    function AsInt64   (const ADefault : Int64    = 0    ) : Int64;
    function AsFloat   (const ADefault : Double   = 0    ) : Double;
    function AsCurrency(const ADefault : Currency = 0    ) : Currency;
    function AsBoolean (const ADefault : Boolean  = False) : Boolean;

    function ToJson       : string;
    function ToPrettyJson : string;
  end;

implementation

end.
