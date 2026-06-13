unit Json4D.Presentation.Proxies.TJsonInterfaceSerializer;

interface

uses
  System.TypInfo,
  Json4D.Contracts.IJsonValue;

type
  TJsonInterfaceSerializer = class
  public
    class function Serialize<T : IInvokable>(const AInstance : T) : string; static;
    class function SerializeDynamic(const ATypeInfo : PTypeInfo; const AInstance : IInterface) : string; static;
    class function BuildValueDynamic(const ATypeInfo : PTypeInfo; const AInstance : IInterface; const APath : string) : IJsonValue; static;
  end;

implementation

uses
  System.SysUtils,
  System.Rtti,
  Json4D.Core.Exceptions,
  Json4D.Core.Paths,
  Json4D.Presentation.Serialization.RttiHelper,
  Json4D.Contracts.IJsonObjectValue,
  Json4D.Infrastructure.SystemJson.JsonStringValue,
  Json4D.Infrastructure.SystemJson.JsonNumberValue,
  Json4D.Infrastructure.SystemJson.JsonBooleanValue,
  Json4D.Infrastructure.SystemJson.JsonObjectValue,
  Json4D.Infrastructure.SystemJson.JsonArrayValue,
  Json4D.Presentation.Proxies.TJsonInterfaceProxy;

const
  DefaultDateTimeFormat = 'yyyy-mm-dd"T"hh:nn:ss.zzz';

var
  GRttiContext : TRttiContext;

function FormatDateTimeWith(const AValue : TDateTime; const AHasFormat : Boolean; const AFormat : string) : string;
var
  Fmt : string;
begin
  if AHasFormat then
    Fmt := AFormat
  else
    Fmt := DefaultDateTimeFormat;
  Result := FormatDateTime(Fmt, AValue);
end;

function BuildScalarValue(const AType : TRttiType; const AInputValue : TValue; const APath : string; const AHasFormat : Boolean; const AFormat : string) : IJsonValue;
var
  Dbl     : Double;
  Curr    : Currency;
  Date    : TDateTime;
  Int     : Integer;
  Int64V  : Int64;
  Str     : string;
begin
  case AType.TypeKind of
    tkUString, tkLString, tkString, tkWString :
      begin
        Str    := AInputValue.AsString;
        Result := TJsonStringValue.Create(Str, APath);
      end;

    tkInteger :
      begin
        Int    := AInputValue.AsInteger;
        Result := TJsonNumberValue.Create(Int, IntToStr(Int), APath);
      end;

    tkInt64 :
      begin
        Int64V := AInputValue.AsInt64;
        Result := TJsonNumberValue.Create(Int64V, IntToStr(Int64V), APath);
      end;

    tkFloat :
      begin
        if AType.Handle = TypeInfo(Currency) then
        begin
          Curr   := AInputValue.AsCurrency;
          Result := TJsonNumberValue.Create(Curr, CurrToStr(Curr), APath);
        end
        else if (AType.Handle = TypeInfo(TDateTime)) or
                (AType.Handle = TypeInfo(TDate)) or
                (AType.Handle = TypeInfo(TTime)) then
        begin
          Date   := AInputValue.AsExtended;
          Result := TJsonStringValue.Create(FormatDateTimeWith(Date, AHasFormat, AFormat), APath);
        end
        else
        begin
          Dbl    := AInputValue.AsExtended;
          Result := TJsonNumberValue.Create(Dbl, FloatToStr(Dbl), APath);
        end;
      end;

    tkEnumeration :
      begin
        if AType.Handle = TypeInfo(Boolean) then
          Result := TJsonBooleanValue.Create(AInputValue.AsBoolean, APath)
        else
          raise EJson4DInterfaceProxyException.CreateFmt('Cannot serialize enumeration at path "%s"', [APath]);
      end;
  else
    raise EJson4DInterfaceProxyException.CreateFmt('Cannot serialize type kind at path "%s"', [APath]);
  end;
end;

function BuildValueFromTValue(const AType : TRttiType; const AInputValue : TValue; const APath : string; const AHasFormat : Boolean; const AFormat : string) : IJsonValue;
var
  ArrLen   : Integer;
  I        : Integer;
  ElemVal  : TValue;
  ElemType : TRttiType;
  ArrJson  : TJsonArrayValue;
  ElemPath : string;
  SubIntf  : IInterface;
