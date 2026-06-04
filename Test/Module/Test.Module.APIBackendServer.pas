unit Test.Module.APIBackendServer;

interface
uses
  DUnitX.TestFramework;
type
  [TestFixture]
  TAPIBackendServerTest = class
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
  end;
implementation
procedure TAPIBackendServerTest.Setup;
begin
end;
procedure TAPIBackendServerTest.TearDown;
begin
end;
initialization
  TDUnitX.RegisterTestFixture(TAPIBackendServerTest);
end.
