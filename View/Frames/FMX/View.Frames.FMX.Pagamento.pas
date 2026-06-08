unit View.Frames.FMX.Pagamento;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Objects, FMX.StdCtrls, FMX.Layouts,
  FMX.Edit, FMX.Controls.Presentation,
  View.Frames.FMX.Base,
  System.Generics.Collections,
  Model.Classes.Cliente;

type
  TFramePagamento = class(TFrameBase)
    recFundo: TRectangle;
    recPainel: TRectangle;
    recHeader: TRectangle;
    lbTitulo: TLabel;
    recResumo: TRectangle;
    lbResumoTitulo: TLabel;
    laySubtotal: TLayout;
    lbSubtotalLabel: TLabel;
    lbSubtotal: TLabel;
    layDescontoResumo: TLayout;
    lbDescontoLabel: TLabel;
    lbDesconto: TLabel;
    Line1: TLine;
    layTotal: TLayout;
    lbTotalLabel: TLabel;
    lbTotal: TLabel;
    recConfirmar: TRectangle;
    lbConfirmar: TLabel;
    layEsquerda: TLayout;
    lbMetodoTitulo: TLabel;
    layMetodos: TLayout;
    layLinha1: TLayout;
    recDinheiro: TRectangle;
    lbDinheiro: TLabel;
    recDebito: TRectangle;
    lbDebito: TLabel;
    layLinha2: TLayout;
    recCredito: TRectangle;
    lbCredito: TLabel;
    recPix: TRectangle;
    lbPix: TLabel;
    lbClienteTitulo: TLabel;
    recClienteSelecionado: TRectangle;
    lbClienteNome: TLabel;
    recBtnBuscarCliente: TRectangle;
    lbBtnBuscar: TLabel;
    layInline: TLayout;
    lbInlineTitulo: TLabel;
    recNome: TRectangle;
    edNomeCliente: TEdit;
    recTelefone: TRectangle;
    edTelefoneCliente: TEdit;
    recVoltar: TCircle;
    lbVoltar: TLabel;
    procedure recConfirmarClick(Sender: TObject);
    procedure MetodoClick(Sender: TObject);
    procedure recBtnBuscarClienteClick(Sender: TObject);
    procedure recVoltarClick(Sender: TObject);
    procedure edTelefoneClienteChangeTracking(Sender: TObject);
  private
    FMetodo: Integer;   // 0 = nenhum; >0 = metodo selecionado (simbolico, nao vai pro banco)
    procedure AtualizarResumo;
    procedure AtualizarCliente;
    procedure MarcarMetodo(ASelecionado: TRectangle);
    procedure ResolverClienteInline;   // se preencheu inline, cadastra e seta no carrinho
  public
    procedure Configurar;   // monta a tela (chamado apos MostrarPopUp)
    procedure Iniciar; override;
  end;

implementation

{$R *.fmx}

uses
  Service.Cache.Manager, Service.Navigation.Manager, Service.API.Manager,
  Model.Generics.Types, Model.Generics.ItemBusca, Infra.API.Util,
  System.Threading;

const
  COR_METODO_NORMAL = $FFFFFFFF;
  COR_METODO_SEL    = $FFEAF1FB;
  COR_BORDA_NORMAL  = $FFE0E0E0;
  COR_BORDA_SEL     = $FF004EA4;

{ ===== Ciclo de vida ===== }

procedure TFramePagamento.Iniciar;
begin
  inherited;
Configurar;
  // montagem real em Configurar (MostrarPopUp nao chama Iniciar)
end;

procedure TFramePagamento.Configurar;
begin
  FMetodo := 0;
  AtualizarResumo;
  AtualizarCliente;
end;

procedure TFramePagamento.edTelefoneClienteChangeTracking(Sender: TObject);
var
  LSoDigitos: string;
  C: Char;
begin
  // mantem so digitos
  LSoDigitos := '';
  for C in edTelefoneCliente.Text do
    if CharInSet(C, ['0'..'9']) then
      LSoDigitos := LSoDigitos + C;

  // limita a 11 (DDD + celular)
  if Length(LSoDigitos) > 11 then
    LSoDigitos := Copy(LSoDigitos, 1, 11);

  // só reescreve se mudou (evita loop de evento e cursor saltando)
  if edTelefoneCliente.Text <> LSoDigitos then
  begin
    edTelefoneCliente.Text := LSoDigitos;
    edTelefoneCliente.CaretPosition := Length(LSoDigitos);   // cursor no fim
  end;
end;

{ ===== Resumo ===== }

procedure TFramePagamento.AtualizarResumo;
var
  LDesconto: Double;
begin
  LDesconto := TCacheManager.Carrinho.Desconto;

  lbSubtotal.Text := FormatFloat('R$ ##0.00', TCacheManager.Carrinho.Subtotal);
  lbDesconto.Text := '- ' + FormatFloat('R$ ##0.00', LDesconto);
  lbTotal.Text    := FormatFloat('R$ ##0.00', TCacheManager.Carrinho.Total);

  layDescontoResumo.Visible := LDesconto > 0;
end;

{ ===== Cliente ===== }

