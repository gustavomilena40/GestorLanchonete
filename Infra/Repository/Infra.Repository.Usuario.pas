unit Infra.Repository.Usuario;

interface

uses
  Infra.Repository.Generic, Model.classes.Usuario;

type
  TUsuarioRepository = class(TRepositoryGeneric<TUsuario>)
  public
    constructor Create;
    function Insert(AObj: TUsuario): Integer;
    function BuscarPorLogin(const ALogin: string): TUsuario;
  end;

implementation

uses
  System.SysUtils;

constructor TUsuarioRepository.Create;
begin
  inherited Create('usuarios');
end;

function TUsuarioRepository.Insert(AObj: TUsuario): Integer;
begin
  FDM.FQuery.SQL.Text :=
    'INSERT INTO usuarios (nome, login, senha, perfil) ' +
    'VALUES (:nome, :login, :senha, :perfil)';
  FDM.FQuery.ParamByName('nome').AsString   := AObj.Nome;
  FDM.FQuery.ParamByName('login').AsString  := AObj.Login;
  FDM.FQuery.ParamByName('senha').AsString  := AObj.Senha;   // já vem com hash
  FDM.FQuery.ParamByName('perfil').AsString := AObj.Perfil;
  FDM.FQuery.ExecSQL;

  FDM.FQuery.SQL.Text := 'SELECT last_insert_rowid() AS id';
  FDM.FQuery.Open;
  Result := FDM.FQuery.FieldByName('id').AsInteger;
  FDM.FQuery.Close;
end;

function TUsuarioRepository.BuscarPorLogin(const ALogin: string): TUsuario;
begin
  Result := nil;
  FDM.FQuery.SQL.Text := 'SELECT * FROM usuarios WHERE login = :login';
  FDM.FQuery.ParamByName('login').AsString := ALogin;
  FDM.FQuery.Open;
  try
    if not FDM.FQuery.IsEmpty then
    begin
      Result := TUsuario.Create;
      Result.Id     := FDM.FQuery.FieldByName('id').AsInteger;
      Result.Nome   := FDM.FQuery.FieldByName('nome').AsString;
      Result.Login  := FDM.FQuery.FieldByName('login').AsString;
      Result.Senha  := FDM.FQuery.FieldByName('senha').AsString;
      Result.Perfil := FDM.FQuery.FieldByName('perfil').AsString;
    end;
  finally
    FDM.FQuery.Close;
  end;
end;

end.
