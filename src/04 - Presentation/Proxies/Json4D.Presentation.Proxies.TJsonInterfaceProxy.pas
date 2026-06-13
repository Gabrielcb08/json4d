unit Json4D.Presentation.Proxies.TJsonInterfaceProxy;

interface

uses
  System.Rtti,
  System.TypInfo,
  Json4D.Contracts.IJsonValue,
  Json4D.Contracts.IJsonDocument,
  Json4D.Contracts.IJsonPathCompiler;

type
  IJsonInterfaceProxyInternals = interface
    ['{8F9A1B2C-3D4E-5F60-7180-92A3B4C5D6E7}']
    function GetDocument : IJsonDocument;
    function GetBasePath : string;
    property Document : IJsonDocument read GetDocument;
    property BasePath : string read GetBasePath;
  end;

  TJsonInterfaceProxy = class
  public
    class function CreateProxy<T : IInvokable>(const ADocument : IJsonDocument; const ABasePath : string; const ACompiler : IJsonPathCompiler) : T; static;
    class function CreateProxyDynamic(const ATypeInfo : PTypeInfo; const ADocument : IJsonDocument; const ABasePath : string; const ACompiler : IJsonPathCompiler) : IInterface; static;
  end;

implementation

uses
  System.SysUtils,
  System.DateUtils,
  Json4D.Core.Exceptions,
  Json4D.Core.Paths,
  Json4D.Presentation.Serialization.RttiHelper,
  Json4D.Contracts.IJsonObjectValue,
  Json4D.Contracts.IJsonArrayValue,
  Json4D.Infrastructure.SystemJson.JsonStringValue,
  Json4D.Infrastructure.SystemJson.JsonNumberValue,
  Json4D.Infrastructure.SystemJson.JsonBooleanValue;

type
  TJson4DVirtualProxy = class(TVirtualInterface, IJsonInterfaceProxyInternals)
  private
    FDocument : IJsonDocument;
    FBasePath : string;
    FCompiler : IJsonPathCompiler;

    procedure HandleInvoke(AMethod : TRttiMethod; const AArgs : TArray<TValue>; out AResult : TValue);

    procedure HandleSetter(const AMethod : TRttiMethod; const AFullPath : string; const AInputValue : TValue);
    function  HandleGetter(const AMethod : TRttiMethod; const AFullPath : string) : TValue;

    function ResolveScalar(const AReturnType : TRttiType; const APath : string; const AHasFormat : Boolean; const AFormat : string; const AHasDefault : Boolean; const ADefaultStr : string) : TValue;
    function ResolveInterface(const AReturnType : TRttiType; const APath : string) : TValue;
    function ResolveDynArray(const AReturnType : TRttiDynamicArrayType; const APath : string) : TValue;
    function ResolveElement(const AElementType : TRttiType; const APath : string) : TValue;

    function ParseDateTime(const AText : string; const AHasFormat : Boolean; const AFormat : string) : TDateTime;
    function BuildScalarJson(const AParamType : TRttiType; const APath : string; const AInputValue : TValue; const AHasFormat : Boolean; const AFormat : string) : IJsonValue;
    procedure WriteParent(const APath : string; const ANewValue : IJsonValue; const AKey : string);

    function DefaultTValue(const AReturnType : TRttiType) : TValue;

    { IJsonInterfaceProxyInternals }
    function GetDocument : IJsonDocument;
    function GetBasePath : string;
  public
    constructor Create(const ATypeInfo : PTypeInfo; const ADocument : IJsonDocument; const ABasePath : string; const ACompiler : IJsonPathCompiler);
  end;

const
  DefaultDateTimeFormat = 'yyyy-mm-dd"T"hh:nn:ss.zzz';

{ TJsonInterfaceProxy }

class function TJsonInterfaceProxy.CreateProxyDynamic(const ATypeInfo : PTypeInfo; const ADocument : IJsonDocument; const ABasePath : string; const ACompiler : IJsonPathCompiler) : IInterface;
var
  Proxy    : TJson4DVirtualProxy;
  TypeData : PTypeData;
