unit Json4D.Tests.Application.BuilderTest;

{
  Tests for the write-side of TJsonValue:
  - bracket-syntax setter (Json['key'] := value) with auto-create
  - fluent builder (Add / AddObj / AddArray / EndObj / EndArray)
}

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TBuilderTest = class
  public
    { --- Bracket setter --- }
    [Test] procedure Bracket_SetExistingKey_Overwrites;
    [Test] procedure Bracket_SetNewKey_AddsToObject;
    [Test] procedure Bracket_AutoCreatesMissingParents;
    [Test] procedure Bracket_OnArrayPath_Raises;
    [Test] procedure Bracket_OnNonObjectExisting_Raises;
    [Test] procedure Bracket_AssignDifferentPrimitives_Works;

    { --- Fluent builder (object root) --- }
    [Test] procedure Add_MultipleKeyValues_BuildsObject;
    [Test] procedure AddObj_NestedAndEndObj_ReturnsToParent;
    [Test] procedure AddArray_NestedAndEndArray_ReturnsToParent;

    { --- Fluent builder (array root) --- }
    [Test] procedure ArrayRoot_AddPrimitives_AppendsAll;
    [Test] procedure ArrayRoot_AddObj_AppendsNested;

    { --- End* idempotent at root --- }
    [Test] procedure EndObj_AtRoot_ReturnsRoot;
    [Test] procedure EndArray_AtRoot_ReturnsRoot;

    { --- Index stays in sync --- }
    [Test] procedure Build_ThenReadBackByPath_Works;
    [Test] procedure Build_ToJson_ReproducesStructure;
  end;

implementation

uses
  System.SysUtils,
  Json4D,
  Json4D.Core.Exceptions;

{ Bracket setter }

procedure TBuilderTest.Bracket_SetExistingKey_Overwrites;
var
  J : TJsonValue;
begin
  J := TJson.Parse('{"nome":"Gabriel"}');
  J['nome'] := 'João';

  Assert.AreEqual('João', J['nome'].AsString);
end;

procedure TBuilderTest.Bracket_SetNewKey_AddsToObject;
var
  J : TJsonValue;
begin
  J := TJson.Parse('{}');
  J['idade'] := 30;

  Assert.AreEqual(30, J['idade'].AsInteger);
end;

procedure TBuilderTest.Bracket_AutoCreatesMissingParents;
var
  J : TJsonValue;
begin
  J := TJson.Parse('{}');
  J['cliente']['endereco']['cidade'] := 'São Paulo';

  Assert.AreEqual('São Paulo', J['cliente']['endereco']['cidade'].AsString);
  Assert.IsTrue(J['cliente'].IsObject);
  Assert.IsTrue(J['cliente']['endereco'].IsObject);
end;

procedure TBuilderTest.Bracket_OnArrayPath_Raises;
var
  J : TJsonValue;
begin
  J := TJson.Parse('{}');
  Assert.WillRaise(
    procedure
    begin
      J['items'][0]['name'] := 'foo';
    end,
    EJson4DPathException
  );
end;

procedure TBuilderTest.Bracket_OnNonObjectExisting_Raises;
var
  J : TJsonValue;
begin
  J := TJson.Parse('{"a":42}');
  Assert.WillRaise(
    procedure
    begin
      J['a']['b'] := 'oops';
    end,
    EJson4DInvalidTypeException
  );
end;

procedure TBuilderTest.Bracket_AssignDifferentPrimitives_Works;
var
  J : TJsonValue;
begin
  J := TJson.Parse('{}');
  J['s'] := 'text';
  J['i'] := 42;
  J['f'] := 3.14;
  J['b'] := True;

  Assert.AreEqual('text', J['s'].AsString);
  Assert.AreEqual(42,     J['i'].AsInteger);
  Assert.AreEqual(3.14,   J['f'].AsFloat, 0.001);
  Assert.IsTrue(J['b'].AsBoolean);
end;

{ Fluent builder (object root) }

