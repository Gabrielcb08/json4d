unit Json4D.Presentation.Variants.TJsonVariantType;

(*
  Custom Variant type enabling JavaScript/PHP-style dynamic dot-access to JSON.
  Inherits from TInvokeableVariantType which implements IVarInvokeable for
  property/function dispatch:

    var Json: Variant;
    Json := TJson.ParseVariant('{"nome":"Gabriel"}');
    Json.nome := 'joao';                        // SetProperty
    WriteLn(string(Json.nome));                 // GetProperty + CastTo(varUString)
    Json.contatos.telefone := '18981367440';    // chained with auto-creation
    WriteLn(string(Json.tags[0]));              // DoFunction with index

  Cast is required because Json.nome returns Variant, not TJsonValue.
*)

interface

uses
  System.Variants,
  Json4D.Contracts.IJsonDocument,
  Json4D.Contracts.IJsonValue;

type
  PJsonVariantData = ^TJsonVariantData;
  TJsonVariantData = record
    Document : IJsonDocument;
    Path     : string;
  end;

  TJsonVariantType = class(TInvokeableVariantType)
  protected
    { JSON keys are case-sensitive. The default FixupIdent uppercases the
      member identifier (e.g. JsonVar.nome -> 'NOME') before it reaches
      GetProperty/SetProperty/DoFunction, which never matches real JSON keys.
      Override to preserve the identifier exactly as written. }
    function FixupIdent(const AText: string): string; override;

    { The Delphi compiler emits indexed member access (e.g. JsonVar.tags[0]) as a
      parameterized property-get (CPropertyGet with arguments). The base
      TInvokeableVariantType only supports 0-argument gets and raises a dispatch
      error otherwise, so reroute that specific case to DoFunction. }
    procedure DispInvoke(Dest: PVarData; [Ref] const Source: TVarData;
      CallDesc: PCallDesc; Params: Pointer); override;
  public
    procedure Clear(var V: TVarData); override;
    procedure Copy(var Dest: TVarData; const Source: TVarData; const Indirect: Boolean); override;
    procedure CastTo(var Dest: TVarData; const Source: TVarData; const AVT: TVarType); override;

    { IVarInvokeable }
    function GetProperty(var Dest: TVarData; const V: TVarData;
      const Name: string): Boolean; override;
    function SetProperty(const V: TVarData; const Name: string;
      const Value: TVarData): Boolean; override;
    function DoFunction(var Dest: TVarData; const V: TVarData;
      const Name: string; const Arguments: TVarDataArray): Boolean; override;
  end;

function JsonVariant(const ADocument: IJsonDocument; const APath: string = ''): Variant;

var
  JsonVariantType: TJsonVariantType;

implementation

uses
  System.SysUtils,
  System.StrUtils,
  Json4D.Core.Paths,
  Json4D.Contracts.IJsonArrayValue,
  Json4D.Presentation.Wrappers.TJsonValue;

function GetDocumentValue(const ADocument: IJsonDocument; const APath: string): IJsonValue;
begin
  if APath = '' then
    Result := ADocument.Root
  else
    ADocument.TryFindPath(APath, Result);
end;

function VarDataToJsonValue(const V: TVarData): TJsonValue;
begin
  case (V.VType and varTypeMask) of
    varSmallInt : Result := Integer(V.VSmallInt);
    varInteger  : Result := V.VInteger;
    varShortInt : Result := Integer(V.VShortInt);
    varByte     : Result := Integer(V.VByte);
    varWord     : Result := Integer(V.VWord);
    varLongWord : Result := Int64(V.VLongWord);
    varInt64    : Result := V.VInt64;
    varSingle   : Result := Double(V.VSingle);
    varDouble   : Result := V.VDouble;
    varCurrency : Result := V.VCurrency;
    varBoolean  : Result := V.VBoolean;
  else
    Result := VarToStr(PVariant(@V)^);
  end;
end;

function TJsonVariantType.FixupIdent(const AText: string): string;
begin
  Result := AText;
end;

procedure TJsonVariantType.DispInvoke(Dest: PVarData; [Ref] const Source: TVarData;
  CallDesc: PCallDesc; Params: Pointer);
const
  CPropertyGet = $02;
var
  LArgCount : Integer;
  LIdent    : string;
  PIdent    : PByte;
  VarParams : TVarDataArray;
  Strings   : TStringRefList;
