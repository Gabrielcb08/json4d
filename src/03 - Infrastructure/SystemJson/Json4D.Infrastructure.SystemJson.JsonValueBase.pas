unit Json4D.Infrastructure.SystemJson.JsonValueBase;

interface

uses
  Json4D.Core.Types,
  Json4D.Contracts.IJsonValue;

type
  TJsonValueBase = class abstract(TInterfacedObject, IJsonValue)
  protected
    FPath : string;

    function TypeName : string; virtual; abstract;
    procedure RaiseTypeError(const ATargetType : string);
  public
    constructor Create(const APath : string);

    function Kind : TJsonValueKind; virtual; abstract;
    function Path : string;

    function IsNull    : Boolean; virtual;
    function IsObject  : Boolean; virtual;
    function IsArray   : Boolean; virtual;
    function IsString  : Boolean; virtual;
    function IsNumber  : Boolean; virtual;
    function IsBoolean : Boolean; virtual;

    function AsString  (const ADefault : string   = ''   ) : string;   virtual;
    function AsInteger (const ADefault : Integer  = 0    ) : Integer;  virtual;
    function AsInt64   (const ADefault : Int64    = 0    ) : Int64;    virtual;
    function AsFloat   (const ADefault : Double   = 0    ) : Double;   virtual;
    function AsCurrency(const ADefault : Currency = 0    ) : Currency; virtual;
    function AsBoolean (const ADefault : Boolean  = False) : Boolean;  virtual;

    function ToJson       : string; virtual; abstract;
    function ToPrettyJson : string; virtual;
  end;

implementation

uses
  System.SysUtils,
  Json4D.Core.Exceptions;

constructor TJsonValueBase.Create(const APath : string);
begin
  inherited Create;
  FPath := APath;
end;

function TJsonValueBase.Path : string;
begin
  Result := FPath;
end;

procedure TJsonValueBase.RaiseTypeError(const ATargetType : string);
begin
  raise EJson4DInvalidTypeException.CreateFmt(
    'Cannot convert %s to %s at path "%s"', [TypeName, ATargetType, FPath]);
end;

function TJsonValueBase.IsNull    : Boolean; begin Result := False; end;
function TJsonValueBase.IsObject  : Boolean; begin Result := False; end;
function TJsonValueBase.IsArray   : Boolean; begin Result := False; end;
function TJsonValueBase.IsString  : Boolean; begin Result := False; end;
function TJsonValueBase.IsNumber  : Boolean; begin Result := False; end;
function TJsonValueBase.IsBoolean : Boolean; begin Result := False; end;

function TJsonValueBase.AsString(const ADefault : string) : string;
begin
  RaiseTypeError('String');
  Result := ADefault;
end;

function TJsonValueBase.AsInteger(const ADefault : Integer) : Integer;
begin
  RaiseTypeError('Integer');
  Result := ADefault;
end;

function TJsonValueBase.AsInt64(const ADefault : Int64) : Int64;
begin
  RaiseTypeError('Int64');
  Result := ADefault;
end;

function TJsonValueBase.AsFloat(const ADefault : Double) : Double;
begin
  RaiseTypeError('Double');
  Result := ADefault;
end;

function TJsonValueBase.AsCurrency(const ADefault : Currency) : Currency;
begin
  RaiseTypeError('Currency');
  Result := ADefault;
end;

function TJsonValueBase.AsBoolean(const ADefault : Boolean) : Boolean;
begin
  RaiseTypeError('Boolean');
  Result := ADefault;
end;

function TJsonValueBase.ToPrettyJson : string;
begin
  Result := ToJson;
end;

end.
