unit Test.Repository.Categoria;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TTesteCategoriaRepository = class
  public
    [Setup]
    procedure Setup;

    [Test]
    procedure InsertDeveRetornarIdMaiorQueZero;

    [Test]
    procedure InsertEDepoisGetByIdDeveTrazerOMesmoNome;

    [Test]
    procedure DeleteDeveRemoverACategoria;
  end;

implementation

uses
  System.SysUtils, System.IOUtils,
  Infra.DB.DataModule,
  Infra.Repository.Categoria,
  Model.classes.Categoria;

procedure TTesteCategoriaRepository.Setup;
var
  LPath: string;
begin
  LPath := TPath.Combine(ExtractFilePath(ParamStr(0)), 'APIServerDataBaseTest.s3db');
  if TFile.Exists(LPath) then
    TFile.Delete(LPath);
  TDatabaseManager.DatabaseOverride := LPath;
end;

procedure TTesteCategoriaRepository.InsertDeveRetornarIdMaiorQueZero;
var
  Repo: TCategoriaRepository;
  Cat: TCategoria;
  Id: Integer;
begin
  Cat := TCategoria.Create;
  Repo := TCategoriaRepository.Create;
  try
    Cat.Nome := 'Sobremesas';
    Id := Repo.Insert(Cat);
    Assert.IsTrue(Id > 0, 'O id gerado deveria ser maior que zero');
  finally
    Cat.Free;
    Repo.Free;
  end;
end;

procedure TTesteCategoriaRepository.InsertEDepoisGetByIdDeveTrazerOMesmoNome;
var
  Repo: TCategoriaRepository;
  Cat, Lido: TCategoria;
  Id: Integer;
begin
  Repo := TCategoriaRepository.Create;
  Cat := TCategoria.Create;
  try
    Cat.Nome := 'Porções';
    Id := Repo.Insert(Cat);

    Lido := Repo.GetById(Id);
    try
      Assert.IsNotNull(Lido, 'Deveria ter encontrado a categoria inserida');
      Assert.AreEqual('Porções', Lido.Nome, 'O nome lido deveria bater com o inserido');
    finally
      Lido.Free;
    end;
  finally
    Cat.Free;
    Repo.Free;
  end;
end;

procedure TTesteCategoriaRepository.DeleteDeveRemoverACategoria;
var
  Repo: TCategoriaRepository;
  Cat, Lido: TCategoria;
  Id: Integer;
begin
  Repo := TCategoriaRepository.Create;
  Cat := TCategoria.Create;
  try
    Cat.Nome := 'Temporária';
    Id := Repo.Insert(Cat);

    Repo.Delete(Id);

    Lido := Repo.GetById(Id);
    try
      Assert.IsNull(Lido, 'A categoria deveria ter sido removida');
    finally
      Lido.Free;   // se for nil, Free é seguro (não faz nada)
    end;
  finally
    Cat.Free;
    Repo.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTesteCategoriaRepository);

end.
