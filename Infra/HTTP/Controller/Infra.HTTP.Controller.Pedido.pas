unit Infra.HTTP.Controller.Pedido;
  //regras de calculo separadas na camada de controller para ganho de agilidade
//regras de descontos fixas de acorod com espessíficicações do teste
//o correto seria um cadastro mais elaborado de combos e promoções
//mas não se encaixa no escopo do teste
interface

uses
  Horse,
  Model.Classes.Pedido;

type
  TPedidoController = class
  private
    class procedure GetAbertos(Req: THorseRequest; Res: THorseResponse); static;
    class procedure Pagar(Req: THorseRequest; Res: THorseResponse); static;
    class procedure Update(Req: THorseRequest; Res: THorseResponse); static;
  public
    class procedure RegisterRoutes;

    class procedure GetAll(Req: THorseRequest; Res: THorseResponse);
    class procedure GetById(Req: THorseRequest; Res: THorseResponse);
    class procedure Create(Req: THorseRequest; Res: THorseResponse);
    class procedure Delete(Req: THorseRequest; Res: THorseResponse);


    class procedure CalcularValores(APedido: TPedido);
    class function CalcularDesconto(APedido: TPedido): Double;
    class procedure ProcessarPromocoes(APedido: TPedido);
  end;

implementation

uses
  System.SysUtils, System.DateUtils, System.Generics.Collections, REST.Json,
  Infra.Repository.Pedido, Infra.Repository.Produto, Infra.Repository.Ingrediente,
  Infra.Repository.Cliente,
  Model.Classes.PedidoProduto, Model.Classes.PedidoProdutoIngrediente,
  Model.Classes.Produto, Model.Classes.Ingrediente, Model.Classes.Cliente;

const
  // nomes usados na regra do refri grátis (ajuste conforme seu cadastro)
  NOME_XSALADA  = 'X-Salada';
  NOME_BATATA   = 'Batata Frita';
  NOME_REFRI    = 'Refrigerante';

  DESCONTO_VALOR_MINIMO = 50.0;   // acima disso, 3%
  PERC_DESCONTO_VALOR   = 0.03;   // 3%
  PERC_DESCONTO_FIEL    = 0.05;   // +5% se cliente > 6 meses
  MESES_FIDELIDADE      = 6;

{ Rotas }

class procedure TPedidoController.RegisterRoutes;
begin
  THorse.Get   ('/pedidos/abertos', GetAbertos);   // ANTES de /:id
  THorse.Get   ('/pedidos',         GetAll);
  THorse.Get   ('/pedidos/:id',     GetById);
  THorse.Post  ('/pedidos',         Create);
  THorse.Put   ('/pedidos/:id/pagar', Pagar);
  THorse.Delete('/pedidos/:id',     Delete);
  THorse.Put('/pedidos/:id', Update);
end;

