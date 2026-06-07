unit Infra.HTTP.Controller.Produto;

interface

uses
  Horse,System.NetEncoding,System.JSON;

type
  TProdutoController = class
  public
    class procedure RegisterRoutes;

    class procedure GetAll(Req: THorseRequest; Res: THorseResponse);
    class procedure GetById(Req: THorseRequest; Res: THorseResponse);
    class procedure Create(Req: THorseRequest; Res: THorseResponse);
    class procedure Update(Req: THorseRequest; Res: THorseResponse);
    class procedure Delete(Req: THorseRequest; Res: THorseResponse);
    class procedure GetImagem(Req: THorseRequest; Res: THorseResponse);
    class procedure SetImagem(Req: THorseRequest; Res: THorseResponse);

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
  THorse.Get('/produtos/:id/imagem', GetImagem);
  THorse.Put('/produtos/:id/imagem', SetImagem);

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
    try
      Repo.Delete(Req.Params['id'].ToInteger);
      Res.Send('{"message":"Produto excluido"}').Status(200);
    except
      on E: Exception do
      begin
        if Pos('FOREIGN KEY', UpperCase(E.Message)) > 0 then
          Res.Send('{"error":"Nao e possivel excluir: produto em uso em pedidos. Ou com ingrediente vinculado"}').Status(409)
        else
          Res.Send(Format('{"error":"%s"}', [E.Message])).Status(400);
      end;
    end;
  finally
    Repo.Free;
  end;
end;


class procedure TProdutoController.GetImagem(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TProdutoRepository;
  Bytes: TBytes;
  Base64: string;
begin
  Repo := TProdutoRepository.Create;
  try
    Bytes := Repo.GetImagem(Req.Params['id'].ToInteger);
    if Length(Bytes) > 0 then
      Base64 := TNetEncoding.Base64.EncodeBytesToString(Bytes)
    else
      Base64 := '';
    Res.Send(Format('{"imagem":"%s"}', [Base64])).Status(200);
  finally
    Repo.Free;
  end;
end;

class procedure TProdutoController.SetImagem(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TProdutoRepository;
  LJson: TJSONObject;
  Base64: string;
  Bytes: TBytes;
begin
  LJson := TJSONObject.ParseJSONValue(Req.Body) as TJSONObject;
  try
    Base64 := LJson.GetValue('imagem').Value;
    Bytes := TNetEncoding.Base64.DecodeStringToBytes(Base64);
    Repo := TProdutoRepository.Create;
    try
      Repo.SetImagem(Req.Params['id'].ToInteger, Bytes);
      Res.Send('{"message":"Imagem salva"}').Status(200);
    finally
      Repo.Free;
    end;
  finally
    LJson.Free;
  end;
end;

end.
