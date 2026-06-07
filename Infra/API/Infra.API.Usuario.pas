unit Infra.API.Usuario;

interface

uses
  Infra.API.Base, Infra.API.Cliente, Model.Classes.Usuario,
  System.SysUtils, REST.Json;

type
  TInfraApiUsuario = class(TInfraApiBase<TUsuario>)
  public
    constructor Create(ACliente: TApiCliente);
    function Criar(AObj: TUsuario): TUsuario;
    function Atualizar(AObj: TUsuario): TUsuario;
  end;

implementation

constructor TInfraApiUsuario.Create(ACliente: TApiCliente);
begin
  inherited Create(ACliente, '/usuarios');
end;

function TInfraApiUsuario.Criar(AObj: TUsuario): TUsuario;
var
  Body, Resposta: string;
begin
  Body := TJson.ObjectToJsonString(AObj);
  Resposta := FCliente.Post(FRota, Body);
  Result := TJson.JsonToObject<TUsuario>(Resposta);
end;

function TInfraApiUsuario.Atualizar(AObj: TUsuario): TUsuario;
var
  Body, Resposta: string;
  LRota: string;
begin
  Body := TJson.ObjectToJsonString(AObj);
  LRota := FRota + '/' + IntToStr(AObj.Id);
  Resposta := FCliente.Put(LRota, Body);
  Result := TJson.JsonToObject<TUsuario>(Resposta);
end;

end.
