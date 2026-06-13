unit Json4D.Tests.Infrastructure.ArchitectureRegressionTest;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TArchitectureRegressionTest = class
  public
    [Test]
    procedure GetItem_ComposesPathDeterministically;

    [Test]
    procedure MissingChain_IsAlwaysSafe;
  end;

implementation

uses
  Json4D;

procedure TArchitectureRegressionTest.GetItem_ComposesPathDeterministically;
var
  J: TJsonValue;
  Target: TJsonValue;
begin
  J := TJson.Parse('{"empresa":{"clientes":[{"nome":"Gabriel"}]}}');

  Target := J['empresa']['clientes'][0]['nome'];

  Assert.AreEqual('empresa.clientes[0].nome', Target.CurrentPath);
  Assert.AreEqual('Gabriel', Target.AsString);
end;

procedure TArchitectureRegressionTest.MissingChain_IsAlwaysSafe;
var
  J: TJsonValue;
begin
  J := TJson.Parse('{}');

  Assert.WillNotRaise(
    procedure
    begin
      J['a']['b'][10]['c'].AsString('ok');
    end
  );

  Assert.AreEqual('ok', J['a']['b'][10]['c'].AsString('ok'));
end;

initialization
  TDUnitX.RegisterTestFixture(TArchitectureRegressionTest);

end.
