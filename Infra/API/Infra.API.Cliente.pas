unit Infra.API.Cliente;

interface

uses
  System.SysUtils, System.Classes, System.Net.HttpClient,
  System.Net.HttpClientComponent, System.Net.URLClient;

type
  EApiException = class(Exception)
  private
    FStatusCode: Integer;
  public
    constructor Create(AStatusCode: Integer; const AMensagem: string);
    property StatusCode: Integer read FStatusCode;
  end;

  TApiCliente = class
  private
    FHttp: TNetHTTPClient;
    FBaseUrl: string;
    function MontarUrl(const ARota: string): string;
    function ProcessarResposta(AResp: IHTTPResponse): string;
    function CorpoComoStream(const ABody: string): TStream;
  public
    constructor Create(const ABaseUrl: string);
    destructor Destroy; override;

    function Get(const ARota: string): string;
    function Post(const ARota, ABody: string): string;
    function Put(const ARota, ABody: string): string;
    function Delete(const ARota: string): string;
  end;

implementation

{ EApiException }

constructor EApiException.Create(AStatusCode: Integer; const AMensagem: string);
begin
  inherited Create(AMensagem);
  FStatusCode := AStatusCode;
end;

{ TApiCliente }

constructor TApiCliente.Create(const ABaseUrl: string);
begin
  inherited Create;
  FBaseUrl := ABaseUrl;
  FHttp := TNetHTTPClient.Create(nil);
  FHttp.ContentType := 'application/json';
  FHttp.AcceptCharSet := 'utf-8';
  FHttp.ConnectionTimeout := 10000;
  FHttp.ResponseTimeout := 15000;
end;

destructor TApiCliente.Destroy;
begin
  FHttp.Free;
  inherited;
end;

function TApiCliente.MontarUrl(const ARota: string): string;
begin
  // junta base + rota evitando barra dupla
  Result := FBaseUrl.TrimRight(['/']) + '/' + ARota.TrimLeft(['/']);
end;

function TApiCliente.CorpoComoStream(const ABody: string): TStream;
begin
  Result := TStringStream.Create(ABody, TEncoding.UTF8);
end;

function TApiCliente.ProcessarResposta(AResp: IHTTPResponse): string;
begin
  Result := AResp.ContentAsString(TEncoding.UTF8);

  // 2xx = sucesso; qualquer outra coisa vira excecao
  if (AResp.StatusCode < 200) or (AResp.StatusCode >= 300) then
    raise EApiException.Create(AResp.StatusCode, Result);
end;

function TApiCliente.Get(const ARota: string): string;
begin
  Result := ProcessarResposta(FHttp.Get(MontarUrl(ARota)));
end;

function TApiCliente.Post(const ARota, ABody: string): string;
var
  LStream: TStream;
begin
  LStream := CorpoComoStream(ABody);
  try
    Result := ProcessarResposta(FHttp.Post(MontarUrl(ARota), LStream));
  finally
    LStream.Free;
  end;
end;

function TApiCliente.Put(const ARota, ABody: string): string;
var
  LStream: TStream;
begin
  LStream := CorpoComoStream(ABody);
  try
    Result := ProcessarResposta(FHttp.Put(MontarUrl(ARota), LStream));
  finally
    LStream.Free;
  end;
end;

function TApiCliente.Delete(const ARota: string): string;
begin
  Result := ProcessarResposta(FHttp.Delete(MontarUrl(ARota)));
end;

end.
