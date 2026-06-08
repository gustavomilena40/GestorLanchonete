program GestorLanchonete;

uses
  System.StartUpCopy,
  FMX.Forms,
  FMX.Skia,
  View.Forms.FMX.MainGestor in 'View\Forms\FMX\View.Forms.FMX.MainGestor.pas' {FormMainGestor},
  Service.Security.Sessao in 'Service\Security\Service.Security.Sessao.pas',
  Infra.API.Cliente in 'Infra\API\Infra.API.Cliente.pas',
  Infra.API.Auth in 'Infra\API\Infra.API.Auth.pas',
  Infra.API.Base in 'Infra\API\Infra.API.Base.pas',
  Infra.API.Ingrediente in 'Infra\API\Infra.API.Ingrediente.pas',
  Infra.API.Categoria in 'Infra\API\Infra.API.Categoria.pas',
  Infra.API.Produto in 'Infra\API\Infra.API.Produto.pas',
  Service.API.Manager in 'Service\API\Service.API.Manager.pas',
  Infra.Navigation.Controller in 'Infra\Navigation\Infra.Navigation.Controller.pas',
  Service.Navigation.Manager in 'Service\Navigation\Service.Navigation.Manager.pas',
  View.Frames.FMX.MenuCadastro in 'View\Frames\FMX\View.Frames.FMX.MenuCadastro.pas' {FrameMenuCadastro: TFrame},
  View.Frames.FMX.Login in 'View\Frames\FMX\View.Frames.FMX.Login.pas' {FrameLogin: TFrame},
  View.Frames.FMX.Base in 'View\Frames\FMX\View.Frames.FMX.Base.pas' {FrameBase: TFrame},
  View.Frames.FMX.CadastroIngrediente in 'View\Frames\FMX\View.Frames.FMX.CadastroIngrediente.pas' {FrameCadastroIngrediente: TFrame},
  Service.Cache.Manager in 'Service\Cache\Service.Cache.Manager.pas',
  Service.Cache.Lista in 'Service\Cache\Service.Cache.Lista.pas',
  Model.Generics.Types in 'Model\Generics\Model.Generics.Types.pas',
  View.Frames.FMX.PopUpMensagem in 'View\Frames\FMX\View.Frames.FMX.PopUpMensagem.pas' {FramePopUpMensagem: TFrame},
  View.Frames.FMX.CadastroCategoria in 'View\Frames\FMX\View.Frames.FMX.CadastroCategoria.pas' {FrameCadastroCategoria: TFrame},
  Infra.API.Util in 'Infra\API\Infra.API.Util.pas',
  View.Frames.FMX.CadastroUsuario in 'View\Frames\FMX\View.Frames.FMX.CadastroUsuario.pas' {FrameCadastroUsuario: TFrame},
  Model.Classes.Categoria in 'Model\Classes\Model.Classes.Categoria.pas',
  Model.Classes.Cliente in 'Model\Classes\Model.Classes.Cliente.pas',
  Model.Classes.Ingrediente in 'Model\Classes\Model.Classes.Ingrediente.pas',
  Model.Classes.Pedido in 'Model\Classes\Model.Classes.Pedido.pas',
  Model.Classes.PedidoProduto in 'Model\Classes\Model.Classes.PedidoProduto.pas',
  Model.Classes.PedidoProdutoIngrediente in 'Model\Classes\Model.Classes.PedidoProdutoIngrediente.pas',
  Model.Classes.Produto in 'Model\Classes\Model.Classes.Produto.pas',
  Model.Classes.Usuario in 'Model\Classes\Model.Classes.Usuario.pas',
  Infra.API.Usuario in 'Infra\API\Infra.API.Usuario.pas',
  View.Frames.FMX.CadastroProduto in 'View\Frames\FMX\View.Frames.FMX.CadastroProduto.pas' {FrameCadastroProduto: TFrame},
  Model.Generics.ItemBusca in 'Model\Generics\Model.Generics.ItemBusca.pas',
  View.Frames.FMX.Busca in 'View\Frames\FMX\View.Frames.FMX.Busca.pas' {FrameBusca: TFrame},
  Service.Cache.Carrinho in 'Service\Cache\Service.Cache.Carrinho.pas',
  Infra.Frames.GenericCardManager in 'Infra\Frames\Infra.Frames.GenericCardManager.pas',
  View.Frames.FMX.Pedido in 'View\Frames\FMX\View.Frames.FMX.Pedido.pas' {FramePedido: TFrame},
  View.Frames.FMX.CardCategoria in 'View\Frames\FMX\View.Frames.FMX.CardCategoria.pas' {FrameCardCategoria: TFrame},
  View.Frames.FMX.CardProduto in 'View\Frames\FMX\View.Frames.FMX.CardProduto.pas' {FrameCardProduto: TFrame},
  Infra.Frames.ConfigCardCategoria in 'Infra\Frames\Infra.Frames.ConfigCardCategoria.pas',
  Infra.Frames.ConfigCardProduto in 'Infra\Frames\Infra.Frames.ConfigCardProduto.pas',
  View.Frames.FMX.CardIngrediente in 'View\Frames\FMX\View.Frames.FMX.CardIngrediente.pas' {FrameCardIngrediente: TFrame},
  Infra.Frames.ConfigCardIngrediente in 'Infra\Frames\Infra.Frames.ConfigCardIngrediente.pas',
  View.Frames.FMX.Produto in 'View\Frames\FMX\View.Frames.FMX.Produto.pas' {FrameProduto: TFrame},
  View.Frames.FMX.CardItemCarrinho in 'View\Frames\FMX\View.Frames.FMX.CardItemCarrinho.pas' {FrameCardItemCarrinho: TFrame},
  Infra.Frames.ConfigCardItemCarrinho in 'Infra\Frames\Infra.Frames.ConfigCardItemCarrinho.pas',
  Infra.API.Pedido in 'Infra\API\Infra.API.Pedido.pas',
  View.Frames.FMX.Pagamento in 'View\Frames\FMX\View.Frames.FMX.Pagamento.pas' {FramePagamento: TFrame},
  Infra.API.Entidade.Cliente in 'Infra\API\Infra.API.Entidade.Cliente.pas',
  View.Frames.FMX.Dashboard in 'View\Frames\FMX\View.Frames.FMX.Dashboard.pas' {FrameDashboard: TFrame},
  Infra.API.Dashboard in 'Infra\API\Infra.API.Dashboard.pas',
  Model.Classes.Dashboard in 'Model\Classes\Model.Classes.Dashboard.pas',
  View.Frames.FMX.CardItemDashboard in 'View\Frames\FMX\View.Frames.FMX.CardItemDashboard.pas' {FrameCardItemDashboard: TFrame},
  Infra.Frames.ConfigCardItemDashboardProduto in 'Infra\Frames\Infra.Frames.ConfigCardItemDashboardProduto.pas',
  Infra.Frames.ConfigCardItemDashboardIngrediente in 'Infra\Frames\Infra.Frames.ConfigCardItemDashboardIngrediente.pas',
  Service.HTTP.Cambio in 'Service\HTTP\Service.HTTP.Cambio.pas',
  Service.Dashboard.CsvExporter in 'Service\Dashboard\Service.Dashboard.CsvExporter.pas',
  Infra.Error.Handler in 'Infra\Error\Infra.Error.Handler.pas',
  Infra.Messaging.Atalho in 'Infra\Messaging\Infra.Messaging.Atalho.pas';

{$R *.res}

begin
  ReportMemoryLeaksOnShutdown:=true;
  GlobalUseSkia := True;
  Application.Initialize;
  Application.OnException := TErrorHandler.HandleException;
  Application.CreateForm(TFormMainGestor, FormMainGestor);
  Application.CreateForm(TFramePedido, FramePedido);
  Application.Run;
end.
