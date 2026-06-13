unit Json4D.Presentation.Wrappers.TJsonValue;

interface

uses
  Json4D.Contracts.IJsonValue,
  Json4D.Contracts.IJsonObjectValue,
  Json4D.Contracts.IJsonArrayValue,
  Json4D.Contracts.IJsonDocument,
  Json4D.Contracts.IJsonCompiledPath,
  Json4D.Contracts.IJsonPathCompiler;

type
  TJsonValue = record
  private
    FDocument : IJsonDocument;
    FValue    : IJsonValue;
    FPath     : string;
    FCompiler : IJsonPathCompiler;

    function GetItemByKey(const AKey : string) : TJsonValue;
    function GetItemByIndex(const AIndex : Integer) : TJsonValue;
    procedure SetItemByKey(const AKey : string; const AValue : TJsonValue);

    function IsValueNull : Boolean; inline;

    function EnsureObject : IJsonObjectValue;
    function EnsureArray : IJsonArrayValue;
    function AutoCreateObject(const APath : string) : IJsonObjectValue;

    function AttachKey(const AKey : string; const ANewValue : IJsonValue) : TJsonValue;
    function AttachIndex(const ANewValue : IJsonValue) : TJsonValue;
    function DescendKey(const AKey : string; const ANewValue : IJsonValue) : TJsonValue;
    function DescendIndex(const ANewValue : IJsonValue) : TJsonValue;

    class function MakeNull : TJsonValue; static;
    class function MakeAt(const ADocument : IJsonDocument; const AValue : IJsonValue; const APath : string; const ACompiler : IJsonPathCompiler) : TJsonValue; static; inline;
    class function Resolve(const ADocument : IJsonDocument; const APath : string; const ACompiler : IJsonPathCompiler) : TJsonValue; static;
    class function RebuildAt(const ASrc : IJsonValue; const APath : string) : IJsonValue; static;
    class function WrapPrimitive(const AValue : IJsonValue) : TJsonValue; static; inline;
  public
    class function Create(const ADocument : IJsonDocument; const AValue : IJsonValue; const APath : string; const ACompiler : IJsonPathCompiler) : TJsonValue; static;

    property Items[const AKey : string] : TJsonValue read GetItemByKey write SetItemByKey; default;
    property Items[const AIndex : Integer] : TJsonValue read GetItemByIndex; default;

    function Path(const APath : string) : TJsonValue;
    function CompilePath(const APath : string) : IJsonCompiledPath;
    function Get(const ACompiledPath : IJsonCompiledPath) : TJsonValue;

    { Fluent builder - object context (current node must be / become an object) }
    function Add(const AKey : string; const AValue : string) : TJsonValue; overload;
    function Add(const AKey : string; const AValue : Integer) : TJsonValue; overload;
    function Add(const AKey : string; const AValue : Int64) : TJsonValue; overload;
    function Add(const AKey : string; const AValue : Double) : TJsonValue; overload;
    function Add(const AKey : string; const AValue : Boolean) : TJsonValue; overload;

    function AddObj(const AKey : string) : TJsonValue; overload;
    function AddArray(const AKey : string) : TJsonValue; overload;

    { Fluent builder - array context (current node must be an array) }
    function Add(const AValue : string) : TJsonValue; overload;
    function Add(const AValue : Integer) : TJsonValue; overload;
    function Add(const AValue : Int64) : TJsonValue; overload;
    function Add(const AValue : Double) : TJsonValue; overload;
    function Add(const AValue : Boolean) : TJsonValue; overload;

    function AddObj : TJsonValue; overload;
    function AddArray : TJsonValue; overload;

    { Navigate back to the parent context; on root, returns Self (idempotent). }
    function EndObj : TJsonValue;
    function EndArray : TJsonValue;

    { Read access }
    function AsString(const ADefault : string = '') : string;
    function AsInteger(const ADefault : Integer = 0) : Integer;
    function AsInt64(const ADefault : Int64 = 0) : Int64;
    function AsFloat(const ADefault : Double = 0) : Double;
    function AsCurrency(const ADefault : Currency = 0) : Currency;
    function AsBoolean(const ADefault : Boolean = False) : Boolean;

    function IsNull : Boolean;
    function IsObject : Boolean;
    function IsArray : Boolean;
    function IsString : Boolean;
    function IsNumber : Boolean;
    function IsBoolean : Boolean;

    function ToJson : string;
    function ToPrettyJson : string;

    function CurrentPath : string;

    { TJsonValue → primitive }
    class operator Implicit(const AValue : TJsonValue) : string;
    class operator Implicit(const AValue : TJsonValue) : Integer;
    class operator Implicit(const AValue : TJsonValue) : Int64;
    class operator Implicit(const AValue : TJsonValue) : Double;
    class operator Implicit(const AValue : TJsonValue) : Currency;
    class operator Implicit(const AValue : TJsonValue) : Boolean;

    { Primitive → TJsonValue (RHS of bracket setter: Json['k'] := 'value') }
    class operator Implicit(const AValue : string) : TJsonValue;
    class operator Implicit(const AValue : Integer) : TJsonValue;
    class operator Implicit(const AValue : Int64) : TJsonValue;
    class operator Implicit(const AValue : Double) : TJsonValue;
    class operator Implicit(const AValue : Extended) : TJsonValue;
    class operator Implicit(const AValue : Currency) : TJsonValue;
    class operator Implicit(const AValue : Boolean) : TJsonValue;
  end;

  { Alias without duplicated Unit.Type visual pattern in aggregators }
  TJsonValueWrapper = TJsonValue;

