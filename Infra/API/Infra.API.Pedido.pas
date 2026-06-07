unit Infra.API.Pedido;

interface

uses
  Infra.API.Base, Infra.API.Cliente, Model.Classes.Pedido,
  System.SysUtils, System.Generics.Collections, REST.Json;

type
  TInfraApiPedido = class(TInfraApiBase<TPedido>)
  public
    constructor Create(ACliente: TApiCliente);
    function Criar(AObj: TPedido): TPedido;
    function Atualizar(AObj: TPedido): TPedido;
    function GetAbertos: TObjectList<TPedido>;   // rota /pedidos/abertos (cabeçalho, sem itens)
    procedure Pagar(AId: Integer);               // PUT /pedidos/:id/pagar
  end;

implementation

constructor TInfraApiPedido.Create(ACliente: TApiCliente);
begin
  inherited Create(ACliente, '/pedidos');
end;

function TInfraApiPedido.Criar(AObj: TPedido): TPedido;
var
  Body, Resposta: string;
begin
  Body := TJson.ObjectToJsonString(AObj);
  Resposta := FCliente.Post(FRota, Body);
  Result := TJson.JsonToObject<TPedido>(Resposta);
end;

function TInfraApiPedido.Atualizar(AObj: TPedido): TPedido;
var
  Body, Resposta, LRota: string;
begin
  Body := TJson.ObjectToJsonString(AObj);
  LRota := FRota + '/' + IntToStr(AObj.Id);   // PUT /pedidos/{id}
  Resposta := FCliente.Put(LRota, Body);
  Result := TJson.JsonToObject<TPedido>(Resposta);
end;

function TInfraApiPedido.GetAbertos: TObjectList<TPedido>;
var
  Resposta: string;
begin
  Resposta := FCliente.Get(FRota + '/abertos');
  Result := TJson.JsonToObject<TObjectList<TPedido>>(Resposta);
end;

procedure TInfraApiPedido.Pagar(AId: Integer);
begin
  FCliente.Put(FRota + '/' + IntToStr(AId) + '/pagar', '{}');
end;

end.
