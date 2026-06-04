unit Infra.API.Base;

interface

uses
  System.Generics.Collections,
  Infra.API.Cliente;

type
  TInfraApiBase<T: class, constructor> = class
  protected
    FCliente: TApiCliente;
    FRota: string;
    function DesserializarLista(const AJson: string): TObjectList<T>;
    function DesserializarObjeto(const AJson: string): T;
  public
    constructor Create(ACliente: TApiCliente; const ARota: string);

    function GetTodos: TObjectList<T>;
    function GetPorId(AId: Integer): T;
    procedure Excluir(AId: Integer);
  end;

implementation

uses
  System.SysUtils, System.JSON, REST.Json;

constructor TInfraApiBase<T>.Create(ACliente: TApiCliente; const ARota: string);
begin
  inherited Create;
  FCliente := ACliente;   // cliente compartilhado, injetado pelo Manager
  FRota := ARota;         // ex: '/ingredientes'
end;

function TInfraApiBase<T>.DesserializarLista(const AJson: string): TObjectList<T>;
begin
  Result := TJson.JsonToObject<TObjectList<T>>(AJson);
end;

function TInfraApiBase<T>.DesserializarObjeto(const AJson: string): T;
begin
  Result := TJson.JsonToObject<T>(AJson);
end;

function TInfraApiBase<T>.GetTodos: TObjectList<T>;
var
  Resposta: string;
begin
  Resposta := FCliente.Get(FRota);
  Result := DesserializarLista(Resposta);
end;

function TInfraApiBase<T>.GetPorId(AId: Integer): T;
var
  Resposta: string;
begin
  Resposta := FCliente.Get(FRota + '/' + AId.ToString);
  Result := DesserializarObjeto(Resposta);
end;

procedure TInfraApiBase<T>.Excluir(AId: Integer);
begin
  FCliente.Delete(FRota + '/' + AId.ToString);
end;

end.
