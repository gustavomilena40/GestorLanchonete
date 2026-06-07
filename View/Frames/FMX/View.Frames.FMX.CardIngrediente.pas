unit View.Frames.FMX.CardIngrediente;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Objects, FMX.StdCtrls, FMX.Layouts,
  FMX.Controls.Presentation, FMX.Forms;

type
  TFrameCardIngrediente = class(TFrame)
    recCard: TRectangle;
    lbNome: TLabel;
    lbValor: TLabel;
    recCheck: TRectangle;     // marcador de selecionado (canto direito)
    lbCheck: TLabel;          // o "+" / "✓"
    procedure recCardClick(Sender: TObject);
  private
    FOnClick: TProc;
  public
    constructor Create(AOwner: TComponent); override;
    procedure SetNome(const ANome: string);
    procedure SetValor(AValor: Double);
    procedure SetSelecionado(ASelecionado: Boolean);
    property OnClick: TProc read FOnClick write FOnClick;
  end;

implementation

{$R *.fmx}

const
  COR_NORMAL      = $FFFFFFFF;
  COR_FUNDO_SEL   = $FFEAF1FB;   // azul claro quando marcado
  COR_BORDA_NORMAL = $FFE0E0E0;
  COR_BORDA_SEL    = $FF004EA4;
  COR_CHECK_OFF   = $FFD0D0D0;   // cinza (não marcado)
  COR_CHECK_ON    = $FF1F9D55;   // verde (marcado)

constructor TFrameCardIngrediente.Create(AOwner: TComponent);
begin
  inherited;
  recCard.OnClick := recCardClick;
end;

procedure TFrameCardIngrediente.recCardClick(Sender: TObject);
begin
  // burro: só avisa o clique. quem faz o toggle de estado é o TFrameProduto.
  if Assigned(FOnClick) then
    FOnClick();
end;

procedure TFrameCardIngrediente.SetNome(const ANome: string);
begin
  lbNome.Text := ANome;
end;

procedure TFrameCardIngrediente.SetValor(AValor: Double);
begin
  lbValor.Text := '+ ' + FormatFloat('R$ ##0.00', AValor);
end;

procedure TFrameCardIngrediente.SetSelecionado(ASelecionado: Boolean);
begin
  if ASelecionado then
  begin
    recCard.Fill.Color := COR_FUNDO_SEL;
    recCard.Stroke.Color := COR_BORDA_SEL;
    recCheck.Fill.Color := COR_CHECK_ON;
    lbCheck.Text := #$2713;   // ✓
  end
  else
  begin
    recCard.Fill.Color := COR_NORMAL;
    recCard.Stroke.Color := COR_BORDA_NORMAL;
    recCheck.Fill.Color := COR_CHECK_OFF;
    lbCheck.Text := '+';
  end;
end;

end.
