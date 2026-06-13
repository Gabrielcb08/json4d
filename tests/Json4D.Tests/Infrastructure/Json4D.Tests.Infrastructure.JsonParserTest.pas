unit Json4D.Tests.Infrastructure.JsonParserTest;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TJsonParserTest = class
  private
    procedure ParseAndExpect(const AJson: string);
  public
    [Test]
    procedure Parse_SimpleObject_ReturnsDocument;

    [Test]
    procedure Parse_SimpleArray_ReturnsDocument;

    [Test]
    procedure Parse_NestedObject_BuildsIndex;

    [Test]
    procedure Parse_ArrayWithObjects_IndexContainsIndexedPaths;

    [Test]
    procedure Parse_DeeplyNested_AllPathsIndexed;

    [Test]
    procedure Parse_EmptyJson_RaisesException;

    [Test]
    procedure Parse_InvalidJson_RaisesException;

    [Test]
    procedure Parse_NullRoot_ReturnsNullDocument;

    [Test]
    procedure Parse_BooleanValues_IndexedCorrectly;

    [Test]
    procedure Parse_NumberValues_IndexedCorrectly;

    [Test]
    procedure Parse_ArraysInsideArrays_IndexedCorrectly;
  end;

implementation

uses
  System.SysUtils,
  DUnitX.Assert,
  Json4D.Contracts.IJsonDocument,
  Json4D.Contracts.IJsonValue,
  Json4D.Contracts.IJsonParser,
  Json4D.Contracts.IJsonValueFactory,
  Json4D.Core.Exceptions,
  Json4D.Infrastructure.SystemJson.JsonValueFactory,
  Json4D.Infrastructure.SystemJson.JsonParser;

procedure TJsonParserTest.ParseAndExpect(const AJson: string);
var
  Parser: IJsonParser;
  Factory: IJsonValueFactory;
  Doc: IJsonDocument;
begin
  Factory := TJsonValueFactory.Create;
  Parser := TJsonParser.Create(Factory);
  Doc := Parser.Parse(AJson);
  Assert.IsNotNull(Doc);
end;

procedure TJsonParserTest.Parse_SimpleObject_ReturnsDocument;
var
  Parser: IJsonParser;
  Factory: IJsonValueFactory;
  Doc: IJsonDocument;
begin
  Factory := TJsonValueFactory.Create;
  Parser := TJsonParser.Create(Factory);

  Doc := Parser.Parse('{"nome":"Gabriel","idade":30}');

  Assert.IsNotNull(Doc);
  Assert.IsNotNull(Doc.Root);
  Assert.IsTrue(Doc.Root.IsObject);
  Assert.IsTrue(Doc.ContainsPath('nome'));
  Assert.IsTrue(Doc.ContainsPath('idade'));
end;

procedure TJsonParserTest.Parse_SimpleArray_ReturnsDocument;
var
  Parser: IJsonParser;
  Factory: IJsonValueFactory;
  Doc: IJsonDocument;
begin
  Factory := TJsonValueFactory.Create;
  Parser := TJsonParser.Create(Factory);

  Doc := Parser.Parse('[1,2,3]');

  Assert.IsNotNull(Doc);
  Assert.IsTrue(Doc.Root.IsArray);
  Assert.IsTrue(Doc.ContainsPath('[0]'));
  Assert.IsTrue(Doc.ContainsPath('[1]'));
  Assert.IsTrue(Doc.ContainsPath('[2]'));
end;

procedure TJsonParserTest.Parse_NestedObject_BuildsIndex;
var
  Parser: IJsonParser;
  Factory: IJsonValueFactory;
  Doc: IJsonDocument;
begin
  Factory := TJsonValueFactory.Create;
  Parser := TJsonParser.Create(Factory);

  Doc := Parser.Parse('{"empresa":{"nome":"Acme","cnpj":"123"}}');

  Assert.IsTrue(Doc.ContainsPath('empresa'));
  Assert.IsTrue(Doc.ContainsPath('empresa.nome'));
  Assert.IsTrue(Doc.ContainsPath('empresa.cnpj'));
end;

procedure TJsonParserTest.Parse_ArrayWithObjects_IndexContainsIndexedPaths;
var
  Parser: IJsonParser;
  Factory: IJsonValueFactory;
  Doc: IJsonDocument;
begin
  Factory := TJsonValueFactory.Create;
  Parser := TJsonParser.Create(Factory);

  Doc := Parser.Parse('{"contatos":[{"telefone":99999},1020]}');

  Assert.IsTrue(Doc.ContainsPath('contatos'));
  Assert.IsTrue(Doc.ContainsPath('contatos[0]'));
  Assert.IsTrue(Doc.ContainsPath('contatos[0].telefone'));
  Assert.IsTrue(Doc.ContainsPath('contatos[1]'));
end;

procedure TJsonParserTest.Parse_DeeplyNested_AllPathsIndexed;
var
  Parser: IJsonParser;
  Factory: IJsonValueFactory;
  Doc: IJsonDocument;
  Json: string;