procedure TBuilderTest.Add_MultipleKeyValues_BuildsObject;
var
  J : TJsonValue;
begin
  J := TJson.ObjectValue;
  J.Add('nome', 'João')
   .Add('idade', 30)
   .Add('ativo', True);

  Assert.AreEqual('João', J['nome'].AsString);
  Assert.AreEqual(30,     J['idade'].AsInteger);
  Assert.IsTrue(J['ativo'].AsBoolean);
end;

procedure TBuilderTest.AddObj_NestedAndEndObj_ReturnsToParent;
var
  J : TJsonValue;
begin
  J := TJson.ObjectValue;
  J
    .AddObj('cliente')
      .Add('nome', 'João')
      .Add('idade', 30)
    .EndObj
    .Add('versao', 1);

  Assert.AreEqual('João', J['cliente']['nome'].AsString);
  Assert.AreEqual(30,     J['cliente']['idade'].AsInteger);
  Assert.AreEqual(1,      J['versao'].AsInteger);
end;

procedure TBuilderTest.AddArray_NestedAndEndArray_ReturnsToParent;
var
  J : TJsonValue;
begin
  J := TJson.ObjectValue;
  J
    .AddArray('telefones')
      .Add('1111')
      .Add('2222')
    .EndArray
    .Add('versao', 1);

  Assert.AreEqual('1111', J['telefones'][0].AsString);
  Assert.AreEqual('2222', J['telefones'][1].AsString);
  Assert.AreEqual(1,      J['versao'].AsInteger);
end;

{ Fluent builder (array root) }

procedure TBuilderTest.ArrayRoot_AddPrimitives_AppendsAll;
var
  J : TJsonValue;
begin
  J := TJson.ArrayValue;
  J.Add(10).Add(20).Add(30);

  Assert.AreEqual(10, J[0].AsInteger);
  Assert.AreEqual(20, J[1].AsInteger);
  Assert.AreEqual(30, J[2].AsInteger);
end;

procedure TBuilderTest.ArrayRoot_AddObj_AppendsNested;
var
  J : TJsonValue;
begin
  J := TJson.ArrayValue;
  J
    .AddObj
      .Add('nome', 'A')
    .EndObj
    .AddObj
      .Add('nome', 'B')
    .EndObj;

  Assert.AreEqual('A', J[0]['nome'].AsString);
  Assert.AreEqual('B', J[1]['nome'].AsString);
end;

{ End* idempotent at root }

procedure TBuilderTest.EndObj_AtRoot_ReturnsRoot;
var
  J, R : TJsonValue;
begin
  J := TJson.ObjectValue;
  R := J.EndObj;
  Assert.AreEqual('', R.CurrentPath);
  Assert.IsTrue(R.IsObject);
end;

procedure TBuilderTest.EndArray_AtRoot_ReturnsRoot;
var
  J, R : TJsonValue;
begin
  J := TJson.ArrayValue;
  R := J.EndArray;
  Assert.AreEqual('', R.CurrentPath);
  Assert.IsTrue(R.IsArray);
end;

{ Index stays in sync }

procedure TBuilderTest.Build_ThenReadBackByPath_Works;
var
  J : TJsonValue;
begin
  J := TJson.ObjectValue;
  J
    .AddObj('a')
      .AddObj('b')
        .Add('c', 'deep')
      .EndObj
    .EndObj;

  Assert.AreEqual('deep', J.Path('a.b.c').AsString);
end;

procedure TBuilderTest.Build_ToJson_ReproducesStructure;
var
  J : TJsonValue;
  S : string;
begin
  J := TJson.ObjectValue;
  J
    .Add('nome', 'João')
    .AddArray('tags')
      .Add('x')
      .Add('y')
    .EndArray;

  S := J.ToJson;
  Assert.IsTrue(S.Contains('"nome":"João"'));
  Assert.IsTrue(S.Contains('"tags":["x","y"]'));
end;

initialization
  TDUnitX.RegisterTestFixture(TBuilderTest);

end.
