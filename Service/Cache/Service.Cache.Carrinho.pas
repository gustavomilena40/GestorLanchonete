unit Service.Cache.Carrinho;

interface

uses
  System.Generics.Collections,
  Model.Classes.Produto, Model.Classes.Ingrediente,
  Model.Classes.Pedido, Model.Classes.PedidoProduto,
  Model.Classes.PedidoProdutoIngrediente,
  Model.Classes.Cliente;

type
  TCarrinho = class
  private
    FPedido: TPedido;     // o carrinho E dono deste pedido em construcao
    FCliente: TCliente;   // cliente selecionado (REF, nao liberar - vem do cache/busca)

    function GetItens: TObjectList<TPedidoProduto>;
    function CopiarProdutoParaItem(AProduto: TProduto;
      const AAdicionais: TArray<TIngrediente>): TPedidoProduto;
    function TemProdutoPorNome(const ANome: string): Boolean;   // helper interno
    function ValorRefriBrinde: Double;                          // valor do brinde p/ abater
    function ClienteFiel: Boolean;
  public
    constructor Create;
    destructor Destroy; override;

    // --- itens ---
    function AddProduto(AProduto: TProduto;
      const AAdicionais: TArray<TIngrediente> = nil): TPedidoProduto;
    procedure RemoverItem(AItem: TPedidoProduto);
    procedure Limpar;
    procedure CarregarPedido(APedido: TPedido);

    // --- estado / valores ---
    function Subtotal: Double;
    function Desconto: Double;
    function Total: Double;
    function QuantidadeItens: Integer;
    function Vazio: Boolean;
    function EmEdicao: Boolean;

    // --- promocao do refri brinde ---
    function TemDireitoRefri: Boolean;     // pedido tem X-Salada + Batata?
    function TemRefriBrinde: Boolean;      // ja existe o brinde no carrinho? (so o marcado)
    function AddRefriBrinde(AProduto: TProduto): TPedidoProduto;  // adiciona marcando o brinde
    procedure RemoverRefriBrinde;          // remove so o brinde (nao toca refri avulso)

    // --- cliente ---
    procedure SetCliente(ACliente: TCliente);
    function Cliente: TCliente;

    property Itens: TObjectList<TPedidoProduto> read GetItens;
    property Pedido: TPedido read FPedido;
  end;

const
  // nomes da regra de promocao (hardcode por nome - decisao consciente)
  PROMO_XSALADA = 'X-Salada';
  PROMO_BATATA  = 'Batata Frita';
  PROMO_REFRI   = 'Refrigerante';

  // regras de desconto (espelham o back)
  DESCONTO_VALOR_MINIMO = 50.0;
  PERC_DESCONTO_VALOR   = 0.03;   // 3% acima do minimo
  PERC_DESCONTO_FIEL    = 0.05;   // +5% se cliente fiel
  MESES_FIDELIDADE      = 6;

implementation

uses
  System.SysUtils, System.DateUtils;

{ TCarrinho }

constructor TCarrinho.Create;
begin
  inherited;
  FPedido := TPedido.Create;     // pedido vazio em construcao
  FPedido.Status := 'aberto';
  FCliente := nil;
end;

destructor TCarrinho.Destroy;
begin
  FPedido.Free;   // leva os itens (OwnsObjects) junto
  // FCliente NAO e liberado (referencia ao cache/busca)
  inherited;
end;

{ ===== Itens ===== }

function TCarrinho.GetItens: TObjectList<TPedidoProduto>;
begin
  Result := FPedido.Produtos;
end;

function TCarrinho.CopiarProdutoParaItem(AProduto: TProduto;
  const AAdicionais: TArray<TIngrediente>): TPedidoProduto;
var
  LIng: TIngrediente;
  LAdic: TPedidoProdutoIngrediente;
  LValorAdicionais: Double;
