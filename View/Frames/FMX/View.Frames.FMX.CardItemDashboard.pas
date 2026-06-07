unit View.Frames.FMX.CardItemDashboard;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Objects, FMX.StdCtrls, FMX.Layouts,
  FMX.Controls.Presentation, FMX.Forms;

type
  // card de item de relatorio (reutilizado por produtos e ingredientes).
  // burro: recebe textos prontos; quem formata e a config de cada tipo.
  TFrameCardItemDashboard = class(TFrame)
    recCard: TRectangle;
    recPosicao: TRectangle;
    lbPosicao: TLabel;
    lbNome: TLabel;
    lbValor1: TLabel;
    lbValor2: TLabel;
  public
    constructor Create(AOwner: TComponent); override;
    procedure SetPosicao(APosicao: Integer);
    procedure SetNome(const ANome: string);
    procedure SetValor1(const ATexto: string);
    procedure SetValor2(const ATexto: string);
    procedure MostrarValor2(AVisivel: Boolean);
  end;

implementation

{$R *.fmx}

const
  COR_OURO   = $FFF4B400;   // 1o lugar
  COR_PRATA  = $FF9E9E9E;   // 2o
  COR_BRONZE = $FFB87333;   // 3o
  COR_NORMAL = $FF004EA4;   // demais (azul do app)

constructor TFrameCardItemDashboard.Create(AOwner: TComponent);
begin
  inherited;
end;

procedure TFrameCardItemDashboard.SetPosicao(APosicao: Integer);
begin
  lbPosicao.Text := IntToStr(APosicao);
  // destaque de podio pros 3 primeiros; demais em azul
  case APosicao of
    1: recPosicao.Fill.Color := COR_OURO;
    2: recPosicao.Fill.Color := COR_PRATA;
    3: recPosicao.Fill.Color := COR_BRONZE;
  else
    recPosicao.Fill.Color := COR_NORMAL;
  end;
end;

procedure TFrameCardItemDashboard.SetNome(const ANome: string);
begin
  lbNome.Text := ANome;
end;

procedure TFrameCardItemDashboard.SetValor1(const ATexto: string);
begin
  lbValor1.Text := ATexto;
end;

procedure TFrameCardItemDashboard.SetValor2(const ATexto: string);
begin
  lbValor2.Text := ATexto;
end;

procedure TFrameCardItemDashboard.MostrarValor2(AVisivel: Boolean);
begin
  lbValor2.Visible := AVisivel;
end;

end.
