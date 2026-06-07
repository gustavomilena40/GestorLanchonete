unit Service.HTTP.Cambio;

interface

uses
  System.SysUtils, System.Classes;

type
  // callback: sucesso (cotacao/valor convertido) ou erro (mensagem)
  TCambioCallback = reference to procedure(ASucesso: Boolean;
    ACotacao: Double; const AErro: string);

  TCambioService = class
  public
    // busca a cotacao USD-BRL de forma assincrona; chama o callback na thread de UI
    class procedure ObterCotacaoDolar(ACallback: TCambioCallback);

    // converte um valor em reais para dolar de forma assincrona
    class procedure ConverterParaDolar(AValorReais: Double; ACallback: TCambioCallback);
  end;

implementation

uses
  System.Threading, System.JSON, System.Net.HttpClient;

const
  URL_CAMBIO = 'https://economia.awesomeapi.com.br/last/USD-BRL';

class procedure TCambioService.ObterCotacaoDolar(ACallback: TCambioCallback);
begin
  TTask.Run(
    procedure
    var
      LHttp: THTTPClient;
      LResp: string;
      LJson, LUsd: TJSONObject;
      LCotacao: Double;
      LFmt: TFormatSettings;
    begin
      try
        LHttp := THTTPClient.Create;
        try
          LResp := LHttp.Get(URL_CAMBIO).ContentAsString(TEncoding.UTF8);
        finally
          LHttp.Free;
        end;

        // parse: { "USDBRL": { "bid": "5.1234", ... } }
        LJson := TJSONObject.ParseJSONValue(LResp) as TJSONObject;
        try
          LUsd := LJson.GetValue('USDBRL') as TJSONObject;

          // o bid vem como string com ponto decimal -> forca o ponto no parse
          LFmt := TFormatSettings.Create;
          LFmt.DecimalSeparator := '.';
          LCotacao := StrToFloat(LUsd.GetValue('bid').Value, LFmt);
        finally
          LJson.Free;
        end;

        TThread.Queue(nil,
          procedure
          begin
            ACallback(True, LCotacao, '');
          end);
      except
        on E: Exception do
        begin
          var LMsg := E.Message;
          TThread.Queue(nil,
            procedure
            begin
              ACallback(False, 0, LMsg);
            end);
        end;
      end;
    end);
end;

class procedure TCambioService.ConverterParaDolar(AValorReais: Double;
  ACallback: TCambioCallback);
begin
  // reusa a cotacao e ja devolve o valor convertido
  ObterCotacaoDolar(
    procedure(ASucesso: Boolean; ACotacao: Double; const AErro: string)
    begin
      if ASucesso and (ACotacao > 0) then
        ACallback(True, AValorReais / ACotacao, '')
      else
        ACallback(False, 0, AErro);
    end);
end;

end.
