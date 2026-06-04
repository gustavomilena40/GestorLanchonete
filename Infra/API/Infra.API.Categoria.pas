unit Infra.API.Categoria;

interface

uses
  Infra.API.Base, Infra.API.Cliente, Model.Classes.Categoria, System.SysUtils,
  rest.json;

type
  TInfraApiCategoria = class(TInfraApiBase<TCategoria>)
  public
    constructor Create(ACliente: TApiCliente);
    function Criar(AObj: TCategoria): TCategoria;
    function Atualizar(AObj: TCategoria): TCategoria;
  end;

implementation



constructor TInfraApiCategoria.Create(ACliente: TApiCliente);
begin
  inherited Create(ACliente, '/categoria');
end;

function TInfraApiCategoria.Criar(AObj: TCategoria): TCategoria;
var
  Body, Resposta: string;
begin
  Body := TJson.ObjectToJsonString(AObj);
  Resposta := FCliente.Post(FRota, Body);
  Result := TJson.JsonToObject<TCategoria>(Resposta);
end;

function TInfraApiCategoria.Atualizar(AObj: TCategoria): TCategoria;
var
  Body, Resposta: string;
  LRota: string;
begin
  Body := TJson.ObjectToJsonString(AObj);
  LRota := FRota + '/' + IntToStr(AObj.Id);
  Resposta := FCliente.Put(LRota, Body);
  Result := TJson.JsonToObject<TCategoria>(Resposta);
end;

end.
