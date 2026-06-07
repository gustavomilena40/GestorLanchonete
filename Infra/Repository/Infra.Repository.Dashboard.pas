unit Infra.Repository.Dashboard;

interface

uses
  Infra.Repository.Generic, Model.Classes.Dashboard;

type
  TDashboardRepository = class(TRepositoryGeneric<TDashboard>)
  private
    procedure CarregarResumo(ADash: TDashboard; const AInicio, AFimExclusivo: string);
    procedure CarregarProdutos(ADash: TDashboard; const AInicio, AFimExclusivo: string);
    procedure CarregarIngredientes(ADash: TDashboard; const AInicio, AFimExclusivo: string);
  public
    constructor Create;
    // periodo: AInicio (>=) e AFimExclusivo (<) ja tratados pelo controller
    function GetDashboard(const AInicio, AFimExclusivo: string): TDashboard;
  end;

implementation

uses
  System.SysUtils;

constructor TDashboardRepository.Create;
begin
  // herda do generic so para reusar FDM/FQuery; a tabela base nao e usada nos selects
  inherited Create('pedidos');
end;

{ Resumo: total de pedidos, faturamento, descontos (so pagos no periodo) }

procedure TDashboardRepository.CarregarResumo(ADash: TDashboard;
  const AInicio, AFimExclusivo: string);
begin
  FDM.FQuery.SQL.Text :=
    'SELECT ' +
    '  COUNT(*)                       AS qtd, ' +
    '  COALESCE(SUM(valorTotal), 0)   AS faturamento, ' +
    '  COALESCE(SUM(desconto), 0)     AS descontos ' +
    'FROM pedidos ' +
    'WHERE status = ''pago'' ' +
    '  AND data >= :inicio AND data < :fim';
  FDM.FQuery.ParamByName('inicio').AsString := AInicio;
  FDM.FQuery.ParamByName('fim').AsString    := AFimExclusivo;
  FDM.FQuery.Open;
  try
    ADash.TotalPedidos := FDM.FQuery.FieldByName('qtd').AsInteger;
    ADash.Faturamento  := FDM.FQuery.FieldByName('faturamento').AsFloat;
    ADash.Descontos    := FDM.FQuery.FieldByName('descontos').AsFloat;

    // ticket medio calculado aqui (evita divisao por zero)
    if ADash.TotalPedidos > 0 then
      ADash.TicketMedio := ADash.Faturamento / ADash.TotalPedidos
    else
      ADash.TicketMedio := 0;
  finally
    FDM.FQuery.Close;
  end;
end;

{ Produtos mais vendidos: agrupa os itens vendidos por nome (so pagos no periodo) }

procedure TDashboardRepository.CarregarProdutos(ADash: TDashboard;
  const AInicio, AFimExclusivo: string);
var
  Prod: TDashboardProduto;
begin
  FDM.FQuery.SQL.Text :=
    'SELECT ' +
    '  pp.nomeProduto              AS nome, ' +
    '  SUM(pp.quantidade)          AS qtd, ' +
    '  SUM(pp.valorTotal)          AS total ' +
    'FROM pedidoProdutos pp ' +
    'JOIN pedidos p ON p.id = pp.idPedido ' +
    'WHERE p.status = ''pago'' ' +
    '  AND p.data >= :inicio AND p.data < :fim ' +
    'GROUP BY pp.nomeProduto ' +
    'ORDER BY qtd DESC';
  FDM.FQuery.ParamByName('inicio').AsString := AInicio;
  FDM.FQuery.ParamByName('fim').AsString    := AFimExclusivo;
  FDM.FQuery.Open;
  try
    while not FDM.FQuery.Eof do
    begin
      Prod := TDashboardProduto.Create;
      Prod.Nome       := FDM.FQuery.FieldByName('nome').AsString;
      Prod.Quantidade := FDM.FQuery.FieldByName('qtd').AsInteger;
      Prod.Total      := FDM.FQuery.FieldByName('total').AsFloat;
      ADash.Produtos.Add(Prod);
      FDM.FQuery.Next;
    end;
  finally
    FDM.FQuery.Close;
  end;
end;

{ Ingredientes mais utilizados (consumo real):
  - composicao dos produtos vendidos: para cada item vendido, os ingredientes da
    ficha tecnica (produtoIngredientes) multiplicados pela quantidade vendida;
  - + adicionais lancados no pedido (pedidoProdutoIngredientes, tipo 'adicional').
  As duas fontes sao unidas (UNION ALL) e agrupadas por nome, somando as quantidades. }

procedure TDashboardRepository.CarregarIngredientes(ADash: TDashboard;
  const AInicio, AFimExclusivo: string);
var
  Ing: TDashboardIngrediente;
begin
  FDM.FQuery.SQL.Text :=
    'SELECT nome, SUM(qtd) AS qtd FROM ( ' +

    // (1) composicao dos produtos vendidos: ingrediente x quantidade vendida
    '  SELECT i.nome AS nome, SUM(pp.quantidade) AS qtd ' +
    '  FROM pedidoProdutos pp ' +
    '  JOIN pedidos p           ON p.id = pp.idPedido ' +
    '  JOIN produtoIngredientes pi ON pi.idProduto = pp.idProduto ' +
    '  JOIN ingredientes i      ON i.id = pi.idIngrediente ' +
    '  WHERE p.status = ''pago'' AND p.data >= :inicio AND p.data < :fim ' +
    '  GROUP BY i.nome ' +

    '  UNION ALL ' +

    // (2) adicionais lancados nos pedidos
    '  SELECT ppi.nomeIngrediente AS nome, COUNT(*) AS qtd ' +
    '  FROM pedidoProdutoIngredientes ppi ' +
    '  JOIN pedidos p ON p.id = ppi.idPedido ' +
    '  WHERE p.status = ''pago'' AND p.data >= :inicio AND p.data < :fim ' +
    '    AND ppi.tipo = ''adicional'' ' +
    '  GROUP BY ppi.nomeIngrediente ' +

    ') ' +
    'GROUP BY nome ' +
    'ORDER BY qtd DESC';
  FDM.FQuery.ParamByName('inicio').AsString := AInicio;
  FDM.FQuery.ParamByName('fim').AsString    := AFimExclusivo;
  FDM.FQuery.Open;
  try
    while not FDM.FQuery.Eof do
    begin
      Ing := TDashboardIngrediente.Create;
      Ing.Nome       := FDM.FQuery.FieldByName('nome').AsString;
      Ing.Quantidade := FDM.FQuery.FieldByName('qtd').AsInteger;
      ADash.Ingredientes.Add(Ing);
      FDM.FQuery.Next;
    end;
  finally
    FDM.FQuery.Close;
  end;
end;

function TDashboardRepository.GetDashboard(const AInicio, AFimExclusivo: string): TDashboard;
begin
  Result := TDashboard.Create;
  try
    CarregarResumo(Result, AInicio, AFimExclusivo);
    CarregarProdutos(Result, AInicio, AFimExclusivo);
    CarregarIngredientes(Result, AInicio, AFimExclusivo);
  except
    Result.Free;
    raise;
  end;
end;

end.
