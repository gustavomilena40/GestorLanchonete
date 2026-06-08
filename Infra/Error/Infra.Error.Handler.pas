unit Infra.Error.Handler;

interface

uses
  System.SysUtils, System.Classes, FMX.Forms,
    Service.Navigation.Manager, Model.Generics.Types,
  Service.Security.Sessao;   // pro TSessao (operador logado)


type
  TErrorHandler = class
  private
    class var FLock: TObject;
    class procedure GravarLog(E: Exception); static;
    class function CaminhoLog: string; static;
  public
    class constructor Create;
    class destructor Destroy;
    class procedure HandleException(Sender: TObject; E: Exception); // assinatura do OnException
  end;

implementation

uses
  System.IOUtils;

{ TErrorHandler }

class constructor TErrorHandler.Create;
begin
  FLock := TObject.Create;
end;

class destructor TErrorHandler.Destroy;
begin
  FLock.Free;
end;

class function TErrorHandler.CaminhoLog: string;
var
  LDir: string;
begin
  // subpasta 'logs' ao lado do executavel
  LDir := TPath.Combine(TPath.GetDirectoryName(ParamStr(0)), 'logs');
  if not TDirectory.Exists(LDir) then
    TDirectory.CreateDirectory(LDir);
  // um arquivo por dia
  Result := TPath.Combine(LDir, 'erros_' + FormatDateTime('yyyymmdd', Now) + '.txt');
end;

class procedure TErrorHandler.GravarLog(E: Exception);
var
  LSb: TStringBuilder;
  LUsuario: string;
begin
  LSb := TStringBuilder.Create;
  try
    // tenta pegar o operador logado no sistema (se houver sessao ativa)
    LUsuario := 'N/D';
    try
      var aSessao :=TSessao.Instancia;
      if Assigned(aSessao) and Assigned(aSessao.Usuario) then
        LUsuario := TSessao.Instancia.Usuario.Nome;
    except
      // ignora: log nunca pode crashar
    end;

    LSb.AppendLine('==================================================');
    LSb.AppendLine('  DATA/HORA : ' + FormatDateTime('dd/mm/yyyy hh:nn:ss', Now));
    LSb.AppendLine('  TIPO      : ' + E.ClassName);
    LSb.AppendLine('  MENSAGEM  : ' + E.Message);
    LSb.AppendLine('  OPERADOR  : ' + LUsuario);
    LSb.AppendLine('  USUARIO SO: ' + GetEnvironmentVariable('USERNAME'));
    LSb.AppendLine('  MAQUINA   : ' + GetEnvironmentVariable('COMPUTERNAME'));
    LSb.AppendLine('  SO        : ' + TOSVersion.ToString);
    LSb.AppendLine('  APP       : ' + ExtractFileName(ParamStr(0)));

    // inner exception, se houver
    if Assigned(E.InnerException) then
    begin
      LSb.AppendLine('  --- INNER EXCEPTION ---');
      LSb.AppendLine('  TIPO      : ' + E.InnerException.ClassName);
      LSb.AppendLine('  MENSAGEM  : ' + E.InnerException.Message);
    end;

    LSb.AppendLine('==================================================');
    LSb.AppendLine;
  except
    // se montar o texto falhar por algum motivo, garante ao menos o minimo
    LSb.Clear;
    LSb.AppendLine(Format('[%s] %s: %s',
      [FormatDateTime('yyyy-mm-dd hh:nn:ss', Now), E.ClassName, E.Message]));
  end;

  TMonitor.Enter(FLock);
  try
    try
      TFile.AppendAllText(CaminhoLog, LSb.ToString, TEncoding.UTF8);
    except
      // se ate o log falhar, nao crashar dentro do handler de erro
    end;
  finally
    TMonitor.Exit(FLock);
    LSb.Free;
  end;
end;

class procedure TErrorHandler.HandleException(Sender: TObject; E: Exception);
begin
  // 1. registra no txt
  GravarLog(E);

  // 2. mostra popup amigavel
  TNavigationManager.Mensagem('Ocorreu um erro',
    'Algo deu errado: ' + E.Message, MTErro);
end;

end.