begin
  // snapshot do produto do catalogo -> item de pedido (copia, nunca a instancia do cache)
  Result := TPedidoProduto.Create;
  Result.IdProduto   := AProduto.Id;
  Result.NomeProduto := AProduto.Nome;
  Result.Quantidade  := 1;            // sem agrupamento nesta versao
  Result.EhPromocao  := False;        // por padrao NAO e brinde (avulso)

  // confia no ValorBase (servidor ja resolveu manual vs soma de ingredientes)
  LValorAdicionais := 0;
  if Assigned(AAdicionais) then
    for LIng in AAdicionais do
    begin
      LAdic := TPedidoProdutoIngrediente.Create;
      LAdic.IdIngrediente   := LIng.Id;
      LAdic.NomeIngrediente := LIng.Nome;
      LAdic.Valor           := LIng.Valor;
      LAdic.Tipo            := 'adicional';
      Result.Ingredientes.Add(LAdic);   // TPedidoProduto e dono do adicional
      LValorAdicionais := LValorAdicionais + LIng.Valor;
    end;

  Result.ValorUnitario := AProduto.ValorBase + LValorAdicionais;
  Result.ValorTotal    := Result.ValorUnitario * Result.Quantidade;
end;

function TCarrinho.AddProduto(AProduto: TProduto;
  const AAdicionais: TArray<TIngrediente>): TPedidoProduto;
begin
  if not Assigned(AProduto) then
    Exit(nil);

  Result := CopiarProdutoParaItem(AProduto, AAdicionais);
  FPedido.Produtos.Add(Result);   // FPedido e dono da linha
end;

procedure TCarrinho.RemoverItem(AItem: TPedidoProduto);
begin
  if Assigned(AItem) then
    FPedido.Produtos.Remove(AItem);   // OwnsObjects libera a linha e seus adicionais
end;

procedure TCarrinho.Limpar;
begin
  FPedido.Free;                  // descarta o pedido antigo (e todos os itens)
  FPedido := TPedido.Create;     // recomeca vazio
  FPedido.Status := 'aberto';
  FCliente := nil;               // zera o cliente (nao herda entre pedidos)
end;

procedure TCarrinho.CarregarPedido(APedido: TPedido);
var
  LItemOrig, LItemCopia: TPedidoProduto;
  LAdicOrig, LAdicCopia: TPedidoProdutoIngrediente;
begin
  FCliente := nil;   // so temos o Id; o objeto vem ao reescolher no pagamento

  FPedido.Free;
  FPedido := TPedido.Create;
  FPedido.Id        := APedido.Id;
  FPedido.IdCliente := APedido.IdCliente;
  FPedido.Status    := APedido.Status;
  FPedido.Data      := APedido.Data;

  // copia os itens (o carrinho e dono das suas copias, nao das instancias vindas da API)
  for LItemOrig in APedido.Produtos do
  begin
    LItemCopia := TPedidoProduto.Create;
    LItemCopia.IdProduto     := LItemOrig.IdProduto;
    LItemCopia.NomeProduto   := LItemOrig.NomeProduto;
    LItemCopia.Quantidade    := LItemOrig.Quantidade;
    LItemCopia.ValorUnitario := LItemOrig.ValorUnitario;
    LItemCopia.ValorTotal    := LItemOrig.ValorTotal;
    LItemCopia.EhPromocao    := LItemOrig.EhPromocao;   // preserva flag (se vier)

    for LAdicOrig in LItemOrig.Ingredientes do
    begin
      LAdicCopia := TPedidoProdutoIngrediente.Create;
      LAdicCopia.IdIngrediente   := LAdicOrig.IdIngrediente;
      LAdicCopia.NomeIngrediente := LAdicOrig.NomeIngrediente;
      LAdicCopia.Valor           := LAdicOrig.Valor;
      LAdicCopia.Tipo            := LAdicOrig.Tipo;
      LItemCopia.Ingredientes.Add(LAdicCopia);
    end;

    FPedido.Produtos.Add(LItemCopia);
  end;
end;

{ ===== Estado / valores ===== }

function TCarrinho.Subtotal: Double;
var
  LItem: TPedidoProduto;
begin
  Result := 0;
  for LItem in FPedido.Produtos do
    Result := Result + LItem.ValorTotal;
end;

function TCarrinho.ValorRefriBrinde: Double;
var
  LItem: TPedidoProduto;
