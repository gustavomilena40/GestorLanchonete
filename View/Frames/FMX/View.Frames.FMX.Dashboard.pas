unit View.Frames.FMX.Dashboard;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  View.Frames.FMX.Base, FMX.Layouts, FMX.DateTimeCtrls,
  FMX.Controls.Presentation, FMX.Objects,
  Model.Classes.Dashboard, system.IOUtils,
  Infra.Frames.GenericCardManager,
  Infra.Frames.ConfigCardItemDashboardProduto,
  Infra.Frames.ConfigCardItemDashboardIngrediente;

type
  TFrameDashboard = class(TFrameBase)
    VertScrollBox1: TVertScrollBox;
    LayoutRaiz: TLayout;
    recHeader: TRectangle;
    lbTitulo: TLabel;
    lbSubtitulo: TLabel;
    recConteudo: TRectangle;
    layPadding: TLayout;
    recFiltro: TRectangle;
    layDataInicio: TLayout;
    lbDataInicio: TLabel;
    edDataInicio: TDateEdit;
    layDataFim: TLayout;
    lbDataFim: TLabel;
    edDataFim: TDateEdit;
    recBtnFiltrar: TRectangle;
    lbBtnFiltrar: TLabel;
    layCards: TLayout;
    recCardFaturamento: TRectangle;
    lbFatTitulo: TLabel;
    lbFatValor: TLabel;
    lbFatDescontos: TLabel;
    recCardVendas: TRectangle;
    lbVendasTitulo: TLabel;
    lbVendasValor: TLabel;
    recCardTicket: TRectangle;
    lbTicketTitulo: TLabel;
    lbTicketValor: TLabel;
    recProdutos: TRectangle;
    recProdutosTop: TRectangle;
    lbProdutosTitulo: TLabel;
    scrollProdutos: TVertScrollBox;
    recIngredientes: TRectangle;
    recIngredientesTop: TRectangle;
    lbIngredientesTitulo: TLabel;
    scrollIngredientes: TVertScrollBox;
    Layout1: TLayout;
    Image1: TImage;
    Label1: TLabel;
    procedure recBtnFiltrarClick(Sender: TObject);
    procedure FramePainting(Sender: TObject; Canvas: TCanvas;
      const ARect: TRectF);
    procedure FrameResize(Sender: TObject);
    procedure Image1Click(Sender: TObject);
  private
    { managers das duas listas (este frame e dono deles) }
    FProdutoManager: TGenericCardManager<TDashboardProduto>;
    FIngredienteManager: TGenericCardManager<TDashboardIngrediente>;

    { configs (guardadas tipadas p/ poder resetar o ranking antes de cada carga) }
    FProdutoConfig: TProdutoVendidoCardConfig;
    FIngredienteConfig: TIngredienteUsadoCardConfig;

    { containers internos dentro dos scrollboxes }
    layCardsProdutos: TFlowLayout;
    layCardsIngredientes: TFlowLayout;
    FUltimoDash: TDashboard;
    procedure InicializarManagers;
    procedure Carregar;                       // chama a API e preenche tudo
    procedure PreencherIndicadores(ADash: TDashboard);
    function AlturaDoFlow(AFlow: TFlowLayout): Single;
    procedure FlowResize(Sender: TObject);
    procedure ExportarCsv;
  public
    procedure Iniciar; override;
    destructor Destroy; override;
  end;

var
  FrameDashboard: TFrameDashboard;

implementation

{$R *.fmx}

uses
  System.Threading, System.DateUtils,
  Service.API.Manager, Service.Navigation.Manager, Model.Generics.Types,
  Infra.API.Util,
  Service.Dashboard.CsvExporter;

{ ===== Ciclo de vida ===== }

procedure TFrameDashboard.Iniciar;
begin
  inherited;

  // periodo default: hoje
  edDataInicio.Date := Date;
  edDataFim.Date    := Date;

  InicializarManagers;
  Carregar;   // ja carrega o dia de hoje ao abrir
end;

destructor TFrameDashboard.Destroy;
begin
  FProdutoManager.Free;
  FIngredienteManager.Free;
  // as configs sao geridas por ARC (interface no manager); nao liberar manual
  inherited;
end;

procedure TFrameDashboard.FramePainting(Sender: TObject; Canvas: TCanvas;
  const ARect: TRectF);
begin
  inherited;
  recCardFaturamento.Width := LayoutRaiz.Width * 0.33;
  recCardTicket.Width := LayoutRaiz.Width * 0.33;
  recCardVendas.Width := LayoutRaiz.Width * 0.33;

end;

procedure TFrameDashboard.FrameResize(Sender: TObject);
begin
  inherited;



end;

{ ===== Setup ===== }

procedure TFrameDashboard.Image1Click(Sender: TObject);
begin
  inherited;
ExportarCsv;
end;

