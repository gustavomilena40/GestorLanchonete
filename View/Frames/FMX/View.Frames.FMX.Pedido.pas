unit View.Frames.FMX.Pedido;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes,
  System.Variants,
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  View.Frames.FMX.Base, FMX.Edit, FMX.Objects, FMX.Layouts,
  FMX.Controls.Presentation, Infra.API.Util,
  System.Generics.Collections,
  Model.Classes.Categoria, Model.Classes.Produto, Model.Classes.PedidoProduto,
  Model.Classes.Ingrediente,
  Infra.Frames.GenericCardManager,
  Infra.Frames.ConfigCardCategoria,
  Infra.Frames.ConfigCardProduto,
  Infra.Frames.ConfigCardItemCarrinho, Model.Generics.ItemBusca,
  Model.Classes.Pedido,
  Model.Classes.Cliente;

type
  TFramePedido = class(TFrameBase)
    LayoutRaiz: TLayout;
    recHeader: TRectangle;
    lbTitulo: TLabel;
    lbOperador: TLabel;
    recConteudo: TRectangle;
    layCategorias: TLayout;
    recCategorias: TRectangle;
    recCategoriasTop: TRectangle;
    lbCategoriasTitulo: TLabel;
    scrollCategorias: TVertScrollBox;
    layCarrinho: TLayout;
    recCarrinho: TRectangle;
    recCarrinhoTop: TRectangle;
    lbCarrinhoTitulo: TLabel;
    scrollCarrinho: TVertScrollBox;
    lbSemItens: TLabel;
    recRodapeCarrinho: TRectangle;
    Line1: TLine;
    layTotal: TLayout;
    lbTotalLabel: TLabel;
    lbTotal: TLabel;
    recConfirmar: TRectangle;
    lbConfirmar: TLabel;
    layProdutos: TLayout;
    recProdutos: TRectangle;
    recProdutosTop: TRectangle;
    recBusca: TRectangle;
    edBusca: TEdit;
    scrollProdutos: TVertScrollBox;
    recConsultaPedido: TRectangle;
    Label1: TLabel;
    Rectangle2: TRectangle;
    Label2: TLabel;
    Circle1: TCircle;
    lbqtd: TLabel;
    layDesconto: TLayout;
    lbTituloDesconto: TLabel;
    lbVLDesconto: TLabel;
    Rectangle3: TRectangle;
    Label3: TLabel;
    timerCLick: TTimer;
    recClienteSelecionado: TRectangle;
    recBtnBuscarCliente: TRectangle;
    lbBtnBuscar: TLabel;
    layCliente: TLayout;
    edTelefoneCliente: TEdit;
    edNomeCliente: TEdit;
    Line2: TLine;
    procedure recConfirmarClick(Sender: TObject);
    procedure recConsultaPedidoClick(Sender: TObject);
    procedure Rectangle2Click(Sender: TObject);
    procedure Rectangle3Click(Sender: TObject);
    procedure timerCLickTimer(Sender: TObject);
    procedure edBuscaChangeTracking(Sender: TObject);
    procedure recBtnBuscarClienteClick(Sender: TObject);
    procedure edTelefoneClienteChangeTracking(Sender: TObject);
  private
    { managers genéricos — este frame é dono deles, NÃO dos dados }
    FCategoriaManager: TGenericCardManager<TCategoria>;
    FProdutoManager: TGenericCardManager<TProduto>;
    FCategoriaSelecionada: TCategoria; // referência ao cache, não liberar
    FCarrinhoManager: TGenericCardManager<TPedidoProduto>;
    layCardsCarrinho: TLayout;

    { containers internos dentro dos scrollboxes (crescem em altura -> scroll) }
    layCardsCategorias: TLayout;
    layCardsProdutos: TLayout;
    FProdutoOverlay: TProduto;
    // campo no TFramePedido:
    FPedidosAbertos: TObjectList<TPedido>;
    // dona dos pedidos da última consulta

    { setup }
    procedure InicializarManagers;

    { carga de dados }
    procedure CarregarCategorias;
    procedure CarregarProdutosDaCategoria(ACategoria: TCategoria);
    procedure FiltrarProdutos(const ATexto: string);

    { callbacks dos cards }
    procedure OnCategoriaClick(ACategoria: TCategoria);
    procedure OnProdutoClick(AProduto: TProduto);

    { carrinho }
    procedure AdicionarAoCarrinho(AProduto: TProduto;
      const AAdicionais: TArray<TIngrediente> = nil);
    procedure AtualizarCarrinho; // redesenha lista lateral + estado vazio
    procedure AtualizarTotal;
    procedure OnRemoverItemCarrinho(AItem: TPedidoProduto);

    { fluxo de adicionais }
    procedure AbrirOverlayAdicionais(AProduto: TProduto);
    procedure OnAdicionaisConfirmados(Sender: TObject);
    procedure CarregarPedidoSelecionado(AId: Integer);
    procedure VerificarPromocaoRefri;
    procedure OnPagamentoConcluido(Sender: TObject);

    { clientes }
    procedure AtualizarCliente;
    procedure ResolverClienteInline;
    function NomeClientePorId(AId: Integer): string;

  public
    procedure Iniciar; override;
    destructor Destroy; override;
  end;

