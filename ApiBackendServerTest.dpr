program ApiBackendServerTest;

{$IFNDEF TESTINSIGHT}
{$APPTYPE CONSOLE}
{$ENDIF}
{$STRONGLINKTYPES ON}
uses
  System.SysUtils,
  {$IFDEF TESTINSIGHT}
  TestInsight.DUnitX,
  {$ELSE}
  DUnitX.Loggers.Console,
  DUnitX.Loggers.Xml.NUnit,
  {$ENDIF }
  DUnitX.TestFramework,
  Test.Module.APIBackendServer in 'Test\Module\Test.Module.APIBackendServer.pas',
  Test.Repository.Ingrediente in 'Test\Repository\Test.Repository.Ingrediente.pas',
  Infra.DB.DataModule in 'Infra\DB\Infra.DB.DataModule.pas' {DatabaseManager: TDataModule},
  Infra.Repository.Generic in 'Infra\Repository\Infra.Repository.Generic.pas',
  Infra.Repository.Ingrediente in 'Infra\Repository\Infra.Repository.Ingrediente.pas',
  Test.Repository.Categoria in 'Test\Repository\Test.Repository.Categoria.pas',
  Infra.Repository.Categoria in 'Infra\Repository\Infra.Repository.Categoria.pas',
  Model.Classes.Categoria in 'Model\Classes\Model.Classes.Categoria.pas',
  Model.Classes.Ingrediente in 'Model\Classes\Model.Classes.Ingrediente.pas',
  Model.Classes.Produto in 'Model\Classes\Model.Classes.Produto.pas',
  Test.Repository.Produto in 'Test\Repository\Test.Repository.Produto.pas',
  Infra.Repository.Produto in 'Infra\Repository\Infra.Repository.Produto.pas';

{ keep comment here to protect the following conditional from being removed by the IDE when adding a unit }
{$IFNDEF TESTINSIGHT}
var
  runner: ITestRunner;
  results: IRunResults;
  logger: ITestLogger;
  nunitLogger : ITestLogger;
{$ENDIF}
begin
{$IFDEF TESTINSIGHT}
  TestInsight.DUnitX.RunRegisteredTests;
{$ELSE}
  try
    //Check command line options, will exit if invalid
    TDUnitX.CheckCommandLine;
    //Create the test runner
    runner := TDUnitX.CreateRunner;
    //Tell the runner to use RTTI to find Fixtures
    runner.UseRTTI := True;
    //When true, Assertions must be made during tests;
    runner.FailsOnNoAsserts := False;

    //tell the runner how we will log things
    //Log to the console window if desired
    if TDUnitX.Options.ConsoleMode <> TDunitXConsoleMode.Off then
    begin
      logger := TDUnitXConsoleLogger.Create(TDUnitX.Options.ConsoleMode = TDunitXConsoleMode.Quiet);
      runner.AddLogger(logger);
    end;
    //Generate an NUnit compatible XML File
    nunitLogger := TDUnitXXMLNUnitFileLogger.Create(TDUnitX.Options.XMLOutputFile);
    runner.AddLogger(nunitLogger);

    //Run tests
    results := runner.Execute;
    if not results.AllPassed then
      System.ExitCode := EXIT_ERRORS;

    {$IFNDEF CI}
    //We don't want this happening when running under CI.
//    if TDUnitX.Options.ExitBehavior = TDUnitXExitBehavior.Pause then
//    begin
      System.Write('Done.. press <Enter> key to quit.');
      System.Readln;
//    end;
    {$ENDIF}
  except
    on E: Exception do
      System.Writeln(E.ClassName, ': ', E.Message);
  end;
{$ENDIF}
end.