implementation

uses
  System.SysUtils,
  Json4D.Core.Types,
  Json4D.Core.Paths,
  Json4D.Core.Exceptions,
  Json4D.Infrastructure.SystemJson.JsonNullValue,
  Json4D.Infrastructure.SystemJson.JsonBooleanValue,
  Json4D.Infrastructure.SystemJson.JsonStringValue,
  Json4D.Infrastructure.SystemJson.JsonNumberValue,
  Json4D.Infrastructure.SystemJson.JsonObjectValue,
  Json4D.Infrastructure.SystemJson.JsonArrayValue;

{ class factories }

class function TJsonValue.MakeNull : TJsonValue;
begin
  Result := default (TJsonValue);
end;

class function TJsonValue.MakeAt(const ADocument : IJsonDocument; const AValue : IJsonValue; const APath : string; const ACompiler : IJsonPathCompiler) : TJsonValue;
begin
  Result.FDocument := ADocument;
  Result.FValue    := AValue;
  Result.FPath     := APath;
  Result.FCompiler := ACompiler;
end;

class function TJsonValue.Resolve(const ADocument : IJsonDocument; const APath : string; const ACompiler : IJsonPathCompiler) : TJsonValue;
var
  FoundValue : IJsonValue;
begin
  if (ADocument = nil) or not ADocument.TryFindPath(APath, FoundValue) then
    FoundValue := nil;
  Result       := MakeAt(ADocument, FoundValue, APath, ACompiler);
end;

class function TJsonValue.Create(const ADocument : IJsonDocument; const AValue : IJsonValue; const APath : string; const ACompiler : IJsonPathCompiler) : TJsonValue;
begin
  Result := MakeAt(ADocument, AValue, APath, ACompiler);
end;

class function TJsonValue.RebuildAt(const ASrc : IJsonValue; const APath : string) : IJsonValue;
begin
  if ASrc = nil then
    Exit(TJsonNullValue.Create(APath));

  case ASrc.Kind of
  TJsonValueKind.jvkNull :
  Result := TJsonNullValue.Create(APath);
  TJsonValueKind.jvkBoolean :
  Result := TJsonBooleanValue.Create(ASrc.AsBoolean, APath);
  TJsonValueKind.jvkString :
  Result := TJsonStringValue.Create(ASrc.AsString, APath);
  TJsonValueKind.jvkNumber :
  Result := TJsonNumberValue.Create(ASrc.AsFloat, ASrc.AsString, APath);
else
raise EJson4DInvalidTypeException.CreateFmt('Cannot assign compound value via bracket setter at path "%s"; use AddObj/AddArray instead', [APath]);
  end;
end;

class function TJsonValue.WrapPrimitive(const AValue : IJsonValue) : TJsonValue;
begin
  Result        := default (TJsonValue);
  Result.FValue := AValue;
end;

{ navigation }

function TJsonValue.IsValueNull : Boolean;
begin
  Result := (FValue = nil) or FValue.IsNull;
end;

function TJsonValue.GetItemByKey(const AKey : string) : TJsonValue;
begin
  Result := Resolve(FDocument, TJsonPath.Compose(FPath, AKey), FCompiler);
end;

function TJsonValue.GetItemByIndex(const AIndex : Integer) : TJsonValue;
begin
  Result := Resolve(FDocument, TJsonPath.ComposeIndex(FPath, AIndex), FCompiler);
end;

function TJsonValue.Path(const APath : string) : TJsonValue;
begin
  Result := Resolve(FDocument, APath, FCompiler);