procedure TFramePagamento.AtualizarCliente;
begin
  var lCliente:=TCacheManager.Carrinho.Cliente;
  if Assigned(lCliente) then
    lbClienteNome.Text := TCacheManager.Carrinho.Cliente.Nome
  else
    lbClienteNome.Text := 'Nenhum cliente selecionado';
end;

procedure TFramePagamento.recBtnBuscarClienteClick(Sender: TObject);
begin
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
                    AtualizarCliente;
                    TCacheManager.Carrinho.Desconto;
                    AtualizarResumo;   // cliente fiel pode mudar o desconto (+5%)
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

// se o usuario preencheu o nome inline, cadastra o cliente e seta no carrinho.
// se nao preencheu, nao faz nada (usa o que ja estiver selecionado pela busca).
procedure TFramePagamento.ResolverClienteInline;
var
  LNome: string;
  LNovo, LCriado: TCliente;
begin
  LNome := edNomeCliente.Text.Trim;
  if LNome = '' then
  begin
    TCacheManager.Carrinho.SetCliente(TCacheManager.Clientes.BuscarPorId(1));
    exit;
  end;

  LNovo := TCliente.Create;
  try
    LNovo.Nome         := LNome;
    LNovo.Telefone     := edTelefoneCliente.Text.Trim;
    LNovo.DataCadastro := FormatDateTime('yyyy-mm-dd', Now);   // ISO, igual o seed/back

    LCriado := TApiManager.Clientes.Criar(LNovo);   // POST /clientes -> retorna com Id
    TCacheManager.Carrinho.SetCliente(LCriado);
    TCacheManager.Clientes.Invalidar;   // cache desatualizado: novo cliente entra na proxima busca
  finally
    LNovo.Free;   // a copia enviada; o retorno (LCriado) e outro objeto
  end;
end;

{ ===== Metodos de pagamento (simbolico) ===== }

procedure TFramePagamento.MarcarMetodo(ASelecionado: TRectangle);

  procedure Estiliza(R: TRectangle; ASel: Boolean);
  begin
    if ASel then
    begin
      R.Fill.Color := COR_METODO_SEL;
      R.Stroke.Color := COR_BORDA_SEL;
    end
    else
    begin
      R.Fill.Color := COR_METODO_NORMAL;
      R.Stroke.Color := COR_BORDA_NORMAL;
    end;
  end;

begin
  Estiliza(recDinheiro, ASelecionado = recDinheiro);
  Estiliza(recDebito,   ASelecionado = recDebito);
  Estiliza(recCredito,  ASelecionado = recCredito);
  Estiliza(recPix,      ASelecionado = recPix);
end;

procedure TFramePagamento.MetodoClick(Sender: TObject);
begin
  if Sender is TRectangle then
  begin
    FMetodo := TRectangle(Sender).Tag;
    MarcarMetodo(TRectangle(Sender));
  end;
end;

{ ===== Acoes ===== }

procedure TFramePagamento.recVoltarClick(Sender: TObject);
begin
  DispararClose;
end;

procedure TFramePagamento.recConfirmarClick(Sender: TObject);
var
  LId: Integer;
begin
  // 1. pedido precisa estar salvo (ter Id) pra poder pagar
  LId := TCacheManager.Carrinho.Pedido.Id;
  if LId <= 0 then
  begin
    TNavigationManager.Mensagem('Atencao',
      'O pedido precisa estar salvo antes de pagar.', MTAviso);
    Exit;
  end;

  // 2. metodo de pagamento selecionado
  if FMetodo = 0 then
  begin
    TNavigationManager.Mensagem('Atencao', 'Selecione um metodo de pagamento.', MTAviso);
    Exit;
  end;

  // 3. resolve cliente inline (se o usuario digitou nome novo)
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

  // 4. EXIGE cliente: so paga se houver cliente (selecionado ou cadastrado)
  var lCliente:=TCacheManager.Carrinho.Cliente;

  if not Assigned(lCliente) then
  begin
    TNavigationManager.Mensagem('Atencao',
      'Selecione ou cadastre um cliente para finalizar o pagamento.', MTAviso);
    AtualizarCliente;
    Exit;
  end;

  // 5. tudo ok -> paga
  recConfirmar.Enabled := False;
  lbConfirmar.Text := 'Processando...';

  TTask.Run(
    procedure
    begin
      try
        TApiManager.Pedidos.Pagar(LId);   // PUT /pedidos/:id/pagar
        TThread.Queue(nil,
          procedure
          begin
            recConfirmar.Enabled := True;
            lbConfirmar.Text := 'Confirmar Pagamento';
            TCacheManager.Carrinho.Limpar;   // pago -> esvazia o carrinho
            TNavigationManager.Mensagem('Sucesso', 'Pagamento realizado!', MTSucesso);
            DispararConfirm;
            DispararClose;

          end);
      except
        on E: Exception do
        begin
          var LMsg := ExtrairMensagemErro(E.Message);
          TThread.Queue(nil,
            procedure
            begin
              recConfirmar.Enabled := True;
              lbConfirmar.Text := 'Confirmar Pagamento';
              TNavigationManager.Mensagem('Erro', 'Erro ao pagar: ' + LMsg, MTErro);
            end);
        end;
      end;
    end);
end;

end.
