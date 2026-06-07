unit Infra.API.Util;

interface

type
  TApiUtil = class
  public
    // extrai o campo "error" de um JSON de erro da API.
    // se nao for JSON valido, devolve o texto original (fallback).
    class function ExtrairMensagemErro(const ABody: string): string; static;
  end;

// versao funcao livre, pra chamar direto sem qualificar a classe
function ExtrairMensagemErro(const ABody: string): string;

implementation

uses
  System.SysUtils, System.JSON;

function ExtrairMensagemErro(const ABody: string): string;
var
  LJson: TJSONValue;
  LErro: TJSONValue;
begin
  Result := ABody;   // fallback: o corpo original

  if ABody.Trim.IsEmpty then
    Exit;

  LJson := TJSONObject.ParseJSONValue(ABody);
  if not Assigned(LJson) then
    Exit;   // nao era JSON -> devolve o corpo cru
  try
    if LJson is TJSONObject then
    begin
      LErro := TJSONObject(LJson).GetValue('error');
      if Assigned(LErro) then
        Result := LErro.Value
      else
      begin
        // tenta "message" tambem, caso a API use esse campo
        LErro := TJSONObject(LJson).GetValue('message');
        if Assigned(LErro) then
          Result := LErro.Value;
      end;
    end;
  finally
    LJson.Free;
  end;
end;

{ TApiUtil }

class function TApiUtil.ExtrairMensagemErro(const ABody: string): string;
begin
  Result := Infra.API.Util.ExtrairMensagemErro(ABody);
end;

end.