begin
  Factory := TJsonValueFactory.Create;
  Parser := TJsonParser.Create(Factory);

  Json :=
    '{"empresa":{"clientes":[{"nome":"Gabriel","contatos":[' +
    '{"tipo":"whatsapp","telefone":99999},' +
    '{"tipo":"email","valor":"teste@email.com"}' +
    ']}]}}';

  Doc := Parser.Parse(Json);

  Assert.IsTrue(Doc.ContainsPath('empresa'));
  Assert.IsTrue(Doc.ContainsPath('empresa.clientes'));
  Assert.IsTrue(Doc.ContainsPath('empresa.clientes[0]'));
  Assert.IsTrue(Doc.ContainsPath('empresa.clientes[0].nome'));
  Assert.IsTrue(Doc.ContainsPath('empresa.clientes[0].contatos'));
  Assert.IsTrue(Doc.ContainsPath('empresa.clientes[0].contatos[0]'));
  Assert.IsTrue(Doc.ContainsPath('empresa.clientes[0].contatos[0].tipo'));
  Assert.IsTrue(Doc.ContainsPath('empresa.clientes[0].contatos[0].telefone'));
  Assert.IsTrue(Doc.ContainsPath('empresa.clientes[0].contatos[1]'));
  Assert.IsTrue(Doc.ContainsPath('empresa.clientes[0].contatos[1].tipo'));
  Assert.IsTrue(Doc.ContainsPath('empresa.clientes[0].contatos[1].valor'));
end;

procedure TJsonParserTest.Parse_EmptyJson_RaisesException;
begin
  Assert.WillRaise(
    procedure
    begin
      var Factory: IJsonValueFactory := TJsonValueFactory.Create;
      var Parser: IJsonParser := TJsonParser.Create(Factory);
      Parser.Parse('');
    end,
    EJson4DParseException
  );
end;

procedure TJsonParserTest.Parse_InvalidJson_RaisesException;
begin
  Assert.WillRaise(
    procedure
    begin
      var Factory: IJsonValueFactory := TJsonValueFactory.Create;
      var Parser: IJsonParser := TJsonParser.Create(Factory);
      Parser.Parse('{invalid}');
    end,
    EJson4DParseException
  );
end;

procedure TJsonParserTest.Parse_NullRoot_ReturnsNullDocument;
var
  Parser: IJsonParser;
  Factory: IJsonValueFactory;
  Doc: IJsonDocument;
begin
  Factory := TJsonValueFactory.Create;
  Parser := TJsonParser.Create(Factory);

  Doc := Parser.Parse('null');

  Assert.IsNotNull(Doc);
  Assert.IsTrue(Doc.Root.IsNull);
end;

procedure TJsonParserTest.Parse_BooleanValues_IndexedCorrectly;
var
  Parser: IJsonParser;
  Factory: IJsonValueFactory;
  Doc: IJsonDocument;
  Val: IJsonValue;
begin
  Factory := TJsonValueFactory.Create;
  Parser := TJsonParser.Create(Factory);

  Doc := Parser.Parse('{"ativo":true,"excluido":false}');

  Assert.IsTrue(Doc.TryFindPath('ativo', Val));
  Assert.IsTrue(Val.IsBoolean);
  Assert.IsTrue(Val.AsBoolean);

  Assert.IsTrue(Doc.TryFindPath('excluido', Val));
  Assert.IsFalse(Val.AsBoolean);
end;

procedure TJsonParserTest.Parse_NumberValues_IndexedCorrectly;
var
  Parser: IJsonParser;
  Factory: IJsonValueFactory;
  Doc: IJsonDocument;
  Val: IJsonValue;
begin
  Factory := TJsonValueFactory.Create;
  Parser := TJsonParser.Create(Factory);

  Doc := Parser.Parse('{"inteiro":42,"decimal":3.14}');

  Assert.IsTrue(Doc.TryFindPath('inteiro', Val));
  Assert.IsTrue(Val.IsNumber);
  Assert.AreEqual(42, Val.AsInteger);

  Assert.IsTrue(Doc.TryFindPath('decimal', Val));
  Assert.AreEqual(3.14, Val.AsFloat, 0.001);
end;

procedure TJsonParserTest.Parse_ArraysInsideArrays_IndexedCorrectly;
var
  Parser: IJsonParser;
  Factory: IJsonValueFactory;
  Doc: IJsonDocument;
begin
  Factory := TJsonValueFactory.Create;
  Parser := TJsonParser.Create(Factory);

  Doc := Parser.Parse('{"matriz":[[1,2],[3,4]]}');

  Assert.IsTrue(Doc.ContainsPath('matriz'));
  Assert.IsTrue(Doc.ContainsPath('matriz[0]'));
  Assert.IsTrue(Doc.ContainsPath('matriz[0][0]'));
  Assert.IsTrue(Doc.ContainsPath('matriz[0][1]'));
  Assert.IsTrue(Doc.ContainsPath('matriz[1]'));
  Assert.IsTrue(Doc.ContainsPath('matriz[1][0]'));
  Assert.IsTrue(Doc.ContainsPath('matriz[1][1]'));
end;

initialization
  TDUnitX.RegisterTestFixture(TJsonParserTest);

end.
