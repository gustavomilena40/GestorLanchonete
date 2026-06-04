unit Infra.Repository.Produto;

interface

uses
  System.Generics.Collections,
  Infra.Repository.Generic, Model.classes.Produto, Model.classes.Ingrediente;

type
  TProdutoRepository = class(TRepositoryGeneric<TProduto>)
  private
    procedure CarregarIngredientes(AProduto: TProduto);
    procedure GravarIngredientes(AIdProduto: Integer; AProduto: TProduto);
  public
    constructor Create;
    function GetAll: TObjectList<TProduto>;

    function GetById(AId: Integer): TProduto;   // sobrescreve pra trazer ingredientes
    function Insert(AObj: TProduto): Integer;
    procedure Update(AObj: TProduto);
  end;

implementation

uses
  REST.Json;

constructor TProdutoRepository.Create;
begin
  inherited Create('produtos');
end;

// busca os ingredientes vinculados e popula a lista do produto
procedure TProdutoRepository.CarregarIngredientes(AProduto: TProduto);
var
  Ing: TIngrediente;
begin
  FDM.FQuery.SQL.Text :=
    'SELECT i.* FROM ingredientes i ' +
    'JOIN produtoIngredientes pi ON pi.idIngrediente = i.id ' +
    'WHERE pi.idProduto = :idProduto';
  FDM.FQuery.ParamByName('idProduto').AsInteger := AProduto.Id;
  FDM.FQuery.Open;
  try
    while not FDM.FQuery.Eof do
    begin
      Ing := TIngrediente.Create;
      Ing.Id    := FDM.FQuery.FieldByName('id').AsInteger;
      Ing.Nome  := FDM.FQuery.FieldByName('nome').AsString;
      Ing.Valor := FDM.FQuery.FieldByName('valor').AsFloat;
      AProduto.Ingredientes.Add(Ing);
      FDM.FQuery.Next;
    end;
  finally
    FDM.FQuery.Close;
  end;
end;

// insere as linhas de relacionamento
procedure TProdutoRepository.GravarIngredientes(AIdProduto: Integer; AProduto: TProduto);
var
  Ing: TIngrediente;
begin
  for Ing in AProduto.Ingredientes do
  begin
    FDM.FQuery.SQL.Text :=
      'INSERT INTO produtoIngredientes (idProduto, idIngrediente) ' +
      'VALUES (:idProduto, :idIngrediente)';
    FDM.FQuery.ParamByName('idProduto').AsInteger    := AIdProduto;
    FDM.FQuery.ParamByName('idIngrediente').AsInteger := Ing.Id;
    FDM.FQuery.ExecSQL;
  end;
end;


function TProdutoRepository.GetAll: TObjectList<TProduto>;
var
  Mapa: TDictionary<Integer, TProduto>;
  Prod: TProduto;
  Ing: TIngrediente;
  IdProd: Integer;
begin
  Result := TObjectList<TProduto>.Create;
  Mapa := TDictionary<Integer, TProduto>.Create;
  try
    // Query 1: todos os produtos
    FDM.FQuery.SQL.Text := 'SELECT * FROM produtos';
    FDM.FQuery.Open;
    while not FDM.FQuery.Eof do
    begin
      Prod := TProduto.Create;
      Prod.Id         := FDM.FQuery.FieldByName('id').AsInteger;
      Prod.Nome       := FDM.FQuery.FieldByName('nome').AsString;
      Prod.ValorBase  := FDM.FQuery.FieldByName('valorBase').AsFloat;
      Prod.IdCategoria := FDM.FQuery.FieldByName('idCategoria').AsInteger;
      Result.Add(Prod);
      Mapa.Add(Prod.Id, Prod);    // índice pra costurar os ingredientes depois
      FDM.FQuery.Next;
    end;
    FDM.FQuery.Close;

    // Query 2: TODOS os vínculos de uma vez (1 query, não N)
    FDM.FQuery.SQL.Text :=
      'SELECT pi.idProduto, i.* FROM ingredientes i ' +
      'JOIN produtoIngredientes pi ON pi.idIngrediente = i.id';
    FDM.FQuery.Open;
    while not FDM.FQuery.Eof do
    begin
      IdProd := FDM.FQuery.FieldByName('idProduto').AsInteger;
      if Mapa.TryGetValue(IdProd, Prod) then   // acha o produto dono em O(1)
      begin
        Ing := TIngrediente.Create;
        Ing.Id    := FDM.FQuery.FieldByName('id').AsInteger;
        Ing.Nome  := FDM.FQuery.FieldByName('nome').AsString;
        Ing.Valor := FDM.FQuery.FieldByName('valor').AsFloat;
        Prod.Ingredientes.Add(Ing);
      end;
      FDM.FQuery.Next;
    end;
    FDM.FQuery.Close;
  finally
    Mapa.Free;   // libera só o dicionário, não os produtos (esses vão no Result)
  end;
