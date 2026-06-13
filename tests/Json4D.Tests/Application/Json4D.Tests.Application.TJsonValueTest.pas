unit Json4D.Tests.Application.TJsonValueTest;

{
  Integration tests that exercise the full public API surface:
  TJson.Parse, bracket indexing, path navigation, compiled paths,
  implicit conversions, safe defaults, and null-safety.
}

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TTJsonValueTest = class
  public
    { --- Parse --- }
    [Test] procedure Parse_ObjectRoot_Works;
    [Test] procedure Parse_ArrayRoot_Works;

    { --- Key access --- }
    [Test] procedure BracketKey_ExistingString_ReturnsValue;
    [Test] procedure BracketKey_ExistingInteger_ReturnsValue;
    [Test] procedure BracketKey_ExistingBoolean_ReturnsValue;
    [Test] procedure BracketKey_MissingKey_ReturnsNull;

    { --- Index access --- }
    [Test] procedure BracketIndex_ExistingElement_ReturnsValue;
    [Test] procedure BracketIndex_OutOfRange_ReturnsNull;

    { --- Chained access --- }
    [Test] procedure ChainedAccess_DeepNested_ReturnsCorrectValue;
    [Test] procedure ChainedAccess_ArrayInsideArray_ReturnsCorrectValue;
    [Test] procedure ChainedAccess_ObjectInsideArray_ReturnsCorrectValue;
    [Test] procedure ChainedAccess_PlainStringInNestedArray_ReturnsValue;
    [Test] procedure ChainedAccess_PlainNumberInNestedArray_ReturnsValue;

    { --- Path() --- }
    [Test] procedure PathMethod_ValidPath_ReturnsValue;
    [Test] procedure PathMethod_MissingPath_ReturnsNull;

    { --- Compiled path --- }
    [Test] procedure CompiledPath_ValidPath_ReturnsValue;
    [Test] procedure CompiledPath_SameTextSameHash_Consistent;

    { --- Null safety --- }
    [Test] procedure NullChain_DoesNotRaiseAccessViolation;
    [Test] procedure NullValue_AsString_ReturnsDefault;
    [Test] procedure NullValue_AsInteger_ReturnsDefault;
    [Test] procedure NullValue_AsBoolean_ReturnsFalse;

    { --- Implicit conversions --- }
    [Test] procedure Implicit_StringConversion_Works;
    [Test] procedure Implicit_IntegerConversion_Works;
    [Test] procedure Implicit_DoubleConversion_Works;
    [Test] procedure Implicit_BooleanConversion_Works;

    { --- Safe defaults --- }
    [Test] procedure AsString_WithDefault_MissingKey_ReturnsDefault;
    [Test] procedure AsInteger_WithDefault_MissingKey_ReturnsDefault;
    [Test] procedure AsBoolean_WithDefault_MissingKey_ReturnsFalse;

    { --- Type errors --- }
    [Test] procedure AsInteger_OnBoolean_RaisesInvalidTypeException;
    [Test] procedure AsBoolean_OnString_RaisesInvalidTypeException;

    { --- Serialization --- }
    [Test] procedure ToJson_SimpleObject_ProducesValidJson;
    [Test] procedure ToPrettyJson_SimpleObject_IsFormatted;

    { --- IsXxx predicates --- }
    [Test] procedure IsObject_OnObject_ReturnsTrue;
    [Test] procedure IsArray_OnArray_ReturnsTrue;
    [Test] procedure IsString_OnString_ReturnsTrue;
    [Test] procedure IsNumber_OnNumber_ReturnsTrue;
    [Test] procedure IsBoolean_OnBoolean_ReturnsTrue;
    [Test] procedure IsNull_OnMissingKey_ReturnsTrue;
  end;

implementation

uses
  System.SysUtils,
  Json4D,
  Json4D.Core.Exceptions,
  Json4D.Contracts.IJsonCompiledPath,
  DUnitX.Assert;

{ helpers }

function Parse(const S: string): TJsonValue;
begin
  Result := TJson.Parse(S);
end;

{ Parse }

procedure TTJsonValueTest.Parse_ObjectRoot_Works;
var
  J: TJsonValue;
begin
  J := Parse('{"nome":"Gabriel"}');
  Assert.IsTrue(J.IsObject);
end;

procedure TTJsonValueTest.Parse_ArrayRoot_Works;
var
  J: TJsonValue;
begin
  J := Parse('[1,2,3]');
  Assert.IsTrue(J.IsArray);
end;

{ Key access }

procedure TTJsonValueTest.BracketKey_ExistingString_ReturnsValue;
var
  J: TJsonValue;
begin
  J := Parse('{"nome":"Gabriel"}');
  Assert.AreEqual('Gabriel', J['nome'].AsString);
end;

procedure TTJsonValueTest.BracketKey_ExistingInteger_ReturnsValue;
var
  J: TJsonValue;
begin
  J := Parse('{"idade":30}');
  Assert.AreEqual(30, J['idade'].AsInteger);
end;