begin
  if (ATypeInfo = nil) or (ATypeInfo.Kind <> tkInterface) then
    raise EJson4DInterfaceProxyException.Create('CreateProxyDynamic requires a non-nil interface TypeInfo');

  TypeData := GetTypeData(ATypeInfo);
  if not (ifHasGuid in TypeData.IntfFlags) then
    raise EJson4DInterfaceProxyException.CreateFmt('Interface "%s" has no GUID; declare a [''{...}''] block or inherit from IInvokable', [string(ATypeInfo.Name)]);

  Proxy := TJson4DVirtualProxy.Create(ATypeInfo, ADocument, ABasePath, ACompiler);

  if Proxy.QueryInterface(TypeData.Guid, Result) <> S_OK then
  begin
    Proxy.Free;
    raise EJson4DInterfaceProxyException.CreateFmt('Could not obtain interface "%s" from proxy', [string(ATypeInfo.Name)]);
  end;
end;

class function TJsonInterfaceProxy.CreateProxy<T>(const ADocument : IJsonDocument; const ABasePath : string; const ACompiler : IJsonPathCompiler) : T;
var
  Untyped : IInterface;
  TI      : PTypeInfo;
  TID     : TGUID;
begin
  TI      := TypeInfo(T);
  Untyped := CreateProxyDynamic(TI, ADocument, ABasePath, ACompiler);
  TID     := GetTypeData(TI).Guid;
  if not Supports(Untyped, TID, Result) then
    raise EJson4DInterfaceProxyException.CreateFmt('Proxy does not support GUID for type "%s"', [string(TI.Name)]);
end;

{ TJson4DVirtualProxy }

constructor TJson4DVirtualProxy.Create(const ATypeInfo : PTypeInfo; const ADocument : IJsonDocument; const ABasePath : string; const ACompiler : IJsonPathCompiler);
begin
  inherited Create(ATypeInfo);
  FDocument := ADocument;
  FBasePath := ABasePath;
  FCompiler := ACompiler;
  OnInvoke  := HandleInvoke;
end;

function TJson4DVirtualProxy.GetDocument : IJsonDocument;
begin
  Result := FDocument;
end;

function TJson4DVirtualProxy.GetBasePath : string;
begin
  Result := FBasePath;
end;

procedure TJson4DVirtualProxy.HandleInvoke(AMethod : TRttiMethod; const AArgs : TArray<TValue>; out AResult : TValue);
var
  Key      : string;
  FullPath : string;
begin
  if TJsonRttiAttributes.IsIgnored(AMethod) then
  begin
    if Assigned(AMethod.ReturnType) then
      AResult := DefaultTValue(AMethod.ReturnType);
    Exit;
  end;

  Key      := TJsonRttiAttributes.ResolveKey(AMethod);
  FullPath := TJsonPath.Compose(FBasePath, Key);

  if TJsonRttiAttributes.IsSetter(AMethod) then
  begin
    HandleSetter(AMethod, FullPath, AArgs[1]);
    Exit;
  end;

  AResult := HandleGetter(AMethod, FullPath);
end;

function TJson4DVirtualProxy.HandleGetter(const AMethod : TRttiMethod; const AFullPath : string) : TValue;
var
  RetType    : TRttiType;
  HasFormat  : Boolean;
  Format     : string;
  HasDefault : Boolean;
  DefaultStr : string;
begin
  RetType := AMethod.ReturnType;
  if RetType = nil then
    raise EJson4DInterfaceProxyException.CreateFmt('Method "%s" has no return type and is not a recognized setter', [AMethod.Name]);

  if Length(AMethod.GetParameters) > 0 then
    raise EJson4DInterfaceProxyException.CreateFmt('Method "%s" with parameters is not supported as a getter', [AMethod.Name]);

  if TJsonRttiAttributes.IsRequired(AMethod) and not FDocument.ContainsPath(AFullPath) then
    raise EJson4DRequiredFieldException.CreateFmt('Required field "%s" is missing from JSON', [AFullPath]);

  HasFormat  := TJsonRttiAttributes.TryGetFormat(AMethod, Format);
  HasDefault := TJsonRttiAttributes.TryGetDefault(AMethod, DefaultStr);

  case RetType.TypeKind of
    tkInterface :
      Result := ResolveInterface(RetType, AFullPath);

    tkDynArray :
      Result := ResolveDynArray(TRttiDynamicArrayType(RetType), AFullPath);
  else
    Result := ResolveScalar(RetType, AFullPath, HasFormat, Format, HasDefault, DefaultStr);
  end;
