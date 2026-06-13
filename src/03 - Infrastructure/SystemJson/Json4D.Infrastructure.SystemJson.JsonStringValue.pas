unit Json4D.Infrastructure.SystemJson.JsonStringValue;

interface

uses
  Json4D.Core.Types,
  Json4D.Infrastructure.SystemJson.JsonValueBase;

type
  TJsonStringValue = class(TJsonValueBase)
  private
    FValue : string;

    procedure RaiseConversionError(const ATargetType : string);
  protected
    function TypeName : string; override;
  public
    constructor Create(const AValue : string; const APath : string);

    function Kind : TJsonValueKind; override;

    function IsString : Boolean; override;

    function AsString  (const ADefault : string   = '') : string;   override;
    function AsInteger (const ADefault : Integer  = 0 ) : Integer;  override;
    function AsInt64   (const ADefault : Int64    = 0 ) : Int64;    override;
    function AsFloat   (const ADefault : Double   = 0 ) : Double;   override;
    function AsCurrency(const ADefault : Currency = 0 ) : Currency; override;

    function ToJson : string; override;
  end;

implementation

uses
  System.SysUtils,
  Json4D.Core.Exceptions;

constructor TJsonStringValue.Create(const AValue : string; const APath : string);
begin
  inherited Create(APath);
  FValue := AValue;
end;

function TJsonStringValue.TypeName : string;
begin
  Result := 'String';
end;

function TJsonStringValue.Kind : TJsonValueKind;
begin
  Result := TJsonValueKind.jvkString;
end;

function TJsonStringValue.IsString : Boolean;
begin
  Result := True;
end;

procedure TJsonStringValue.RaiseConversionError(const ATargetType : string);
begin
  raise EJson4DInvalidTypeException.CreateFmt(
    'Cannot convert String "%s" to %s at path "%s"', [FValue, ATargetType, FPath]);
end;

function TJsonStringValue.AsString(const ADefault : string) : string;
begin
  Result := FValue;
end;

function TJsonStringValue.AsInteger(const ADefault : Integer) : Integer;
begin
  if not TryStrToInt(FValue, Result) then
    RaiseConversionError('Integer');
end;

function TJsonStringValue.AsInt64(const ADefault : Int64) : Int64;
begin
  if not TryStrToInt64(FValue, Result) then
    RaiseConversionError('Int64');
end;

function TJsonStringValue.AsFloat(const ADefault : Double) : Double;
begin
  if not TryStrToFloat(FValue, Result) then
    RaiseConversionError('Double');
end;

function TJsonStringValue.AsCurrency(const ADefault : Currency) : Currency;
begin
  if not TryStrToCurr(FValue, Result) then
    RaiseConversionError('Currency');
end;

function TJsonStringValue.ToJson : string;
var
  Escaped : string;
begin
  Escaped := FValue
    .Replace('\', '\\')
    .Replace('"', '\"')
    .Replace(#8 , '\b')
    .Replace(#9 , '\t')
    .Replace(#10, '\n')
    .Replace(#12, '\f')
    .Replace(#13, '\r');
  Result := '"' + Escaped + '"';
end;

end.
