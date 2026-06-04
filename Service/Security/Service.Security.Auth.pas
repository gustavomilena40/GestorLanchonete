unit Service.Security.Auth;

interface

uses
  Model.Classes.Usuario;

type
  TAuthService = class
  public
    // retorna o usuário se login+senha conferem; nil se não
    function Autenticar(const ALogin, ASenha: string): TUsuario;
  end;

implementation

uses
  System.SysUtils,
  Infra.Repository.Usuario, Infra.Security.Hash;

function TAuthService.Autenticar(const ALogin, ASenha: string): TUsuario;
var
  Repo: TUsuarioRepository;
  Usuario: TUsuario;
  HashSenha: string;
begin
  Result := nil;
  Repo := TUsuarioRepository.Create;
  try
    Usuario := Repo.BuscarPorLogin(ALogin);
    if not Assigned(Usuario) then
      Exit;   // login não existe

    HashSenha := THashHelper.SHA256(ASenha);
    if Usuario.Senha = HashSenha then
      Result := Usuario        // senha confere, devolve o usuário
    else
      Usuario.Free;            // senha errada, libera e retorna nil
  finally
    Repo.Free;
  end;
end;

end.