const
  PROMO_XSALADA = 'X-Salada';
  PROMO_BATATA = 'Batata Frita';
  PROMO_REFRI = 'Refrigerante';

  DESCONTO_VALOR_MINIMO = 50.0;
  PERC_DESCONTO_VALOR = 0.03; // 3%
  PERC_DESCONTO_FIEL = 0.05; // +5%
  MESES_FIDELIDADE = 6;

var
  FramePedido: TFramePedido;

implementation

{$R *.fmx}

uses
  Service.Cache.Manager, Service.Navigation.Manager, Model.Generics.Types,
  Service.Security.Sessao, System.Threading, View.Frames.FMX.CardCategoria,
  View.Frames.FMX.cardproduto,
  View.Frames.FMX.Produto,
  View.Frames.FMX.carditemcarrinho,
  Service.API.Manager;

{ ===== Ciclo de vida ===== }

procedure TFramePedido.Iniciar;
begin
  inherited;
  lbOperador.Text := 'Operador: ' + TSessao.Instancia.Usuario.Nome;
  FCategoriaSelecionada := nil;

  InicializarManagers;
  CarregarCategorias;
  AtualizarCarrinho;
  AtualizarCliente; //

end;

destructor TFramePedido.Destroy;
begin
  FCategoriaManager.Free;
  FProdutoManager.Free;
  FCarrinhoManager.Free;
  // NÃO liberar FCategoriaSelecionada nem o carrinho (são do cache/sessão)
  inherited;
end;


{ ===== Setup ===== }

procedure TFramePedido.InicializarManagers;
begin
  layCardsCategorias := TLayout.Create(Self);
  layCardsCategorias.Parent := scrollCategorias;
  layCardsCategorias.Align := TAlignLayout.Top;

  FCategoriaManager := TGenericCardManager<TCategoria>.Create
    (layCardsCategorias, TCategoriaCardConfig.Create(OnCategoriaClick));

  layCardsProdutos := TLayout.Create(Self);
  layCardsProdutos.Parent := scrollProdutos;
  layCardsProdutos.Align := TAlignLayout.Top;

  FProdutoManager := TGenericCardManager<TProduto>.Create(layCardsProdutos,
    TProdutoCardConfig.Create(OnProdutoClick));

  layCardsCarrinho := TLayout.Create(Self);
  layCardsCarrinho.Parent := scrollCarrinho;
  layCardsCarrinho.Align := TAlignLayout.Top;

  FCarrinhoManager := TGenericCardManager<TPedidoProduto>.Create
    (layCardsCarrinho, TItemCarrinhoCardConfig.Create(OnRemoverItemCarrinho));