procedure TTJsonValueTest.BracketKey_ExistingBoolean_ReturnsValue;
var
  J: TJsonValue;
begin
  J := Parse('{"ativo":true}');
  Assert.IsTrue(J['ativo'].AsBoolean);
end;

procedure TTJsonValueTest.BracketKey_MissingKey_ReturnsNull;
var
  J: TJsonValue;
begin
  J := Parse('{"nome":"Gabriel"}');
  Assert.IsTrue(J['inexistente'].IsNull);
end;

{ Index access }

procedure TTJsonValueTest.BracketIndex_ExistingElement_ReturnsValue;
var
  J: TJsonValue;
begin
  J := Parse('[10,20,30]');
  Assert.AreEqual(20, J[1].AsInteger);
end;

procedure TTJsonValueTest.BracketIndex_OutOfRange_ReturnsNull;
var
  J: TJsonValue;
begin
  J := Parse('[1,2,3]');
  Assert.IsTrue(J[99].IsNull);
end;

{ Chained access }

procedure TTJsonValueTest.ChainedAccess_DeepNested_ReturnsCorrectValue;
var
  J: TJsonValue;
  Telefone: Integer;
begin
  J := Parse('{"nome":"Gabriel","contatos":[{"telefone":99999},1020]}');
  Telefone := J['contatos'][0]['telefone'].AsInteger;
  Assert.AreEqual(99999, Telefone);
end;

procedure TTJsonValueTest.ChainedAccess_ArrayInsideArray_ReturnsCorrectValue;
var
  J: TJsonValue;
begin
  J := Parse('{"matriz":[[1,2],[3,4]]}');
  Assert.AreEqual(4, J['matriz'][1][1].AsInteger);
end;

procedure TTJsonValueTest.ChainedAccess_ObjectInsideArray_ReturnsCorrectValue;
var
  J: TJsonValue;
begin
  J := Parse('{"empresa":{"clientes":[{"nome":"Gabriel"}]}}');
  Assert.AreEqual('Gabriel', J['empresa']['clientes'][0]['nome'].AsString);
end;

procedure TTJsonValueTest.ChainedAccess_PlainStringInNestedArray_ReturnsValue;
var
  J: TJsonValue;
  Contato: string;
begin
  J := Parse('{"nome":"Gabriel","contatos":["telefone", 1020]}');
  Contato := J['contatos'][0].AsString;
  Assert.AreEqual('telefone', Contato);
end;

procedure TTJsonValueTest.ChainedAccess_PlainNumberInNestedArray_ReturnsValue;
var
  J: TJsonValue;
begin
  J := Parse('{"nome":"Gabriel","contatos":["telefone", 1020]}');
  Assert.AreEqual(1020, J['contatos'][1].AsInteger);
end;

{ Path() }

procedure TTJsonValueTest.PathMethod_ValidPath_ReturnsValue;
var
  J: TJsonValue;
  Telefone: Integer;
begin
  J := Parse('{"contatos":[{"telefone":99999}]}');
  Telefone := J.Path('contatos[0].telefone').AsInteger;
  Assert.AreEqual(99999, Telefone);
end;

procedure TTJsonValueTest.PathMethod_MissingPath_ReturnsNull;
var
  J: TJsonValue;
begin
  J := Parse('{"nome":"Gabriel"}');
  Assert.IsTrue(J.Path('nao.existe').IsNull);
end;

{ Compiled path }

procedure TTJsonValueTest.CompiledPath_ValidPath_ReturnsValue;
var
  J: TJsonValue;
  CP: IJsonCompiledPath;
  Telefone: Integer;
begin
  J := Parse('{"contatos":[{"telefone":55555}]}');
  CP := J.CompilePath('contatos[0].telefone');
  Telefone := J.Get(CP).AsInteger;
  Assert.AreEqual(55555, Telefone);
end;

procedure TTJsonValueTest.CompiledPath_SameTextSameHash_Consistent;
var
  J: TJsonValue;
  CP1, CP2: IJsonCompiledPath;
begin
  J := Parse('{"a":1}');
  CP1 := J.CompilePath('a');
  CP2 := J.CompilePath('a');
  Assert.AreEqual(CP1.Hash, CP2.Hash);
  Assert.AreEqual(CP1.Text, CP2.Text);
end;

{ Null safety }

procedure TTJsonValueTest.NullChain_DoesNotRaiseAccessViolation;
var
  J: TJsonValue;
  Cidade: string;
begin
  J := Parse('{}');
  Assert.WillNotRaise(
    procedure
    begin
      Cidade := J['cliente']['endereco']['cidade'].AsString('NÃ£o informado');
    end
  );
  Assert.AreEqual('NÃ£o informado', J['cliente']['endereco']['cidade'].AsString('NÃ£o informado'));
end;

procedure TTJsonValueTest.NullValue_AsString_ReturnsDefault;
var
  J: TJsonValue;
begin
  J := Parse('{}');
  Assert.AreEqual('default', J['nao_existe'].AsString('default'));
end;