class procedure TPedidoController.Update(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TPedidoRepository;
  Pedido: TPedido;
begin
  Pedido := TJson.JsonToObject<TPedido>(Req.Body);
  try
    Pedido.Id := Req.Params['id'].ToInteger;   // o id vem da URL, manda na model
    Pedido.Status := 'aberto';

    try
      CalcularValores(Pedido);
      ProcessarPromocoes(Pedido);
      Pedido.Desconto := CalcularDesconto(Pedido);
    except
      on E: Exception do
      begin
        Res.Send(Format('{"error":"%s"}', [E.Message])).Status(400);
        Exit;
      end;
    end;

    Repo := TPedidoRepository.Create;
    try
      Repo.Update(Pedido);
      Res.Send(TJson.ObjectToJsonString(Pedido)).Status(200);
    finally
      Repo.Free;
    end;
  finally
    Pedido.Free;
  end;
end;

class procedure TPedidoController.CalcularValores(APedido: TPedido);
var
  RepoProduto: TProdutoRepository;
  RepoIngrediente: TIngredienteRepository;
  Item: TPedidoProduto;
  Adicional: TPedidoProdutoIngrediente;
  Produto: TProduto;
  Ingrediente: TIngrediente;
  ValorItem: Double;
begin
  RepoProduto := TProdutoRepository.Create;
  RepoIngrediente := TIngredienteRepository.Create;
  try
    APedido.ValorTotal := 0;

    for Item in APedido.Produtos do
    begin
      Produto := RepoProduto.GetById(Item.IdProduto);
      if not Assigned(Produto) then
        raise Exception.CreateFmt('Produto %d nao encontrado', [Item.IdProduto]);
      try
        // dentro do CalcularValores, troca o bloco do valor unitário:
        Item.NomeProduto := Produto.Nome;

        if Produto.TipoPreco then          // preço manual
          ValorItem := Produto.ValorBase
        else                               // preço por ingredientes
        begin
          ValorItem := 0;
          for Ingrediente in Produto.Ingredientes do
            ValorItem := ValorItem + Ingrediente.Valor;
        end;

        Item.ValorUnitario := ValorItem;

        if Produto.Ingredientes.Count > 0 then
        begin
          ValorItem := 0;
          for Ingrediente in Produto.Ingredientes do
            ValorItem := ValorItem + Ingrediente.Valor;
        end
        else
          ValorItem := Produto.ValorBase;

        Item.ValorUnitario := ValorItem;
      finally
        Produto.Free;
      end;

      for Adicional in Item.Ingredientes do
      begin
        Adicional.IdPedido := APedido.Id;   // desnormalizado

        if Adicional.Tipo = 'adicional' then
        begin
          Ingrediente := RepoIngrediente.GetById(Adicional.IdIngrediente);
          if Assigned(Ingrediente) then
          try
            Adicional.NomeIngrediente := Ingrediente.Nome;
            Adicional.Valor := Ingrediente.Valor;
            Item.ValorUnitario := Item.ValorUnitario + Ingrediente.Valor;
          finally
            Ingrediente.Free;
          end;
        end;
       end;

      Item.ValorTotal := Item.ValorUnitario * Item.Quantidade;
      APedido.ValorTotal := APedido.ValorTotal + Item.ValorTotal;
    end;
  finally
    RepoProduto.Free;
    RepoIngrediente.Free;
  end;
end;

// Calcula o desconto sobre o valorTotal já calculado.
// 3% se total > R$50; +5% se cliente cadastrado há mais de 6 meses.
class function TPedidoController.CalcularDesconto(APedido: TPedido): Double;
var
  RepoCliente: TClienteRepository;
  Cliente: TCliente;
  Perc: Double;
  DataCadastro: TDateTime;
  ClienteFiel: Boolean;
begin
  Perc := 0;

  // 3% acima do valor mínimo
  if APedido.ValorTotal > DESCONTO_VALOR_MINIMO then
    Perc := Perc + PERC_DESCONTO_VALOR;

  // +5% se cliente fiel (> 6 meses), só se já tem o desconto de valor
  // (o requisito diz "e mais 5%", indicando que soma ao caso anterior)
  if Perc > 0 then
  begin
    ClienteFiel := False;
    RepoCliente := TClienteRepository.Create;
    try
      Cliente := RepoCliente.GetById(APedido.IdCliente);
      if Assigned(Cliente) then
      try
        if TryStrToDate(Cliente.DataCadastro, DataCadastro) or
           TryISO8601ToDate(Cliente.DataCadastro, DataCadastro) then
        begin
          if MonthsBetween(Now, DataCadastro) > MESES_FIDELIDADE then
            ClienteFiel := True;
        end;
      finally
        Cliente.Free;
      end;
    finally
      RepoCliente.Free;
    end;

    if ClienteFiel then
      Perc := Perc + PERC_DESCONTO_FIEL;
  end;

  Result := APedido.ValorTotal * Perc;
end;

class procedure TPedidoController.ProcessarPromocoes(APedido: TPedido);
var
  Item: TPedidoProduto;
  TemXSalada, TemBatata, TemRefriGratis: Boolean;
begin
  TemXSalada := False;
  TemBatata := False;
  TemRefriGratis := False;

  for Item in APedido.Produtos do
  begin
    if SameText(Item.NomeProduto, NOME_XSALADA) then TemXSalada := True;
    if SameText(Item.NomeProduto, NOME_BATATA)  then TemBatata := True;
    if SameText(Item.NomeProduto, NOME_REFRI) and (Item.ValorTotal = 0) then
      TemRefriGratis := True;
  end;

  // se mandou refri grátis mas não tem direito -> promoção inválida
  if TemRefriGratis and not (TemXSalada and TemBatata) then
    raise Exception.Create(
      'Refrigerante gratis invalido: requer X-Salada e Batata Frita no pedido');
end;

class procedure TPedidoController.Create(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TPedidoRepository;
  Pedido: TPedido;
begin
  Pedido := TJson.JsonToObject<TPedido>(Req.Body);
  try
    if Pedido.Data = '' then
      Pedido.Data := DateToISO8601(Now);
    if Pedido.Status = '' then
      Pedido.Status := 'aberto';

    try
      CalcularValores(Pedido);
      ProcessarPromocoes(Pedido);          // agora valida, não adiciona
      Pedido.Desconto := CalcularDesconto(Pedido);
    except
      on E: Exception do
      begin
        Res.Send(Format('{"error":"%s"}', [E.Message])).Status(400);
        Exit;
      end;
    end;

    Repo := TPedidoRepository.Create;
    try
      Pedido.Id := Repo.Insert(Pedido);
      Res.Send(TJson.ObjectToJsonString(Pedido)).Status(201);
    finally
      Repo.Free;
    end;
  finally
    Pedido.Free;
  end;
end;
class procedure TPedidoController.GetAll(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TPedidoRepository;
  Lista: TObjectList<TPedido>;
begin
  Repo := TPedidoRepository.Create;
  try
    Lista := Repo.GetAll;
    try
      Res.Send(TJson.ObjectToJsonString(Lista)).Status(200);
    finally
      Lista.Free;
    end;
  finally
    Repo.Free;
  end;
end;

class procedure TPedidoController.GetById(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TPedidoRepository;
  Pedido: TPedido;
begin
  Repo := TPedidoRepository.Create;
  try
    Pedido := Repo.GetById(Req.Params['id'].ToInteger);
    if Assigned(Pedido) then
    try
      Res.Send(TJson.ObjectToJsonString(Pedido)).Status(200);
    finally
      Pedido.Free;
    end
    else
      Res.Send('{"error":"Pedido nao encontrado"}').Status(404);
  finally
    Repo.Free;
  end;
end;

class procedure TPedidoController.Delete(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TPedidoRepository;
begin
  Repo := TPedidoRepository.Create;
  try
    Repo.Delete(Req.Params['id'].ToInteger);
    Res.Send('{"message":"Pedido excluido"}').Status(200);
  finally
    Repo.Free;
  end;
end;

class procedure TPedidoController.GetAbertos(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TPedidoRepository;
  Lista: TObjectList<TPedido>;
begin
  Repo := TPedidoRepository.Create;
  try
    Lista := Repo.GetPorStatus('aberto');
    try
      Res.Send(TJson.ObjectToJsonString(Lista)).Status(200);
    finally
      Lista.Free;
    end;
  finally
    Repo.Free;
  end;
end;

class procedure TPedidoController.Pagar(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TPedidoRepository;
begin
  Repo := TPedidoRepository.Create;
  try
    Repo.AtualizarStatus(Req.Params['id'].ToInteger, 'pago');
    Res.Send('{"message":"Pedido pago"}').Status(200);
  finally
    Repo.Free;
  end;
end;

end.
