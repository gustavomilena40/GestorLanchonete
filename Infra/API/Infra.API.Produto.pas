unit Infra.API.Produto;

interface

uses
  Infra.API.Base, Infra.API.Cliente, Model.Classes.Produto,
  System.SysUtils, REST.Json;

type
  TInfraApiProduto = class(TInfraApiBase<TProduto>)
  public
    constructor Create(ACliente: TApiCliente);
    function Criar(AObj: TProduto): TProduto;
    function Atualizar(AObj: TProduto): TProduto;
  end;

implementation

constructor TInfraApiProduto.Create(ACliente: TApiCliente);
begin
  inherited Create(ACliente, '/produtos');
end;

function TInfraApiProduto.Criar(AObj: TProduto): TProduto;
var
  Body, Resposta: string;
begin
  Body := TJson.ObjectToJsonString(AObj);
  Resposta := FCliente.Post(FRota, Body);
  Result := TJson.JsonToObject<TProduto>(Resposta);
end;

function TInfraApiProduto.Atualizar(AObj: TProduto): TProduto;
var
  Body, Resposta: string;
  LRota: string;
begin
  Body := TJson.ObjectToJsonString(AObj);
  LRota := FRota + '/' + IntToStr(AObj.Id);
  Resposta := FCliente.Put(LRota, Body);
  Result := TJson.JsonToObject<TProduto>(Resposta);
end;

end.
