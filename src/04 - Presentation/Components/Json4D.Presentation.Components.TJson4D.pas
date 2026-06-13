unit Json4D.Presentation.Components.TJson4D;

interface

uses
  System.SysUtils,
  System.Classes,
  Json4D.Presentation.Wrappers.TJsonValue,
  Json4D.Presentation.Facades.TJson;

type
  TJson4DParseEvent = procedure (Sender : TObject; const AValue : TJsonValue) of object;
  TJson4DErrorEvent = procedure (Sender : TObject; E : Exception; var AHandled : Boolean) of object;

  TJson4D = class(TComponent)
  private
    FJson         : TStrings;
    FPrettyPrint  : Boolean;
    FAutoParse    : Boolean;
    FLoading      : Boolean;
    FOnParse      : TJson4DParseEvent;
    FOnError      : TJson4DErrorEvent;
    FOnChange     : TNotifyEvent;

    procedure SetJson(const AValue : TStrings);
    procedure JsonChanged(Sender : TObject);
    function  HandleError(E : Exception) : Boolean;
  protected
    procedure Loaded; override;
  public
    constructor Create(AOwner : TComponent); override;
    destructor  Destroy; override;

    { Document API }
    function Parse                       : TJsonValue;                            overload;
    function Parse(const AJson : string) : TJsonValue;                            overload;
    function ObjectValue                 : TJsonValue;
    function ArrayValue                  : TJsonValue;

    { Typed API }
    function Deserialize<T : IInvokable>                       : T;      overload;
    function Deserialize<T : IInvokable>(const AJson : string) : T;      overload;
    function Serialize  <T : IInvokable>(const AInstance : T)  : string;

    { File helpers }
    procedure LoadFromFile  (const AFileName : string; AEncoding : TEncoding = nil);
    procedure SaveToFile    (const AFileName : string; AEncoding : TEncoding = nil);
    procedure LoadFromStream(AStream : TStream; AEncoding : TEncoding = nil);
    procedure SaveToStream  (AStream : TStream; AEncoding : TEncoding = nil);

    { Convenience accessors }
    function AsText       : string;
    function AsPrettyText : string;
    procedure SetText(const AJson : string);
    procedure Clear;
  published
    property Json        : TStrings           read FJson        write SetJson;
    property PrettyPrint : Boolean            read FPrettyPrint write FPrettyPrint default False;
    property AutoParse   : Boolean            read FAutoParse   write FAutoParse   default True;
    property OnParse     : TJson4DParseEvent  read FOnParse     write FOnParse;
    property OnError     : TJson4DErrorEvent  read FOnError     write FOnError;
    property OnChange    : TNotifyEvent       read FOnChange    write FOnChange;
  end;

implementation

{ TJson4D }

constructor TJson4D.Create(AOwner : TComponent);
begin
  inherited Create(AOwner);
  FJson              := TStringList.Create;
  TStringList(FJson).OnChange := JsonChanged;
  FAutoParse         := True;
  FPrettyPrint       := False;
end;

destructor TJson4D.Destroy;
begin
  FJson.Free;
  inherited Destroy;
end;

procedure TJson4D.Loaded;
begin
  inherited Loaded;
  if FAutoParse and (Trim(AsText) <> '') then
  try
    Parse;
  except
    on E : Exception do
      if not HandleError(E) then
        raise;
  end;
end;

procedure TJson4D.SetJson(const AValue : TStrings);
begin
  FJson.Assign(AValue);
end;

procedure TJson4D.JsonChanged(Sender : TObject);
begin
  if FLoading then
    Exit;
  if Assigned(FOnChange) then
    FOnChange(Self);
  if FAutoParse and not (csLoading in ComponentState) and (Trim(AsText) <> '') then
  try
    Parse;
  except
    on E : Exception do
      if not HandleError(E) then
        raise;
  end;
end;

function TJson4D.HandleError(E : Exception) : Boolean;
begin
  Result := False;
  if Assigned(FOnError) then
    FOnError(Self, E, Result);
end;

function TJson4D.AsText : string;
begin
  Result := FJson.Text;
end;

function TJson4D.AsPrettyText : string;
var
  Value : TJsonValue;
begin
  Value  := Parse;
  Result := Value.ToPrettyJson;
end;

procedure TJson4D.SetText(const AJson : string);
begin
  FLoading := True;
  try
    FJson.Text := AJson;
  finally
    FLoading := False;
  end;
  JsonChanged(FJson);
end;

procedure TJson4D.Clear;
begin
  SetText('');
end;

function TJson4D.Parse : TJsonValue;
begin
  Result := TJson.Parse(AsText);
  if Assigned(FOnParse) then
    FOnParse(Self, Result);
end;

function TJson4D.Parse(const AJson : string) : TJsonValue;
begin
  SetText(AJson);
  Result := TJson.Parse(AJson);
  if Assigned(FOnParse) then
    FOnParse(Self, Result);
end;

function TJson4D.ObjectValue : TJsonValue;
begin
  Result := TJson.ObjectValue;
  SetText(Result.ToJson);
end;

function TJson4D.ArrayValue : TJsonValue;
begin
  Result := TJson.ArrayValue;
  SetText(Result.ToJson);
end;

function TJson4D.Deserialize<T> : T;
begin
  Result := TJson.Deserialize<T>(AsText);
end;

function TJson4D.Deserialize<T>(const AJson : string) : T;
begin
  SetText(AJson);
  Result := TJson.Deserialize<T>(AJson);
end;

function TJson4D.Serialize<T>(const AInstance : T) : string;
begin
  Result := TJson.Serialize<T>(AInstance);
  if FPrettyPrint then
    Result := TJson.Parse(Result).ToPrettyJson;
  SetText(Result);
end;

procedure TJson4D.LoadFromFile(const AFileName : string; AEncoding : TEncoding);
begin
  FLoading := True;
  try
    if AEncoding = nil then
      FJson.LoadFromFile(AFileName)
    else
      FJson.LoadFromFile(AFileName, AEncoding);
  finally
    FLoading := False;
  end;
  JsonChanged(FJson);
end;

procedure TJson4D.SaveToFile(const AFileName : string; AEncoding : TEncoding);
var
  Buffer : TStringList;
begin
  if AEncoding = nil then
    AEncoding := TEncoding.UTF8;

  Buffer := TStringList.Create;
  try
    if FPrettyPrint then
      Buffer.Text := AsPrettyText
    else
      Buffer.Text := AsText;
    Buffer.SaveToFile(AFileName, AEncoding);
  finally
    Buffer.Free;
  end;
end;

procedure TJson4D.LoadFromStream(AStream : TStream; AEncoding : TEncoding);
begin
  FLoading := True;
  try
    if AEncoding = nil then
      FJson.LoadFromStream(AStream)
    else
      FJson.LoadFromStream(AStream, AEncoding);
  finally
    FLoading := False;
  end;
  JsonChanged(FJson);
end;

procedure TJson4D.SaveToStream(AStream : TStream; AEncoding : TEncoding);
var
  Buffer : TStringList;
begin
  Buffer := TStringList.Create;
  try
    if FPrettyPrint then
      Buffer.Text := AsPrettyText
    else
      Buffer.Text := AsText;

    if AEncoding = nil then
      Buffer.SaveToStream(AStream, TEncoding.UTF8)
    else
      Buffer.SaveToStream(AStream, AEncoding);
  finally
    Buffer.Free;
  end;
end;

end.
