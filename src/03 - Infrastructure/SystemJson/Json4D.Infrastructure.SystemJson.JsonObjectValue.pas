unit Json4D.Infrastructure.SystemJson.JsonObjectValue;

interface

uses
  System.Generics.Collections,
  Json4D.Core.Types,
  Json4D.Contracts.IJsonValue,
  Json4D.Contracts.IJsonObjectValue,
  Json4D.Infrastructure.SystemJson.JsonValueBase;

type
  TJsonObjectValue = class(TJsonValueBase, IJsonObjectValue)
  private
    FKeys  : TList<string>;
    FItems : TDictionary<string, IJsonValue>;

    function BuildJson(const AIndent : Integer) : string;
  protected
    function TypeName : string; override;
  public
    constructor Create(const APath : string);
    destructor  Destroy; override;

    function Kind : TJsonValueKind; override;

    function IsObject : Boolean; override;

    function ToJson       : string; override;
    function ToPrettyJson : string; override;

    { IJsonObjectValue }
    procedure SetValue(const AKey : string; const AValue : IJsonValue);
    function HasKey(const AKey : string) : Boolean;
    function Keys : TArray<string>;
  end;

implementation

uses
  System.SysUtils;

constructor TJsonObjectValue.Create(const APath : string);
begin
  inherited Create(APath);
  FKeys  := TList<string>.Create;
  FItems := TDictionary<string, IJsonValue>.Create;
end;

destructor TJsonObjectValue.Destroy;
begin
  FKeys.Free;
  FItems.Free;
  inherited Destroy;
end;

function TJsonObjectValue.TypeName : string;
begin
  Result := 'Object';
end;

function TJsonObjectValue.Kind : TJsonValueKind;
begin
  Result := TJsonValueKind.jvkObject;
end;

function TJsonObjectValue.IsObject : Boolean;
begin
  Result := True;
end;

function TJsonObjectValue.BuildJson(const AIndent : Integer) : string;
var
  SB             : TStringBuilder;
  Key            : string;
  Value          : IJsonValue;
  IsFirst        : Boolean;
  Pretty         : Boolean;
  IndentStr      : string;
  ChildIndentStr : string;
  EscapedKey     : string;
begin
  Pretty := AIndent >= 0;
  if Pretty then
  begin
    IndentStr      := StringOfChar(' ', AIndent * 2);
    ChildIndentStr := StringOfChar(' ', (AIndent + 1) * 2);
  end;

  SB := TStringBuilder.Create;
  try
    SB.Append('{');
    IsFirst := True;

    for Key in FKeys do
    begin
      if not FItems.TryGetValue(Key, Value) then
        Continue;

      if not IsFirst then
        SB.Append(',');

      if Pretty then
      begin
        SB.AppendLine;
        SB.Append(ChildIndentStr);
      end;

      EscapedKey := Key.Replace('\', '\\').Replace('"', '\"');
      SB.Append('"').Append(EscapedKey).Append('":');

      if Pretty then
        SB.Append(' ').Append(Value.ToPrettyJson)
      else
        SB.Append(Value.ToJson);

      IsFirst := False;
    end;

    if (not IsFirst) and Pretty then
    begin
      SB.AppendLine;
      SB.Append(IndentStr);
    end;

    SB.Append('}');
    Result := SB.ToString;
  finally
    SB.Free;
  end;
end;

function TJsonObjectValue.ToJson : string;
begin
  Result := BuildJson(-1);
end;

function TJsonObjectValue.ToPrettyJson : string;
begin
  Result := BuildJson(0);
end;

procedure TJsonObjectValue.SetValue(const AKey : string; const AValue : IJsonValue);
begin
  if not FItems.ContainsKey(AKey) then
    FKeys.Add(AKey);
  FItems.AddOrSetValue(AKey, AValue);
end;

function TJsonObjectValue.HasKey(const AKey : string) : Boolean;
begin
  Result := FItems.ContainsKey(AKey);
end;

function TJsonObjectValue.Keys : TArray<string>;
begin
  Result := FKeys.ToArray;
end;

end.
