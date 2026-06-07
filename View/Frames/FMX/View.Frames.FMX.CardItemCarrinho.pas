unit View.Frames.FMX.CardItemCarrinho;

interface

uses
  System.SysUtils, System.Classes, System.Math,
  FMX.Types, FMX.Controls, FMX.Objects, FMX.StdCtrls, FMX.Layouts,
  FMX.Controls.Presentation, FMX.Forms;

type
  TFrameCardItemCarrinho = class(TFrame)
    recCard: TRectangle;
    lbNome: TLabel;
    lbAdicionais: TLabel;
    lbValor: TLabel;
    recBtnRemover: TRectangle;
    lbBtnRemover: TLabel;
    procedure recBtnRemoverClick(Sender: TObject);
  private
    FOnRemover: TProc;
    FTextoAdicionais: string;
    procedure AjustarAltura;
  public
    constructor Create(AOwner: TComponent); override;
    procedure SetNome(const ANome: string);
    procedure SetValor(AValor: Double);
    procedure SetAdicionais(const ATexto: string);   // texto pronto; '' = sem adicionais
    property OnRemover: TProc read FOnRemover write FOnRemover;
  end;

implementation

{$R *.fmx}

const
  CHARS_POR_LINHA = 38;   // estimativa p/ largura ~260px na fonte 13
  ALTURA_LINHA    = 18;
  ALTURA_BASE     = 84;   // nome + valor/botão + paddings (sem adicionais)

constructor TFrameCardItemCarrinho.Create(AOwner: TComponent);
begin
  inherited;
  // só o botão remove; o corpo não tem ação
  recBtnRemover.OnClick := recBtnRemoverClick;
end;

procedure TFrameCardItemCarrinho.recBtnRemoverClick(Sender: TObject);
begin
  if Assigned(FOnRemover) then
    FOnRemover();
end;

procedure TFrameCardItemCarrinho.SetNome(const ANome: string);
begin
  lbNome.Text := ANome;
end;

procedure TFrameCardItemCarrinho.SetValor(AValor: Double);
begin
  lbValor.Text := FormatFloat('R$ ##0.00', AValor);
end;

procedure TFrameCardItemCarrinho.SetAdicionais(const ATexto: string);
begin
  FTextoAdicionais := ATexto;
  lbAdicionais.Text := ATexto;
  lbAdicionais.Visible := ATexto <> '';
  AjustarAltura;   // adicionais é o último dado que afeta altura -> recalcula aqui
end;

procedure TFrameCardItemCarrinho.AjustarAltura;
var
  LLinhas: Integer;
begin
  if FTextoAdicionais = '' then
  begin
    Self.Height := ALTURA_BASE;
    Exit;
  end;

  LLinhas := Ceil(Length(FTextoAdicionais) / CHARS_POR_LINHA);
  if LLinhas < 1 then
    LLinhas := 1;

  lbAdicionais.Height := LLinhas * ALTURA_LINHA;
  Self.Height := ALTURA_BASE + (LLinhas * ALTURA_LINHA);
end;

end.
