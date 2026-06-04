unit Infra.HTTP.Controller.Produto;

interface

uses
  Horse;

type
  TProdutoController = class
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
  Infra.Repository.Produto, Model.classes.Produto;

class procedure TProdutoController.RegisterRoutes;
begin
  THorse.Get   ('/produtos',     GetAll);
  THorse.Get   ('/produtos/:id', GetById);
  THorse.Post  ('/produtos',     Create);
  THorse.Put   ('/produtos/:id', Update);
  THorse.Delete('/produtos/:id', Delete);
end;

class procedure TProdutoController.GetAll(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TProdutoRepository;
  Lista: TObjectList<TProduto>;
begin
  Repo := TProdutoRepository.Create;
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

class procedure TProdutoController.GetById(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TProdutoRepository;
  Obj: TProduto;
begin
  Repo := TProdutoRepository.Create;
  try
    Obj := Repo.GetById(Req.Params['id'].ToInteger);
    if Assigned(Obj) then
    try
      Res.Send(TJson.ObjectToJsonString(Obj)).Status(200);
    finally
      Obj.Free;
    end
    else
      Res.Send('{"error":"Produto não encontrado"}').Status(404);
  finally
    Repo.Free;
  end;
end;

class procedure TProdutoController.Create(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TProdutoRepository;
  Obj: TProduto;
begin
  Obj := TJson.JsonToObject<TProduto>(Req.Body);
  Repo := TProdutoRepository.Create;
  try
    Obj.Id := Repo.Insert(Obj);
    Res.Send(TJson.ObjectToJsonString(Obj)).Status(201);
  finally
    Repo.Free;
    Obj.Free;
  end;
end;

class procedure TProdutoController.Update(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TProdutoRepository;
  Obj: TProduto;
begin
  Obj := TJson.JsonToObject<TProduto>(Req.Body);
  Repo := TProdutoRepository.Create;
  try
    Obj.Id := Req.Params['id'].ToInteger;
    Repo.Update(Obj);
    Res.Send(TJson.ObjectToJsonString(Obj)).Status(200);
  finally
    Repo.Free;
    Obj.Free;
  end;
end;

class procedure TProdutoController.Delete(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TProdutoRepository;
begin
  Repo := TProdutoRepository.Create;
  try
    Repo.Delete(Req.Params['id'].ToInteger);
    Res.Send('{"message":"Produto excluído"}').Status(200);
  finally
    Repo.Free;
  end;
end;

end.
