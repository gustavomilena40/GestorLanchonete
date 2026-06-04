unit Infra.HTTP.Controller.Auth;

interface

uses
  Horse;

type
  TAuthController = class
  public
    class procedure RegisterRoutes;
    class procedure Login(Req: THorseRequest; Res: THorseResponse);
  end;

implementation

uses
  System.SysUtils, System.JSON, REST.Json,
  Service.Security.Auth, Model.Classes.Usuario;

class procedure TAuthController.RegisterRoutes;
begin
  THorse.Post('/auth/login', Login);
end;

class procedure TAuthController.Login(Req: THorseRequest; Res: THorseResponse);
var
  Service: TAuthService;
  Usuario: TUsuario;
  Body: TJSONObject;
  LLogin, LSenha: string;
begin
  Body := TJSONObject.ParseJSONValue(Req.Body) as TJSONObject;
  try
    if not Assigned(Body) then
    begin
      Res.Send('{"error":"Body invalido"}').Status(400);
      Exit;
    end;

    LLogin := Body.GetValue<string>('login', '');
    LSenha := Body.GetValue<string>('senha', '');

    Service := TAuthService.Create;
    try
      Usuario := Service.Autenticar(LLogin, LSenha);
      if Assigned(Usuario) then
      try
        Usuario.Senha := '';   // NUNCA devolve o hash da senha na resposta
        Res.Send(TJson.ObjectToJsonString(Usuario)).Status(200);
      finally
        Usuario.Free;
      end
      else
        Res.Send('{"error":"Login ou senha inválidos"}').Status(401);
    finally
      Service.Free;
    end;
  finally
    Body.Free;
  end;
end;

end.
