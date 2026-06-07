unit View.Frames.FMX.PopUpMensagem;

interface

uses
  System.SysUtils, System.Classes, System.UITypes,
  FMX.Types, FMX.Controls, FMX.StdCtrls, FMX.Objects, FMX.Layouts,
  View.Frames.FMX.Base, Model.Generics.Types, FMX.Effects,
  FMX.Controls.Presentation, FMX.Ani;

type
  TFramePopUpMensagem = class(TFrameBase)
    LayoutFundo: TLayout;
    RectangleFundoEscuro: TRectangle;
    LayoutCentral: TLayout;
    RectangleCard: TRectangle;
    LayoutConteudo: TLayout;
    CircleIcone: TCircle;
    LBIcone: TLabel;
    LbTitulo: TLabel;
    lbMensagem: TLabel;
    RectBtnFechar: TRectangle;
    LBBtnFechar: TLabel;
    procedure RectBtnFecharClick(Sender: TObject);
    procedure RectangleFundoEscuroClick(Sender: TObject);
  private
    procedure ConfigurarIcone(const ATipo: TMensagemType);
  public
    procedure Exibir(const ATitulo, AMensagem: string; const ATipo: TMensagemType = MTInfo);
  end;

implementation

{$R *.fmx}

procedure TFramePopUpMensagem.Exibir(const ATitulo, AMensagem: string; const ATipo: TMensagemType);
begin
  LbTitulo.Text := ATitulo;
  lbMensagem.Text := AMensagem;
  ConfigurarIcone(ATipo);
end;

procedure TFramePopUpMensagem.ConfigurarIcone(const ATipo: TMensagemType);
begin
  case ATipo of
    MTSucesso:
      begin
        CircleIcone.Fill.Color := $FF4CAF50;
        LBIcone.Text := '✓';
      end;
    MTErro:
      begin
        CircleIcone.Fill.Color := $FFF44336;
        LBIcone.Text := '✕';
      end;
    MTAviso:
      begin
        CircleIcone.Fill.Color := $FFFF9800;
        LBIcone.Text := '!';
      end;
  else  // MTInfo
    CircleIcone.Fill.Color := $FF2196F3;
    LBIcone.Text := 'i';
  end;
end;

procedure TFramePopUpMensagem.RectBtnFecharClick(Sender: TObject);
begin
  DispararClose;   // herdado do TFrameBase - seguro no Android
end;

procedure TFramePopUpMensagem.RectangleFundoEscuroClick(Sender: TObject);
begin
  DispararClose;   // clicar fora também fecha
end;

end.
