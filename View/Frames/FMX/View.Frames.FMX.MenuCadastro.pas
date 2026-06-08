unit View.Frames.FMX.MenuCadastro;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants, 
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  View.Frames.FMX.Base, FMX.Effects, FMX.Controls.Presentation, FMX.Objects,
  FMX.Layouts;

type
  TFrameMenuCadastro = class(TFrameBase)
    recProdutos: TRectangle;
    GlowEffect1: TGlowEffect;
    Circle1: TCircle;
    Label1: TLabel;
    Label2: TLabel;
    recIngredientes: TRectangle;
    GlowEffect2: TGlowEffect;
    Circle2: TCircle;
    Label3: TLabel;
    Label4: TLabel;
    recUsuarios: TRectangle;
    GlowEffect3: TGlowEffect;
    Circle3: TCircle;
    Label5: TLabel;
    Label6: TLabel;
    ShadowEffect1: TShadowEffect;
    recTop: TRectangle;
    lbTitulo: TLabel;
    FlowLayout1: TFlowLayout;
    recCategorias: TRectangle;
    GlowEffect4: TGlowEffect;
    Circle4: TCircle;
    Label7: TLabel;
    Label8: TLabel;
    ShadowEffect2: TShadowEffect;
    procedure recIngredientesClick(Sender: TObject);
    procedure recCategoriasClick(Sender: TObject);
    procedure recUsuariosClick(Sender: TObject);
    procedure recProdutosClick(Sender: TObject);
  private

    { Private declarations }
  public
      procedure iniciar; override;
    { Public declarations }
  end;

var
  FrameMenuCadastro: TFrameMenuCadastro;

implementation
uses
Service.Navigation.Manager, Service.Security.Sessao;

{$R *.fmx}

procedure TFrameMenuCadastro.iniciar;
begin
  inherited;
  if TSessao.Instancia.EhGerente then
  begin
     recUsuarios.Visible := false;
  end;
end;

procedure TFrameMenuCadastro.recProdutosClick(Sender: TObject);
begin
  inherited;
 TNavigationManager.IrParaCadastroProduto;

end;

procedure TFrameMenuCadastro.recCategoriasClick(Sender: TObject);
begin
  inherited;
 TNavigationManager.IrParaCadastroCategoria;
end;

procedure TFrameMenuCadastro.recIngredientesClick(Sender: TObject);
begin
  inherited;
  TNavigationManager.IrParaCadastroIngrediente;
end;

procedure TFrameMenuCadastro.recUsuariosClick(Sender: TObject);
begin
  inherited;
  TNavigationManager.IrParaCadastroUsuario;
end;

end.
