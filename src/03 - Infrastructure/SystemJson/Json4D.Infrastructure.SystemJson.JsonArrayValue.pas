unit Json4D.Infrastructure.SystemJson.JsonArrayValue;

interface

uses
  System.Generics.Collections,
  Json4D.Core.Types,
  Json4D.Contracts.IJsonValue,
  Json4D.Contracts.IJsonArrayValue,
  Json4D.Infrastructure.SystemJson.JsonValueBase;

type
  TJsonArrayValue = class(TJsonValueBase, IJsonArrayValue)
  private
    FItems : TList<IJsonValue>;

    function BuildJson(const AIndent : Integer) : string;
  protected
    function TypeName : string; override;
  public
    constructor Create(const APath : string);
    destructor  Destroy; override;

    function Kind : TJsonValueKind; override;

    function IsArray : Boolean; override;

    function ToJson       : string; override;
    function ToPrettyJson : string; override;

    { IJsonArrayValue }
    procedure Add(const AValue : IJsonValue);
    function Count : Integer;
  end;

implementation

uses
  System.SysUtils;

constructor TJsonArrayValue.Create(const APath : string);
begin
  inherited Create(APath);
  FItems := TList<IJsonValue>.Create;
end;

destructor TJsonArrayValue.Destroy;
begin
  FItems.Free;
  inherited Destroy;
end;

function TJsonArrayValue.TypeName : string;
begin
  Result := 'Array';
end;

function TJsonArrayValue.Kind : TJsonValueKind;
begin
  Result := TJsonValueKind.jvkArray;
end;

function TJsonArrayValue.IsArray : Boolean;
begin
  Result := True;
end;

function TJsonArrayValue.BuildJson(const AIndent : Integer) : string;
var
  SB             : TStringBuilder;
  Item           : IJsonValue;
  IsFirst        : Boolean;
  Pretty         : Boolean;
  IndentStr      : string;
  ChildIndentStr : string;
begin
  Pretty := AIndent >= 0;
  if Pretty then
  begin
    IndentStr      := StringOfChar(' ', AIndent * 2);
    ChildIndentStr := StringOfChar(' ', (AIndent + 1) * 2);
  end;

  SB := TStringBuilder.Create;
  try
    SB.Append('[');
    IsFirst := True;

    for Item in FItems do
    begin
      if not IsFirst then
        SB.Append(',');

      if Pretty then
      begin
        SB.AppendLine;
        SB.Append(ChildIndentStr).Append(Item.ToPrettyJson);
      end
      else
        SB.Append(Item.ToJson);

      IsFirst := False;
    end;

    if (not IsFirst) and Pretty then
    begin
      SB.AppendLine;
      SB.Append(IndentStr);
    end;

    SB.Append(']');
    Result := SB.ToString;
  finally
    SB.Free;
  end;
end;

function TJsonArrayValue.ToJson : string;
begin
  Result := BuildJson(-1);
end;

function TJsonArrayValue.ToPrettyJson : string;
begin
  Result := BuildJson(0);
end;

procedure TJsonArrayValue.Add(const AValue : IJsonValue);
begin
  FItems.Add(AValue);
end;

function TJsonArrayValue.Count : Integer;
begin
  Result := FItems.Count;
end;

end.
