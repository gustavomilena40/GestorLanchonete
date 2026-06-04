unit Service.Security.Sessao;

interface

uses
  Model.Classes.Usuario;

type
  TSessao = class
  private
    class var FInstancia: TSessao;
  private
    FUsuario: TUsuario;
    constructor CreatePrivate;

  public
    class function Instancia: TSessao;
    class procedure Liberar;

    procedure Login(AUsuario: TUsuario);
    procedure Logout;

    function Logado: Boolean;

    property Usuario: TUsuario read FUsuario;

    function EhAdmin: Boolean;
    function EhGerente: Boolean;
    function EhAtendente: Boolean;
    function PodeGerenciarCadastros: Boolean;
    function PodeFazerPedido: Boolean;
  end;

implementation

uses
  System.SysUtils;

constructor TSessao.CreatePrivate;
begin
  inherited Create;
  FUsuario := nil;
end;

class function TSessao.Instancia: TSessao;
begin
  if not Assigned(FInstancia) then
    FInstancia := TSessao.CreatePrivate;
  Result := FInstancia;
end;

class procedure TSessao.Liberar;
begin
  if Assigned(FInstancia) then
    FreeAndNil(FInstancia);
end;

procedure TSessao.Login(AUsuario: TUsuario);
begin
  if Assigned(FUsuario) then
    FUsuario.Free;
  FUsuario := AUsuario;
end;

procedure TSessao.Logout;
begin
  if Assigned(FUsuario) then
    FreeAndNil(FUsuario);
end;

function TSessao.Logado: Boolean;
begin
  Result := Assigned(FUsuario);
end;

function TSessao.EhAdmin: Boolean;
begin
  Result := Logado and (FUsuario.Perfil = 'admin');
end;

function TSessao.EhGerente: Boolean;
begin
  Result := Logado and (FUsuario.Perfil = 'gerente');
end;

function TSessao.EhAtendente: Boolean;
begin
  Result := Logado and (FUsuario.Perfil = 'atendente');
end;

function TSessao.PodeGerenciarCadastros: Boolean;
begin
  Result := EhAdmin or EhGerente;
end;

function TSessao.PodeFazerPedido: Boolean;
begin
  Result := EhAdmin or EhGerente or EhAtendente;
end;

end.