procedure TTJsonValueTest.NullValue_AsInteger_ReturnsDefault;
var
  J: TJsonValue;
begin
  J := Parse('{}');
  Assert.AreEqual(18, J['idade'].AsInteger(18));
end;

procedure TTJsonValueTest.NullValue_AsBoolean_ReturnsFalse;
var
  J: TJsonValue;
begin
  J := Parse('{}');
  Assert.IsFalse(J['ativo'].AsBoolean(False));
end;

{ Implicit conversions }

procedure TTJsonValueTest.Implicit_StringConversion_Works;
var
  J: TJsonValue;
  Nome: string;
begin
  J := Parse('{"nome":"Gabriel"}');
  Nome := J['nome'];
  Assert.AreEqual('Gabriel', Nome);
end;

procedure TTJsonValueTest.Implicit_IntegerConversion_Works;
var
  J: TJsonValue;
  Idade: Integer;
begin
  J := Parse('{"idade":25}');
  Idade := J['idade'];
  Assert.AreEqual(25, Idade);
end;

procedure TTJsonValueTest.Implicit_DoubleConversion_Works;
var
  J: TJsonValue;
  Valor: Double;
begin
  J := Parse('{"valor":9.99}');
  Valor := J['valor'];
  Assert.AreEqual(9.99, Valor, 0.001);
end;

procedure TTJsonValueTest.Implicit_BooleanConversion_Works;
var
  J: TJsonValue;
  Ativo: Boolean;
begin
  J := Parse('{"ativo":true}');
  Ativo := J['ativo'];
  Assert.IsTrue(Ativo);
end;

{ Safe defaults }

procedure TTJsonValueTest.AsString_WithDefault_MissingKey_ReturnsDefault;
var
  J: TJsonValue;
begin
  J := Parse('{}');
  Assert.AreEqual('N/A', J['campo'].AsString('N/A'));
end;

procedure TTJsonValueTest.AsInteger_WithDefault_MissingKey_ReturnsDefault;
var
  J: TJsonValue;
begin
  J := Parse('{}');
  Assert.AreEqual(99, J['campo'].AsInteger(99));
end;

procedure TTJsonValueTest.AsBoolean_WithDefault_MissingKey_ReturnsFalse;
var
  J: TJsonValue;
begin
  J := Parse('{}');
  Assert.IsFalse(J['campo'].AsBoolean(False));
end;

{ Type errors }

procedure TTJsonValueTest.AsInteger_OnBoolean_RaisesInvalidTypeException;
var
  J: TJsonValue;
begin
  J := Parse('{"ativo":true}');
  Assert.WillRaise(
    procedure begin J['ativo'].AsInteger(0); end,
    EJson4DInvalidTypeException
  );
end;

procedure TTJsonValueTest.AsBoolean_OnString_RaisesInvalidTypeException;
var
  J: TJsonValue;
begin
  J := Parse('{"nome":"Gabriel"}');
  Assert.WillRaise(
    procedure begin J['nome'].AsBoolean(False); end,
    EJson4DInvalidTypeException
  );
end;

{ Serialization }

procedure TTJsonValueTest.ToJson_SimpleObject_ProducesValidJson;
var
  J: TJsonValue;
  S: string;
begin
  J := Parse('{"nome":"Gabriel","idade":30}');
  S := J.ToJson;
  Assert.IsNotEmpty(S);
  Assert.IsTrue(S.Contains('Gabriel'));
  Assert.IsTrue(S.Contains('30'));
end;

procedure TTJsonValueTest.ToPrettyJson_SimpleObject_IsFormatted;
var
  J: TJsonValue;
  S: string;
begin
  J := Parse('{"nome":"Gabriel"}');
  S := J.ToPrettyJson;
  Assert.IsTrue(S.Contains(#10) or S.Contains(#13));
end;

{ IsXxx predicates }

procedure TTJsonValueTest.IsObject_OnObject_ReturnsTrue;
begin
  Assert.IsTrue(TJson.Parse('{}').IsObject);
end;

procedure TTJsonValueTest.IsArray_OnArray_ReturnsTrue;
begin
  Assert.IsTrue(TJson.Parse('[]').IsArray);
end;

procedure TTJsonValueTest.IsString_OnString_ReturnsTrue;
begin
  Assert.IsTrue(TJson.Parse('{"s":"x"}')['s'].IsString);
end;

procedure TTJsonValueTest.IsNumber_OnNumber_ReturnsTrue;
begin
  Assert.IsTrue(TJson.Parse('{"n":1}')['n'].IsNumber);
end;

procedure TTJsonValueTest.IsBoolean_OnBoolean_ReturnsTrue;
begin
  Assert.IsTrue(TJson.Parse('{"b":true}')['b'].IsBoolean);
end;

procedure TTJsonValueTest.IsNull_OnMissingKey_ReturnsTrue;
begin
  Assert.IsTrue(TJson.Parse('{}')['nao_existe'].IsNull);
end;

initialization
  TDUnitX.RegisterTestFixture(TTJsonValueTest);

end.
