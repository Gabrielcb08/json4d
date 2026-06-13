unit Json4D.Tests.Application.InterfaceProxyTest;

{
  Integration tests for TJson.Deserialize<T> / TJson.Serialize<T> — the typed
  interface-proxy API powered by RTTI + custom attributes.
}

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TInterfaceProxyTest = class
  public
    { --- Deserialize: primitives --- }
    [Test] procedure Deserialize_String_ReturnsValue;
    [Test] procedure Deserialize_Integer_ReturnsValue;
    [Test] procedure Deserialize_Boolean_ReturnsValue;
    [Test] procedure Deserialize_Double_ReturnsValue;

    { --- Missing key fallbacks --- }
    [Test] procedure Deserialize_MissingString_ReturnsEmpty;
    [Test] procedure Deserialize_MissingInteger_ReturnsZero;
    [Test] procedure Deserialize_JsonDefault_AppliedWhenMissing;

    { --- Attribute behavior --- }
    [Test] procedure Deserialize_JsonName_RemapsKey;
    [Test] procedure Deserialize_JsonIgnore_ReturnsDefault;
    [Test] procedure Deserialize_JsonRequired_RaisesWhenMissing;

    { --- Nested + arrays --- }
    [Test] procedure Deserialize_NestedInterface_ReadsSubPath;
    [Test] procedure Deserialize_StringArray_ReadsAllElements;
    [Test] procedure Deserialize_InterfaceArray_EachElementResponds;

    { --- Setter --- }
    [Test] procedure Setter_UpdatesValue_ReflectedInSerialize;

    { --- Serialize round-trip --- }
    [Test] procedure Serialize_ProxyRoundTrip_PreservesExtraKeys;

    { --- Errors --- }
    [Test] procedure Deserialize_NoGuid_Raises;
  end;

implementation

uses
  System.SysUtils,
  Json4D,
  Json4D.Core.Exceptions,
  DUnitX.Assert;

type
  IAddress = interface(IInvokable)
    ['{D2C8E5A4-9F38-4F11-AE0C-CB1E6F0B9101}']
    function cidade : string;
    function uf : string;
  end;

  IContact = interface(IInvokable)
    ['{D2C8E5A4-9F38-4F11-AE0C-CB1E6F0B9102}']
    function tipo : string;
    function valor : string;
  end;

  IClient = interface(IInvokable)
    ['{D2C8E5A4-9F38-4F11-AE0C-CB1E6F0B9103}']
    function nome     : string;
    function idade    : Integer;
    function ativo    : Boolean;
    function salario  : Double;

    [JsonName('first_name')]
    function primeiroNome : string;

    [JsonIgnore]
    function senha : string;

    [JsonRequired]
    function cpf : string;

    [JsonDefault('99')]
    function score : Integer;

    function endereco : IAddress;
    function tags     : TArray<string>;
    function contatos : TArray<IContact>;

    procedure SetNome(const V : string);
  end;

  IClientWithoutGuid = interface(IInvokable)
    function any : string;
  end;

{ helpers }

function FullJson : string;
begin
  Result :=
    '{' +
    '"nome":"Teste 01",' +
    '"idade":30,' +
    '"ativo":true,' +
    '"salario":1234.56,' +
    '"first_name":"Joao",' +
    '"senha":"hidden",' +
    '"cpf":"000.000.000-00",' +
    '"endereco":{"cidade":"Curitiba","uf":"PR"},' +
    '"tags":["a","b","c"],' +
    '"contatos":[' +
      '{"tipo":"email","valor":"j@x.com"},' +
      '{"tipo":"fone","valor":"99999"}' +
    '],' +
    '"extra":"keep-me"' +
    '}';
end;

{ Deserialize - primitives }

procedure TInterfaceProxyTest.Deserialize_String_ReturnsValue;
var C : IClient;
begin
  C := TJson.Deserialize<IClient>(FullJson);
  Assert.AreEqual('Teste 01', C.nome);
end;

procedure TInterfaceProxyTest.Deserialize_Integer_ReturnsValue;
var C : IClient;
begin
  C := TJson.Deserialize<IClient>(FullJson);
  Assert.AreEqual(30, C.idade);
end;

procedure TInterfaceProxyTest.Deserialize_Boolean_ReturnsValue;
var C : IClient;
begin
  C := TJson.Deserialize<IClient>(FullJson);
  Assert.IsTrue(C.ativo);
end;

