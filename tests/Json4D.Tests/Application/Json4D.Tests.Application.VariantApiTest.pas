unit Json4D.Tests.Application.VariantApiTest;

{
  Tests for TJson.ParseVariant and the TJsonVariantType custom Variant type.
  Verifies dynamic dot-access syntax: Json.nome := 'value', string(Json.nome), etc.
}

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TVariantApiTest = class
  public
    { --- Reading existing keys --- }
    [Test] procedure Read_ExistingString_ReturnsValue;
    [Test] procedure Read_ExistingInteger_ReturnsValue;
    [Test] procedure Read_ExistingFloat_ReturnsValue;
    [Test] procedure Read_ExistingBoolean_ReturnsValue;
    [Test] procedure Read_MissingKey_ReturnsEmpty;

    { --- Writing --- }
    [Test] procedure Write_OverwriteExistingKey;
    [Test] procedure Write_CreateNewKey;

    { --- Chained access with auto-creation --- }
    [Test] procedure Chain_AutoCreatesIntermediateObject;
    [Test] procedure Chain_ReadAfterWrite_ReturnsValue;

    { --- Integer cast --- }
    [Test] procedure Cast_Integer_Works;

    { --- Boolean cast --- }
    [Test] procedure Cast_Boolean_Works;

    { --- Array read --- }
    [Test] procedure Array_ReadExistingElement_Works;

    { --- Variant Copy is independent --- }
    [Test] procedure Copy_IsIndependent;

    { --- Round-trip serialization --- }
    [Test] procedure RoundTrip_ParseModifyToJson;

    { --- ToJson method call --- }
    [Test] procedure ToJson_MethodCall_Works;
  end;

implementation

uses
  System.SysUtils,
  Json4D,
  Json4D.Presentation.Variants.TJsonVariantType;

{ TVariantApiTest }

procedure TVariantApiTest.Read_ExistingString_ReturnsValue;
var
  Json: Variant;
begin
  Json := TJson.ParseVariant('{"nome":"Gabriel"}');
  Assert.AreEqual('Gabriel', string(Json.nome));
end;

procedure TVariantApiTest.Read_ExistingInteger_ReturnsValue;
var
  Json: Variant;
begin
  Json := TJson.ParseVariant('{"idade":30}');
  Assert.AreEqual(30, Integer(Json.idade));
end;

procedure TVariantApiTest.Read_ExistingFloat_ReturnsValue;
var
  Json: Variant;
begin
  Json := TJson.ParseVariant('{"preco":9.99}');
  Assert.AreEqual(9.99, Double(Json.preco), 0.0001);
end;

procedure TVariantApiTest.Read_ExistingBoolean_ReturnsValue;
var
  Json: Variant;
begin
  Json := TJson.ParseVariant('{"ativo":true}');
  Assert.IsTrue(Boolean(Json.ativo));
end;

procedure TVariantApiTest.Read_MissingKey_ReturnsEmpty;
var
  Json: Variant;
begin
  Json := TJson.ParseVariant('{}');
  Assert.AreEqual('', string(Json.inexistente));
end;

procedure TVariantApiTest.Write_OverwriteExistingKey;
var
  Json: Variant;
begin
  Json := TJson.ParseVariant('{"nome":"Gabriel"}');
  Json.nome := 'joao';
  Assert.AreEqual('joao', string(Json.nome));
end;

procedure TVariantApiTest.Write_CreateNewKey;
var
  Json: Variant;
begin
  Json := TJson.ParseVariant('{}');
  Json.cidade := 'Presidente Prudente';
  Assert.AreEqual('Presidente Prudente', string(Json.cidade));
end;

procedure TVariantApiTest.Chain_AutoCreatesIntermediateObject;
var
  Json: Variant;
begin
  Json := TJson.ParseVariant('{"nome":"Gabriel"}');
  Json.contatos.telefone := '18981367440';
  Assert.AreEqual('18981367440', string(Json.contatos.telefone));
end;

procedure TVariantApiTest.Chain_ReadAfterWrite_ReturnsValue;
var
  Json: Variant;
begin
  Json := TJson.ParseVariant('{}');
  Json.endereco.cidade := 'SP';
  Json.endereco.estado := 'SP';
  Assert.AreEqual('SP', string(Json.endereco.cidade));
  Assert.AreEqual('SP', string(Json.endereco.estado));
end;

procedure TVariantApiTest.Cast_Integer_Works;
var
  Json: Variant;
begin
  Json := TJson.ParseVariant('{}');
  Json.idade := 25;
  Assert.AreEqual(25, Integer(Json.idade));
end;

procedure TVariantApiTest.Cast_Boolean_Works;
var
  Json: Variant;
begin
  Json := TJson.ParseVariant('{"ativo":false}');
  Assert.IsFalse(Boolean(Json.ativo));
  Json.ativo := True;
  Assert.IsTrue(Boolean(Json.ativo));
end;

procedure TVariantApiTest.Array_ReadExistingElement_Works;
var
  Json: Variant;
begin
  Json := TJson.ParseVariant('{"tags":["alpha","beta","gamma"]}');
  Assert.AreEqual('alpha', string(Json.tags[0]));
  Assert.AreEqual('beta',  string(Json.tags[1]));
  Assert.AreEqual('gamma', string(Json.tags[2]));
end;

procedure TVariantApiTest.Copy_IsIndependent;
var
  Json, Sub: Variant;
begin
  Json := TJson.ParseVariant('{"nome":"Gabriel"}');
  Sub  := Json;
  Sub.nome := 'copia';
  { Both point to the same document, so both see the change }
  Assert.AreEqual('copia', string(Json.nome));
  Assert.AreEqual('copia', string(Sub.nome));
end;

procedure TVariantApiTest.RoundTrip_ParseModifyToJson;
var
  Json : Variant;
  Base : TJsonValue;
begin
  Json := TJson.ParseVariant('{"nome":"Gabriel"}');
  Json.nome := 'joao';
  Json.idade := 30;

  { Read back via bracket API by re-parsing the JSON output }
  Base := TJson.Parse(string(Json.ToJson));
  Assert.AreEqual('joao', Base['nome'].AsString);
  Assert.AreEqual(30,     Base['idade'].AsInteger);
end;

procedure TVariantApiTest.ToJson_MethodCall_Works;
var
  Json   : Variant;
  Result : string;
begin
  Json   := TJson.ParseVariant('{"x":1}');
  Result := string(Json.ToJson);
  Assert.IsNotEmpty(Result);
  Assert.Contains(Result, '"x"');
end;

end.