end;

function TProdutoRepository.GetById(AId: Integer): TProduto;
begin
  Result := nil;
  FDM.FQuery.SQL.Text := 'SELECT * FROM produtos WHERE id = :id';
  FDM.FQuery.ParamByName('id').AsInteger := AId;
  FDM.FQuery.Open;
  try
    if not FDM.FQuery.IsEmpty then
    begin
      Result := TProduto.Create;
      Result.Id          := FDM.FQuery.FieldByName('id').AsInteger;
      Result.Nome        := FDM.FQuery.FieldByName('nome').AsString;
      Result.ValorBase   := FDM.FQuery.FieldByName('valorBase').AsFloat;
      Result.IdCategoria  := FDM.FQuery.FieldByName('idCategoria').AsInteger;
    end;
  finally
    FDM.FQuery.Close;
  end;

  if Assigned(Result) then
    CarregarIngredientes(Result);   // segunda query pra montar a lista
end;

function TProdutoRepository.Insert(AObj: TProduto): Integer;
begin
  FDM.Conexao.StartTransaction;
  try
    FDM.FQuery.SQL.Text :=
      'INSERT INTO produtos (nome, valorBase, idCategoria) ' +
      'VALUES (:nome, :valorBase, :idCategoria)';
    FDM.FQuery.ParamByName('nome').AsString       := AObj.Nome;
    FDM.FQuery.ParamByName('valorBase').AsFloat   := AObj.ValorBase;
    FDM.FQuery.ParamByName('idCategoria').AsInteger := AObj.IdCategoria;
    FDM.FQuery.ExecSQL;

    FDM.FQuery.SQL.Text := 'SELECT last_insert_rowid() AS id';
    FDM.FQuery.Open;
    Result := FDM.FQuery.FieldByName('id').AsInteger;
    FDM.FQuery.Close;

    GravarIngredientes(Result, AObj);

    FDM.Conexao.Commit;
  except
    FDM.Conexao.Rollback;
    raise;
  end;
end;

procedure TProdutoRepository.Update(AObj: TProduto);
begin
  FDM.Conexao.StartTransaction;
  try
    FDM.FQuery.SQL.Text :=
      'UPDATE produtos SET nome = :nome, valorBase = :valorBase, ' +
      'idCategoria = :idCategoria WHERE id = :id';
    FDM.FQuery.ParamByName('nome').AsString        := AObj.Nome;
    FDM.FQuery.ParamByName('valorBase').AsFloat    := AObj.ValorBase;
    FDM.FQuery.ParamByName('idCategoria').AsInteger := AObj.IdCategoria;
    FDM.FQuery.ParamByName('id').AsInteger          := AObj.Id;
    FDM.FQuery.ExecSQL;

    // estratégia simples: apaga os vínculos e regrava
    FDM.FQuery.SQL.Text := 'DELETE FROM produtoIngredientes WHERE idProduto = :id';
    FDM.FQuery.ParamByName('id').AsInteger := AObj.Id;
    FDM.FQuery.ExecSQL;

    GravarIngredientes(AObj.Id, AObj);

    FDM.Conexao.Commit;
  except
    FDM.Conexao.Rollback;
    raise;
  end;
end;

end.
