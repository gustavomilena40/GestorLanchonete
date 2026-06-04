unit Infra.API.Ingrediente;

interface

uses
  Infra.API.Base, Infra.API.Cliente, Model.Classes.Ingrediente, System.SysUtils,
  rest.json;

type
  TInfraApiIngrediente = class(TInfraApiBase<TIngrediente>)
  public
    constructor Create(ACliente: TApiCliente);
    function Criar(AObj: TIngrediente): TIngrediente;
    function Atualizar(AObj: TIngrediente): TIngrediente;
  end;

implementation



constructor TInfraApiIngrediente.Create(ACliente: TApiCliente);
begin
  inherited Create(ACliente, '/ingredientes');   // só diz a rota
end;

function TInfraApiIngrediente.Criar(AObj: TIngrediente): TIngrediente;
var
  Body, Resposta: string;
begin
  Body := TJson.ObjectToJsonString(AObj);
  Resposta := FCliente.Post(FRota, Body);
  Result := TJson.JsonToObject<TIngrediente>(Resposta);
end;

function TInfraApiIngrediente.Atualizar(AObj: TIngrediente): TIngrediente;
var
  Body, Resposta: string;
  LRota: string;
begin
  Body := TJson.ObjectToJsonString(AObj);
  LRota := FRota + '/' + IntToStr(AObj.Id);     // troca AObj.Id.ToString por IntToStr
  Resposta := FCliente.Put(LRota, Body);
  Result := TJson.JsonToObject<TIngrediente>(Resposta);
end;

end.