end;

function TJson4DVirtualProxy.ResolveScalar(const AReturnType : TRttiType; const APath : string; const AHasFormat : Boolean; const AFormat : string; const AHasDefault : Boolean; const ADefaultStr : string) : TValue;
var
  Value : IJsonValue;
  Found : Boolean;
begin
  Found := FDocument.TryFindPath(APath, Value) and (Value <> nil) and not Value.IsNull;

  case AReturnType.TypeKind of
    tkUString, tkLString, tkString, tkWString :
      begin
        if Found then
          Result := TValue.From<string>(Value.AsString)
        else if AHasDefault then
          Result := TValue.From<string>(ADefaultStr)
        else
          Result := TValue.From<string>('');
      end;

    tkInteger :
      begin
        if Found then
          Result := TValue.From<Integer>(Value.AsInteger)
        else if AHasDefault then
          Result := TValue.From<Integer>(StrToIntDef(ADefaultStr, 0))
        else
          Result := TValue.From<Integer>(0);
      end;

    tkInt64 :
      begin
        if Found then
          Result := TValue.From<Int64>(Value.AsInt64)
        else if AHasDefault then
          Result := TValue.From<Int64>(StrToInt64Def(ADefaultStr, 0))
        else
          Result := TValue.From<Int64>(0);
      end;

    tkFloat :
      begin
        if AReturnType.Handle = TypeInfo(Currency) then
        begin
          if Found then
            Result := TValue.From<Currency>(Value.AsCurrency)
          else if AHasDefault then
            Result := TValue.From<Currency>(StrToCurrDef(ADefaultStr, 0))
          else
            Result := TValue.From<Currency>(0);
        end
        else if (AReturnType.Handle = TypeInfo(TDateTime)) or
                (AReturnType.Handle = TypeInfo(TDate)) or
                (AReturnType.Handle = TypeInfo(TTime)) then
        begin
          if Found then
            Result := TValue.From<TDateTime>(ParseDateTime(Value.AsString, AHasFormat, AFormat))
          else if AHasDefault then
            Result := TValue.From<TDateTime>(ParseDateTime(ADefaultStr, AHasFormat, AFormat))
          else
            Result := TValue.From<TDateTime>(0);
        end
        else
        begin
          if Found then
            Result := TValue.From<Double>(Value.AsFloat)
          else if AHasDefault then
            Result := TValue.From<Double>(StrToFloatDef(ADefaultStr, 0))
          else
            Result := TValue.From<Double>(0);
        end;
      end;

    tkEnumeration :
      begin
        if AReturnType.Handle = TypeInfo(Boolean) then
        begin
          if Found then
            Result := TValue.From<Boolean>(Value.AsBoolean)
          else if AHasDefault then
            Result := TValue.From<Boolean>(SameText(ADefaultStr, 'true'))
          else
            Result := TValue.From<Boolean>(False);
        end
        else
          raise EJson4DInterfaceProxyException.CreateFmt('Unsupported enumeration return type at path "%s"', [APath]);
      end;
  else
    raise EJson4DInterfaceProxyException.CreateFmt('Unsupported return type kind for path "%s"', [APath]);
  end;
end;

function TJson4DVirtualProxy.ResolveInterface(const AReturnType : TRttiType; const APath : string) : TValue;
var
  SubProxy : IInterface;
begin
  SubProxy := TJsonInterfaceProxy.CreateProxyDynamic(AReturnType.Handle, FDocument, APath, FCompiler);
  TValue.Make(@SubProxy, AReturnType.Handle, Result);
end;

