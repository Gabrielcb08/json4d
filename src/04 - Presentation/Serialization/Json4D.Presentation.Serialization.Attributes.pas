unit Json4D.Presentation.Serialization.Attributes;

interface

type
  JsonNameAttribute = class(TCustomAttribute)
  private
    FName : string;
  public
    constructor Create(const AName : string);
    property Name : string read FName;
  end;

  JsonIgnoreAttribute   = class(TCustomAttribute);
  JsonRequiredAttribute = class(TCustomAttribute);

  JsonFormatAttribute = class(TCustomAttribute)
  private
    FFormat : string;
  public
    constructor Create(const AFormat : string);
    property Format : string read FFormat;
  end;

  JsonDefaultAttribute = class(TCustomAttribute)
  private
    FValue : string;
  public
    constructor Create(const AValue : string);
    property Value : string read FValue;
  end;

implementation

constructor JsonNameAttribute.Create(const AName : string);
begin
  inherited Create;
  FName := AName;
end;

constructor JsonFormatAttribute.Create(const AFormat : string);
begin
  inherited Create;
  FFormat := AFormat;
end;

constructor JsonDefaultAttribute.Create(const AValue : string);
begin
  inherited Create;
  FValue := AValue;
end;

end.
