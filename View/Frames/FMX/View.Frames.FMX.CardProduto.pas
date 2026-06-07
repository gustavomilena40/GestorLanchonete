unit View.Frames.FMX.CardProduto;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Objects, FMX.StdCtrls, FMX.Layouts,
  FMX.Graphics, FMX.Controls.Presentation, FMX.Forms;

type
  TFrameCardProduto = class(TFrame)
    recCard: TRectangle;
    recTopo: TRectangle;
    imgProduto: TImage;
    lbSemImagem: TLabel;
    layInfo: TLayout;
    lbNome: TLabel;
    layRodape: TLayout;
    lbPreco: TLabel;
    procedure recCardClick(Sender: TObject);
  private
    FOnClick: TProc;
  public
    constructor Create(AOwner: TComponent); override;
    procedure SetNome(const ANome: string);
    procedure SetPreco(APreco: Double);
    procedure SetImagem(ABitmap: TBitmap);
    procedure SetSemImagem;
    procedure SetSelecionado(ASelecionado: Boolean);
    property OnClick: TProc read FOnClick write FOnClick;
  end;

implementation

{$R *.fmx}

const
  COR_BORDA_NORMAL = $FFE0E0E0;
  COR_BORDA_SEL    = $FF004EA4;   // azul do app

constructor TFrameCardProduto.Create(AOwner: TComponent);
begin
  inherited;
  recCard.OnClick := recCardClick;
end;

procedure TFrameCardProduto.recCardClick(Sender: TObject);
begin
  // burro: card inteiro é o botão; só dispara o evento
  if Assigned(FOnClick) then
    FOnClick();
end;

procedure TFrameCardProduto.SetNome(const ANome: string);
begin
  lbNome.Text := ANome;
end;

procedure TFrameCardProduto.SetPreco(APreco: Double);
begin
  lbPreco.Text := FormatFloat('R$ ##0.00', APreco);
end;

procedure TFrameCardProduto.SetImagem(ABitmap: TBitmap);
begin
  imgProduto.Bitmap.Assign(ABitmap);   // cópia própria; quem chamou continua dono do original
  imgProduto.Visible := True;
  lbSemImagem.Visible := False;
end;

procedure TFrameCardProduto.SetSemImagem;
begin
  imgProduto.Visible := False;
  lbSemImagem.Visible := True;
end;

procedure TFrameCardProduto.SetSelecionado(ASelecionado: Boolean);
begin
  // produto não tem estado "selecionado" persistente como a categoria,
  // mas deixo o gancho pronto (ex: feedback visual ao clicar)
  if ASelecionado then
    recCard.Stroke.Color := COR_BORDA_SEL
  else
    recCard.Stroke.Color := COR_BORDA_NORMAL;
end;

end.