function TJson4DVirtualProxy.ResolveDynArray(const AReturnType : TRttiDynamicArrayType; const APath : string) : TValue;
var
  Value    : IJsonValue;
  ArrIntf  : IJsonArrayValue;
  Count, I : Integer;
  Elements : TArray<TValue>;
  ElemType : TRttiType;
  ElemPath : string;
begin
  ElemType := AReturnType.ElementType;
  if ElemType = nil then
    raise EJson4DInterfaceProxyException.CreateFmt('Cannot resolve element type for array at path "%s"', [APath]);

  if (not FDocument.TryFindPath(APath, Value)) or (Value = nil) or Value.IsNull or
     (not Supports(Value, IJsonArrayValue, ArrIntf)) then
  begin
    Result := TValue.FromArray(AReturnType.Handle, []);
    Exit;
  end;

  Count := ArrIntf.Count;
  SetLength(Elements, Count);

  for I := 0 to Count - 1 do
  begin
    ElemPath    := TJsonPath.ComposeIndex(APath, I);
    Elements[I] := ResolveElement(ElemType, ElemPath);
  end;

  Result := TValue.FromArray(AReturnType.Handle, Elements);
end;

function TJson4DVirtualProxy.ResolveElement(const AElementType : TRttiType; const APath : string) : TValue;
begin
  case AElementType.TypeKind of
    tkInterface :
      Result := ResolveInterface(AElementType, APath);
    tkDynArray :
      Result := ResolveDynArray(TRttiDynamicArrayType(AElementType), APath);
  else
    Result := ResolveScalar(AElementType, APath, False, '', False, '');
  end;
end;

function TJson4DVirtualProxy.ParseDateTime(const AText : string; const AHasFormat : Boolean; const AFormat : string) : TDateTime;
var
  FS  : TFormatSettings;
  I   : Integer;
  Sep : Char;
begin
  if AText = '' then
    Exit(0);

  if not AHasFormat then
  begin
    if TryISO8601ToDate(AText, Result, False) then
      Exit;
    if TryStrToDateTime(AText, Result) then
      Exit;
    Exit(0);
  end;

  FS  := TFormatSettings.Create;
  Sep := #0;
  for I := 1 to Length(AFormat) do
    if CharInSet(AFormat[I], ['-', '/', '.']) then
    begin
      Sep := AFormat[I];
      Break;
    end;
  if Sep <> #0 then
    FS.DateSeparator := Sep;

  FS.ShortDateFormat := AFormat;
  FS.LongDateFormat  := AFormat;

  if Pos(':', AFormat) > 0 then
  begin
    FS.LongTimeFormat  := AFormat;
    FS.ShortTimeFormat := AFormat;
    FS.TimeSeparator   := ':';
  end;

  if not TryStrToDateTime(AText, Result, FS) then
    if not TryStrToDate(AText, Result, FS) then
      Result := 0;
end;

procedure TJson4DVirtualProxy.HandleSetter(const AMethod : TRttiMethod; const AFullPath : string; const AInputValue : TValue);
var
  Params    : TArray<TRttiParameter>;
  ParamType : TRttiType;
  HasFormat : Boolean;
  Format    : string;
  NewValue  : IJsonValue;
  Key       : string;
begin
  Params := AMethod.GetParameters;
  if Length(Params) <> 1 then
    raise EJson4DInterfaceProxyException.CreateFmt('Setter "%s" must have exactly one parameter', [AMethod.Name]);

  ParamType := Params[0].ParamType;
  if ParamType = nil then
    raise EJson4DInterfaceProxyException.CreateFmt('Setter "%s" parameter has no type info', [AMethod.Name]);

  HasFormat := TJsonRttiAttributes.TryGetFormat(AMethod, Format);
  NewValue  := BuildScalarJson(ParamType, AFullPath, AInputValue, HasFormat, Format);

  Key := TJsonPath.LastKey(AFullPath);
  WriteParent(AFullPath, NewValue, Key);
  FDocument.SetPath(AFullPath, NewValue);
end;

