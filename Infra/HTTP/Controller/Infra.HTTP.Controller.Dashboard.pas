unit Infra.HTTP.Controller.Dashboard;

interface

uses
  Horse;

type
  TDashboardController = class
  public
    class procedure RegisterRoutes;
    class procedure GetDashboard(Req: THorseRequest; Res: THorseResponse);
  end;

implementation

uses
  System.SysUtils, System.DateUtils, REST.Json,
  Infra.Repository.Dashboard, Model.Classes.Dashboard;

class procedure TDashboardController.RegisterRoutes;
begin
  THorse.Get('/dashboard', GetDashboard);
end;

// GET /dashboard?inicio=yyyy-mm-dd&fim=yyyy-mm-dd
// periodo inclusivo nos dois extremos; o fim e convertido para "dia seguinte"
// (exclusivo) porque a data dos pedidos tem hora (ex: 2026-06-06T18:48:01Z).
class procedure TDashboardController.GetDashboard(Req: THorseRequest; Res: THorseResponse);
var
  Repo: TDashboardRepository;
  Dash: TDashboard;
  LInicio, LFim, LFimExclusivo: string;
  LData: TDateTime;
begin
  // defaults: se nao vier periodo, usa o dia de hoje
  LInicio := Req.Query['inicio'];
  LFim    := Req.Query['fim'];

  if LInicio = '' then
    LInicio := FormatDateTime('yyyy-mm-dd', Now);
  if LFim = '' then
    LFim := FormatDateTime('yyyy-mm-dd', Now);

  // fim exclusivo = fim + 1 dia (pega o dia inteiro mesmo com hora gravada)
  if TryStrToDate(LFim, LData, TFormatSettings.Create('en-US')) or
     TryISO8601ToDate(LFim, LData) then
    LFimExclusivo := FormatDateTime('yyyy-mm-dd', IncDay(LData, 1))
  else
    LFimExclusivo := LFim;   // fallback: usa como veio

  try
    Repo := TDashboardRepository.Create;
    try
      Dash := Repo.GetDashboard(LInicio, LFimExclusivo);
      try
        Res.Send(TJson.ObjectToJsonString(Dash)).Status(200);
      finally
        Dash.Free;
      end;
    finally
      Repo.Free;
    end;
  except
    on E: Exception do
      Res.Send(Format('{"error":"%s"}', [E.Message])).Status(400);
  end;
end;

end.
