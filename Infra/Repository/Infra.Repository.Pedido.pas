unit Infra.Repository.Pedido;

interface

uses
  System.Generics.Collections,
  Infra.Repository.Generic, Model.Classes.Pedido,
  Model.Classes.PedidoProduto, Model.Classes.PedidoProdutoIngrediente;

type
  TPedidoRepository = class(TRepositoryGeneric<TPedido>)
  private
    procedure GravarProdutos(AIdPedido: Integer; APedido: TPedido);
    procedure GravarIngredientes(AIdPedido, AIdPedidoProduto: Integer; AItem: TPedidoProduto);
    procedure CarregarProdutos(APedido: TPedido);
    procedure CarregarIngredientes(AItem: TPedidoProduto);
  public
    constructor Create;
    function GetById(AId: Integer): TPedido;
    function Insert(AObj: TPedido): Integer;
    procedure AtualizarStatus(AId: Integer; const AStatus: string);
    function GetPorStatus(const AStatus: string): TObjectList<TPedido>;
    function Update(AObj: TPedido): Boolean;

  end;

implementation

uses
  System.SysUtils, Data.DB,System.DateUtils;

constructor TPedidoRepository.Create;
begin
  inherited Create('pedidos');
end;


function TPedidoRepository.Update(AObj: TPedido): Boolean;
begin
  FDM.Conexao.StartTransaction;
  try
    // 1. atualiza o cabeçalho
    FDM.FQuery.SQL.Text :=
      'UPDATE pedidos SET idCliente = :idCliente, valorTotal = :valorTotal, ' +
      'desconto = :desconto WHERE id = :id AND status = :status';
    FDM.FQuery.ParamByName('idCliente').AsInteger := AObj.IdCliente;
    FDM.FQuery.ParamByName('valorTotal').AsFloat  := AObj.ValorTotal;
    FDM.FQuery.ParamByName('desconto').AsFloat    := AObj.Desconto;
    FDM.FQuery.ParamByName('id').AsInteger        := AObj.Id;
    FDM.FQuery.ParamByName('status').AsString     := 'aberto';   // só edita aberto
    FDM.FQuery.ExecSQL;

    // 2. apaga os filhos antigos (adicionais primeiro, FK)
    FDM.FQuery.SQL.Text := 'DELETE FROM pedidoProdutoIngredientes WHERE idPedido = :id';
    FDM.FQuery.ParamByName('id').AsInteger := AObj.Id;
    FDM.FQuery.ExecSQL;

    FDM.FQuery.SQL.Text := 'DELETE FROM pedidoProdutos WHERE idPedido = :id';
    FDM.FQuery.ParamByName('id').AsInteger := AObj.Id;
    FDM.FQuery.ExecSQL;

    // 3. regrava os filhos novos (reusa o que já existe)
    GravarProdutos(AObj.Id, AObj);

    FDM.Conexao.Commit;
    Result := True;
  except
    FDM.Conexao.Rollback;
    raise;
  end;
end;
{ Gravação }

procedure TPedidoRepository.GravarIngredientes(AIdPedido, AIdPedidoProduto: Integer; AItem: TPedidoProduto);
var
  Ing: TPedidoProdutoIngrediente;
begin
  for Ing in AItem.Ingredientes do
  begin
    Ing.IdPedido := AIdPedido;
    Ing.IdPedidoProduto := AIdPedidoProduto;   // <- adiciona esta linha
    FDM.FQuery.SQL.Text :=
      'INSERT INTO pedidoProdutoIngredientes ' +
      '(idPedido, idPedidoProduto, idIngrediente, nomeIngrediente, valor, tipo) ' +
      'VALUES (:idPedido, :idPedidoProduto, :idIngrediente, :nomeIngrediente, :valor, :tipo)';
    FDM.FQuery.ParamByName('idPedido').AsInteger        := AIdPedido;
    FDM.FQuery.ParamByName('idPedidoProduto').AsInteger := AIdPedidoProduto;
    FDM.FQuery.ParamByName('idIngrediente').AsInteger   := Ing.IdIngrediente;
    FDM.FQuery.ParamByName('nomeIngrediente').AsString  := Ing.NomeIngrediente;
    FDM.FQuery.ParamByName('valor').AsFloat             := Ing.Valor;
    FDM.FQuery.ParamByName('tipo').AsString             := Ing.Tipo;
    FDM.FQuery.ExecSQL;
  end;
