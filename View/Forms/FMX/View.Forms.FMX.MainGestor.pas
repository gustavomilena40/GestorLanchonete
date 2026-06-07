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
    Rectangle1: TRectangle;
    Label1: TLabel;
    procedure FormShow(Sender: TObject);
    procedure recCadastroClick(Sender: TObject);
    procedure recPedidoClick(Sender: TObject);
    procedure Rectangle1Click(Sender: TObject);
  private
    procedure AplicarPermissoes;
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormMainGestor: TFormMainGestor;

implementation
uses
Service.Navigation.Manager,Infra.Navigation.Controller,
Service.Security.Sessao;

{$R *.fmx}


procedure TFormMainGestor.FormShow(Sender: TObject);
begin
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
end;

procedure TFormMainGestor.recPedidoClick(Sender: TObject);
begin
TNavigationManager.IrParaPedidos;
end;

procedure TFormMainGestor.Rectangle1Click(Sender: TObject);
begin
TNavigationManager.irParaDashboard;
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
     //TNavigationManager
  end;

  // (Pedidos todos acessam, não mexe)
end;

end.
