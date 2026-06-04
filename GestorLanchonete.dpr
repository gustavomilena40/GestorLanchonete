program GestorLanchonete;

uses
  System.StartUpCopy,
  FMX.Forms,
  View.Forms.FMX.MainGestor in 'View\Forms\FMX\View.Forms.FMX.MainGestor.pas' {Form1},
  Service.Security.Sessao in 'Service\Security\Service.Security.Sessao.pas',
  Infra.API.Cliente in 'Infra\API\Infra.API.Cliente.pas',
  Infra.API.Auth in 'Infra\API\Infra.API.Auth.pas',
  Infra.API.Base in 'Infra\API\Infra.API.Base.pas',
  Infra.API.Ingrediente in 'Infra\API\Infra.API.Ingrediente.pas',
  Infra.API.Categoria in 'Infra\API\Infra.API.Categoria.pas',
  Infra.API.Produto in 'Infra\API\Infra.API.Produto.pas',
  Service.API.Manager in 'Service\API\Service.API.Manager.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
