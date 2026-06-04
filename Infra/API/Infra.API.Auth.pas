unit Infra.API.Auth;

interface

uses
  Model.Classes.Usuario, Infra.API.Cliente;

type
  TInfraApiAuth = class
  private
    FCliente: TApiCliente;
  public
    constructor Create(ACliente: TApiCliente);
    function Login(const ALogin, ASenha: string): TUsuario;
  end;

implementation

uses
  System.SysUtils, System.JSON, REST.Json;

constructor TInfraApiAuth.Create(ACliente: TApiCliente);
begin
  inherited Create;
  FCliente := ACliente;
end;

function TInfraApiAuth.Login(const ALogin, ASenha: string): TUsuario;
var
  Body, Resposta: string;
begin
  Body := Format('{"login":"%s","senha":"%s"}', [ALogin, ASenha]);
  Resposta := FCliente.Post('/auth/login', Body);   // pode lançar EApiException
  Result := TJson.JsonToObject<TUsuario>(Resposta);
end;

end.