procedure TInterfaceProxyTest.Deserialize_Double_ReturnsValue;
var C : IClient;
begin
  C := TJson.Deserialize<IClient>(FullJson);
  Assert.AreEqual(Double(1234.56), C.salario, 0.001);
end;

{ Missing key fallbacks }

procedure TInterfaceProxyTest.Deserialize_MissingString_ReturnsEmpty;
var C : IClient;
begin
  C := TJson.Deserialize<IClient>('{"idade":1,"cpf":"x"}');
  Assert.AreEqual('', C.nome);
end;

procedure TInterfaceProxyTest.Deserialize_MissingInteger_ReturnsZero;
var C : IClient;
begin
  C := TJson.Deserialize<IClient>('{"nome":"x","cpf":"x"}');
  Assert.AreEqual(0, C.idade);
end;

procedure TInterfaceProxyTest.Deserialize_JsonDefault_AppliedWhenMissing;
var C : IClient;
begin
  C := TJson.Deserialize<IClient>('{"nome":"x","cpf":"y"}');
  Assert.AreEqual(99, C.score);
end;

{ Attribute behavior }

procedure TInterfaceProxyTest.Deserialize_JsonName_RemapsKey;
var C : IClient;
begin
  C := TJson.Deserialize<IClient>(FullJson);
  Assert.AreEqual('Joao', C.primeiroNome);
end;

procedure TInterfaceProxyTest.Deserialize_JsonIgnore_ReturnsDefault;
var C : IClient;
begin
  C := TJson.Deserialize<IClient>(FullJson);
  Assert.AreEqual('', C.senha);
end;

procedure TInterfaceProxyTest.Deserialize_JsonRequired_RaisesWhenMissing;
var C : IClient;
begin
  C := TJson.Deserialize<IClient>('{"nome":"x"}');
  Assert.WillRaise(
    procedure begin C.cpf; end,
    EJson4DRequiredFieldException);
end;

{ Nested + arrays }

procedure TInterfaceProxyTest.Deserialize_NestedInterface_ReadsSubPath;
var C : IClient;
begin
  C := TJson.Deserialize<IClient>(FullJson);
  Assert.AreEqual('Curitiba', C.endereco.cidade);
  Assert.AreEqual('PR',       C.endereco.uf);
end;

procedure TInterfaceProxyTest.Deserialize_StringArray_ReadsAllElements;
var
  C    : IClient;
  Tags : TArray<string>;
begin
  C    := TJson.Deserialize<IClient>(FullJson);
  Tags := C.tags;
  Assert.AreEqual(3,   Length(Tags));
  Assert.AreEqual('a', Tags[0]);
  Assert.AreEqual('b', Tags[1]);
  Assert.AreEqual('c', Tags[2]);
end;

procedure TInterfaceProxyTest.Deserialize_InterfaceArray_EachElementResponds;
var
  C : IClient;
  L : TArray<IContact>;
begin
  C := TJson.Deserialize<IClient>(FullJson);
  L := C.contatos;
  Assert.AreEqual(2,         Length(L));
  Assert.AreEqual('email',   L[0].tipo);
  Assert.AreEqual('j@x.com', L[0].valor);
  Assert.AreEqual('fone',    L[1].tipo);
end;

{ Setter }

procedure TInterfaceProxyTest.Setter_UpdatesValue_ReflectedInSerialize;
var
  C : IClient;
  S : string;
begin
  C := TJson.Deserialize<IClient>(FullJson);
  C.SetNome('Trocado');
  S := TJson.Serialize<IClient>(C);
  Assert.IsTrue(S.Contains('"Trocado"'), 'Serialized JSON should contain new value');
end;

{ Serialize round-trip }

procedure TInterfaceProxyTest.Serialize_ProxyRoundTrip_PreservesExtraKeys;
var
  C : IClient;
  S : string;
begin
  C := TJson.Deserialize<IClient>(FullJson);
  S := TJson.Serialize<IClient>(C);
  Assert.IsTrue(S.Contains('"extra"'),     'Round-trip should preserve undeclared keys');
  Assert.IsTrue(S.Contains('"keep-me"'),   'Round-trip should preserve undeclared values');
end;

{ Errors }

procedure TInterfaceProxyTest.Deserialize_NoGuid_Raises;
begin
  Assert.WillRaise(
    procedure
    var X : IClientWithoutGuid;
    begin
      X := TJson.Deserialize<IClientWithoutGuid>('{}');
    end,
    EJson4DInterfaceProxyException);
end;

initialization
  TDUnitX.RegisterTestFixture(TInterfaceProxyTest);

end.