end;

function TJsonValue.CompilePath(const APath : string) : IJsonCompiledPath;
begin
  if FCompiler = nil then
    raise EInvalidOpException.Create('PathCompiler not available on this TJsonValue');
  Result := FCompiler.Compile(APath);
end;

function TJsonValue.Get(const ACompiledPath : IJsonCompiledPath) : TJsonValue;
begin
  if ACompiledPath = nil then
    Exit(MakeNull);
  Result := Path(ACompiledPath.Text);
end;

{ mutation core }

function TJsonValue.EnsureObject : IJsonObjectValue;
begin
  if Supports(FValue, IJsonObjectValue, Result) then
    Exit;

  if (FValue <> nil) and not FValue.IsNull then
    raise EJson4DInvalidTypeException.CreateFmt('Cannot add named entries: path "%s" is not an object', [FPath]);

  if FDocument = nil then
    raise EJson4DPathException.Create('Cannot mutate TJsonValue without a document context');

  Result := AutoCreateObject(FPath);
end;

function TJsonValue.EnsureArray : IJsonArrayValue;
begin
  if not Supports(FValue, IJsonArrayValue, Result) then
    raise EJson4DInvalidTypeException.CreateFmt('Cannot append items: path "%s" is not an array', [FPath]);
end;

function TJsonValue.AutoCreateObject(const APath : string) : IJsonObjectValue;
var
  Existing  : IJsonValue;
  ParentObj : IJsonObjectValue;
  NewObj    : TJsonObjectValue;
  Key       : string;
begin
  if APath = '' then
  begin
    if not Supports(FDocument.Root, IJsonObjectValue, Result) then
      raise EJson4DInvalidTypeException.Create('Root is not an object');
    Exit;
  end;

  if FDocument.TryFindPath(APath, Existing) and Supports(Existing, IJsonObjectValue, Result) then
    Exit;

  if TJsonPath.HasIndex(APath) then
    raise EJson4DPathException.CreateFmt('Cannot auto-create path "%s": array indices require the fluent builder (AddArray/AddObj)', [APath]);

  ParentObj := AutoCreateObject(TJsonPath.Parent(APath));
  Key       := TJsonPath.LastKey(APath);
  NewObj    := TJsonObjectValue.Create(APath);

  ParentObj.SetValue(Key, NewObj);
  FDocument.SetPath(APath, NewObj);
  Result := NewObj;
end;

function TJsonValue.AttachKey(const AKey : string; const ANewValue : IJsonValue) : TJsonValue;
var
  Obj     : IJsonObjectValue;
  NewPath : string;
begin
  Obj     := EnsureObject;
  NewPath := TJsonPath.Compose(FPath, AKey);
  Obj.SetValue(AKey, ANewValue);
  FDocument.SetPath(NewPath, ANewValue);
  Result := Self;
end;

function TJsonValue.AttachIndex(const ANewValue : IJsonValue) : TJsonValue;
var
  Arr     : IJsonArrayValue;
  NewPath : string;
begin
  Arr     := EnsureArray;
  NewPath := TJsonPath.ComposeIndex(FPath, Arr.Count);
  Arr.Add(ANewValue);
  FDocument.SetPath(NewPath, ANewValue);
  Result := Self;
end;

function TJsonValue.DescendKey(const AKey : string; const ANewValue : IJsonValue) : TJsonValue;
var
  Obj     : IJsonObjectValue;
  NewPath : string;
begin
  Obj     := EnsureObject;
  NewPath := TJsonPath.Compose(FPath, AKey);
  Obj.SetValue(AKey, ANewValue);
  FDocument.SetPath(NewPath, ANewValue);
  Result := MakeAt(FDocument, ANewValue, NewPath, FCompiler);
end;

function TJsonValue.DescendIndex(const ANewValue : IJsonValue) : TJsonValue;
var
  Arr     : IJsonArrayValue;
  NewPath : string;
begin
  Arr     := EnsureArray;
  NewPath := TJsonPath.ComposeIndex(FPath, Arr.Count);
  Arr.Add(ANewValue);
  FDocument.SetPath(NewPath, ANewValue);
  Result := MakeAt(FDocument, ANewValue, NewPath, FCompiler);
end;

{ setter }

procedure TJsonValue.SetItemByKey(const AKey : string; const AValue : TJsonValue);
var
  Obj      : IJsonObjectValue;
  NewPath  : string;
  NewValue : IJsonValue;
