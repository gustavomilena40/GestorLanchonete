unit View.Forms.FMX.MainGestor;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.Controls.Presentation, FMX.StdCtrls, FMX.Objects;

type
  TFormMainGestor = class(TForm)
    recMenu: TRectangle;
    recCadastro: TRectangle;
    lbCadastro: TLabel;
    recPedido: TRectangle;
    lbPedido: TLabel;
    recIcon: TRectangle;
    Image1: TImage;
    recFrame: TRectangle;
    recRElatorios: TRectangle;
    Label1: TLabel;
    procedure FormShow(Sender: TObject);
    procedure recCadastroClick(Sender: TObject);
    procedure recPedidoClick(Sender: TObject);
    procedure recRElatoriosClick(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; var KeyChar: WideChar;
      Shift: TShiftState);

  private
    FRecSelecionado:TRectangle;
    procedure AplicarPermissoes;
    procedure SelecionaRec(Sender: TObject);

    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormMainGestor: TFormMainGestor;

implementation
uses
Service.Navigation.Manager,Infra.Navigation.Controller,
Service.Security.Sessao,
Infra.Messaging.Atalho, System.Messaging;

{$R *.fmx}


procedure TFormMainGestor.Button1Click(Sender: TObject);
begin
strtoint('a');
end;

procedure TFormMainGestor.FormKeyDown(Sender: TObject; var Key: Word;
  var KeyChar: WideChar; Shift: TShiftState);
begin
  TMessageManager.DefaultManager.SendMessage(Self,
    TAtalhoMessage.Create(TAtalhoData.Create(Key, Shift)));

end;

procedure TFormMainGestor.FormShow(Sender: TObject);
begin
  FRecSelecionado  :=recCadastro;
  TNavigationManager.Inicializar(recFrame,self) ;

  TNavigationController.Instancia.OnOverlayFechado :=
    procedure
    begin
      AplicarPermissoes;
    end;

  TNavigationManager.IrParaLogin;
end;

procedure TFormMainGestor.recCadastroClick(Sender: TObject);
begin
  TNavigationManager.IrParaMenuCadastro;
  SelecionaRec(sender);
end;

procedure TFormMainGestor.recPedidoClick(Sender: TObject);
begin
TNavigationManager.IrParaPedidos;
  SelecionaRec(sender);

end;

procedure TFormMainGestor.recRElatoriosClick(Sender: TObject);
begin
TNavigationManager.irParaDashboard;
  SelecionaRec(sender);

end;

procedure TFormMainGestor.SelecionaRec(Sender: TObject);
begin
  FRecSelecionado.Fill.Kind :=  TBrushKind.None;
  Trectangle(Sender).Fill.Kind :=  TBrushKind.Solid;
  Trectangle(Sender).Fill.color := $1BFFFFFF;
  FRecSelecionado:=Trectangle(Sender);
end;

procedure TFormMainGestor.AplicarPermissoes;
begin
  // atendente não vê cadastros; admin e gerente veem
  if TSessao.Instancia.PodeGerenciarCadastros then
  begin

    TNavigationManager.IrParaMenuCadastro;
  end;



  if TSessao.Instancia.EhAtendente then
  begin
     recCadastro.Visible := false;
     recRElatorios.Visible :=false;


  end;

  // (Pedidos todos acessam, não mexe)
end;

end.
