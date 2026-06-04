unit Infra.HTTP.Controller.Ingrediente;

interface

uses
  Horse;

type
  TIngredienteController = class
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
  Infra.Repository.Ingrediente, Model.classes.Ingrediente;

class procedure TIngredienteController.RegisterRoutes;
begin
  THorse.Get   ('/ingredientes',     GetAll);
  THorse.Get   ('/ingredientes/:id', GetById);
  THorse.Post  ('/ingredientes',     Create);
  THorse.Put   ('/ingredientes/:id', Update);
  THorse.Delete('/ingredientes/:id', Delete);
end;

class procedure TIngredienteController.GetAll(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TIngredienteRepository;
  Lista: TObjectList<TIngrediente>;
begin
  Repo := TIngredienteRepository.Create;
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

class procedure TIngredienteController.GetById(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TIngredienteRepository;
  Obj: TIngrediente;
begin
  Repo := TIngredienteRepository.Create;
  try
    Obj := Repo.GetById(Req.Params['id'].ToInteger);
    if Assigned(Obj) then
    try
      Res.Send(TJson.ObjectToJsonString(Obj)).Status(200);
    finally
      Obj.Free;
    end
    else
      Res.Send('{"error":"Ingrediente não encontrado"}').Status(404);
  finally
    Repo.Free;
  end;
end;

class procedure TIngredienteController.Create(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TIngredienteRepository;
  Obj: TIngrediente;
begin
  Obj := TJson.JsonToObject<TIngrediente>(Req.Body);
  Repo := TIngredienteRepository.Create;
  try
    Obj.Id := Repo.Insert(Obj);
    Res.Send(TJson.ObjectToJsonString(Obj)).Status(201);
  finally
    Repo.Free;
    Obj.Free;
  end;
end;

class procedure TIngredienteController.Update(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TIngredienteRepository;
  Obj: TIngrediente;
begin
  Obj := TJson.JsonToObject<TIngrediente>(Req.Body);
  Repo := TIngredienteRepository.Create;
  try
    Obj.Id := Req.Params['id'].ToInteger;   // id vem da URL
    Repo.Update(Obj);
    Res.Send(TJson.ObjectToJsonString(Obj)).Status(200);
  finally
    Repo.Free;
    Obj.Free;
  end;
end;

class procedure TIngredienteController.Delete(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TIngredienteRepository;
begin
  Repo := TIngredienteRepository.Create;
  try
    Repo.Delete(Req.Params['id'].ToInteger);
    Res.Send('{"message":"Ingrediente excluído"}').Status(200);
  finally
    Repo.Free;
  end;
end;

end.
