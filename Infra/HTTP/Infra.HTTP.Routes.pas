unit Infra.HTTP.Routes;

interface

procedure RegisterRoutes;

implementation

uses
  Horse, System.JSON,
  Infra.HTTP.Controller.Ingrediente,
  Infra.HTTP.Controller.Categoria,
  infra.HTTP.Controller.Produto,
  Infra.HTTP.Controller.Auth;

procedure RegisterHealthCheck;
begin
  THorse.Get('/ping',
    procedure(Req: THorseRequest; Res: THorseResponse)
    begin
      Res.Send(
        TJSONObject.Create
          .AddPair('status', 'ok')
          .AddPair('message', 'API Lanchonete no ar!')
      ).Status(200);
    end);
end;

procedure RegisterRoutes;
begin
  RegisterHealthCheck;
  TIngredienteController.RegisterRoutes;
   TCategoriaController.RegisterRoutes;
   TProdutoController.RegisterRoutes;
   TAuthController.RegisterRoutes;
    // <- adiciona
end;

end.