end;

procedure TPedidoRepository.GravarProdutos(AIdPedido: Integer; APedido: TPedido);
var
  Item: TPedidoProduto;
  IdItem: Integer;
begin
  for Item in APedido.Produtos do
  begin
    Item.IdPedido := AIdPedido;
    FDM.FQuery.SQL.Text :=
      'INSERT INTO pedidoProdutos ' +
      '(idPedido, idProduto, nomeProduto, valorUnitario, quantidade, valorTotal) ' +
      'VALUES (:idPedido, :idProduto, :nomeProduto, :valorUnitario, :quantidade, :valorTotal)';
    FDM.FQuery.ParamByName('idPedido').AsInteger      := AIdPedido;
    FDM.FQuery.ParamByName('idProduto').AsInteger     := Item.IdProduto;
    FDM.FQuery.ParamByName('nomeProduto').AsString    := Item.NomeProduto;
    FDM.FQuery.ParamByName('valorUnitario').AsFloat   := Item.ValorUnitario;
    FDM.FQuery.ParamByName('quantidade').AsInteger    := Item.Quantidade;
    FDM.FQuery.ParamByName('valorTotal').AsFloat      := Item.ValorTotal;
    FDM.FQuery.ExecSQL;

    // id do item recém-criado, pra vincular os adicionais
    FDM.FQuery.SQL.Text := 'SELECT last_insert_rowid() AS id';
    FDM.FQuery.Open;
    IdItem := FDM.FQuery.FieldByName('id').AsInteger;
    FDM.FQuery.Close;

    GravarIngredientes(AIdPedido, IdItem, Item);
  end;
end;

function TPedidoRepository.Insert(AObj: TPedido): Integer;
begin
  FDM.Conexao.StartTransaction;
  try
    FDM.FQuery.SQL.Text :=
      'INSERT INTO pedidos (idCliente, data, status, valorTotal, desconto) ' +
      'VALUES (:idCliente, :data, :status, :valorTotal, :desconto)';

    if AObj.IdCliente > 0 then
    FDM.FQuery.ParamByName('idCliente').AsInteger := AObj.IdCliente
  else
    FDM.FQuery.ParamByName('idCliente').AsInteger := 1;

  // data: garante valor (o front pode mandar vazio)
  if AObj.Data = '' then
    AObj.Data := DateToISO8601(Now);
  FDM.FQuery.ParamByName('data').AsString := AObj.Data;

  FDM.FQuery.ParamByName('status').AsString    := AObj.Status;
  FDM.FQuery.ParamByName('valorTotal').AsFloat := AObj.ValorTotal;
  FDM.FQuery.ParamByName('desconto').AsFloat   := AObj.Desconto;
    FDM.FQuery.ExecSQL;

    FDM.FQuery.SQL.Text := 'SELECT last_insert_rowid() AS id';
    FDM.FQuery.Open;
    Result := FDM.FQuery.FieldByName('id').AsInteger;
    FDM.FQuery.Close;

    GravarProdutos(Result, AObj);

    FDM.Conexao.Commit;
  except
    FDM.Conexao.Rollback;
    raise;
  end;
end;

{ Leitura }

procedure TPedidoRepository.CarregarIngredientes(AItem: TPedidoProduto);
var
  Ing: TPedidoProdutoIngrediente;
begin
  FDM.FQuery.SQL.Text :=
    'SELECT * FROM pedidoProdutoIngredientes WHERE idPedidoProduto = :id';
  FDM.FQuery.ParamByName('id').AsInteger := AItem.Id;
  FDM.FQuery.Open;
  try
    while not FDM.FQuery.Eof do
    begin
      Ing := TPedidoProdutoIngrediente.Create;
      Ing.Id              := FDM.FQuery.FieldByName('id').AsInteger;
      Ing.IdPedido        := FDM.FQuery.FieldByName('idPedido').AsInteger;
      Ing.IdPedidoProduto := FDM.FQuery.FieldByName('idPedidoProduto').AsInteger;
      Ing.IdIngrediente   := FDM.FQuery.FieldByName('idIngrediente').AsInteger;
      Ing.NomeIngrediente := FDM.FQuery.FieldByName('nomeIngrediente').AsString;
      Ing.Valor           := FDM.FQuery.FieldByName('valor').AsFloat;
      Ing.Tipo            := FDM.FQuery.FieldByName('tipo').AsString;
      AItem.Ingredientes.Add(Ing);
      FDM.FQuery.Next;
    end;
  finally
    FDM.FQuery.Close;
  end;
