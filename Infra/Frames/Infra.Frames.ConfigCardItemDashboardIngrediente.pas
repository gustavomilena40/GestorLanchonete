unit Infra.Frames.ConfigCardItemDashboardIngrediente;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Forms,
  Infra.Frames.GenericCardManager,
  Model.Classes.Dashboard,
  View.Frames.FMX.CardItemDashboard;

type
  TIngredienteUsadoCardConfig = class(TInterfacedObject, ICardConfiguration<TDashboardIngrediente>)
  private
    FPosicao: Integer;
  public
    constructor Create;
    procedure ResetPosicao;
    { ICardConfiguration<TDashboardIngrediente> }
    function CreateCardFrame: TFrame;
    procedure ConfigureCard(AFrame: TFrame; AData: TDashboardIngrediente);
    function GetCardHeight: Single;
    function GetCardWidth: Single;
    function GetCardMargin: Single;
  end;

implementation

constructor TIngredienteUsadoCardConfig.Create;
begin
  inherited Create;
  FPosicao := 0;
end;

procedure TIngredienteUsadoCardConfig.ResetPosicao;
begin
  FPosicao := 0;
end;

function TIngredienteUsadoCardConfig.CreateCardFrame: TFrame;
begin
  Result := TFrameCardItemDashboard.Create(nil);
end;

procedure TIngredienteUsadoCardConfig.ConfigureCard(AFrame: TFrame; AData: TDashboardIngrediente);
var
  LCard: TFrameCardItemDashboard;
begin
  LCard := TFrameCardItemDashboard(AFrame);
//  Inc(FPosicao);
//
//  LCard.SetPosicao(FPosicao);
  LCard.SetPosicao(AData.Posicao);
  LCard.SetNome(AData.Nome);
  LCard.SetValor1(IntToStr(AData.Quantidade) + 'x');
  LCard.MostrarValor2(False);   // ingrediente só tem quantidade
end;

function TIngredienteUsadoCardConfig.GetCardHeight: Single;
begin
  Result := 50;
end;

function TIngredienteUsadoCardConfig.GetCardWidth: Single;
begin
  Result := 500;
end;

function TIngredienteUsadoCardConfig.GetCardMargin: Single;
begin
  Result := 10;
end;

end.
