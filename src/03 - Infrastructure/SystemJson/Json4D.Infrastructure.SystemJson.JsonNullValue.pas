unit Json4D.Infrastructure.SystemJson.JsonNullValue;

interface

uses
  Json4D.Core.Types,
  Json4D.Contracts.IJsonValue,
  Json4D.Infrastructure.SystemJson.JsonValueBase;

type
  TJsonNullValue = class(TJsonValueBase)
  protected
    function TypeName : string; override;
  public
    function Kind : TJsonValueKind; override;

    function IsNull : Boolean; override;

    function AsString  (const ADefault : string   = ''   ) : string;   override;
    function AsInteger (const ADefault : Integer  = 0    ) : Integer;  override;
    function AsInt64   (const ADefault : Int64    = 0    ) : Int64;    override;
    function AsFloat   (const ADefault : Double   = 0    ) : Double;   override;
    function AsCurrency(const ADefault : Currency = 0    ) : Currency; override;
    function AsBoolean (const ADefault : Boolean  = False) : Boolean;  override;

    function ToJson : string; override;
  end;

function NullJsonValue : IJsonValue;

implementation

var
  GNullJsonValue : IJsonValue;

function NullJsonValue : IJsonValue;
begin
  Result := GNullJsonValue;
end;

function TJsonNullValue.TypeName : string;
begin
  Result := 'Null';
end;

function TJsonNullValue.Kind : TJsonValueKind;
begin
  Result := TJsonValueKind.jvkNull;
end;

function TJsonNullValue.IsNull : Boolean;
begin
  Result := True;
end;

function TJsonNullValue.AsString  (const ADefault : string)   : string;   begin Result := ADefault; end;
function TJsonNullValue.AsInteger (const ADefault : Integer)  : Integer;  begin Result := ADefault; end;
function TJsonNullValue.AsInt64   (const ADefault : Int64)    : Int64;    begin Result := ADefault; end;
function TJsonNullValue.AsFloat   (const ADefault : Double)   : Double;   begin Result := ADefault; end;
function TJsonNullValue.AsCurrency(const ADefault : Currency) : Currency; begin Result := ADefault; end;
function TJsonNullValue.AsBoolean (const ADefault : Boolean)  : Boolean;  begin Result := ADefault; end;

function TJsonNullValue.ToJson : string;
begin
  Result := 'null';
end;

initialization
  GNullJsonValue := TJsonNullValue.Create('');

finalization
  GNullJsonValue := nil;

end.
