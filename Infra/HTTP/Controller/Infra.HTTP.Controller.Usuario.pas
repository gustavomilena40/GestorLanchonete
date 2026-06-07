unit Infra.HTTP.Controller.Usuario;

interface

uses
  Horse;

type
  TUsuarioController = class
  public
    class procedure RegisterRoutes;
    class procedure GetAll(Req: THorseRequest; Res: THorseResponse);
    class procedure GetById(Req: THorseRequest; Res: THorseResponse);
    class procedure Create(Req: THorseRequest; Res: THorseResponse);
    class procedure Update(Req: THorseRequest; Res: THorseResponse);
    class procedure Delete(Req: THorseRequest; Res: THorseResponse);
  end;

implementation

uses
  System.SysUtils, System.Generics.Collections, REST.Json,
  Infra.Repository.Usuario, Model.Classes.Usuario,
  Infra.Security.Hash;   // a unit do hash que ja usamos no login

class procedure TUsuarioController.RegisterRoutes;
begin
  THorse.Get   ('/usuarios',     GetAll);
  THorse.Get   ('/usuarios/:id', GetById);
  THorse.Post  ('/usuarios',     Create);
  THorse.Put   ('/usuarios/:id', Update);
  THorse.Delete('/usuarios/:id', Delete);
end;

class procedure TUsuarioController.GetAll(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TUsuarioRepository;
  Lista: TObjectList<TUsuario>;
begin
  Repo := TUsuarioRepository.Create;
  try
    Lista := Repo.GetAll;
    try
      Res.Send(TJson.ObjectToJsonString(Lista)).Status(200);
    finally
      Lista.Free;
    end;
  finally
    Repo.Free;
  end;
end;

class procedure TUsuarioController.GetById(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TUsuarioRepository;
  Obj: TUsuario;
begin
  Repo := TUsuarioRepository.Create;
  try
    Obj := Repo.GetById(Req.Params['id'].ToInteger);
    if Assigned(Obj) then
    try
      Res.Send(TJson.ObjectToJsonString(Obj)).Status(200);
    finally
      Obj.Free;
    end
    else
      Res.Send('{"error":"Usuario nao encontrado"}').Status(404);
  finally
    Repo.Free;
  end;
end;

class procedure TUsuarioController.Create(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TUsuarioRepository;
  Obj: TUsuario;
begin
  Obj := TJson.JsonToObject<TUsuario>(Req.Body);
  Repo := TUsuarioRepository.Create;
  try
    // senha vem em texto puro -> hasheia antes de gravar
    Obj.Senha := THashHelper.SHA256(Obj.Senha);
    Obj.Id := Repo.Insert(Obj);
    Obj.Senha := '';   // nao devolve a senha na resposta
    Res.Send(TJson.ObjectToJsonString(Obj)).Status(201);
  finally
    Repo.Free;
    Obj.Free;
  end;
end;

class procedure TUsuarioController.Update(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TUsuarioRepository;
  Obj, Atual: TUsuario;
begin
  Obj := TJson.JsonToObject<TUsuario>(Req.Body);
  Repo := TUsuarioRepository.Create;
  try
    Obj.Id := Req.Params['id'].ToInteger;

    // senha vazia = manter a atual; senha preenchida = hashear a nova
    if Obj.Senha.Trim.IsEmpty then
    begin
      Atual := Repo.GetById(Obj.Id);
      if Assigned(Atual) then
      try
        Obj.Senha := Atual.Senha;   // mantem o hash que ja estava
      finally
        Atual.Free;
      end;
    end
    else
      Obj.Senha := THashHelper.SHA256(Obj.Senha);   // nova senha -> hasheia

    Repo.Update(Obj);
    Obj.Senha := '';   // nao devolve a senha
    Res.Send(TJson.ObjectToJsonString(Obj)).Status(200);
  finally
    Repo.Free;
    Obj.Free;
  end;
end;

class procedure TUsuarioController.Delete(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TUsuarioRepository;
begin
  Repo := TUsuarioRepository.Create;
  try
    Repo.Delete(Req.Params['id'].ToInteger);
    Res.Send('{"message":"Usuario excluido"}').Status(200);
  finally
    Repo.Free;
  end;
end;

end.
