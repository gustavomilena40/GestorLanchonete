unit View.Frames.FMX.CardCategoria;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Objects, FMX.StdCtrls, FMX.Controls.Presentation,
  FMX.Forms;

type
  TFrameCardCategoria = class(TFrame)
    recCard: TRectangle;
    lbNome: TLabel;
    recIndicador: TRectangle;
    procedure recCardClick(Sender: TObject);
  private
    FOnClick: TProc;
  public
    constructor Create(AOwner: TComponent); override;
    procedure SetNome(const ANome: string);
    procedure SetSelecionado(ASelecionado: Boolean);
    property OnClick: TProc read FOnClick write FOnClick;
  end;

implementation

{$R *.fmx}


const
  COR_NORMAL      = $FFFFFFFF;   // branco
  COR_FUNDO_SEL   = $FFEAF1FB;   // azul bem claro (fundo selecionado)
  COR_TXT_NORMAL  = $FF333333;   // cinza escuro
  COR_TXT_SEL     = $FF004EA4;   // azul do app (texto selecionado)

constructor TFrameCardCategoria.Create(AOwner: TComponent);
begin
  inherited;
  recCard.OnClick := recCardClick;
end;

procedure TFrameCardCategoria.recCardClick(Sender: TObject);
begin

  if Assigned(FOnClick) then
    FOnClick();
end;

procedure TFrameCardCategoria.SetNome(const ANome: string);
begin
  lbNome.Text := ANome;
end;

procedure TFrameCardCategoria.SetSelecionado(ASelecionado: Boolean);
begin
  recIndicador.Visible := ASelecionado;
  if ASelecionado then
  begin
    recCard.Fill.Color := COR_FUNDO_SEL;
    lbNome.TextSettings.FontColor := COR_TXT_SEL;
  end
  else
  begin
    recCard.Fill.Color := COR_NORMAL;
    lbNome.TextSettings.FontColor := COR_TXT_NORMAL;
  end;
end;



end.
