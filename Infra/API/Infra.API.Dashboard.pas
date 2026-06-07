unit Infra.API.Dashboard;

interface

uses
  Infra.API.Cliente, Model.Classes.Dashboard,
  System.SysUtils, REST.Json;

type
  TInfraApiDashboard = class
  private
    FCliente: TApiCliente;
  public
    constructor Create(ACliente: TApiCliente);
    // periodo no formato yyyy-mm-dd; retorna o relatorio montado pelo back
    function GetDashboard(const AInicio, AFim: string): TDashboard;
  end;

implementation

constructor TInfraApiDashboard.Create(ACliente: TApiCliente);
begin
  inherited Create;
  FCliente := ACliente;
end;

function TInfraApiDashboard.GetDashboard(const AInicio, AFim: string): TDashboard;
var
  LRota, LResposta: string;
begin
  LRota := Format('/dashboard?inicio=%s&fim=%s', [AInicio, AFim]);
  LResposta := FCliente.Get(LRota);
  Result := TJson.JsonToObject<TDashboard>(LResposta);
end;

end.
