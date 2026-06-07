unit Infra.HTTP.Controller.Categoria;

interface

uses
  Horse;

type
  TCategoriaController = class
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
  Infra.Repository.Categoria, Model.classes.Categoria;

class procedure TCategoriaController.RegisterRoutes;
begin
  THorse.Get   ('/categoria',     GetAll);
  THorse.Get   ('/categoria/:id', GetById);
  THorse.Post  ('/categoria',     Create);
  THorse.Put   ('/categoria/:id', Update);
  THorse.Delete('/categoria/:id', Delete);
end;

class procedure TCategoriaController.GetAll(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TCategoriaRepository;
  Lista: TObjectList<TCategoria>;
begin
  Repo := TCategoriaRepository.Create;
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

class procedure TCategoriaController.GetById(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TCategoriaRepository;
  Obj: TCategoria;
begin
  Repo := TCategoriaRepository.Create;
  try
    Obj := Repo.GetById(Req.Params['id'].ToInteger);
    if Assigned(Obj) then
    try
      Res.Send(TJson.ObjectToJsonString(Obj)).Status(200);
    finally
      Obj.Free;
    end
    else
      Res.Send('{"error":"Categoria não encontrada"}').Status(404);
  finally
    Repo.Free;
  end;
end;

class procedure TCategoriaController.Create(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TCategoriaRepository;
  Obj: TCategoria;
begin
  Obj := TJson.JsonToObject<TCategoria>(Req.Body);
  Repo := TCategoriaRepository.Create;
  try
    Obj.Id := Repo.Insert(Obj);
    Res.Send(TJson.ObjectToJsonString(Obj)).Status(201);
  finally
    Repo.Free;
    Obj.Free;
  end;
end;

class procedure TCategoriaController.Update(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TCategoriaRepository;
  Obj: TCategoria;
begin
  Obj := TJson.JsonToObject<TCategoria>(Req.Body);
  Repo := TCategoriaRepository.Create;
  try
    Obj.Id := Req.Params['id'].ToInteger;
    Repo.Update(Obj);
    Res.Send(TJson.ObjectToJsonString(Obj)).Status(200);
  finally
    Repo.Free;
    Obj.Free;
  end;
end;

class procedure TCategoriaController.Delete(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TCategoriaRepository;
begin
  Repo := TCategoriaRepository.Create;
  try
    try
    Repo.Delete(Req.Params['id'].ToInteger);
    Res.Send('{"message":"Categoria excluída"}').Status(200);
    except
      on E: Exception do
      begin
              // FK ou outro erro de exclusao -> mensagem amigavel
        if Pos('FOREIGN KEY', UpperCase(E.Message)) > 0 then
          Res.Send('{"error":"Nao e possivel excluir: ingrediente em uso em produtos ou pedidos."}').Status(409)
        else
          Res.Send(Format('{"error":"%s"}', [E.Message])).Status(400);
      end;

    end;
  finally
    Repo.Free;
  end;
end;

end.