end;

procedure TPedidoRepository.CarregarProdutos(APedido: TPedido);
var
  Item: TPedidoProduto;
begin
  // lê todos os itens primeiro e fecha a query (evita query aninhada no mesmo FQuery)
  FDM.FQuery.SQL.Text := 'SELECT * FROM pedidoProdutos WHERE idPedido = :id';
  FDM.FQuery.ParamByName('id').AsInteger := APedido.Id;
  FDM.FQuery.Open;
  while not FDM.FQuery.Eof do
  begin
    Item := TPedidoProduto.Create;
    Item.Id            := FDM.FQuery.FieldByName('id').AsInteger;
    Item.IdPedido      := FDM.FQuery.FieldByName('idPedido').AsInteger;
    Item.IdProduto     := FDM.FQuery.FieldByName('idProduto').AsInteger;
    Item.NomeProduto   := FDM.FQuery.FieldByName('nomeProduto').AsString;
    Item.ValorUnitario := FDM.FQuery.FieldByName('valorUnitario').AsFloat;
    Item.Quantidade    := FDM.FQuery.FieldByName('quantidade').AsInteger;
    Item.ValorTotal    := FDM.FQuery.FieldByName('valorTotal').AsFloat;
    APedido.Produtos.Add(Item);
    FDM.FQuery.Next;
  end;
  FDM.FQuery.Close;

  // agora os adicionais de cada item (FQuery já livre)
  for Item in APedido.Produtos do
    CarregarIngredientes(Item);
end;

function TPedidoRepository.GetById(AId: Integer): TPedido;
begin
  Result := nil;
  FDM.FQuery.SQL.Text := 'SELECT * FROM pedidos WHERE id = :id';
  FDM.FQuery.ParamByName('id').AsInteger := AId;
  FDM.FQuery.Open;
  try
    if not FDM.FQuery.IsEmpty then
    begin
      Result := TPedido.Create;
      Result.Id         := FDM.FQuery.FieldByName('id').AsInteger;
      Result.IdCliente  := FDM.FQuery.FieldByName('idCliente').AsInteger;
      Result.Data       := FDM.FQuery.FieldByName('data').AsString;
      Result.Status     := FDM.FQuery.FieldByName('status').AsString;
      Result.ValorTotal := FDM.FQuery.FieldByName('valorTotal').AsFloat;
      Result.Desconto   := FDM.FQuery.FieldByName('desconto').AsFloat;
    end;
  finally
    FDM.FQuery.Close;
  end;

  if Assigned(Result) then
    CarregarProdutos(Result);
end;


function TPedidoRepository.GetPorStatus(const AStatus: string): TObjectList<TPedido>;
var
  Ped: TPedido;
begin
  Result := TObjectList<TPedido>.Create;
  FDM.FQuery.SQL.Text := 'SELECT * FROM pedidos WHERE status = :status ORDER BY id DESC';
  FDM.FQuery.ParamByName('status').AsString := AStatus;
  FDM.FQuery.Open;
  try
    while not FDM.FQuery.Eof do
    begin
      Ped := TPedido.Create;
      Ped.Id         := FDM.FQuery.FieldByName('id').AsInteger;
      Ped.IdCliente  := FDM.FQuery.FieldByName('idCliente').AsInteger;
      Ped.Data       := FDM.FQuery.FieldByName('data').AsString;
      Ped.Status     := FDM.FQuery.FieldByName('status').AsString;
      Ped.ValorTotal := FDM.FQuery.FieldByName('valorTotal').AsFloat;
      Ped.Desconto   := FDM.FQuery.FieldByName('desconto').AsFloat;
      Result.Add(Ped);
      FDM.FQuery.Next;
    end;
  finally
    FDM.FQuery.Close;
  end;
end;

procedure TPedidoRepository.AtualizarStatus(AId: Integer; const AStatus: string);
begin
  FDM.FQuery.SQL.Text := 'UPDATE pedidos SET status = :status WHERE id = :id';
  FDM.FQuery.ParamByName('status').AsString := AStatus;
  FDM.FQuery.ParamByName('id').AsInteger := AId;
  FDM.FQuery.ExecSQL;
end;

end.
