unit Json4D.Infrastructure.SystemJson.JsonBooleanValue;

interface

uses
  Json4D.Core.Types,
  Json4D.Infrastructure.SystemJson.JsonValueBase;

type
  TJsonBooleanValue = class(TJsonValueBase)
  private
    FValue : Boolean;
  protected
    function TypeName : string; override;
  public
    constructor Create(const AValue : Boolean; const APath : string);

    function Kind : TJsonValueKind; override;

    function IsBoolean : Boolean; override;

    function AsString (const ADefault : string  = ''   ) : string;  override;
    function AsBoolean(const ADefault : Boolean = False) : Boolean; override;

    function ToJson : string; override;
  end;

implementation

constructor TJsonBooleanValue.Create(const AValue : Boolean; const APath : string);
begin
  inherited Create(APath);
  FValue := AValue;
end;

function TJsonBooleanValue.TypeName : string;
begin
  Result := 'Boolean';
end;

function TJsonBooleanValue.Kind : TJsonValueKind;
begin
  Result := TJsonValueKind.jvkBoolean;
end;

function TJsonBooleanValue.IsBoolean : Boolean;
begin
  Result := True;
end;

function TJsonBooleanValue.AsString(const ADefault : string) : string;
begin
  if FValue then
    Result := 'true'
  else
    Result := 'false';
end;

function TJsonBooleanValue.AsBoolean(const ADefault : Boolean) : Boolean;
begin
  Result := FValue;
end;

function TJsonBooleanValue.ToJson : string;
begin
  Result := AsString;
end;

end.