end;

{ ===== Categorias ===== }

procedure TFramePedido.CarregarCategorias;
begin
  TTask.Run(
    procedure
    begin
      try
        TCacheManager.Categorias.Lista; // garante carga
        TThread.Queue(nil,
          procedure
          begin
            FCategoriaManager.LoadData(TCacheManager.Categorias.Lista);
            timerCLick.Enabled := true;

          end);

      except
        on E: Exception do
        begin
          var
          LMsg := E.Message;
          TThread.Queue(nil,
            procedure
            begin
              TNavigationManager.Mensagem('Erro',
                'Erro ao carregar categorias: ' + LMsg, MTErro);
            end);
        end;
      end;
    end);
end;

procedure TFramePedido.OnCategoriaClick(ACategoria: TCategoria);
begin
  FCategoriaSelecionada := ACategoria;
  CarregarProdutosDaCategoria(ACategoria);

  // liga o card da categoria clicada, desliga os outros
  for var I := 0 to FCategoriaManager.Cards.Count - 1 do
    TFrameCardCategoria(FCategoriaManager.Cards[I])
      .SetSelecionado(FCategoriaManager.Data[I] = ACategoria);

  // TODO: marcar visualmente o card selecionado (SetSelecionado nos cards)
end;

{ ===== Produtos ===== }

procedure TFramePedido.CarregarProdutosDaCategoria(ACategoria: TCategoria);
var
  LFiltrados: TObjectList<TProduto>;
  LProd: TProduto;
begin
  // lista filtrada NÃO-owner: só referencia os produtos do cache, não copia nem libera
  LFiltrados := TObjectList<TProduto>.Create(False);
  try
    for LProd in TCacheManager.Produtos.Lista do
      if LProd.IdCategoria = ACategoria.Id then
        LFiltrados.Add(LProd);

    FProdutoManager.LoadData(LFiltrados);
  finally
    LFiltrados.Free; // libera só o invólucro; os produtos seguem vivos no cache
  end;
end;

procedure TFramePedido.FiltrarProdutos(const ATexto: string);
begin
  // TODO: filtra os produtos da categoria atual pelo texto da busca
end;

procedure TFramePedido.OnProdutoClick(AProduto: TProduto);
begin
  // se o produto tem ingredientes -> abre overlay de adicionais
  // senão -> adiciona direto ao carrinho
  if AProduto.Ingredientes.Count > 0 then
    AbrirOverlayAdicionais(AProduto)
  else
    AdicionarAoCarrinho(AProduto);
end;

{ ===== Carrinho ===== }

procedure TFramePedido.AdicionarAoCarrinho(AProduto: TProduto;
const AAdicionais: TArray<TIngrediente>);
begin
  TCacheManager.Carrinho.AddProduto(AProduto, AAdicionais);
  AtualizarCarrinho;
end;

procedure TFramePedido.AtualizarCarrinho;
begin
  // Itens é FPedido.Produtos (owner); o manager copia refs pra FData não-owner -> seguro
  FCarrinhoManager.LoadData(TCacheManager.Carrinho.Itens);

  lbSemItens.Visible := TCacheManager.Carrinho.Vazio;
  scrollCarrinho.Visible := not TCacheManager.Carrinho.Vazio;

  AtualizarTotal;
  VerificarPromocaoRefri;
  // verifica e, se mudar o carrinho, redesenha de novo (sem reentrar)

end;

procedure TFramePedido.AtualizarTotal;
var
  LDesconto: Double;
begin
  LDesconto := TCacheManager.Carrinho.Desconto;

  lbTotal.Text := FormatFloat('R$ ##0.00', TCacheManager.Carrinho.Total);
  lbqtd.Text := IntToStr(TCacheManager.Carrinho.QuantidadeItens);

  // desconto só aparece quando há valor
  lbVLDesconto.Text := '- ' + FormatFloat('R$ ##0.00', LDesconto);
  layDesconto.Visible := LDesconto > 0;
  // aqui é só o subtotal de exibição por enquanto.