begin
  Obj      := EnsureObject;
  NewPath  := TJsonPath.Compose(FPath, AKey);
  NewValue := RebuildAt(AValue.FValue, NewPath);
  Obj.SetValue(AKey, NewValue);
  FDocument.SetPath(NewPath, NewValue);
end;

{ fluent builder - object context }

function TJsonValue.Add(const AKey : string; const AValue : string) : TJsonValue;
begin
  Result := AttachKey(AKey, TJsonStringValue.Create(AValue, TJsonPath.Compose(FPath, AKey)));
end;

function TJsonValue.Add(const AKey : string; const AValue : Integer) : TJsonValue;
begin
  Result := AttachKey(AKey, TJsonNumberValue.Create(AValue, IntToStr(AValue), TJsonPath.Compose(FPath, AKey)));
end;

function TJsonValue.Add(const AKey : string; const AValue : Int64) : TJsonValue;
begin
  Result := AttachKey(AKey, TJsonNumberValue.Create(AValue, IntToStr(AValue), TJsonPath.Compose(FPath, AKey)));
end;

function TJsonValue.Add(const AKey : string; const AValue : Double) : TJsonValue;
begin
  Result := AttachKey(AKey, TJsonNumberValue.Create(AValue, FloatToStr(AValue), TJsonPath.Compose(FPath, AKey)));
end;

function TJsonValue.Add(const AKey : string; const AValue : Boolean) : TJsonValue;
begin
  Result := AttachKey(AKey, TJsonBooleanValue.Create(AValue, TJsonPath.Compose(FPath, AKey)));
end;

function TJsonValue.AddObj(const AKey : string) : TJsonValue;
begin
  Result := DescendKey(AKey, TJsonObjectValue.Create(TJsonPath.Compose(FPath, AKey)));
end;

function TJsonValue.AddArray(const AKey : string) : TJsonValue;
begin
  Result := DescendKey(AKey, TJsonArrayValue.Create(TJsonPath.Compose(FPath, AKey)));
end;

{ fluent builder - array context }

function TJsonValue.Add(const AValue : string) : TJsonValue;
begin
  Result := AttachIndex(TJsonStringValue.Create(AValue, TJsonPath.ComposeIndex(FPath, EnsureArray.Count)));
end;

function TJsonValue.Add(const AValue : Integer) : TJsonValue;
begin
  Result := AttachIndex(TJsonNumberValue.Create(AValue, IntToStr(AValue), TJsonPath.ComposeIndex(FPath, EnsureArray.Count)));
end;

function TJsonValue.Add(const AValue : Int64) : TJsonValue;
begin
  Result := AttachIndex(TJsonNumberValue.Create(AValue, IntToStr(AValue), TJsonPath.ComposeIndex(FPath, EnsureArray.Count)));
end;

function TJsonValue.Add(const AValue : Double) : TJsonValue;
begin
  Result := AttachIndex(TJsonNumberValue.Create(AValue, FloatToStr(AValue), TJsonPath.ComposeIndex(FPath, EnsureArray.Count)));
end;

function TJsonValue.Add(const AValue : Boolean) : TJsonValue;
begin
  Result := AttachIndex(TJsonBooleanValue.Create(AValue, TJsonPath.ComposeIndex(FPath, EnsureArray.Count)));
end;

function TJsonValue.AddObj : TJsonValue;
begin
  Result := DescendIndex(TJsonObjectValue.Create(TJsonPath.ComposeIndex(FPath, EnsureArray.Count)));
end;

function TJsonValue.AddArray : TJsonValue;
begin
  Result := DescendIndex(TJsonArrayValue.Create(TJsonPath.ComposeIndex(FPath, EnsureArray.Count)));
end;

{ navigate back }

function TJsonValue.EndObj : TJsonValue;
var
  ParentPath : string;
  ParentVal  : IJsonValue;
begin
  if FDocument = nil then
    Exit(Self);

  if FPath = '' then
    Exit(Self);

  ParentPath := TJsonPath.Parent(FPath);
  if (ParentPath = '') then
    Result := MakeAt(FDocument, FDocument.Root, '', FCompiler)
  else if FDocument.TryFindPath(ParentPath, ParentVal) then
    Result := MakeAt(FDocument, ParentVal, ParentPath, FCompiler)
  else
    raise EJson4DPathException.CreateFmt('Parent path "%s" not found', [ParentPath]);
end;

function TJsonValue.EndArray : TJsonValue;
begin
  Result := EndObj;
end;

{ read access }

function TJsonValue.AsString(const ADefault : string) : string;
begin
  if FValue = nil then
    Exit(ADefault);
  Result := FValue.AsString(ADefault);