begin
  case AType.TypeKind of
    tkInterface :
      begin
        SubIntf := AInputValue.AsInterface;
        if SubIntf = nil then
          Exit(TJsonObjectValue.Create(APath));
        Result := TJsonInterfaceSerializer.BuildValueDynamic(AType.Handle, SubIntf, APath);
      end;

    tkDynArray :
      begin
        ElemType := TRttiDynamicArrayType(AType).ElementType;
        ArrJson  := TJsonArrayValue.Create(APath);
        ArrLen   := AInputValue.GetArrayLength;
        for I := 0 to ArrLen - 1 do
        begin
          ElemVal  := AInputValue.GetArrayElement(I);
          ElemPath := TJsonPath.ComposeIndex(APath, I);
          ArrJson.Add(BuildValueFromTValue(ElemType, ElemVal, ElemPath, AHasFormat, AFormat));
        end;
        Result := ArrJson;
      end;
  else
    Result := BuildScalarValue(AType, AInputValue, APath, AHasFormat, AFormat);
  end;
end;

class function TJsonInterfaceSerializer.BuildValueDynamic(const ATypeInfo : PTypeInfo; const AInstance : IInterface; const APath : string) : IJsonValue;
var
  RttiType    : TRttiType;
  IntfType    : TRttiInterfaceType;
  Method      : TRttiMethod;
  Key         : string;
  ChildPath   : string;
  HasFormat   : Boolean;
  Format      : string;
  Obj         : TJsonObjectValue;
  Invoked     : TValue;
  Internals   : IJsonInterfaceProxyInternals;
  Existing    : IJsonValue;
begin
  if (AInstance <> nil) and Supports(AInstance, IJsonInterfaceProxyInternals, Internals) then
  begin
    if Internals.BasePath = '' then
      Exit(Internals.Document.Root);

    Internals.Document.TryFindPath(Internals.BasePath, Existing);
    Exit(Existing);
  end;

  if (ATypeInfo = nil) or (ATypeInfo.Kind <> tkInterface) then
    raise EJson4DInterfaceProxyException.Create('BuildValueDynamic requires an interface TypeInfo');

  RttiType := GRttiContext.GetType(ATypeInfo);
  if not (RttiType is TRttiInterfaceType) then
    raise EJson4DInterfaceProxyException.CreateFmt('TypeInfo "%s" is not an interface type', [string(ATypeInfo.Name)]);

  IntfType := TRttiInterfaceType(RttiType);
  Obj      := TJsonObjectValue.Create(APath);
  try
    for Method in IntfType.GetMethods do
    begin
      if TJsonRttiAttributes.IsIgnored(Method) then
        Continue;

      if (Method.MethodKind = mkProcedure) and (Length(Method.GetParameters) > 0) then
        Continue;

      if Method.ReturnType = nil then
        Continue;

      if Length(Method.GetParameters) > 0 then
        Continue;

      Key       := TJsonRttiAttributes.ResolveKey(Method);
      ChildPath := TJsonPath.Compose(APath, Key);
      HasFormat := TJsonRttiAttributes.TryGetFormat(Method, Format);

      Invoked := Method.Invoke(TValue.From<IInterface>(AInstance), []);

      Obj.SetValue(Key, BuildValueFromTValue(Method.ReturnType, Invoked, ChildPath, HasFormat, Format));
    end;
  except
    Obj.Free;
    raise;
  end;

  Result := Obj;
end;

class function TJsonInterfaceSerializer.SerializeDynamic(const ATypeInfo : PTypeInfo; const AInstance : IInterface) : string;
var
  Internals : IJsonInterfaceProxyInternals;
  RootVal   : IJsonValue;
begin
  if (AInstance <> nil) and Supports(AInstance, IJsonInterfaceProxyInternals, Internals) then
  begin
    if Internals.BasePath = '' then
      Exit(Internals.Document.Root.ToJson);

    if Internals.Document.TryFindPath(Internals.BasePath, RootVal) and (RootVal <> nil) then
      Exit(RootVal.ToJson);

    Exit('null');
  end;

  Result := BuildValueDynamic(ATypeInfo, AInstance, '').ToJson;
end;

class function TJsonInterfaceSerializer.Serialize<T>(const AInstance : T) : string;
var
  V      : TValue;
  AsIntf : IInterface;
begin
  V      := TValue.From<T>(AInstance);
  AsIntf := V.AsInterface;
  Result := SerializeDynamic(TypeInfo(T), AsIntf);
end;

initialization
  GRttiContext := TRttiContext.Create;

finalization
  GRttiContext.Free;

end.
