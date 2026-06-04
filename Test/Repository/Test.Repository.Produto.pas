unit Test.Repository.Produto;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TTesteProdutoRepository = class
  private
    function CriarIngrediente(const ANome: string; AValor: Double): Integer;
  public
    [Setup]
    procedure Setup;

    [Test]
    procedure InsertComIngredientesDeveRetornarIdValido;

    [Test]
    procedure GetByIdDeveTrazerProdutoComIngredientes;

    [Test]
    procedure UpdateDeveSincronizarIngredientes;

    [Test]
    procedure ProdutoSemIngredientesDeveUsarValorBase;
  end;

implementation

uses
  System.SysUtils, System.IOUtils,
  Infra.DB.DataModule,
  Infra.Repository.Produto, Infra.Repository.Ingrediente,
  Model.classes.Produto, Model.classes.Ingrediente,
   Infra.Repository.Categoria, Model.Classes.Categoria;

procedure TTesteProdutoRepository.Setup;
var
  LPath: string;
    CatRepo: TCategoriaRepository;
  Cat: TCategoria;
begin
  LPath := TPath.Combine(ExtractFilePath(ParamStr(0)), 'APIServerDataBaseTest.s3db');
  if TFile.Exists(LPath) then
    TFile.Delete(LPath);
  TDatabaseManager.DatabaseOverride := LPath;

  // garante que existe a categoria 1 pros produtos se vincularem
  CatRepo := TCategoriaRepository.Create;
  Cat := TCategoria.Create;
  try
    Cat.Nome := 'Lanches';
    Cat.Id := CatRepo.Insert(Cat);   // primeira inserção vira id 1

    Cat.Nome := 'Bebidas';
    CatRepo.Insert(Cat);             // id 2 (pro teste da Coca)
  finally
    Cat.Free;
    CatRepo.Free;
  end;
end;

// helper: cria um ingrediente e devolve o id, pra usar nos vínculos
function TTesteProdutoRepository.CriarIngrediente(const ANome: string; AValor: Double): Integer;
var
  Repo: TIngredienteRepository;
  Ing: TIngrediente;
begin
  Repo := TIngredienteRepository.Create;
  Ing := TIngrediente.Create;
  try
    Ing.Nome := ANome;
    Ing.Valor := AValor;
    Result := Repo.Insert(Ing);
  finally
    Ing.Free;
    Repo.Free;
  end;
end;

procedure TTesteProdutoRepository.InsertComIngredientesDeveRetornarIdValido;
var
  Repo: TProdutoRepository;
  Prod: TProduto;
  Ing: TIngrediente;
  IdPao, IdQueijo, Id: Integer;
begin
  // Arrange: cria ingredientes primeiro
  IdPao := CriarIngrediente('Pão', 2.0);
  IdQueijo := CriarIngrediente('Queijo', 3.0);

  Repo := TProdutoRepository.Create;
  Prod := TProduto.Create;
  try
    Prod.Nome := 'X-Queijo';
    Prod.ValorBase := 0;
    Prod.IdCategoria := 1;

    Ing := TIngrediente.Create;
    Ing.Id := IdPao;
    Prod.Ingredientes.Add(Ing);

    Ing := TIngrediente.Create;
    Ing.Id := IdQueijo;
    Prod.Ingredientes.Add(Ing);

    // Act
    Id := Repo.Insert(Prod);

    // Assert
    Assert.IsTrue(Id > 0, 'O id do produto deveria ser maior que zero');
  finally
    Prod.Free;
    Repo.Free;
  end;
end;

procedure TTesteProdutoRepository.GetByIdDeveTrazerProdutoComIngredientes;
var
  Repo: TProdutoRepository;
  Prod, Lido: TProduto;
  Ing: TIngrediente;
  IdPao, IdCarne, Id: Integer;
begin
  IdPao := CriarIngrediente('Pão', 2.0);
  IdCarne := CriarIngrediente('Hambúrguer', 8.0);

  Repo := TProdutoRepository.Create;
  Prod := TProduto.Create;
  try
    Prod.Nome := 'X-Burguer';
    Prod.IdCategoria := 1;

    Ing := TIngrediente.Create; Ing.Id := IdPao;   Prod.Ingredientes.Add(Ing);
    Ing := TIngrediente.Create; Ing.Id := IdCarne; Prod.Ingredientes.Add(Ing);

    Id := Repo.Insert(Prod);

    Lido := Repo.GetById(Id);
    try
      Assert.IsNotNull(Lido, 'Deveria ter encontrado o produto');
      Assert.AreEqual(2, Lido.Ingredientes.Count, 'O produto deveria ter 2 ingredientes');
    finally
      Lido.Free;
    end;
  finally
    Prod.Free;
    Repo.Free;
  end;
end;

procedure TTesteProdutoRepository.UpdateDeveSincronizarIngredientes;
var
  Repo: TProdutoRepository;
  Prod, Lido: TProduto;
  Ing: TIngrediente;
  Id1, Id2, Id3, IdProd: Integer;
begin
  // cria 3 ingredientes
  Id1 := CriarIngrediente('Pão', 2.0);
  Id2 := CriarIngrediente('Carne', 8.0);
  Id3 := CriarIngrediente('Bacon', 5.0);

  Repo := TProdutoRepository.Create;
  Prod := TProduto.Create;
  try
    // insere produto com 3 ingredientes
    Prod.Nome := 'X-Tudo';
    Prod.IdCategoria := 1;
    Ing := TIngrediente.Create; Ing.Id := Id1; Prod.Ingredientes.Add(Ing);
    Ing := TIngrediente.Create; Ing.Id := Id2; Prod.Ingredientes.Add(Ing);
    Ing := TIngrediente.Create; Ing.Id := Id3; Prod.Ingredientes.Add(Ing);
    IdProd := Repo.Insert(Prod);

    // edita: agora só 2 ingredientes (tira o bacon)
    Prod.Id := IdProd;
    Prod.Ingredientes.Clear;   // limpa a lista (libera os objetos antigos)
    Ing := TIngrediente.Create; Ing.Id := Id1; Prod.Ingredientes.Add(Ing);
    Ing := TIngrediente.Create; Ing.Id := Id2; Prod.Ingredientes.Add(Ing);
    Repo.Update(Prod);

    // confere: deve ter exatamente 2
    Lido := Repo.GetById(IdProd);
    try
      Assert.AreEqual(2, Lido.Ingredientes.Count,
        'Após o update, o produto deveria ter 2 ingredientes (apaga-e-regrava)');
    finally
      Lido.Free;
    end;
  finally
    Prod.Free;
    Repo.Free;
  end;
end;

procedure TTesteProdutoRepository.ProdutoSemIngredientesDeveUsarValorBase;
var
  Repo: TProdutoRepository;
  Prod, Lido: TProduto;
  Id: Integer;
begin
  Repo := TProdutoRepository.Create;
  Prod := TProduto.Create;
  try
    Prod.Nome := 'Coca-Cola';
    Prod.ValorBase := 6.0;
    Prod.IdCategoria := 2;
    // sem adicionar ingredientes

    Id := Repo.Insert(Prod);

    Lido := Repo.GetById(Id);
    try
      Assert.IsNotNull(Lido, 'Deveria ter encontrado a bebida');
      Assert.AreEqual(0, Lido.Ingredientes.Count, 'Bebida não deveria ter ingredientes');
      Assert.AreEqual(6.0, Lido.ValorBase, 0.001, 'O valorBase deveria ser 6.0');
    finally
      Lido.Free;
    end;
  finally
    Prod.Free;
    Repo.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTesteProdutoRepository);

end.