begin
  LArgCount := CallDesc^.ArgCount;

  { Indexed read like JsonVar.tags[0] arrives here as CPropertyGet with arguments
    and a destination. Parse it the same way the RTL does, then hand it to
    DoFunction (which composes 'tags[0]'). Everything else goes to the base. }
  if (CallDesc^.CallType = CPropertyGet) and (LArgCount > 0) and (Dest <> nil) then
  begin
    PIdent := @CallDesc^.ArgTypes[LArgCount];
    LIdent := FixupIdent(UTF8ToString(MarshaledAString(PIdent)));
    SetLength(Strings, LArgCount);
    VarParams := GetDispatchInvokeArgs(CallDesc, Params, Strings, True);
    try
      if not DoFunction(Dest^, Source, LIdent, VarParams) then
        RaiseDispError;
    finally
      FinalizeDispatchInvokeArgs(CallDesc, VarParams, True);
    end;
    Exit;
  end;

  inherited DispInvoke(Dest, Source, CallDesc, Params);
end;

procedure TJsonVariantType.Clear(var V: TVarData);
var
  Data: PJsonVariantData;
begin
  V.VType := varEmpty;
  Data    := PJsonVariantData(V.VPointer);
  if Assigned(Data) then
  begin
    Finalize(Data^);
    Dispose(Data);
    V.VPointer := nil;
  end;
end;

procedure TJsonVariantType.Copy(var Dest: TVarData; const Source: TVarData; const Indirect: Boolean);
var
  SrcData, DstData: PJsonVariantData;
begin
  if Indirect and VarDataIsByRef(Source) then
    VarDataCopyNoInd(Dest, Source)
  else
  begin
    VarDataClear(Dest);
    Dest.VType := Source.VType;
    New(DstData);
    Initialize(DstData^);
    SrcData           := PJsonVariantData(Source.VPointer);
    DstData^.Document := SrcData^.Document;
    DstData^.Path     := SrcData^.Path;
    Dest.VPointer     := DstData;
  end;
end;

procedure TJsonVariantType.CastTo(var Dest: TVarData; const Source: TVarData; const AVT: TVarType);
var
  Data  : PJsonVariantData;
  Value : IJsonValue;
  S     : string;
begin
  Data  := PJsonVariantData(Source.VPointer);
  Value := GetDocumentValue(Data^.Document, Data^.Path);

  VarDataClear(Dest);

  case (AVT and varTypeMask) of
    varString, varUString:
      begin
        if Value.IsNull then
          S := ''
        else if Value.IsBoolean then
          S := IfThen(Value.AsBoolean(False), 'true', 'false')
        else if Value.IsObject or Value.IsArray then
          S := Value.ToJson
        else
          S := Value.AsString('');
        Dest.VType    := varUString;
        Dest.VUString := nil;
        string(Dest.VUString) := S;
      end;

    varSmallInt, varInteger, varShortInt, varByte, varWord:
      begin
        Dest.VType    := varInteger;
        Dest.VInteger := Value.AsInteger(0);
      end;

    varLongWord, varInt64:
      begin
        Dest.VType  := varInt64;
        Dest.VInt64 := Value.AsInt64(0);
      end;

    varSingle, varDouble:
      begin
        Dest.VType   := varDouble;
        Dest.VDouble := Value.AsFloat(0);
      end;

    varCurrency:
      begin
        Dest.VType     := varCurrency;
        Dest.VCurrency := Value.AsCurrency(0);
      end;

    varBoolean:
      begin
        Dest.VType    := varBoolean;
        Dest.VBoolean := Value.AsBoolean(False);
      end;

  else
    RaiseCastError;
  end;
end;

function TJsonVariantType.GetProperty(var Dest: TVarData; const V: TVarData;
  const Name: string): Boolean;
var
  SrcData      : PJsonVariantData;
  DstData      : PJsonVariantData;
  Index        : Integer;
  ComposedPath : string;
  PathValue    : IJsonValue;
  ArrayValue   : IJsonArrayValue;
  VArr         : Variant;
  I            : Integer;
