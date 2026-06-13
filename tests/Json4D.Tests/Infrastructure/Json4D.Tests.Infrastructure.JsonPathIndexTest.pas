unit Json4D.Tests.Infrastructure.JsonPathIndexTest;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TJsonPathIndexTest = class
  public
    [Test]
    procedure Add_ThenContains_ReturnsTrue;

    [Test]
    procedure TryGet_ExistingPath_ReturnsValue;

    [Test]
    procedure TryGet_MissingPath_ReturnsFalse;

    [Test]
    procedure Contains_MissingPath_ReturnsFalse;

    [Test]
    procedure Add_DuplicatePath_OverwritesValue;

    [Test]
    procedure Count_ReflectsAddedPaths;

    [Test]
    procedure PathIndex_IsCaseSensitive;
  end;

implementation

uses
  Json4D.Contracts.IJsonValue,
  Json4D.Contracts.IJsonPathIndex,
  Json4D.Infrastructure.Indexing.JsonPathIndex,
  Json4D.Infrastructure.SystemJson.JsonStringValue;

procedure TJsonPathIndexTest.Add_ThenContains_ReturnsTrue;
var
  Index: IJsonPathIndex;
  Value: IJsonValue;
begin
  Index := TJsonPathIndex.Create;
  Value := TJsonStringValue.Create('Gabriel', 'nome');

  Index.Add('nome', Value);

  Assert.IsTrue(Index.Contains('nome'));
end;

procedure TJsonPathIndexTest.TryGet_ExistingPath_ReturnsValue;
var
  Index: IJsonPathIndex;
  Value, Found: IJsonValue;
begin
  Index := TJsonPathIndex.Create;
  Value := TJsonStringValue.Create('Gabriel', 'nome');

  Index.Add('nome', Value);
  Assert.IsTrue(Index.TryGet('nome', Found));
  Assert.AreSame(Value, Found);
end;

procedure TJsonPathIndexTest.TryGet_MissingPath_ReturnsFalse;
var
  Index: IJsonPathIndex;
  Found: IJsonValue;
begin
  Index := TJsonPathIndex.Create;

  Assert.IsFalse(Index.TryGet('nao.existe', Found));
end;

procedure TJsonPathIndexTest.Contains_MissingPath_ReturnsFalse;
var
  Index: IJsonPathIndex;
begin
  Index := TJsonPathIndex.Create;

  Assert.IsFalse(Index.Contains('qualquer.coisa'));
end;

procedure TJsonPathIndexTest.Add_DuplicatePath_OverwritesValue;
var
  Index: IJsonPathIndex;
  First, Second, Found: IJsonValue;
begin
  Index := TJsonPathIndex.Create;
  First  := TJsonStringValue.Create('Primeiro', 'nome');
  Second := TJsonStringValue.Create('Segundo', 'nome');

  Index.Add('nome', First);
  Index.Add('nome', Second);

  Assert.IsTrue(Index.TryGet('nome', Found));
  Assert.AreSame(Second, Found);
end;

procedure TJsonPathIndexTest.Count_ReflectsAddedPaths;
var
  Index: IJsonPathIndex;
begin
  Index := TJsonPathIndex.Create;

  Index.Add('a', TJsonStringValue.Create('1', 'a'));
  Index.Add('b', TJsonStringValue.Create('2', 'b'));
  Index.Add('c', TJsonStringValue.Create('3', 'c'));

  Assert.AreEqual(3, Index.Count);
end;

procedure TJsonPathIndexTest.PathIndex_IsCaseSensitive;
var
  Index: IJsonPathIndex;
  Value: IJsonValue;
begin
  Index := TJsonPathIndex.Create;
  Index.Add('Nome', TJsonStringValue.Create('Gabriel', 'Nome'));

  Assert.IsTrue(Index.Contains('Nome'));
  Assert.IsFalse(Index.Contains('nome'));
  Assert.IsFalse(Index.Contains('NOME'));
end;

initialization
  TDUnitX.RegisterTestFixture(TJsonPathIndexTest);

end.