function TJson4DVirtualProxy.BuildScalarJson(const AParamType : TRttiType; const APath : string; const AInputValue : TValue; const AHasFormat : Boolean; const AFormat : string) : IJsonValue;
var
  AsDouble : Double;
  AsDate   : TDateTime;
  AsCurr   : Currency;
  AsStr    : string;
  AsInt    : Integer;
  AsInt64  : Int64;
  Fmt      : string;
begin
  case AParamType.TypeKind of
    tkUString, tkLString, tkString, tkWString :
      begin
        AsStr  := AInputValue.AsString;
        Result := TJsonStringValue.Create(AsStr, APath);
      end;

    tkInteger :
      begin
        AsInt  := AInputValue.AsInteger;
        Result := TJsonNumberValue.Create(AsInt, IntToStr(AsInt), APath);
      end;

    tkInt64 :
      begin
        AsInt64 := AInputValue.AsInt64;
        Result  := TJsonNumberValue.Create(AsInt64, IntToStr(AsInt64), APath);
      end;

    tkFloat :
      begin
        if AParamType.Handle = TypeInfo(Currency) then
        begin
          AsCurr := AInputValue.AsCurrency;
          Result := TJsonNumberValue.Create(AsCurr, CurrToStr(AsCurr), APath);
        end
        else if (AParamType.Handle = TypeInfo(TDateTime)) or
                (AParamType.Handle = TypeInfo(TDate)) or
                (AParamType.Handle = TypeInfo(TTime)) then
        begin
          AsDate := AInputValue.AsExtended;
          if AHasFormat then
            Fmt := AFormat
          else
            Fmt := DefaultDateTimeFormat;
          Result := TJsonStringValue.Create(FormatDateTime(Fmt, AsDate), APath);
        end
        else
        begin
          AsDouble := AInputValue.AsExtended;
          Result   := TJsonNumberValue.Create(AsDouble, FloatToStr(AsDouble), APath);
        end;
      end;

    tkEnumeration :
      begin
        if AParamType.Handle = TypeInfo(Boolean) then
          Result := TJsonBooleanValue.Create(AInputValue.AsBoolean, APath)
        else
          raise EJson4DInterfaceProxyException.CreateFmt('Setter at "%s": unsupported enumeration type', [APath]);
      end;
  else
    raise EJson4DInterfaceProxyException.CreateFmt('Setter at "%s": unsupported parameter type (interface/array setters require Parse + bracket setter)', [APath]);
  end;
end;

procedure TJson4DVirtualProxy.WriteParent(const APath : string; const ANewValue : IJsonValue; const AKey : string);
var
  ParentPath : string;
  ParentVal  : IJsonValue;
  Obj        : IJsonObjectValue;
begin
  ParentPath := TJsonPath.Parent(APath);

  if ParentPath = '' then
    ParentVal := FDocument.Root
  else if not FDocument.TryFindPath(ParentPath, ParentVal) then
    raise EJson4DPathException.CreateFmt('Cannot write at "%s": parent path "%s" not found', [APath, ParentPath]);

  if not Supports(ParentVal, IJsonObjectValue, Obj) then
    raise EJson4DInvalidTypeException.CreateFmt('Cannot write at "%s": parent is not an object', [APath]);

  Obj.SetValue(AKey, ANewValue);
end;

function TJson4DVirtualProxy.DefaultTValue(const AReturnType : TRttiType) : TValue;
begin
  case AReturnType.TypeKind of
    tkUString, tkLString, tkString, tkWString :
      Result := TValue.From<string>('');
    tkInteger :
      Result := TValue.From<Integer>(0);
    tkInt64 :
      Result := TValue.From<Int64>(0);
    tkFloat :
      Result := TValue.From<Double>(0);
    tkEnumeration :
      if AReturnType.Handle = TypeInfo(Boolean) then
        Result := TValue.From<Boolean>(False)
      else
        TValue.Make(nil, AReturnType.Handle, Result);
    tkInterface :
      TValue.Make(nil, AReturnType.Handle, Result);
    tkDynArray :
      Result := TValue.FromArray(AReturnType.Handle, []);
  else
    TValue.Make(nil, AReturnType.Handle, Result);
  end;
end;

end.