end;

procedure TFramePedido.OnRemoverItemCarrinho(AItem: TPedidoProduto);
begin
  TCacheManager.Carrinho.RemoverItem(AItem);
  AtualizarCarrinho;
end;

{ ===== Adicionais ===== }

procedure TFramePedido.AbrirOverlayAdicionais(AProduto: TProduto);
begin
  // esboço — montar no TFramePedido
  FProdutoOverlay := AProduto;
  TNavigationManager.AbrirOverlayProduto(AProduto, OnAdicionaisConfirmados);
end;

{ ===== Eventos de UI ===== }

procedure TFramePedido.recBtnBuscarClienteClick(Sender: TObject);
begin
  // se ja tem cliente selecionado, o botao age como "Novo": solta o cliente e libera os edits
  var aCliente:=TCacheManager.Carrinho.Cliente;
  if Assigned(aCliente) then
  begin
    TCacheManager.Carrinho.SetCliente(nil);   // volta a anonimo (IdCliente := 0)
    edNomeCliente.Text     := '';
    edTelefoneCliente.Text := '';
    AtualizarCliente;        // libera edits + botao volta a "Buscar"
    AtualizarTotal;          // sem cliente fiel, o +5% pode sair -> recalcula
    Exit;
  end;

  // senao: abre a busca de clientes
  TTask.Run(
    procedure
    var
      LClientes: TObjectList<TCliente>;
      LItens: TList<TItemBusca>;
    begin
      try
        TCacheManager.Clientes.Lista;   // garante carga (lazy)
        TThread.Queue(nil,
          procedure
          begin
            LClientes := TCacheManager.Clientes.Lista;   // do cache (NAO liberar)
            LItens := TList<TItemBusca>.Create;
            try
              for var LCli in LClientes do
                LItens.Add(TItemBusca.Create(
                  Format('%s - %s', [LCli.Nome, LCli.Telefone]), LCli));

              TNavigationManager.AbrirBusca('Selecionar cliente', LItens.ToArray, False,
                procedure(const ASelecionados: TArray<TObject>)
                begin
                  if Length(ASelecionados) > 0 then
                  begin
                    TCacheManager.Carrinho.SetCliente(TCliente(ASelecionados[0]));
                    AtualizarCliente;   // preenche + trava + botao "Novo"
                    AtualizarTotal;     // cliente fiel pode ativar o +5%
                  end;
                end);
            finally
              LItens.Free;   // so o involucro; os TCliente sao do cache
            end;
          end);
      except
        on E: Exception do
        begin
          var LMsg := ExtrairMensagemErro(E.Message);
          TThread.Queue(nil,
            procedure
            begin
              TNavigationManager.Mensagem('Erro', 'Erro ao buscar clientes: ' + LMsg, MTErro);
            end);
        end;
      end;
    end);

end;

procedure TFramePedido.recConfirmarClick(Sender: TObject);
var
  LEditando: Boolean;
  LPedido: TPedido;
