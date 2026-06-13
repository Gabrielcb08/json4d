unit Json4D.Presentation.Facades.TJson;

interface

uses
  Json4D.Presentation.Wrappers.TJsonValue;

type
  TJson = class
  public
    class function Parse      (const AJson : string) : TJsonValue; static;
    class function ObjectValue                       : TJsonValue; static;
    class function ArrayValue                        : TJsonValue; static;

    class function ParseVariant(const AJson : string) : Variant; static;

    class function Deserialize<T : IInvokable>(const AJson : string)     : T;      static;
    class function Serialize  <T : IInvokable>(const AInstance : T)      : string; static;
  end;

  { Alias without duplicated Unit.Type visual pattern in aggregators }
  TJsonFacade = TJson;

implementation

uses
  Json4D.Contracts.IJsonDocument,
  Json4D.Contracts.IJsonParser,
  Json4D.Contracts.IJsonPathCompiler,
  Json4D.Contracts.IJsonValueFactory,
  Json4D.Infrastructure.SystemJson.JsonValueFactory,
  Json4D.Infrastructure.SystemJson.JsonParser,
  Json4D.Infrastructure.Indexing.JsonPathCompiler,
  Json4D.Presentation.Proxies.TJsonInterfaceProxy,
  Json4D.Presentation.Proxies.TJsonInterfaceSerializer,
  Json4D.Presentation.Variants.TJsonVariantType;

class function TJson.Parse(const AJson : string) : TJsonValue;
var
  Factory  : IJsonValueFactory;
  Parser   : IJsonParser;
  Compiler : IJsonPathCompiler;
  Document : IJsonDocument;
begin
  Factory  := TJsonValueFactory.Create;
  Compiler := TJsonPathCompiler.Create;
  Parser   := TJsonParser.Create(Factory);
  Document := Parser.Parse(AJson);

  Result := TJsonValue.Create(Document, Document.Root, '', Compiler);
end;

class function TJson.ObjectValue : TJsonValue;
begin
  Result := Parse('{}');
end;

class function TJson.ArrayValue : TJsonValue;
begin
  Result := Parse('[]');
end;

class function TJson.ParseVariant(const AJson : string) : Variant;
var
  Factory  : IJsonValueFactory;
  Parser   : IJsonParser;
  Document : IJsonDocument;
begin
  Factory  := TJsonValueFactory.Create;
  Parser   := TJsonParser.Create(Factory);
  Document := Parser.Parse(AJson);
  Result   := JsonVariant(Document);
end;

class function TJson.Deserialize<T>(const AJson : string) : T;
var
  Factory  : IJsonValueFactory;
  Parser   : IJsonParser;
  Compiler : IJsonPathCompiler;
  Document : IJsonDocument;
begin
  Factory  := TJsonValueFactory.Create;
  Compiler := TJsonPathCompiler.Create;
  Parser   := TJsonParser.Create(Factory);
  Document := Parser.Parse(AJson);

  Result := TJsonInterfaceProxy.CreateProxy<T>(Document, '', Compiler);
end;

class function TJson.Serialize<T>(const AInstance : T) : string;
begin
  Result := TJsonInterfaceSerializer.Serialize<T>(AInstance);
end;

end.
