unit Test.Repository.Ingrediente;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TTesteIngredienteRepository = class
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure InsertDeveRetornarIdMaiorQueZero;

    [Test]
    procedure InsertEDepoisGetByIdDeveTrazerOMesmoNome;
  end;

implementation

uses
  System.SysUtils, System.IOUtils,
  Infra.DB.DataModule,
  Infra.Repository.Ingrediente,
  Model.Classes.Ingrediente;

procedure TTesteIngredienteRepository.Setup;
var
  LPath: string;
begin
  // aponta para o banco de teste e garante que começa limpo
  LPath := TPath.Combine(ExtractFilePath(ParamStr(0)), 'APIServerDataBaseTest.s3db');
  if TFile.Exists(LPath) then
    TFile.Delete(LPath);                       // banco zerado a cada rodada
  TDatabaseManager.DatabaseOverride := LPath;
end;

procedure TTesteIngredienteRepository.TearDown;
begin
  // nada por enquanto; o Setup já recria limpo na próxima
end;

procedure TTesteIngredienteRepository.InsertDeveRetornarIdMaiorQueZero;
var
  Repo: TIngredienteRepository;
  Ing: TIngrediente;
  Id: Integer;
begin
  // Arrange
  Ing := TIngrediente.Create;
  Repo := TIngredienteRepository.Create;
  try
    Ing.Nome := 'Bacon';
    Ing.Valor := 5.5;

    // Act
    Id := Repo.Insert(Ing);

    // Assert
    Assert.IsTrue(Id > 0, 'O id gerado deveria ser maior que zero');
  finally
    Ing.Free;
    Repo.Free;
  end;
end;

procedure TTesteIngredienteRepository.InsertEDepoisGetByIdDeveTrazerOMesmoNome;
var
  Repo: TIngredienteRepository;
  Ing, Lido: TIngrediente;
  Id: Integer;
begin
  Repo := TIngredienteRepository.Create;
  Ing := TIngrediente.Create;
  try
    Ing.Nome := 'Queijo';
    Ing.Valor := 3.0;
    Id := Repo.Insert(Ing);

    Lido := Repo.GetById(Id);
    try
      Assert.IsNotNull(Lido, 'Deveria ter encontrado o ingrediente inserido');
      Assert.AreEqual('Queijo', Lido.Nome, 'O nome lido deveria bater com o inserido');
      Assert.AreEqual(3.0, Lido.Valor, 0.001, 'O valor lido deveria bater');
    finally
      Lido.Free;
    end;
  finally
    Ing.Free;
    Repo.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTesteIngredienteRepository);

end.
