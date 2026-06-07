unit Infra.HTTP.Controller.Cliente;

interface

uses
  Horse;

type
  TClienteController = class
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
  Infra.Repository.Cliente, Model.Classes.Cliente;

class procedure TClienteController.RegisterRoutes;
begin
  THorse.Get   ('/clientes',     GetAll);
  THorse.Get   ('/clientes/:id', GetById);
  THorse.Post  ('/clientes',     Create);
  THorse.Put   ('/clientes/:id', Update);
  THorse.Delete('/clientes/:id', Delete);
end;

class procedure TClienteController.GetAll(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TClienteRepository;
  Lista: TObjectList<TCliente>;
begin
  Repo := TClienteRepository.Create;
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

class procedure TClienteController.GetById(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TClienteRepository;
  Obj: TCliente;
begin
  Repo := TClienteRepository.Create;
  try
    Obj := Repo.GetById(Req.Params['id'].ToInteger);
    if Assigned(Obj) then
    try
      Res.Send(TJson.ObjectToJsonString(Obj)).Status(200);
    finally
      Obj.Free;
    end
    else
      Res.Send('{"error":"Cliente nao encontrado"}').Status(404);
  finally
    Repo.Free;
  end;
end;

class procedure TClienteController.Create(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TClienteRepository;
  Obj: TCliente;
begin
  Obj := TJson.JsonToObject<TCliente>(Req.Body);
  Repo := TClienteRepository.Create;
  try
    Obj.Id := Repo.Insert(Obj);
    Res.Send(TJson.ObjectToJsonString(Obj)).Status(201);
  finally
    Repo.Free;
    Obj.Free;
  end;
end;

class procedure TClienteController.Update(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TClienteRepository;
  Obj: TCliente;
begin
  Obj := TJson.JsonToObject<TCliente>(Req.Body);
  Repo := TClienteRepository.Create;
  try
    Obj.Id := Req.Params['id'].ToInteger;
    Repo.Update(Obj);
    Res.Send(TJson.ObjectToJsonString(Obj)).Status(200);
  finally
    Repo.Free;
    Obj.Free;
  end;
end;

class procedure TClienteController.Delete(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TClienteRepository;
begin
  Repo := TClienteRepository.Create;
  try
    Repo.Delete(Req.Params['id'].ToInteger);
    Res.Send('{"message":"Cliente excluido"}').Status(200);
  finally
    Repo.Free;
  end;
end;

end.
