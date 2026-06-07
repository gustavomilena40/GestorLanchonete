unit Infra.Frames.ConfigCardItemCarrinho;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Forms,
  Infra.Frames.GenericCardManager,
  Model.Classes.PedidoProduto, Model.Classes.PedidoProdutoIngrediente,
  View.Frames.FMX.CardItemCarrinho;

type
  TItemCarrinhoCardConfig = class(TInterfacedObject, ICardConfiguration<TPedidoProduto>)
  private
    FOnRemover: TProc<TPedidoProduto>;
    function MontarTextoAdicionais(AItem: TPedidoProduto): string;
  public
    constructor Create(AOnRemover: TProc<TPedidoProduto>);
    function CreateCardFrame: TFrame;
    procedure ConfigureCard(AFrame: TFrame; AData: TPedidoProduto);
    function GetCardHeight: Single;
    function GetCardWidth: Single;
    function GetCardMargin: Single;

  end;

implementation

constructor TItemCarrinhoCardConfig.Create(AOnRemover: TProc<TPedidoProduto>);
begin
  inherited Create;
  FOnRemover := AOnRemover;
end;

function TItemCarrinhoCardConfig.CreateCardFrame: TFrame;
begin
  Result := TFrameCardItemCarrinho.Create(nil);
end;

function TItemCarrinhoCardConfig.GetCardHeight: Single;
begin
result:=70;
end;

function TItemCarrinhoCardConfig.GetCardMargin: Single;
begin
result:=0;
end;

function TItemCarrinhoCardConfig.GetCardWidth: Single;
begin
result:=300;
end;

function TItemCarrinhoCardConfig.MontarTextoAdicionais(AItem: TPedidoProduto): string;
var
  LIng: TPedidoProdutoIngrediente;
  LPartes: string;
begin
  LPartes := '';
  for LIng in AItem.Ingredientes do
    if LIng.Tipo = 'adicional' then
    begin
      if LPartes <> '' then
        LPartes := LPartes + ', ';
      LPartes := LPartes + '+ ' + LIng.NomeIngrediente;
    end;
  Result := LPartes;   // '' se não houver adicionais
end;

procedure TItemCarrinhoCardConfig.ConfigureCard(AFrame: TFrame; AData: TPedidoProduto);
var
  LCard: TFrameCardItemCarrinho;
  LItem: TPedidoProduto;
begin
  LCard := TFrameCardItemCarrinho(AFrame);
  LItem := AData;   // capturado pela closure

  LCard.SetNome(AData.NomeProduto);
  LCard.SetValor(AData.ValorTotal);
  LCard.SetAdicionais(MontarTextoAdicionais(AData));   // último -> dispara AjustarAltura

  LCard.OnRemover :=
    procedure
    begin
      if Assigned(FOnRemover) then
        FOnRemover(LItem);
    end;
end;

end.