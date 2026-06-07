unit Infra.Frames.ConfigCardProduto;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Forms,
  Infra.Frames.GenericCardManager,
  Model.Classes.Produto,
  View.Frames.FMX.CardProduto;

type
  TProdutoCardConfig = class(TInterfacedObject, ICardConfiguration<TProduto>)
  private
    FOnProdutoClick: TProc<TProduto>;
  public
    constructor Create(AOnClick: TProc<TProduto>);
    { ICardConfiguration<TProduto> }
    function CreateCardFrame: TFrame;
    procedure ConfigureCard(AFrame: TFrame; AData: TProduto);
    function GetCardHeight: Single;
    function GetCardWidth: Single;
    function GetCardMargin: Single;

  end;

implementation

constructor TProdutoCardConfig.Create(AOnClick: TProc<TProduto>);
begin
  inherited Create;
  FOnProdutoClick := AOnClick;
end;

function TProdutoCardConfig.CreateCardFrame: TFrame;
begin
  Result := TFrameCardProduto.Create(nil);
end;

function TProdutoCardConfig.GetCardHeight: Single;
begin
  result:=220;
end;

function TProdutoCardConfig.GetCardMargin: Single;
begin
  result:=12;

end;

function TProdutoCardConfig.GetCardWidth: Single;
begin
  result:=180;

end;

procedure TProdutoCardConfig.ConfigureCard(AFrame: TFrame; AData: TProduto);
var
  LCard: TFrameCardProduto;
  LProduto: TProduto;
begin
  LCard := TFrameCardProduto(AFrame);
  LProduto := AData;   // capturado pela closure -> cada card aponta pro seu produto

  LCard.SetNome(AData.Nome);
  LCard.SetPreco(AData.ValorBase);
  LCard.SetSemImagem;   // opção 1: placeholder por enquanto

  LCard.OnClick :=
    procedure
    begin
      if Assigned(FOnProdutoClick) then
        FOnProdutoClick(LProduto);
    end;
end;

end.