begin
  if TCacheManager.Carrinho.Vazio then
  begin
    TNavigationManager.Mensagem('Atenção', 'Adicione itens ao pedido.',
      MTAviso);
    Exit;
  end;


  var aCliente := TCacheManager.Carrinho.Cliente ;
  if not Assigned(aCliente) then
  try
    ResolverClienteInline;
  except
    on E: Exception do
    begin
      TNavigationManager.Mensagem('Erro',
        'Erro ao cadastrar cliente: ' + ExtrairMensagemErro(E.Message), MTErro);
      Exit;
    end;
  end;


  LEditando := TCacheManager.Carrinho.EmEdicao;
  LPedido := TCacheManager.Carrinho.Pedido;
  // o pedido em construção (carrinho é dono)

  recConfirmar.Enabled := False;
  lbConfirmar.Text := 'Salvando...';

  TTask.Run(
    procedure
    begin
      try
        if LEditando then
          TApiManager.Pedidos.Atualizar(LPedido).Free // PUT /pedidos/:id
        else
          TApiManager.Pedidos.Criar(LPedido).Free;
        // POST /pedidos (vem 'aberto')

        TThread.Queue(nil,
          procedure
          begin
            recConfirmar.Enabled := true;
            lbConfirmar.Text := 'Confirmar Pedido';
            TCacheManager.Carrinho.Limpar; // zera (e volta a POST: Id = 0)
            AtualizarCarrinho;
            if LEditando then
              TNavigationManager.Mensagem('Sucesso', 'Pedido atualizado.',
                MTSucesso)
            else
              TNavigationManager.Mensagem('Sucesso', 'Pedido salvo.',
                MTSucesso);
          end);
      except
        on E: Exception do
        begin
          var
          LMsg := ExtrairMensagemErro(E.Message);
          TThread.Queue(nil,
            procedure
            begin
              recConfirmar.Enabled := true;
              lbConfirmar.Text := 'Confirmar Pedido';
              TNavigationManager.Mensagem('Erro', 'Erro ao salvar: ' +
                LMsg, MTErro);
            end);
        end;
      end;
    end);
end;

procedure TFramePedido.recConsultaPedidoClick(Sender: TObject);
var
a:integer;
// helper rapido (pode ser uma function privada no frame)
begin

  TTask.Run(
    procedure
    var
      LItens: TList<TItemBusca>;
      LPed: TPedido;
    begin
      try
        FreeAndNil(FPedidosAbertos); // limpa a consulta anterior
        // libera a consulta anterior e guarda a nova como campo (vive enquanto a busca está aberta)
        var
        LLista := TApiManager.Pedidos.GetAbertos;
        TThread.Queue(nil,
          procedure
          begin
            FreeAndNil(FPedidosAbertos);
            FPedidosAbertos := LLista; // assume a posse

            LItens := TList<TItemBusca>.Create;
            try
              for var LPed in FPedidosAbertos do
              begin
                var LNomeCli := NomeClientePorId(LPed.IdCliente);
                if LNomeCli.Trim = '' then
                  LNomeCli := 'Consumidor';
                LItens.Add(TItemBusca.Create(
                  Format('Pedido #%d - %s - %s',
                    [LPed.Id, LNomeCli, FormatFloat('R$ ##0.00', LPed.ValorTotal)]),
                  LPed));
              end;              // guarda ref ao TPedido vivo (FPedidosAbertos é dona)

              TNavigationManager.AbrirBusca('Pedidos em aberto',
                LItens.ToArray, False,
                procedure(const ASelecionados: TArray<TObject>)
                begin
                  if Length(ASelecionados) > 0 then
                    CarregarPedidoSelecionado(TPedido(ASelecionados[0]).Id);
                  // não libero FPedidosAbertos aqui: só na próxima consulta ou no Destroy
                end);
            finally
              LItens.Free;
              // o invólucro de TItemBusca; os TPedido seguem em FPedidosAbertos
            end;
          end);
      except
        on E: Exception do
        begin
          var
          LMsg := ExtrairMensagemErro(E.Message);
          TThread.Queue(nil,
            procedure
            begin
              TNavigationManager.Mensagem('Erro', 'Erro ao buscar pedidos: ' +
                LMsg, MTErro);
            end);
        end;
      end;
    end);
end;

procedure TFramePedido.Rectangle2Click(Sender: TObject);
begin
  inherited;
  TCacheManager.Carrinho.Limpar; // zera itens E o Id (volta a POST)
  AtualizarCarrinho;
  FCategoriaSelecionada := nil;

end;

procedure TFramePedido.Rectangle3Click(Sender: TObject);
var
  LEditando: Boolean;
  LPedido: TPedido;
