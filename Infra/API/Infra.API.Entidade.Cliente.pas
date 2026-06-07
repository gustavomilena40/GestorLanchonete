unit Infra.API.Entidade.Cliente;

interface

uses
  Infra.API.Base, Infra.API.Cliente, Model.Classes.Cliente,
  System.SysUtils, REST.Json;

type
  TInfraApiEntidadeCliente = class(TInfraApiBase<TCliente>)
  public
    constructor Create(ACliente: TApiCliente);
    function Criar(AObj: TCliente): TCliente;
    function Atualizar(AObj: TCliente): TCliente;
  end;

implementation

constructor TInfraApiEntidadeCliente.Create(ACliente: TApiCliente);
begin
  inherited Create(ACliente, '/clientes');
end;

function TInfraApiEntidadeCliente.Criar(AObj: TCliente): TCliente;
var
  Body, Resposta: string;
begin
  Body := TJson.ObjectToJsonString(AObj);
  Resposta := FCliente.Post(FRota, Body);
  Result := TJson.JsonToObject<TCliente>(Resposta);
end;

function TInfraApiEntidadeCliente.Atualizar(AObj: TCliente): TCliente;
var
  Body, Resposta, LRota: string;
begin
  Body := TJson.ObjectToJsonString(AObj);
  LRota := FRota + '/' + IntToStr(AObj.Id);
  Resposta := FCliente.Put(LRota, Body);
  Result := TJson.JsonToObject<TCliente>(Resposta);
end;

end.