begin
  SrcData := PJsonVariantData(V.VPointer);

  { Virtual method properties — CPropertyGet (no parens) routes here only.
    Must be handled before path composition so they don't become real keys. }
  if SameText(Name, 'ToJson') then
  begin
    PathValue := GetDocumentValue(SrcData^.Document, SrcData^.Path);
    VarDataClear(Dest);
    Dest.VType    := varUString;
    Dest.VUString := nil;
    string(Dest.VUString) := PathValue.ToJson;
    Exit(True);
  end;
  if SameText(Name, 'ToPrettyJson') then
  begin
    PathValue := GetDocumentValue(SrcData^.Document, SrcData^.Path);
    VarDataClear(Dest);
    Dest.VType    := varUString;
    Dest.VUString := nil;
    string(Dest.VUString) := PathValue.ToPrettyJson;
    Exit(True);
  end;

  if TryStrToInt(Name, Index) then
    ComposedPath := TJsonPath.ComposeIndex(SrcData^.Path, Index)
  else
    ComposedPath := TJsonPath.Compose(SrcData^.Path, Name);

  { If the path resolves to an existing array, return a real VarArray so that
    a two-step access (tagsVar := v.tags; tagsVar[0]) works via VarArrayGet. }
  PathValue := GetDocumentValue(SrcData^.Document, ComposedPath);
  if Assigned(PathValue) and PathValue.IsArray
    and Supports(PathValue, IJsonArrayValue, ArrayValue)
    and (ArrayValue.Count > 0) then
  begin
    VArr := VarArrayCreate([0, ArrayValue.Count - 1], varVariant);
    for I := 0 to ArrayValue.Count - 1 do
      VArr[I] := JsonVariant(SrcData^.Document, TJsonPath.ComposeIndex(ComposedPath, I));
    VarDataClear(Dest);
    PVariant(@Dest)^ := VArr;
    Exit(True);
  end;

  { Lazy sub-variant (supports chained writes with auto-creation) }
  VarDataClear(Dest);
  Dest.VType := VarType;
  New(DstData);
  Initialize(DstData^);
  DstData^.Document := SrcData^.Document;
  DstData^.Path     := ComposedPath;
  Dest.VPointer     := DstData;
  Result := True;
end;

function TJsonVariantType.SetProperty(const V: TVarData; const Name: string;
  const Value: TVarData): Boolean;
var
  Data   : PJsonVariantData;
  Bridge : TJsonValue;
begin
  Data   := PJsonVariantData(V.VPointer);
  Bridge := TJsonValue.Create(Data^.Document, Data^.Document.FindPath(Data^.Path), Data^.Path, nil);
  Bridge[Name] := VarDataToJsonValue(Value);
  Result := True;
end;

function TJsonVariantType.DoFunction(var Dest: TVarData; const V: TVarData;
  const Name: string; const Arguments: TVarDataArray): Boolean;
var
  Data    : PJsonVariantData;
  DstData : PJsonVariantData;
  Index   : Integer;
  Value   : IJsonValue;
  S       : string;
begin
  Data := PJsonVariantData(V.VPointer);

  { Indexed access composes the named property (if any), then appends the integer
    index to produce a sub-variant at e.g. 'tags[0]'. Reached two ways:
      v.prop[i] → CPropertyGet with args, rerouted here by our DispInvoke;
      v[i]      → CDoMethod, Name='', Args=[i] (rare). }
  if Length(Arguments) = 1 then
  begin
    case (Arguments[0].VType and varTypeMask) of
      varSmallInt, varInteger, varShortInt, varByte, varWord:
        Index := Arguments[0].VInteger;
      varLongWord, varInt64:
        Index := Integer(Arguments[0].VInt64);
    else
      Index := -1;
    end;
    if Index >= 0 then
    begin
      VarDataClear(Dest);
      Dest.VType := VarType;
      New(DstData);
      Initialize(DstData^);
      DstData^.Document := Data^.Document;
      if Name = '' then
        DstData^.Path := TJsonPath.ComposeIndex(Data^.Path, Index)
      else
        DstData^.Path := TJsonPath.ComposeIndex(TJsonPath.Compose(Data^.Path, Name), Index);
      Dest.VPointer := DstData;
      Exit(True);
    end;
  end;

  { Method calls with no arguments — also reachable when called with parens,
    e.g. JsonVar.ToJson() (CDoMethod, LArgCount=0, falls through GetProperty). }
  if SameText(Name, 'ToJson') then
  begin
    Value := GetDocumentValue(Data^.Document, Data^.Path);
    S     := Value.ToJson;
    VarDataClear(Dest);
    Dest.VType    := varUString;
    Dest.VUString := nil;
    string(Dest.VUString) := S;
    Exit(True);
  end;
  if SameText(Name, 'ToPrettyJson') then
  begin
    Value := GetDocumentValue(Data^.Document, Data^.Path);
    S     := Value.ToPrettyJson;
    VarDataClear(Dest);
    Dest.VType    := varUString;
    Dest.VUString := nil;
    string(Dest.VUString) := S;
    Exit(True);
  end;

  Result := inherited DoFunction(Dest, V, Name, Arguments);
end;

function JsonVariant(const ADocument: IJsonDocument; const APath: string): Variant;
var
  Data: PJsonVariantData;
begin
  VarClear(Result);
  New(Data);
  Initialize(Data^);
  Data^.Document            := ADocument;
  Data^.Path                := APath;
  TVarData(Result).VType    := JsonVariantType.VarType;
  TVarData(Result).VPointer := Data;
end;

initialization
  JsonVariantType := TJsonVariantType.Create;

finalization
  FreeAndNil(JsonVariantType);

end.
