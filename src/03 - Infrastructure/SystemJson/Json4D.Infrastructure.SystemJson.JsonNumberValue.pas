unit Json4D.Infrastructure.SystemJson.JsonNumberValue;

interface

uses
  Json4D.Core.Types,
  Json4D.Infrastructure.SystemJson.JsonValueBase;

type
  TJsonNumberValue = class(TJsonValueBase)
  private
    FRaw   : string;
    FValue : Double;
  protected
    function TypeName : string; override;
  public
    constructor Create(const AValue : Double; const ARaw : string; const APath : string);

    function Kind : TJsonValueKind; override;

    function IsNumber : Boolean; override;

    function AsString  (const ADefault : string   = '') : string;   override;
    function AsInteger (const ADefault : Integer  = 0 ) : Integer;  override;
    function AsInt64   (const ADefault : Int64    = 0 ) : Int64;    override;
    function AsFloat   (const ADefault : Double   = 0 ) : Double;   override;
    function AsCurrency(const ADefault : Currency = 0 ) : Currency; override;

    function ToJson : string; override;
  end;

implementation

uses
  System.SysUtils;

constructor TJsonNumberValue.Create(const AValue : Double; const ARaw : string; const APath : string);
begin
  inherited Create(APath);
  FValue := AValue;
  FRaw   := ARaw;
end;

function TJsonNumberValue.TypeName : string;
begin
  Result := 'Number';
end;

function TJsonNumberValue.Kind : TJsonValueKind;
begin
  Result := TJsonValueKind.jvkNumber;
end;

function TJsonNumberValue.IsNumber : Boolean;
begin
  Result := True;
end;

function TJsonNumberValue.AsString(const ADefault : string) : string;
begin
  if FRaw <> '' then
    Result := FRaw
  else
    Result := FloatToStr(FValue);
end;

function TJsonNumberValue.AsInteger (const ADefault : Integer)  : Integer;  begin Result := Trunc(FValue); end;
function TJsonNumberValue.AsInt64   (const ADefault : Int64)    : Int64;    begin Result := Trunc(FValue); end;
function TJsonNumberValue.AsFloat   (const ADefault : Double)   : Double;   begin Result := FValue;        end;
function TJsonNumberValue.AsCurrency(const ADefault : Currency) : Currency; begin Result := FValue;        end;

function TJsonNumberValue.ToJson : string;
begin
  Result := AsString;
end;

end.
