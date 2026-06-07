unit Infra.Frames.ConfigCardItemDashboardProduto;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Forms,
  Infra.Frames.GenericCardManager,
  Model.Classes.Dashboard,
  View.Frames.FMX.CardItemDashboard;

type
  TProdutoVendidoCardConfig = class(TInterfacedObject, ICardConfiguration<TDashboardProduto>)
  private
    FPosicao: Integer;   // contador de ranking (1, 2, 3...)
  public
    constructor Create;
    procedure ResetPosicao;
    { ICardConfiguration<TDashboardProduto> }
    function CreateCardFrame: TFrame;
    procedure ConfigureCard(AFrame: TFrame; AData: TDashboardProduto);
    function GetCardHeight: Single;
    function GetCardWidth: Single;
    function GetCardMargin: Single;
  end;

implementation

constructor TProdutoVendidoCardConfig.Create;
begin
  inherited Create;
  FPosicao := 0;
end;

procedure TProdutoVendidoCardConfig.ResetPosicao;
begin
  FPosicao := 0;
end;

function TProdutoVendidoCardConfig.CreateCardFrame: TFrame;
begin
  Result := TFrameCardItemDashboard.Create(nil);
end;

procedure TProdutoVendidoCardConfig.ConfigureCard(AFrame: TFrame; AData: TDashboardProduto);
var
  LCard: TFrameCardItemDashboard;
begin
  LCard := TFrameCardItemDashboard(AFrame);
//  Inc(FPosicao);
//
//  LCard.SetPosicao(FPosicao);
  LCard.SetPosicao(AData.Posicao);
  LCard.SetNome(AData.Nome);
  LCard.SetValor1(IntToStr(AData.Quantidade) + ' un');
  LCard.SetValor2(FormatFloat('R$ ##0.00', AData.Total));
  LCard.MostrarValor2(True);
end;

// width/height/margin = 0 -> arranjo controlado por Align (cards Top no container)
function TProdutoVendidoCardConfig.GetCardHeight: Single;
begin
  Result := 50;
end;

function TProdutoVendidoCardConfig.GetCardWidth: Single;
begin
  Result := 500;
end;

function TProdutoVendidoCardConfig.GetCardMargin: Single;
begin
  Result := 10;
end;

end.
