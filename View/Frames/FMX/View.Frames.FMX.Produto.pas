unit View.Frames.FMX.Produto;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Objects, FMX.StdCtrls, FMX.Layouts,
  FMX.Graphics, FMX.Controls.Presentation,
  View.Frames.FMX.Base,
  System.Generics.Collections,
  Model.Classes.Produto, Model.Classes.Ingrediente,
  Infra.Frames.GenericCardManager, System.Types;

type
  TFrameProduto = class(TFrameBase)
    recFundo: TRectangle;          // dim de fundo (overlay)
    recPainel: TRectangle;         // o painel branco central
    recFoto: TRectangle;           // topo com a foto (placeholder por ora)
    lbSemImagem: TLabel;
    lbNome: TLabel;
    lbValorBase: TLabel;
    lbIngredientesTitulo: TLabel;
    scrollIngredientes: TVertScrollBox;
    recRodape: TRectangle;
    lbTotal: TLabel;
    recBtnCancelar: TRectangle;
    lbBtnCancelar: TLabel;
    recBtnConfirmar: TRectangle;
    lbBtnConfirmar: TLabel;
    procedure recBtnCancelarClick(Sender: TObject);
    procedure recBtnConfirmarClick(Sender: TObject);
    procedure FramePainting(Sender: TObject; Canvas: TCanvas;
      const ARect: TRectF);
  private
    FProduto: TProduto;                          // ref do cache, não liberar
    FSelecionados: TList<TIngrediente>;          // refs marcadas (não-owner)
    FIngredienteManager: TGenericCardManager<TIngrediente>;
    layCardsIngredientes: TLayout;

    procedure InicializarManager;
    procedure CarregarIngredientes;
    procedure ToggleIngrediente(AIngrediente: TIngrediente);
    function IngredienteSelecionado(AIngrediente: TIngrediente): Boolean;
    procedure AtualizarTotal;
  public
    procedure Configurar(AProduto: TProduto);    // chamado antes de mostrar
    procedure Iniciar; override;
    destructor Destroy; override;
    function Produto: TProduto;
    function Selecionados: TArray<TIngrediente>;  // pro chamador ler no OnConfirm
  end;

implementation
uses
Infra.Frames.ConfigCardIngrediente, FMX.Forms,
View.Frames.FMX.CardIngrediente, Service.Cache.Manager;

{$R *.fmx}

{ Configuração externa (antes de abrir) }

procedure TFrameProduto.Configurar(AProduto: TProduto);
begin
  FProduto := AProduto;

    inherited;
  if not Assigned(FSelecionados) then
    FSelecionados := TList<TIngrediente>.Create;   // só refs, não libera conteúdo

  lbNome.Text := FProduto.Nome;
  lbValorBase.Text := FormatFloat('R$ ##0.00', FProduto.ValorBase);
  lbSemImagem.Visible := True;   // opção 1: placeholder

  InicializarManager;
  CarregarIngredientes;
  AtualizarTotal;

end;

{ Ciclo de vida }

procedure TFrameProduto.Iniciar;
begin
end;

destructor TFrameProduto.Destroy;
begin
  FIngredienteManager.Free;
  FSelecionados.Free;   // libera só a lista, não os ingredientes (são do cache)
  // NÃO liberar FProduto
  inherited;
end;


procedure TFrameProduto.FramePainting(Sender: TObject; Canvas: TCanvas;
  const ARect: TRectF);
begin
  inherited;
recPainel.Height := Self.Height -30;
end;

{ Manager de ingredientes }

procedure TFrameProduto.InicializarManager;
begin
  layCardsIngredientes := TLayout.Create(Self);
  layCardsIngredientes.Parent := scrollIngredientes;
  layCardsIngredientes.Align := TAlignLayout.Top;

  FIngredienteManager := TGenericCardManager<TIngrediente>.Create(
    layCardsIngredientes,
    TIngredienteCardConfig.Create(
      ToggleIngrediente,
      IngredienteSelecionado));
end;

procedure TFrameProduto.CarregarIngredientes;
//var
//  LLista: TObjectList<TIngrediente>;
//  LIng: TIngrediente;
//begin
//  // os ingredientes do produto vêm da própria model (já carregada com o produto)
//  LLista := TObjectList<TIngrediente>.Create(False);   // não-owner
//  try
//    for LIng in FProduto.Ingredientes do
//      LLista.Add(LIng);
//    FIngredienteManager.LoadData(LLista);
//  finally
//    LLista.Free;   // invólucro só
//  end;

var
  LLista: TObjectList<TIngrediente>;
  LIng: TIngrediente;
begin
  // adicionais = todos os ingredientes cadastrados (sem filtro)
  LLista := TObjectList<TIngrediente>.Create(False);   // não-owner
  try
    for LIng in TCacheManager.Ingredientes.Lista do
      LLista.Add(LIng);
    FIngredienteManager.LoadData(LLista);
  finally
    LLista.Free;   // invólucro só
  end;
end;

{ Toggle + estado }

function TFrameProduto.IngredienteSelecionado(AIngrediente: TIngrediente): Boolean;
begin
  Result := FSelecionados.Contains(AIngrediente);
end;

procedure TFrameProduto.ToggleIngrediente(AIngrediente: TIngrediente);
var
  LCard: TFrame;
begin
  if FSelecionados.Contains(AIngrediente) then
    FSelecionados.Remove(AIngrediente)
  else
    FSelecionados.Add(AIngrediente);

  // reflete no card clicado
  LCard := FIngredienteManager.FindCardByData(AIngrediente);
  if Assigned(LCard) then
    TFrameCardIngrediente(LCard).SetSelecionado(IngredienteSelecionado(AIngrediente));

  AtualizarTotal;
end;

procedure TFrameProduto.AtualizarTotal;
var
  LTotal: Double;
  LIng: TIngrediente;
begin
  LTotal := FProduto.ValorBase;
  for LIng in FSelecionados do
    LTotal := LTotal + LIng.Valor;
  lbTotal.Text := FormatFloat('R$ ##0.00', LTotal);
end;

{ Resultado pro chamador }

function TFrameProduto.Selecionados: TArray<TIngrediente>;
begin
  Result := FSelecionados.ToArray;
end;

{ Botões }

procedure TFrameProduto.recBtnCancelarClick(Sender: TObject);
begin
  DispararClose;
end;

procedure TFrameProduto.recBtnConfirmarClick(Sender: TObject);
begin
  DispararConfirm;
  DispararClose;

end;


function TFrameProduto.Produto: TProduto;
begin
  Result := FProduto;
end;

end.