begin
  if TCacheManager.Carrinho.Vazio then
  begin
    TNavigationManager.Mensagem('Atenção', 'Adicione itens ao pedido.',
      MTAviso);
    Exit;
  end;

  var aCliente := TCacheManager.Carrinho.Cliente ;
  if not Assigned(aCliente) then
  try
    ResolverClienteInline;
  except
    on E: Exception do
    begin
      TNavigationManager.Mensagem('Erro',
        'Erro ao cadastrar cliente: ' + ExtrairMensagemErro(E.Message), MTErro);
      Exit;
    end;
  end;


  LEditando := TCacheManager.Carrinho.EmEdicao;
  LPedido := TCacheManager.Carrinho.Pedido;
  // o pedido em construção (carrinho é dono)

  recConfirmar.Enabled := False;
  lbConfirmar.Text := 'Salvando...';

  TTask.Run(
    procedure
    begin
      try
        if LEditando then
          TApiManager.Pedidos.Atualizar(LPedido).Free // PUT /pedidos/:id
        else
          TApiManager.Pedidos.Criar(LPedido).Free;
        // POST /pedidos (vem 'aberto')

        TThread.Queue(nil,
          procedure
          begin
            recConfirmar.Enabled := true;
            lbConfirmar.Text := 'Confirmar Pedido';
            // TCacheManager.Carrinho.Limpar;   // zera (e volta a POST: Id = 0)
            AtualizarCarrinho;

            TNavigationManager.irParaPagamento(OnPagamentoConcluido);
            // if LEditando then
            // TNavigationManager.Mensagem('Sucesso', 'Pedido atualizado.', MTSucesso)
            // else
            // TNavigationManager.Mensagem('Sucesso', 'Pedido salvo.', MTSucesso);
          end);
      except
        on E: Exception do
        begin
          var
          LMsg := ExtrairMensagemErro(E.Message);
          TThread.Queue(nil,
            procedure
            begin
              recConfirmar.Enabled := true;
              lbConfirmar.Text := 'Confirmar Pedido';
              TNavigationManager.Mensagem('Erro', 'Erro ao salvar: ' +
                LMsg, MTErro);
            end);
        end;
      end;
    end);

end;

procedure TFramePedido.timerCLickTimer(Sender: TObject);
begin
  inherited;
  // precisa disso aqui por questão de render da tela
  // se não, quando ele calcular as posições não vai fazer o calculo com o tamanmho correto
  // solução mais fácil é essa

  timerCLick.Enabled := False;

  TThread.ForceQueue(nil,
    procedure
    begin
      if FCategoriaManager.Data.Count > 0 then
        OnCategoriaClick(FCategoriaManager.Data[0]);

    end);

end;

procedure TFramePedido.CarregarPedidoSelecionado(AId: Integer);
begin
  TTask.Run(
    procedure
    var
      LPedido: TPedido;
    begin
      try
        LPedido := TApiManager.Pedidos.GetPorId(AId);
        // GET /pedidos/:id (COM itens)
        TThread.Queue(nil,
          procedure
          begin
            TCacheManager.Carrinho.CarregarPedido(LPedido);
            // copia tudo pra dentro
            AtualizarCarrinho;
            LPedido.Free; // libera DEPOIS de copiar, dentro do Queue
            TNavigationManager.Mensagem('Pedido',
              Format('Pedido #%d carregado.', [AId]), MTInfo);
          end);
      except
        on E: Exception do
        begin
          var
          LMsg := ExtrairMensagemErro(E.Message);
          TThread.Queue(nil,
            procedure
            begin
              TNavigationManager.Mensagem('Erro', 'Erro ao carregar pedido: ' +
                LMsg, MTErro);
            end);
        end;
      end;
    end);
end;

procedure TFramePedido.edBuscaChangeTracking(Sender: TObject);
begin
  FiltrarProdutos(edBusca.Text);
end;

procedure TFramePedido.edTelefoneClienteChangeTracking(Sender: TObject);
var
  LSoDigitos: string;
  C: Char;
