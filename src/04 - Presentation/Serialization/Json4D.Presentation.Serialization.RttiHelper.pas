unit Json4D.Presentation.Serialization.RttiHelper;

interface

uses
  System.Rtti,
  Json4D.Presentation.Serialization.Attributes;

type
  TJsonRttiAttributes = class
  public
    class function ResolveKey   (const AMethod : TRttiMethod) : string; static;
    class function IsIgnored    (const AMethod : TRttiMethod) : Boolean; static;
    class function IsRequired   (const AMethod : TRttiMethod) : Boolean; static;
    class function TryGetFormat (const AMethod : TRttiMethod; out AFormat : string) : Boolean; static;
    class function TryGetDefault(const AMethod : TRttiMethod; out AValue : string) : Boolean; static;

    class function IsSetter(const AMethod : TRttiMethod) : Boolean; static;
    class function StripSetterPrefix(const AName : string) : string; static;
  end;

implementation

uses
  System.SysUtils,
  System.TypInfo;

class function TJsonRttiAttributes.IsSetter(const AMethod : TRttiMethod) : Boolean;
begin
  Result := (AMethod.MethodKind = mkProcedure) and (Length(AMethod.GetParameters) = 1);
end;

class function TJsonRttiAttributes.StripSetterPrefix(const AName : string) : string;
begin
  if (Length(AName) > 3) and SameText(Copy(AName, 1, 3), 'Set') then
  begin
    { Strip "Set" + lowercase the first char so SetNome -> "nome"
      matches the common camelCase JSON convention. For PascalCase JSON
      ("Nome"), the consumer must annotate the setter with [JsonName('Nome')]. }
    Result := Copy(AName, 4, MaxInt);
    if Length(Result) > 0 then
      Result[1] := LowerCase(Result[1])[1];
  end
  else
    Result := AName;
end;

class function TJsonRttiAttributes.ResolveKey(const AMethod : TRttiMethod) : string;
var
  Attr : TCustomAttribute;
begin
  for Attr in AMethod.GetAttributes do
    if Attr is JsonNameAttribute then
      Exit(JsonNameAttribute(Attr).Name);

  if IsSetter(AMethod) then
    Result := StripSetterPrefix(AMethod.Name)
  else
    Result := AMethod.Name;
end;

class function TJsonRttiAttributes.IsIgnored(const AMethod : TRttiMethod) : Boolean;
var
  Attr : TCustomAttribute;
begin
  for Attr in AMethod.GetAttributes do
    if Attr is JsonIgnoreAttribute then
      Exit(True);
  Result := False;
end;

class function TJsonRttiAttributes.IsRequired(const AMethod : TRttiMethod) : Boolean;
var
  Attr : TCustomAttribute;
begin
  for Attr in AMethod.GetAttributes do
    if Attr is JsonRequiredAttribute then
      Exit(True);
  Result := False;
end;

class function TJsonRttiAttributes.TryGetFormat(const AMethod : TRttiMethod; out AFormat : string) : Boolean;
var
  Attr : TCustomAttribute;
begin
  for Attr in AMethod.GetAttributes do
    if Attr is JsonFormatAttribute then
    begin
      AFormat := JsonFormatAttribute(Attr).Format;
      Exit(True);
    end;
  AFormat := '';
  Result  := False;
end;

class function TJsonRttiAttributes.TryGetDefault(const AMethod : TRttiMethod; out AValue : string) : Boolean;
var
  Attr : TCustomAttribute;
begin
  for Attr in AMethod.GetAttributes do
    if Attr is JsonDefaultAttribute then
    begin
      AValue := JsonDefaultAttribute(Attr).Value;
      Exit(True);
    end;
  AValue := '';
  Result := False;
end;

end.
