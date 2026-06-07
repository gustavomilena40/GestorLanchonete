unit View.Frames.FMX.MenuCadastro;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants, 
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  View.Frames.FMX.Base, FMX.Effects, FMX.Controls.Presentation, FMX.Objects,
  FMX.Layouts;

type
  TFrameMenuCadastro = class(TFrameBase)
    recAberturaCaixa: TRectangle;
    GlowEffect1: TGlowEffect;
    Circle1: TCircle;
    Label1: TLabel;
    Label2: TLabel;
    Rectangle3: TRectangle;
    GlowEffect2: TGlowEffect;
    Circle2: TCircle;
    Label3: TLabel;
    Label4: TLabel;
    Rectangle4: TRectangle;
    GlowEffect3: TGlowEffect;
    Circle3: TCircle;
    Label5: TLabel;
    Label6: TLabel;
    ShadowEffect1: TShadowEffect;
    recTop: TRectangle;
    lbTitulo: TLabel;
    FlowLayout1: TFlowLayout;
    Rectangle1: TRectangle;
    GlowEffect4: TGlowEffect;
    Circle4: TCircle;
    Label7: TLabel;
    Label8: TLabel;
    ShadowEffect2: TShadowEffect;
    procedure Rectangle3Click(Sender: TObject);
    procedure Rectangle1Click(Sender: TObject);
    procedure Rectangle4Click(Sender: TObject);
    procedure recAberturaCaixaClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FrameMenuCadastro: TFrameMenuCadastro;

implementation
uses
Service.Navigation.Manager;

{$R *.fmx}

procedure TFrameMenuCadastro.recAberturaCaixaClick(Sender: TObject);
begin
  inherited;
 TNavigationManager.IrParaCadastroProduto;

end;

procedure TFrameMenuCadastro.Rectangle1Click(Sender: TObject);
begin
  inherited;
 TNavigationManager.IrParaCadastroCategoria;
end;

procedure TFrameMenuCadastro.Rectangle3Click(Sender: TObject);
begin
  inherited;
  TNavigationManager.IrParaCadastroIngrediente;
end;

procedure TFrameMenuCadastro.Rectangle4Click(Sender: TObject);
begin
  inherited;
  TNavigationManager.IrParaCadastroUsuario;
end;

end.