begin
  LSoDigitos := '';
  for C in edTelefoneCliente.Text do
    if CharInSet(C, ['0'..'9']) then
      LSoDigitos := LSoDigitos + C;

  if Length(LSoDigitos) > 11 then
    LSoDigitos := Copy(LSoDigitos, 1, 11);

  if edTelefoneCliente.Text <> LSoDigitos then
  begin
    edTelefoneCliente.Text := LSoDigitos;
    edTelefoneCliente.CaretPosition := Length(LSoDigitos);
  end;
end;

procedure TFramePedido.OnAdicionaisConfirmados(Sender: TObject);
var
  LFrame: TFrameProduto;
begin
  LFrame := TFrameProduto(Sender);
  AdicionarAoCarrinho(FProdutoOverlay, LFrame.Selecionados);

end;

procedure TFramePedido.VerificarPromocaoRefri;
var
  LRefri: TProduto;
begin
  if TCacheManager.Carrinho.TemDireitoRefri and not TCacheManager.Carrinho.TemRefriBrinde
  then // só checa o BRINDE, não avulso
  begin
    LRefri := nil;
    for var P in TCacheManager.Produtos.Lista do
      if SameText(P.Nome, PROMO_REFRI) then
      begin
        LRefri := P;
        Break;
      end;

    if Assigned(LRefri) then
    begin
      TCacheManager.Carrinho.AddRefriBrinde(LRefri); // marca como brinde
      AtualizarCarrinho;
      TNavigationManager.Mensagem('Promoção',
        'Você ganhou um Refrigerante grátis!', MTSucesso);
    end;
  end
  else if (not TCacheManager.Carrinho.TemDireitoRefri) and
    TCacheManager.Carrinho.TemRefriBrinde then
  begin
    TCacheManager.Carrinho.RemoverRefriBrinde; // remove só o brinde
    AtualizarCarrinho;
  end;
end;

procedure TFramePedido.OnPagamentoConcluido(Sender: TObject);
begin
  // pagou -> limpa e redesenha
  TCacheManager.Carrinho.Limpar;
  AtualizarCarrinho;
end;

procedure TFramePedido.AtualizarCliente;
var
  LCliente: TCliente;
begin
  LCliente := TCacheManager.Carrinho.Cliente;

  if Assigned(LCliente) then
  begin
    // tem cliente -> exibe nos edits e trava; botao vira "Novo"
    edNomeCliente.Text := LCliente.Nome;
    edTelefoneCliente.Text := LCliente.Telefone;
    edNomeCliente.Enabled := False;
    edTelefoneCliente.Enabled := False;
    lbBtnBuscar.Text := 'Novo';
  end
  else
  begin
    // sem cliente -> libera os edits pra cadastro inline; botao "Buscar"
    edNomeCliente.Enabled := true;
    edTelefoneCliente.Enabled := true;
    lbBtnBuscar.Text := 'Buscar';
  end;
end;


procedure TFramePedido.ResolverClienteInline;
var
  LNome: string;
  LNovo, LCriado: TCliente;
begin
  LNome := edNomeCliente.Text.Trim;
  if LNome = '' then
    Exit;

  LNovo := TCliente.Create;
  try
    LNovo.Nome := LNome;
    LNovo.Telefone := edTelefoneCliente.Text.Trim;
    LNovo.DataCadastro := FormatDateTime('yyyy-mm-dd', Now);

    LCriado := TApiManager.Clientes.Criar(LNovo);
    // POST /clientes -> retorna com Id
    TCacheManager.Carrinho.SetCliente(LCriado);
    TCacheManager.Clientes.Invalidar;
  finally
    LNovo.Free;
  end;

edNomeCliente.Text:='';
edTelefoneCliente.Text:='';
end;


function  TFramePedido.NomeClientePorId(AId: Integer): string;
begin
  Result := '';
  for var LCli in TCacheManager.Clientes.Lista do
    if LCli.Id = AId then
      Exit(LCli.Nome);
end;


end.