procedure TFrameDashboard.InicializarManagers;
begin
  layCardsProdutos := TFlowLayout.Create(Self);
  layCardsProdutos.Parent := scrollProdutos;
  layCardsProdutos.Align := TAlignLayout.Top;
  layCardsProdutos.HorizontalGap := 3;
  layCardsProdutos.VerticalGap := 3;
  layCardsProdutos.OnResize := FlowResize;


  layCardsIngredientes := TFlowLayout.Create(Self);
  layCardsIngredientes.Parent := scrollIngredientes;
  layCardsIngredientes.Align := TAlignLayout.Top;
  layCardsIngredientes.HorizontalGap := 3;
  layCardsIngredientes.VerticalGap := 3;
  layCardsIngredientes.OnResize := FlowResize;

  // guarda as configs tipadas (p/ ResetPosicao) e passa como interface ao manager
  FProdutoConfig := TProdutoVendidoCardConfig.Create;
  FIngredienteConfig := TIngredienteUsadoCardConfig.Create;

  FProdutoManager := TGenericCardManager<TDashboardProduto>.Create(
    layCardsProdutos, FProdutoConfig);

  FIngredienteManager := TGenericCardManager<TDashboardIngrediente>.Create(
    layCardsIngredientes, FIngredienteConfig);
end;

{ ===== Carga ===== }

procedure TFrameDashboard.PreencherIndicadores(ADash: TDashboard);
begin
  lbFatValor.Text     := FormatFloat('R$ ##0.00', ADash.Faturamento);
  lbFatDescontos.Text := 'Descontos: ' + FormatFloat('R$ ##0.00', ADash.Descontos);
  lbVendasValor.Text  := IntToStr(ADash.TotalPedidos);
  lbTicketValor.Text  := FormatFloat('R$ ##0.00', ADash.TicketMedio);
end;

procedure TFrameDashboard.Carregar;
var
  LInicio, LFim: string;
begin
  // datas no formato que o back espera (yyyy-mm-dd)
  LInicio := FormatDateTime('yyyy-mm-dd', edDataInicio.Date);
  LFim    := FormatDateTime('yyyy-mm-dd', edDataFim.Date);

  recBtnFiltrar.Enabled := False;
  lbBtnFiltrar.Text := 'Carregando...';

  TTask.Run(
    procedure
    var
      LDash: TDashboard;
    begin
      try
        LDash := TApiManager.Dashboard.GetDashboard(LInicio, LFim);
        TThread.Queue(nil,
          procedure
          begin
            try
              PreencherIndicadores(LDash);

              // reseta o ranking antes de recarregar (senao continua de onde parou)
              FProdutoConfig.ResetPosicao;
              FIngredienteConfig.ResetPosicao;

              for var I := 0 to LDash.Produtos.Count - 1 do
                LDash.Produtos[I].Posicao := I + 1;

              for var I := 0 to LDash.Ingredientes.Count - 1 do
                LDash.Ingredientes[I].Posicao := I + 1;

              FProdutoManager.LoadData(LDash.Produtos);
              FIngredienteManager.LoadData(LDash.Ingredientes);

              // frame assume a posse da ultima carga (p/ exportar depois)
              FUltimoDash.Free;
              FUltimoDash := LDash;
            finally
              recBtnFiltrar.Enabled := True;
              lbBtnFiltrar.Text := 'Filtrar';
            end;
          end);
        except
        on E: Exception do
        begin
          var LMsg := ExtrairMensagemErro(E.Message);
          TThread.Queue(nil,
            procedure
            begin
              recBtnFiltrar.Enabled := True;
              lbBtnFiltrar.Text := 'Filtrar';
              TNavigationManager.Mensagem('Erro', 'Erro ao carregar dashboard: ' + LMsg, MTErro);
            end);
        end;
      end;
    end);
end;

{ ===== Eventos ===== }

procedure TFrameDashboard.recBtnFiltrarClick(Sender: TObject);
begin
  Carregar;
end;


function TFrameDashboard.AlturaDoFlow(AFlow: TFlowLayout): Single;
var
  I: Integer;
  LMaxBottom: Single;
  LCtrl: TControl;
begin
  // a altura necessaria = o maior (Position.Y + Height) entre os filhos
  LMaxBottom := 0;
  for I := 0 to AFlow.ControlsCount - 1 do
    if AFlow.Controls[I] is TControl then
    begin
      LCtrl := TControl(AFlow.Controls[I]);
      if (LCtrl.Position.Y + LCtrl.Height) > LMaxBottom then
        LMaxBottom := LCtrl.Position.Y + LCtrl.Height;
    end;
  Result := LMaxBottom;
end;


procedure TFrameDashboard.FlowResize(Sender: TObject);
begin
  TThread.ForceQueue(nil,
    procedure
    begin
       tflowlayout(Sender).Height := AlturaDoFlow(tflowlayout(Sender)) + 12;
    end);
end;

procedure TFrameDashboard.ExportarCsv;
var
  LExporter: IDashboardCsvExporter;
  LArquivo: string;
begin
  if not Assigned(FUltimoDash) then
  begin
    TNavigationManager.Mensagem('Atencao',
      'Carregue o dashboard antes de exportar.', MTErro);
    Exit;
  end;

  // salva em Documentos com timestamp no nome
  LArquivo := TPath.Combine(
    TPath.GetDocumentsPath,
    'relatorio_' + FormatDateTime('yyyymmdd_hhnnss', Now) + '.csv');

  LExporter := TDashboardCsvExporter.Create;
  try
    LExporter.Salvar(FUltimoDash, LArquivo);
    TNavigationManager.Mensagem('Sucesso',
      'Relatorio salvo em: ' + LArquivo, MTSucesso);
  except
    on E: Exception do
      TNavigationManager.Mensagem('Erro',
        'Falha ao exportar: ' + E.Message, MTErro);
  end;
end;

end.