begin
  // valor do refri marcado como brinde (para abater no desconto)
  Result := 0;
  for LItem in FPedido.Produtos do
    if LItem.EhPromocao and SameText(LItem.NomeProduto, PROMO_REFRI) then
    begin
      Result := LItem.ValorTotal;
      Break;
    end;
end;

function TCarrinho.Desconto: Double;
var
  LSubtotal, LPerc: Double;
begin
  LSubtotal := Subtotal;

  // percentual: 3% acima do minimo; +5% se cliente fiel
  // (o +5% so soma quando ja ha o 3%, igual o back)
  LPerc := 0;
  if LSubtotal > DESCONTO_VALOR_MINIMO then
  begin
    LPerc := PERC_DESCONTO_VALOR;
    if ClienteFiel then
      LPerc := LPerc + PERC_DESCONTO_FIEL;
  end;

  // desconto = percentual sobre o subtotal + valor do refri brinde (abatido integral)
  Result := (LSubtotal * LPerc) + ValorRefriBrinde;
end;

function TCarrinho.Total: Double;
begin
  Result := Subtotal - Desconto;
  if Result < 0 then
    Result := 0;
end;

function TCarrinho.QuantidadeItens: Integer;
begin
  Result := FPedido.Produtos.Count;
end;

function TCarrinho.Vazio: Boolean;
begin
  Result := FPedido.Produtos.Count = 0;
end;

function TCarrinho.EmEdicao: Boolean;
begin
  Result := FPedido.Id > 0;
end;

{ ===== Promocao do refri brinde ===== }

function TCarrinho.TemProdutoPorNome(const ANome: string): Boolean;
var
  LItem: TPedidoProduto;
begin
  Result := False;
  for LItem in FPedido.Produtos do
    if SameText(LItem.NomeProduto, ANome) then
      Exit(True);
end;

function TCarrinho.TemDireitoRefri: Boolean;
begin
  // condicao da promocao: tem X-Salada E Batata Frita no carrinho
  Result := TemProdutoPorNome(PROMO_XSALADA) and TemProdutoPorNome(PROMO_BATATA);
end;

function TCarrinho.TemRefriBrinde: Boolean;
var
  LItem: TPedidoProduto;
begin
  // so o refri MARCADO como brinde (ignora refri avulso comprado pelo cliente)
  Result := False;
  for LItem in FPedido.Produtos do
    if LItem.EhPromocao and SameText(LItem.NomeProduto, PROMO_REFRI) then
      Exit(True);
end;

function TCarrinho.AddRefriBrinde(AProduto: TProduto): TPedidoProduto;
begin
  Result := AddProduto(AProduto);   // item normal, preco cheio
  if Assigned(Result) then
    Result.EhPromocao := True;       // marca como brinde -> distingue do avulso
end;

procedure TCarrinho.RemoverRefriBrinde;
var
  I: Integer;
begin
  // remove apenas o brinde; refri avulso (EhPromocao = False) nunca e tocado
  for I := FPedido.Produtos.Count - 1 downto 0 do
    if FPedido.Produtos[I].EhPromocao and
       SameText(FPedido.Produtos[I].NomeProduto, PROMO_REFRI) then
    begin
      FPedido.Produtos.Delete(I);   // OwnsObjects libera
      Break;                        // so um
    end;
end;

{ ===== Cliente ===== }

procedure TCarrinho.SetCliente(ACliente: TCliente);
begin
  FCliente := ACliente;
  if Assigned(ACliente) then
    FPedido.IdCliente := ACliente.Id
  else
    FPedido.IdCliente := 0;   // sem cliente -> consumidor/anonimo
end;

function TCarrinho.Cliente: TCliente;
begin
  Result := FCliente;
end;

function TCarrinho.ClienteFiel: Boolean;
var
  LData: TDateTime;
begin
  Result := False;
  if not Assigned(FCliente) then
    Exit;

  // ISO primeiro (formato padrao do sistema), BR como fallback p/ dados antigos
  if TryISO8601ToDate(FCliente.DataCadastro, LData) or
     TryStrToDate(FCliente.DataCadastro, LData) then
    Result := MonthsBetween(Now, LData) > MESES_FIDELIDADE;
end;

end.
