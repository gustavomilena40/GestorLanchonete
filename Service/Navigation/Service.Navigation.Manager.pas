unit Service.Navigation.Manager;

interface
uses
  FMX.Forms, FMX.Types, Model.Generics.Types,Model.Generics.ItemBusca,
  Model.Classes.Produto, System.Classes ;

type
  TNavigationManager = class
  public
    class procedure Inicializar(AContainer: TFmxObject; AFormPrincipal: TForm);
    class procedure IrParaMenuCadastro;
    class procedure IrParaLogin;
    class procedure IrParaCadastroIngrediente;
    class procedure IrParaCadastroCategoria;
    class procedure Mensagem(const ATitulo, AMensagem: string; const ATipo: TMensagemType = MTInfo);
    class procedure IrParaCadastroUsuario;
    class procedure IrParaCadastroProduto;
    class procedure AbrirBusca(const ATitulo: string;
    const AItens: TArray<TItemBusca>; AMultiSelecao: Boolean;
    AOnConfirmar: TBuscaConfirmCallback);
    class procedure IrParaPedidos;
    class procedure AbrirOverlayProduto(AProduto: TProduto;
      AOnConfirmar: TNotifyEvent);
    class procedure irParaPagamento(aOnConfirm:TNotifyEvent);
    class procedure irParaDashboard;

    // descomenta conforme cria cada frame:
    //
    // class procedure IrParaCadastroIngrediente;
    //
    // class procedure IrParaCadastroCliente;
    // ;
  end;

implementation

uses
  Infra.Navigation.Controller,
  View.Frames.FMX.MenuCadastro,
  View.frames.FMX.Login,
  view.Frames.FMX.CadastroIngrediente,
  View.Frames.FMX.PopUpMensagem,
  View.Frames.FMX.CadastroCategoria,
  View.Frames.FMX.CadastroUsuario,
  View.Frames.FMX.CadastroProduto,
  View.Frames.FMX.Busca,
  View.Frames.FMX.Pedido,
  View.Frames.FMX.Produto,
  View.Frames.FMX.Pagamento,
  View.Frames.FMX.Dashboard;



class procedure TNavigationManager.AbrirOverlayProduto(AProduto: TProduto;
  AOnConfirmar: TNotifyEvent);
var
  Frame: TFrameProduto;
begin
  Frame := TFrameProduto(
    TNavigationController.Instancia.MostrarPopUp(TFrameProduto));
  Frame.OnConfirm := AOnConfirmar;     // o pedido recebe o frame no Sender e lê Selecionados
  Frame.Configurar(AProduto);

end;

class procedure TNavigationManager.Inicializar(AContainer: TFmxObject; AFormPrincipal: TForm);
begin
  TNavigationController.Instancia.Inicializar(AContainer,AFormPrincipal);   // passa o client cinza

end;

class procedure TNavigationManager.IrParaCadastroCategoria;
begin
  TNavigationController.Instancia.MostrarFrame(TFrameCadastroCategoria);
end;

class procedure TNavigationManager.IrParaCadastroIngrediente;
begin
  TNavigationController.Instancia.MostrarFrame(TFrameCadastroIngrediente);

end;

class procedure TNavigationManager.IrParaCadastroProduto;
begin
  TNavigationController.Instancia.MostrarFrame(TFrameCadastroProduto);

end;

class procedure TNavigationManager.IrParaCadastroUsuario;
begin

  TNavigationController.Instancia.MostrarFrame(TFrameCadastroUsuario);

end;

class procedure TNavigationManager.irParaDashboard;
begin
  TNavigationController.Instancia.MostrarFrame(TFrameDashboard);

end;

class procedure TNavigationManager.IrParaLogin;
begin
  TNavigationController.Instancia.MostrarOverlay(TFrameLogin);

end;

class procedure TNavigationManager.IrParaMenuCadastro;
begin
  TNavigationController.Instancia.MostrarFrame(TFrameMenuCadastro);
end;

class procedure TNavigationManager.irParaPagamento(aOnConfirm:TNotifyEvent);
var
  Frame: TFramePagamento;
begin
  Frame := TFramePagamento(
    TNavigationController.Instancia.MostrarPopUp(TFramePagamento));
  Frame.OnConfirm := aOnConfirm;   // tela de pedido recebe o aviso de "pagou"
  Frame.Configurar;
end;

class procedure TNavigationManager.IrParaPedidos;
begin
   TNavigationController.Instancia.MostrarFrame(TFramePedido);

end;

class procedure TNavigationManager.Mensagem(const ATitulo, AMensagem: string;
  const ATipo: TMensagemType);
var
  Popup: TFramePopUpMensagem;
begin
  Popup := TFramePopUpMensagem(
    TNavigationController.Instancia.MostrarPopUp(TFramePopUpMensagem));
  Popup.Exibir(ATitulo, AMensagem, ATipo);
end;

class procedure TNavigationManager.AbrirBusca(const ATitulo: string;
  const AItens: TArray<TItemBusca>; AMultiSelecao: Boolean;
  AOnConfirmar: TBuscaConfirmCallback);
var
  Frame: TFrameBusca;
begin
  Frame := TFrameBusca(
    TNavigationController.Instancia.MostrarPopUp(TFrameBusca));
  Frame.Configurar(ATitulo, AItens, AMultiSelecao, AOnConfirmar);
end;

end.