end;

function TJsonValue.AsInteger(const ADefault : Integer) : Integer;
begin
  if FValue = nil then
    Exit(ADefault);
  Result := FValue.AsInteger(ADefault);
end;

function TJsonValue.AsInt64(const ADefault : Int64) : Int64;
begin
  if FValue = nil then
    Exit(ADefault);
  Result := FValue.AsInt64(ADefault);
end;

function TJsonValue.AsFloat(const ADefault : Double) : Double;
begin
  if FValue = nil then
    Exit(ADefault);
  Result := FValue.AsFloat(ADefault);
end;

function TJsonValue.AsCurrency(const ADefault : Currency) : Currency;
begin
  if FValue = nil then
    Exit(ADefault);
  Result := FValue.AsCurrency(ADefault);
end;

function TJsonValue.AsBoolean(const ADefault : Boolean) : Boolean;
begin
  if FValue = nil then
    Exit(ADefault);
  Result := FValue.AsBoolean(ADefault);
end;

function TJsonValue.IsNull : Boolean;
begin
  Result := IsValueNull;
end;

function TJsonValue.IsObject : Boolean;
begin
  Result := (FValue <> nil) and FValue.IsObject;
end;

function TJsonValue.IsArray : Boolean;
begin
  Result := (FValue <> nil) and FValue.IsArray;
end;

function TJsonValue.IsString : Boolean;
begin
  Result := (FValue <> nil) and FValue.IsString;
end;

function TJsonValue.IsNumber : Boolean;
begin
  Result := (FValue <> nil) and FValue.IsNumber;
end;

function TJsonValue.IsBoolean : Boolean;
begin
  Result := (FValue <> nil) and FValue.IsBoolean;
end;

function TJsonValue.ToJson : string;
begin
  if FValue = nil then
    Exit('null');
  Result := FValue.ToJson;
end;

function TJsonValue.ToPrettyJson : string;
begin
  if FValue = nil then
    Exit('null');
  Result := FValue.ToPrettyJson;
end;

function TJsonValue.CurrentPath : string;
begin
  Result := FPath;
end;

{ operators - TJsonValue → primitive }

class operator TJsonValue.Implicit(const AValue : TJsonValue) : string;
begin
  Result := AValue.AsString('');
end;

class operator TJsonValue.Implicit(const AValue : TJsonValue) : Integer;
begin
  Result := AValue.AsInteger(0);
end;

class operator TJsonValue.Implicit(const AValue : TJsonValue) : Int64;
begin
  Result := AValue.AsInt64(0);
end;

class operator TJsonValue.Implicit(const AValue : TJsonValue) : Double;
begin
  Result := AValue.AsFloat(0);
end;

class operator TJsonValue.Implicit(const AValue : TJsonValue) : Currency;
begin
  Result := AValue.AsCurrency(0);
end;

class operator TJsonValue.Implicit(const AValue : TJsonValue) : Boolean;
begin
  Result := AValue.AsBoolean(False);
end;

{ operators - primitive → TJsonValue (RHS of bracket setter) }

class operator TJsonValue.Implicit(const AValue : string) : TJsonValue;
begin
  Result := WrapPrimitive(TJsonStringValue.Create(AValue, ''));
end;

class operator TJsonValue.Implicit(const AValue : Integer) : TJsonValue;
begin
  Result := WrapPrimitive(TJsonNumberValue.Create(AValue, IntToStr(AValue), ''));
end;

class operator TJsonValue.Implicit(const AValue : Int64) : TJsonValue;
begin
  Result := WrapPrimitive(TJsonNumberValue.Create(AValue, IntToStr(AValue), ''));
end;

class operator TJsonValue.Implicit(const AValue : Double) : TJsonValue;
begin
  Result := WrapPrimitive(TJsonNumberValue.Create(AValue, FloatToStr(AValue), ''));
end;

class operator TJsonValue.Implicit(const AValue : Extended) : TJsonValue;
begin
  Result := WrapPrimitive(TJsonNumberValue.Create(AValue, FloatToStr(AValue), ''));
end;

class operator TJsonValue.Implicit(const AValue : Currency) : TJsonValue;
begin
  Result := WrapPrimitive(TJsonNumberValue.Create(AValue, CurrToStr(AValue), ''));
end;

class operator TJsonValue.Implicit(const AValue : Boolean) : TJsonValue;
begin
  Result := WrapPrimitive(TJsonBooleanValue.Create(AValue, ''));
end;

end.
