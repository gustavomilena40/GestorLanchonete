program ApiBackendServer;

uses
  Vcl.Forms,
  View.Forms.Vcl.MainAPIConsole in 'View\Forms\VCL\View.Forms.Vcl.MainAPIConsole.pas' {FormAPIConsole},
  Infra.DB.DataModule in 'Infra\DB\Infra.DB.DataModule.pas' {DatabaseManager: TDataModule},
  Infra.Repository.Generic in 'Infra\Repository\Infra.Repository.Generic.pas',
  Infra.Repository.Ingrediente in 'Infra\Repository\Infra.Repository.Ingrediente.pas',
  Infra.HTTP.Controller.Ingrediente in 'Infra\HTTP\Controller\Infra.HTTP.Controller.Ingrediente.pas',
  Infra.HTTP.Routes in 'Infra\HTTP\Infra.HTTP.Routes.pas',
  Infra.Repository.Categoria in 'Infra\Repository\Infra.Repository.Categoria.pas',
  Infra.HTTP.Controller.Categoria in 'Infra\HTTP\Controller\Infra.HTTP.Controller.Categoria.pas',
  Infra.Repository.Produto in 'Infra\Repository\Infra.Repository.Produto.pas',
  Infra.HTTP.Controller.Produto in 'Infra\HTTP\Controller\Infra.HTTP.Controller.Produto.pas',
  Model.Classes.Categoria in 'Model\Classes\Model.Classes.Categoria.pas',
  Model.Classes.Ingrediente in 'Model\Classes\Model.Classes.Ingrediente.pas',
  Model.Classes.Produto in 'Model\Classes\Model.Classes.Produto.pas',
  Infra.HTTP.Middleware.Logger in 'Infra\HTTP\Middleware\Infra.HTTP.Middleware.Logger.pas',
  Model.Classes.Usuario in 'Model\Classes\Model.Classes.Usuario.pas',
  Infra.Security.Hash in 'Infra\Security\Infra.Security.Hash.pas',
  Infra.Repository.Usuario in 'Infra\Repository\Infra.Repository.Usuario.pas',
  Infra.HTTP.Controller.Auth in 'Infra\HTTP\Controller\Infra.HTTP.Controller.Auth.pas',
  Service.Security.Auth in 'Service\Security\Service.Security.Auth.pas',
  Model.Classes.Cliente in 'Model\Classes\Model.Classes.Cliente.pas',
  Infra.Repository.Cliente in 'Infra\Repository\Infra.Repository.Cliente.pas',
  Infra.HTTP.Controller.Cliente in 'Infra\HTTP\Controller\Infra.HTTP.Controller.Cliente.pas',
  Model.Classes.Pedido in 'Model\Classes\Model.Classes.Pedido.pas',
  Model.Classes.PedidoProdutoIngrediente in 'Model\Classes\Model.Classes.PedidoProdutoIngrediente.pas',
  Model.Classes.PedidoProduto in 'Model\Classes\Model.Classes.PedidoProduto.pas',
  Infra.Repository.Pedido in 'Infra\Repository\Infra.Repository.Pedido.pas',
  Infra.HTTP.Controller.Pedido in 'Infra\HTTP\Controller\Infra.HTTP.Controller.Pedido.pas',
  Infra.HTTP.Controller.Usuario in 'Infra\HTTP\Controller\Infra.HTTP.Controller.Usuario.pas',
  Model.Classes.Dashboard in 'Model\Classes\Model.Classes.Dashboard.pas',
  Infra.Repository.Dashboard in 'Infra\Repository\Infra.Repository.Dashboard.pas',
  Infra.HTTP.Controller.Dashboard in 'Infra\HTTP\Controller\Infra.HTTP.Controller.Dashboard.pas';

{$R *.res}

begin


  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFormAPIConsole, FormAPIConsole);
  Application.Run;


end.
